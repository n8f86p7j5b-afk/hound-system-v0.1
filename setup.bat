@echo off
chcp 65001 >nul
title Hound System Installer
echo.
echo ========================================
echo   Hound System Installer
echo ========================================
echo.

REM Check if PowerShell is available
where powershell >nul 2>nul
if %errorlevel% neq 0 (
    echo [Error] PowerShell is not available on this system.
    echo         Please install PowerShell or use manual installation.
    pause
    exit /b 1
)

REM Get the directory where this batch file is located
set "SCRIPT_DIR=%~dp0"

REM Run the PowerShell script
powershell -ExecutionPolicy Bypass -NoProfile -File "%SCRIPT_DIR%install.ps1"

REM Keep window open so user can see the results
echo.
echo Press any key to close this window...
pause > nul

exit /b 0
