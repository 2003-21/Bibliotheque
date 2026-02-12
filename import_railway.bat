@echo off
REM Script pour importer facilement votre base de données sur Railway
REM Assurez-vous que mysql-client est installé (choco install mysql-client)

echo.
echo ==================================================
echo   Script d'import MySQL sur Railway
echo ==================================================
echo.

REM Vérifier si mysql est disponible
where mysql >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ❌ ERREUR: mysql-client n'est pas installé
    echo.
    echo Pour installer mysql-client sous Windows:
    echo   1. Installez Chocolatey si vous l'avez pas: https://chocolatey.org/install
    echo   2. Exécutez: choco install mysql-client
    echo   3. Relancez ce script
    echo.
    pause
    exit /b 1
)

echo ✅ mysql-client trouvé
echo.

REM Demander les informations
echo Entrez vos credentials Railway:
echo.
set /p DB_HOST="DB_HOST (ex: saru.railway.internal): "
set /p DB_USER="DB_USER (ex: root): "
set /p DB_PASSWORD="DB_PASSWORD: "
set /p DB_NAME="DB_NAME (ex: railway): "
set /p SQL_FILE="Chemin complet du fichier SQL (ex: C:\Users\HP\127_0_0_1.sql): "

REM Valider que le fichier existe
if not exist "%SQL_FILE%" (
    echo.
    echo ❌ ERREUR: Le fichier '%SQL_FILE%' n'existe pas
    pause
    exit /b 1
)

echo.
echo ==================================================
echo   Connexion et import...
echo ==================================================
echo.

REM Créer la base de données si elle n'existe pas
echo Création de la base de données si nécessaire...
mysql -h %DB_HOST% -u %DB_USER% -p%DB_PASSWORD% -e "CREATE DATABASE IF NOT EXISTS %DB_NAME%;"

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ❌ ERREUR de connexion. Vérifiez vos credentials Railway
    echo.
    echo Vérifiez que:
    echo   - DB_HOST contient ".railway.internal"
    echo   - DB_USER et DB_PASSWORD sont corrects
    echo   - Vous avez une connexion internet stable
    echo.
    pause
    exit /b 1
)

REM Importer le fichier SQL
echo Importation du fichier SQL...
mysql -h %DB_HOST% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < "%SQL_FILE%"

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ❌ ERREUR lors de l'import. Vérifiez votre fichier SQL
    pause
    exit /b 1
)

echo.
echo ==================================================
echo   ✅ SUCCÈS! Importation complétée
echo ==================================================
echo.
echo Votre base de données est maintenant sur Railway!
echo.
echo Prochaines étapes:
echo   1. Vérifiez les tables dans Railway
echo   2. Mettez à jour .env avec ces credentials
echo   3. Déployez votre aide sur Railway
echo   4. Mettez à jour l'URL API dans Flutter
echo.
pause
