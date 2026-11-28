@echo off
title Rozgar Voiceover Portal
cd /d "%~dp0"
setlocal enabledelayedexpansion

set "PORT=8000"
set "APP_URL=http://127.0.0.1:%PORT%"
set "NO_BROWSER=1"

:: Check if server is already responding on port 8000
netstat -ano | findstr :%PORT% | findstr LISTENING >nul
if %errorlevel% neq 0 (
    echo Starting Rozgar Voice Portal server...
    where pythonw >nul 2>nul
    if %errorlevel% equ 0 (
        start "" pythonw run.py
    ) else (
        start /min "Rozgar Server" python run.py
    )
    
    :: Wait for server to become ready (up to 12 seconds)
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$ready = $false; for ($i=0; $i -lt 24; $i++) { try { $res = Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/health' -TimeoutSec 1; if ($res.status -eq 'healthy') { $ready = $true; break; } } catch {}; Start-Sleep -Milliseconds 500 }; if (-not $ready) { exit 1 }"
)

:: Find browser executable for standalone app window mode
set "BROWSER_EXE="
if exist "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" (
    set "BROWSER_EXE=C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
) else if exist "C:\Program Files\Microsoft\Edge\Application\msedge.exe" (
    set "BROWSER_EXE=C:\Program Files\Microsoft\Edge\Application\msedge.exe"
) else if exist "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe" (
    set "BROWSER_EXE=%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe"
) else if exist "C:\Program Files\Google\Chrome\Application\chrome.exe" (
    set "BROWSER_EXE=C:\Program Files\Google\Chrome\Application\chrome.exe"
) else if exist "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe" (
    set "BROWSER_EXE=C:\Program Files (x86)\Google\Chrome\Application\chrome.exe"
)

if defined BROWSER_EXE (
    start "" "!BROWSER_EXE!" --app="%APP_URL%"
) else (
    start "" "%APP_URL%"
)

exit /b 0
