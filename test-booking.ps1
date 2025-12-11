# Substitueix aquest token pel que has vist als logs (el complet, no només els primers 20 caràcters)
$token = 'eyJhbGciOiJIUzM4NCJ9.eyJzdWIiOiJsaWRpYUBleGFtcGxlLmNvbSIsImlhdCI6MTc2NTMxMzk3MywiZXhwIjoxNzY1NDAwMzczfQ.9E3Q67xFNiuiBaDlZHmlX6neZjxH1D_YBmnsAQPyRXrvj5B8dxBY1VYJ1P_j5X3k'

$headers = @{
    'Content-Type' = 'application/json'
    'Authorization' = "Bearer $token"
}

$body = @{
    flightNumber = 'AI2286'
    adults = 1
    children = 0
    infants = 0
    cabinBag = 0
    checkedBag = 0
    passengers = @(
        @{
            firstName = 'John'
            lastName = 'Doe'
            documentNumber = 'ABC123456'
            documentType = 'PASSPORT'
            birthDate = '1990-01-01'
            type = 'ADULT'
        }
    )
} | ConvertTo-Json -Depth 10

Write-Host 'Sending request...'
try {
    $response = Invoke-WebRequest -Uri 'http://192.168.1.181:8080/api/bookings' -Method Post -Headers $headers -Body $body
    Write-Host "Status: $($response.StatusCode)"
    Write-Host "Body: $($response.Content)"
} catch {
    Write-Host "Error: $($_.Exception.Message)"
    Write-Host "Response: $($_.Exception.Response)"
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        Write-Host "Body: $($reader.ReadToEnd())"
    }
}
