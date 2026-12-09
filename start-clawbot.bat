@echo off
setlocal
title Tarot ClawBot
cd /d "%~dp0"
if "%~1"=="" (
  echo No PagesBaseUrl was provided. Starting local-only mode.
  echo This launches the Gateway and the local ClawBot backend without a public tunnel.
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start-stack.ps1" -LocalOnly
) else (
  echo Starting with the provided arguments.
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start-stack.ps1" %*
)
set "EXIT_CODE=%ERRORLEVEL%"
if not "%EXIT_CODE%"=="0" (
  echo.
  echo ClawBot startup failed with exit code %EXIT_CODE%.
  echo Check the message above and keep this window open while diagnosing.
  pause
)
endlocal & exit /b %EXIT_CODE%
