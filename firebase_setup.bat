@echo off
cd /d "%~dp0"
set PATH=%PATH%;%LOCALAPPDATA%\Pub\Cache\bin
echo ===== 1/4 Installation de Firebase CLI =====
call npm install -g firebase-tools
echo.
echo ===== 2/4 Connexion a Firebase (une page Chrome va s ouvrir) =====
call firebase login
echo.
echo ===== 3/4 Installation de FlutterFire CLI + packages =====
call dart pub global activate flutterfire_cli
call flutter pub add firebase_core firebase_auth cloud_firestore
echo.
echo ===== 4/4 Liaison avec le projet Mon-SIRH =====
echo Choisissez le projet Mon-SIRH puis cochez android et web (espace pour cocher, Entree pour valider)
call flutterfire configure
echo.
echo Termine. Prenez une capture de cette fenetre et envoyez-la a Claude.
pause
