# Reindex airports from SQL to Elasticsearch
Write-Host "Starting airport reindex..." -ForegroundColor Cyan

$uri = 'http://192.168.1.181:8080/api/admin/reindex-airports'

try {
    $resp = Invoke-RestMethod -Uri $uri -Method Post -Headers @{'Content-Type' = 'application/json'}
    Write-Host "SUCCESS: $resp" -ForegroundColor Green
} catch {
    Write-Host "ERROR: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Waiting 2 seconds before verifying..." -ForegroundColor Yellow
Start-Sleep -Seconds 2

Write-Host ""
Write-Host "Verifying reindex..." -ForegroundColor Cyan

$verifyUri = 'http://192.168.1.181:8080/api/routes/origins'

try {
    $verifyResp = Invoke-RestMethod -Uri $verifyUri -Method Get
    
    Write-Host "Got $(($verifyResp | Measure-Object).Count) origins" -ForegroundColor Green
    Write-Host ""
    Write-Host "First 5 origins:" -ForegroundColor Yellow
    
    $verifyResp | Select-Object -First 5 | ForEach-Object {
        Write-Host "  Code: $($_.code), City: $($_.city)"
    }
    
    Write-Host ""
    Write-Host "REINDEX COMPLETE!" -ForegroundColor Green
} catch {
    Write-Host "ERROR: $_" -ForegroundColor Red
    exit 1
}
