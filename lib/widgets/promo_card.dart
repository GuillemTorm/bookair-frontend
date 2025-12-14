import 'package:flutter/material.dart';
import '../screens/promotions/new_year_promo_screen.dart';

// `PromoCard` — targeta promocional amb imatge i CTA.
// Aquesta versió és estàtica; en producció, el `title` i `subtitle`
// es podrien obtenir des d'una API.
class PromoCard extends StatelessWidget {
  final String title;
  final String subtitle;
  const PromoCard({
    Key? key,
    this.title = 'Latest Promotions',
    this.subtitle = 'See All',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(
          image: NetworkImage('https://picsum.photos/seed/promo/800/300'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.25),
            BlendMode.darken,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Happy New Year',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Up to 30% off select destinations',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            // Botó CTA: obre la pantalla de New Year Promo
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => NewYearPromoScreen()),
                );
              },
              child: Text('See All'),
            ),
          ],
        ),
      ),
    );
  }
}
