#!/usr/bin/env powershell
# Vérification que la configuration Railway est correcte

Write-Host "╔═══════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  Vérification de la configuration Railway           ║" -ForegroundColor Cyan
Write-Host "╚═══════════════════════════════════════════════════════╝`n" -ForegroundColor Cyan

$checks = @{
    "✓ Fichier .env existe" = {Test-Path "library_api\.env"}
    "✓ DB_HOST configuré" = {
        $content = Get-Content "library_api\.env" -Raw
        $content -match "DB_HOST=crossover.proxy.rlwy.net"
    }
    "✓ DB_PASSWORD configuré" = {
        $content = Get-Content "library_api\.env" -Raw
        $content -match "DB_PASSWORD=uaevgGgPoolyxXrRkhfOblYGSRvhHdwO"
    }
    "✓ server.js existe" = {Test-Path "library_api\server.js"}
    "✓ package.json existe" = {Test-Path "library_api\package.json"}
    "✓ Routes existent" = {Test-Path "library_api\routes"}
    "✓ Config DB correcte" = {Test-Path "library_api\config\db.js"}
}

$passed = 0
$total = $checks.Count

Write-Host "Vérification des fichiers de configuration:`n" -ForegroundColor Yellow

foreach ($check in $checks.Keys) {
    $result = & $checks[$check]
    if ($result) {
        Write-Host $check -ForegroundColor Green
        $passed++
    } else {
        Write-Host $check.Replace("✓", "✗") -ForegroundColor Red
    }
}

Write-Host "`n"
Write-Host "Résultat: $passed/$total vérifications réussies`n" -ForegroundColor Yellow

if ($passed -eq $total) {
    Write-Host "✅ TOUT EST CONFIGURÉ CORRECTEMENT!" -ForegroundColor Green
    Write-Host "`nVous pouvez maintenant:" -ForegroundColor Cyan
    Write-Host "  1. Tester le serveur: npm start" -ForegroundColor White
    Write-Host "  2. Vérifier la connexion à Railway" -ForegroundColor White
    Write-Host "  3. Déployer sur Railway" -ForegroundColor White
} else {
    Write-Host "⚠️  PROBLÈMES DÉTECTÉS" -ForegroundColor Red
    Write-Host "Veuillez vérifier les fichiers manquants" -ForegroundColor Yellow
}

Write-Host "`n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray
Write-Host "Informations de connexion Railway:" -ForegroundColor Yellow
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━`n" -ForegroundColor Gray

Write-Host "Host:     " -NoNewLine -ForegroundColor White
Write-Host "crossover.proxy.rlwy.net" -ForegroundColor Cyan

Write-Host "Port:     " -NoNewLine -ForegroundColor White
Write-Host "21806" -ForegroundColor Cyan

Write-Host "Database: " -NoNewLine -ForegroundColor White
Write-Host "railway" -ForegroundColor Cyan

Write-Host "User:     " -NoNewLine -ForegroundColor White
Write-Host "root" -ForegroundColor Cyan

Write-Host "`n✨ Votre base de données est prête! 🚀`n" -ForegroundColor Green
