@echo off
title WindowTopMost
powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0WindowTopMost.ps1"
pause
