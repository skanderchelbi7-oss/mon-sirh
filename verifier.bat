@echo off
cd /d "%~dp0"
echo Mon SIRH - verification en cours, patientez...
(
echo ===== flutter pub get =====
call flutter pub get
echo.
echo ===== flutter analyze =====
call flutter analyze
echo.
echo ===== flutter test =====
call flutter test
echo.
echo ===== FIN =====
) > resultat.txt 2>&1
echo.
echo Termine. Le fichier resultat.txt est cree dans ce dossier.
echo Retournez dans Claude et ecrivez : fini
pause
