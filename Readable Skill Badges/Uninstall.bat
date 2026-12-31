@echo off
title Readable Skill Badges - Uninstall
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0Badges.ps1" -Action Uninstall
set "RESULT=%ERRORLEVEL%"
echo.
pause
exit /b %RESULT%
