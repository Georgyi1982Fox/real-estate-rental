@echo off
rem Bina.ai: выключить автозапуск (TASK-126). Запускать вручную — start-bina.bat
chcp 65001 >nul
del "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\bina-autostart.cmd" >nul 2>&1
echo.
echo Автозапуск выключен.
pause
