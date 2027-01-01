@echo off
rem Bina.ai: включить автозапуск (TASK-126). При входе в Windows сам запускается
rem start-bina.bat auto: Docker, приложение и оба туннеля (окна туннелей свёрнуты).
chcp 65001 >nul
cd /d "%~dp0"
set "STARTUP=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup"
if not exist "%STARTUP%" goto failed

set "TARGET=%STARTUP%\bina-autostart.cmd"
> "%TARGET%" echo @echo off
>> "%TARGET%" echo start "Bina - start" /min cmd /c ""%~dp0start-bina.bat" auto"
if not exist "%TARGET%" goto failed

echo.
echo Автозапуск включён: после входа в Windows приложение и туннели запустятся сами
echo (подождите 2-3 минуты, пока проснётся Docker).
echo Выключить: autostart-off.bat
pause
exit /b 0

:failed
echo.
echo Не получилось. Пришлите текст выше.
pause
exit /b 1
