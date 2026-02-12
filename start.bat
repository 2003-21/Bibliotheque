@echo off
REM Script de démarrage rapide du projet pour Windows

echo ==========================================
echo Démarrage du Projet Bibliothèque
echo ==========================================

REM Vérifications
echo.
echo [1/4] Vérifications des prérequis...

where node >nul 2>nul
if %errorlevel% neq 0 (
    echo X Node.js non trouve
    exit /b 1
)
echo [OK] Node.js installé

where mysql >nul 2>nul
if %errorlevel% neq 0 (
    echo X MySQL non trouve
    exit /b 1
)
echo [OK] MySQL installé

where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo X Flutter non trouve
    exit /b 1
)
echo [OK] Flutter installé

REM Configuration Backend
echo.
echo [2/4] Configuration du backend...

cd library_api

if not exist .env (
    echo Création du fichier .env...
    copy .env.example .env
    echo.
    echo ATTENTION: Veuillez éditer library_api\.env avec vos paramètres MySQL
    pause
)

if not exist node_modules (
    echo Installation des dépendances npm...
    call npm install
)
echo [OK] Backend configuré

cd ..

REM Configuration Frontend
echo.
echo [3/4] Configuration du frontend...

if not exist build (
    echo Installation des dépendances Flutter...
    flutter pub get
    if errorlevel 1 goto error
)
echo [OK] Frontend configuré

REM Lancement
echo.
echo [4/4] Lancement des services...

echo.
echo [INFO] Démarrage du backend...
cd library_api
start "Bibliothèque API" cmd /k npm start
cd ..
echo [OK] Backend lancé

timeout /t 3 /nobreak

echo.
echo ==========================================
echo Projet Prêt!
echo ==========================================
echo.
echo Services lancés:
echo   Backend: http://localhost:3000
echo   Frontend: flutter run (dans un autre terminal)
echo.
echo Documentation:
echo   SETUP_GUIDE.md
echo   VERIFICATION_CHECKLIST.md
echo   API_DOCUMENTATION.dart
echo.
echo Pour démarrer le frontend, dans un nouveau terminal:
echo   flutter run
echo ==========================================

goto :eof

:error
echo Erreur lors du démarrage!
pause
exit /b 1
