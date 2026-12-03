@echo off
cd /d "%~dp0"
title Yape Tracker
echo === Yape Tracker: arranque rapido ===
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter no esta instalado o no esta en el PATH. Lee requirements.txt y REQUISITOS.md
  pause
  exit /b 1
)
if not exist web call flutter create --platforms=web --project-name yape_tracker .
if exist test\widget_test.dart del test\widget_test.dart
call flutter pub get
if errorlevel 1 (
  echo Fallo flutter pub get. Copia el mensaje de arriba y pasalo para revisarlo.
  pause
  exit /b 1
)
call flutter run -d chrome
pause
