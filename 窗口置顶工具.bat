@echo off
chcp 65001 >nul 2>&1
title Window TopMost Tool
echo Loading...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0WindowTopMost.ps1"
if %errorlevel% neq 0 (
    echo.
    echo === Error occurred ===
    echo Error code: %errorlevel%
    echo.
    echo Please check if PowerShell script is accessible.
    echo.
    pause
)
