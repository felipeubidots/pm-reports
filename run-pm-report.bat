@echo off
REM PM Daily Report Automation Batch Script
REM Run this via Windows Task Scheduler at 9:10 AM

setlocal enabledelayedexpansion

REM Set Shortcut API Token (configure as needed)
set SHORTCUT_TOKEN=YOUR_SHORTCUT_API_TOKEN

REM Run PowerShell script
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Work\pm-reports\pm-daily-report.ps1"

REM Check exit code
if %ERRORLEVEL% EQU 0 (
    echo [%date% %time%] PM Report generated successfully
) else (
    echo [%date% %time%] ERROR: PM Report generation failed with code %ERRORLEVEL%
)

exit /b %ERRORLEVEL%
