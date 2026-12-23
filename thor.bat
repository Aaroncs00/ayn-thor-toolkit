@echo off
title AYN Thor Toolkit
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0thor.ps1" %*
pause
