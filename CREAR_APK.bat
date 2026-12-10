@echo off
cd /d "%~dp0"
title TrackerGest - crear APK
powershell -ExecutionPolicy Bypass -File scripts\build_apk.ps1
pause
