# Generate secure keys for environment variables

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Generating Secure Keys" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

function New-RandomKey {
    param([int]$Length = 32)
    $bytes = New-Object byte[] $Length
    [Security.Cryptography.RNGCryptoServiceProvider]::Create().GetBytes($bytes)
    return [Convert]::ToBase64String($bytes)
}

$secretKey = New-RandomKey -Length 32
$jwtSecretKey = New-RandomKey -Length 32

Write-Host "Generated keys (save these in backend/.env):" -ForegroundColor Yellow
Write-Host ""
Write-Host "SECRET_KEY=$secretKey" -ForegroundColor Green
Write-Host "JWT_SECRET_KEY=$jwtSecretKey" -ForegroundColor Green
Write-Host ""
Write-Host "Copy these to your backend/.env file" -ForegroundColor Cyan
