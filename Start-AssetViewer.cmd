@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -STA -ExecutionPolicy RemoteSigned -File "%~dp0viewer\Showcase.ps1" %*
if errorlevel 1 pause
