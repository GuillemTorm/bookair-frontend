package com.bookair.backend.service;

import com.bookair.backend.model.search.FlightDocument;
import com.bookair.backend.model.search.AirportDocument;
import lombok.RequiredArgsConstructor;
import org.springframework.data.elasticsearch.client.elc.NativeQuery;
import org.springframework.data.elasticsearch.core.ElasticsearchOperations;
import org.springframework.data.elasticsearch.core.SearchHits;
import org.springframework.data.elasticsearch.core.SearchHit;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class RouteService {

    private final ElasticsearchOperations elasticsearchOperations;

    /**
     * Cerca aeroports amb origens de vols utilitzant Elasticsearch
     * @param searchText Text per buscar (nom de ciutat o codi)
     * @param limit Número màxim de resultats
     * @return Llista d'aeroports amb vols d'origen
     */
    public List<Map<String, String>> searchOrigins(String searchText, int limit) {
        System.out.println("🔍 Searching origins with text: '" + searchText + "' (limit: " + limit + ")");
        
        try {
            // Primer: obtenir codis únics d'origen des dels vols
            var flightAggQuery = NativeQuery.builder()
                    .withQuery(q -> q.matchAll(m -> m))
                    .withAggregation("unique_origins", a -> a
                            .terms(t -> t
                                    .field("originCode")
                                    .size(10000)))
                    .withMaxResults(0)
                    .build();

            var flightResults = elasticsearchOperations.search(flightAggQuery, FlightDocument.class);
            
            var originCodes = flightResults.getAggregations()
                    .get("unique_origins")
                    .aggregation()
                    .getAggregate()
                    .sterms()
                    .buckets()
                    .array()
                    .stream()
                    .map(bucket -> bucket.key().stringValue())
                    .collect(Collectors.toSet());

            System.out.println("Found " + originCodes.size() + " unique origin codes from flights");

            // Segon: buscar aeroports que coincideixin amb el text de cerca
            var airportQuery = NativeQuery.builder()
                    .withQuery(q -> {
                        if (searchText == null || searchText.trim().isEmpty()) {
                            return q.matchAll(m -> m);
                        } else {
                            return q.bool(b -> b
                                    .should(s -> s.match(m -> m
                                            .field("city")
                                            .query(searchText)
                                            .fuzziness("AUTO")))
                                    .should(s -> s.match(m -> m
                                            .field("code")
                                            .query(searchText.toUpperCase())
                                            .boost(2.0f))) // Prioritza coincidències de codi
                                    .minimumShouldMatch("1"));
                        }
                    })
                    .withMaxResults(Math.min(limit * 2, 100)) // Busca més per filtrar després
                    .build();

            var airportHits = elasticsearchOperations.search(airportQuery, AirportDocument.class);

            // Tercer: filtrar només aeroports que tinguin vols d'origen
            List<Map<String, String>> results = airportHits.getSearchHits().stream()
                    .map(SearchHit::getContent)
                    .filter(airport -> originCodes.contains(airport.getCode()))
                    .limit(limit)
                    .map(airport -> {
                        Map<String, String> result = new HashMap<>();
                        result.put("code", airport.getCode());
                        result.put("city", airport.getCity() != null ? airport.getCity() : airport.getCode());
                        return result;
                    })
                    .collect(Collectors.toList());

            System.out.println("Returning " + results.size() + " origins matching '" + searchText + "'");
            return results;

        } catch (Exception e) {
            System.err.println("❌ Error searching origins: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

                // Use scroll or search_after for large datasets
                SearchHits<AirportDocument> hits = elasticsearchOperations.search(query, AirportDocument.class);
                
                if (hits.isEmpty()) {
                    hasMore = false;
                } else {
                    for (SearchHit<AirportDocument> hit : hits) {
                        AirportDocument airport = hit.getContent();
                        if (airport.getCode() != null && airport.getCity() != null) {
                            codeToCity.put(airport.getCode(), airport.getCity());
                        }
                    }
                    
                    System.out.println("Loaded batch: " + hits.getSearchHits().size() + " airports (total: " + codeToCity.size() + ")");
                    
                    // If we got less than batchSize, we're done
                    if (hits.getSearchHits().size() < batchSize) {
                        hasMore = false;
                    }
                    
                    from += batchSize;
                }
                
                // Safety limit to prevent infinite loops
                if (from > 100000) {
                    System.out.println("WARNING: Reached safety limit of 100k airports");
                    break;
                }
            }
            
            System.out.println("✅ Total airports loaded into cache: " + codeToCity.size());
            return codeToCity;
        } catch (Exception e) {
            System.out.println("❌ ERROR in loadAllAirportCities: " + e.getMessage());
            e.printStackTrace();
            return new HashMap<>();
        }
    }

    public List<Map<String, String>> getAllOrigins() {
        try {
            var query = NativeQuery.builder()
                    .withQuery(q -> q.matchAll(m -> m))
                    .withMaxResults(10000)
                    .build();

            SearchHits<FlightDocument> searchHits = elasticsearchOperations.search(query, FlightDocument.class);

            Map<String, String> codeToCity = cachedAirportCities;
            if (codeToCity == null || codeToCity.isEmpty()) {
                System.out.println("⚠️ WARNING: Cache is empty! Reloading...");
                codeToCity = loadAllAirportCities();
                cachedAirportCities = codeToCity;
            }

            Map<String, String> finalCodeToCity = codeToCity;
            List<Map<String, String>> results = searchHits.stream()
                    .map(hit -> hit.getContent().getOriginCode())
                    .distinct()
                    .sorted()
                    .map(code -> {
                        String city = finalCodeToCity.getOrDefault(code, code);
                        return Map.of("code", code, "city", city);
                    })
                    .collect(Collectors.toList());
            
            System.out.println("📍 Returning " + results.size() + " origins");
            if (!results.isEmpty()) {
                System.out.println("   Sample: " + results.get(0));
            }
            
            return results;
        } catch (Exception e) {
            System.out.println("❌ Error getting origins: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public List<Map<String, String>> getDestinationsByOrigin(String originCode) {
        try {
            var query = NativeQuery.builder()
                    .withQuery(q -> q.term(t -> t.field("originCode.keyword").value(originCode)))
                    .withMaxResults(10000)
                    .build();

            SearchHits<FlightDocument> searchHits = elasticsearchOperations.search(query, FlightDocument.class);

            Map<String, String> codeToCity = cachedAirportCities;
            if (codeToCity == null || codeToCity.isEmpty()) {
                System.out.println("⚠️ WARNING: Cache is empty! Reloading...");
                codeToCity = loadAllAirportCities();
                cachedAirportCities = codeToCity;
            }

            Map<String, String> finalCodeToCity = codeToCity;
            List<Map<String, String>> results = searchHits.stream()
                    .map(hit -> hit.getContent().getDestinationCode())
                    .distinct()
                    .sorted()
                    .map(code -> {
                        String city = finalCodeToCity.getOrDefault(code, code);
                        return Map.of("code", code, "city", city);
                    })
                    .collect(Collectors.toList());
            
            System.out.println("📍 Returning " + results.size() + " destinations for origin " + originCode);
            if (!results.isEmpty()) {
                System.out.println("   Sample: " + results.get(0));
            }
            
            return results;
        } catch (Exception e) {
            System.out.println("❌ Error getting destinations: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Cerca aeroports amb origens de vols utilitzant Elasticsearch
     * @param searchText Text per buscar (nom de ciutat o codi)
     * @param limit Número màxim de resultats
     * @return Llista d'aeroports amb vols d'origen
     */
    public List<Map<String, String>> searchOrigins(String searchText, int limit) {
        System.out.println("🔍 Searching origins with text: '" + searchText + "' (limit: " + limit + ")");
        
        try {
            // Primer: obtenir codis únics d'origen des dels vols
            var flightAggQuery = NativeQuery.builder()
                    .withQuery(q -> q.matchAll(m -> m))
                    .withAggregation("unique_origins",
                            co.elastic.clients.elasticsearch._types.aggregations.Aggregation.of(a -> a
                                    .terms(t -> t.field("originCode").size(10000))
                            ))
                    .withMaxResults(0)
                    .build();

            SearchHits<FlightDocument> flightResults = elasticsearchOperations.search(flightAggQuery, FlightDocument.class);
            
            // Extreure codis únics
            Set<String> originCodes = new HashSet<>();
            if (flightResults.getAggregations() != null) {
                var aggs = (org.springframework.data.elasticsearch.client.elc.ElasticsearchAggregations) flightResults.getAggregations();
                var uniqueOrigins = aggs.aggregationsAsMap().get("unique_origins");
                if (uniqueOrigins != null) {
                    var aggregate = uniqueOrigins.aggregation().getAggregate();
                    if (aggregate.isSterms()) {
                        aggregate.sterms().buckets().array().forEach(bucket -> {
                            originCodes.add(bucket.key().stringValue());
                        });
                    }
                }
            }

            System.out.println("Found " + originCodes.size() + " unique origin codes from flights");
            
            if (originCodes.isEmpty()) {
                System.out.println("No origins found in flights");
                return new ArrayList<>();
            }

            // Segon: per cada codi d'origen, buscar l'aeroport amb city
            List<Map<String, String>> allOrigins = new ArrayList<>();
            for (String code : originCodes) {
                var airportQuery = NativeQuery.builder()
                        .withQuery(q -> q.match(m -> m.field("code").query(code)))
                        .withMaxResults(1)
                        .build();

                SearchHits<AirportDocument> airportHits = elasticsearchOperations.search(airportQuery, AirportDocument.class);

                String city = code; // Per defecte, usar el codi
                if (!airportHits.isEmpty()) {
                    AirportDocument airport = airportHits.getSearchHit(0).getContent();
                    if (airport.getCity() != null) {
                        city = airport.getCity();
                    }
                }
                
                allOrigins.add(Map.of("code", code, "city", city));
            }
            
            // Tercer: filtrar per text de cerca si n'hi ha
            List<Map<String, String>> results = allOrigins.stream()
                    .filter(origin -> {
                        if (searchText == null || searchText.trim().isEmpty()) {
                            return true; // Retorna tots si no hi ha cerca (fins al limit)
                        }
                        String searchLower = searchText.toLowerCase();
                        String city = origin.get("city").toLowerCase();
                        String code = origin.get("code").toLowerCase();
                        return city.contains(searchLower) || code.contains(searchLower);
                    })
                    .limit(limit)
                    .collect(Collectors.toList());

            System.out.println("Returning " + results.size() + " origins (filtered from " + allOrigins.size() + " total)");
            return results;

        } catch (Exception e) {
            System.err.println("❌ Error searching origins: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Cerca destinacions per una ciutat origen específica
     * @param originCode Codi de l'aeroport d'origen
     * @param searchText Text de cerca opcional
     * @param limit Número màxim de resultats
     */
    public List<Map<String, String>> searchDestinations(String originCode, String searchText, int limit) {
        System.out.println("🔍 Searching destinations from " + originCode + " with text: '" + searchText + "'");
        
        try {
            // Primer: obtenir codis únics de destinació per aquest origen
            var flightAggQuery = NativeQuery.builder()
                    .withQuery(q -> q.match(m -> m
                            .field("originCode")
                            .query(originCode)))
                    .withAggregation("unique_destinations",
                            co.elastic.clients.elasticsearch._types.aggregations.Aggregation.of(a -> a
                                    .terms(t -> t.field("destinationCode").size(10000))
                            ))
                    .withMaxResults(0)
                    .build();

            SearchHits<FlightDocument> flightResults = elasticsearchOperations.search(flightAggQuery, FlightDocument.class);
            
            // Extreure codis únics
            Set<String> destCodes = new HashSet<>();
            if (flightResults.getAggregations() != null) {
                var aggs = (org.springframework.data.elasticsearch.client.elc.ElasticsearchAggregations) flightResults.getAggregations();
                var uniqueDestinations = aggs.aggregationsAsMap().get("unique_destinations");
                if (uniqueDestinations != null) {
                    var aggregate = uniqueDestinations.aggregation().getAggregate();
                    if (aggregate.isSterms()) {
                        aggregate.sterms().buckets().array().forEach(bucket -> {
                            destCodes.add(bucket.key().stringValue());
                        });
                    }
                }
            }

            System.out.println("Found " + destCodes.size() + " unique destinations from " + originCode);
            
            if (destCodes.isEmpty()) {
                System.out.println("No destinations found for origin " + originCode);
                return new ArrayList<>();
            }

            // Segon: per cada codi de destinació, buscar l'aeroport amb city
            List<Map<String, String>> allDestinations = new ArrayList<>();
            for (String code : destCodes) {
                var airportQuery = NativeQuery.builder()
                        .withQuery(q -> q.match(m -> m.field("code").query(code)))
                        .withMaxResults(1)
                        .build();

                SearchHits<AirportDocument> airportHits = elasticsearchOperations.search(airportQuery, AirportDocument.class);

                String city = code; // Per defecte, usar el codi
                if (!airportHits.isEmpty()) {
                    AirportDocument airport = airportHits.getSearchHit(0).getContent();
                    if (airport.getCity() != null) {
                        city = airport.getCity();
                    }
                }
                
                allDestinations.add(Map.of("code", code, "city", city));
            }
            
            // Tercer: filtrar per text de cerca si n'hi ha
            List<Map<String, String>> results = allDestinations.stream()
                    .filter(dest -> {
                        if (searchText == null || searchText.trim().isEmpty()) {
                            return true; // Retorna tots si no hi ha cerca
                        }
                        String searchLower = searchText.toLowerCase();
                        String city = dest.get("city").toLowerCase();
                        String code = dest.get("code").toLowerCase();
                        return city.contains(searchLower) || code.contains(searchLower);
                    })
                    .limit(limit)
                    .collect(Collectors.toList());

            System.out.println("Returning " + results.size() + " destinations (filtered from " + allDestinations.size() + ")");
            return results;

        } catch (Exception e) {
            System.err.println("❌ Error searching destinations: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }
}
