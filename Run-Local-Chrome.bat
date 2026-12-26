@echo off
setlocal
cd /d "%~dp0"
where py >nul 2>nul
if %errorlevel% equ 0 (
  py -3 tool\demo.py --flutter
) else (
  python tool\demo.py --flutter
)
if errorlevel 1 pause
