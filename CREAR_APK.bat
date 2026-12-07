@echo off
cd /d "%~dp0"
title Yape Tracker - crear APK
powershell -ExecutionPolicy Bypass -File scripts\build_apk.ps1
pause
