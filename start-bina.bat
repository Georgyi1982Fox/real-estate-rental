@echo off
rem Bina.ai: запуск всего одним двойным кликом (TASK-087).
rem Docker (база, API, сайт Mini App, бот, парсер) + туннель Cloudflare.
rem start-bina.bat auto — автозапуск при входе в Windows (TASK-126, autostart-on.bat):
rem окна туннелей свёрнуты, в конце не ждёт нажатия клавиши.
chcp 65001 >nul
cd /d "%~dp0"
set "AUTO="
set "MIN="
if /i "%~1"=="auto" (
    set "AUTO=1"
    set "MIN=/min"
)

echo === Bina.ai: запуск ===
echo.

docker info >nul 2>&1
if errorlevel 1 (
    echo Docker Desktop не запущен, запускаю...
    if exist "%ProgramFiles%\Docker\Docker\Docker Desktop.exe" (
        start "" "%ProgramFiles%\Docker\Docker\Docker Desktop.exe"
    ) else (
        echo Не нашёл Docker Desktop. Запустите его вручную и снова откройте этот файл.
        pause
        exit /b 1
    )
)

echo Жду, пока Docker будет готов...
set /a tries=0
:wait_docker
docker info >nul 2>&1
if not errorlevel 1 goto docker_ready
set /a tries+=1
if %tries% GEQ 60 (
    echo Docker не запустился за 5 минут. Проверьте Docker Desktop и попробуйте ещё раз.
    pause
    exit /b 1
)
timeout /t 5 /nobreak >nul
goto wait_docker

:docker_ready
echo.
rem Старый сайт npm run dev занимает порт 5173 — сайт теперь в Docker (TASK-123):
rem останавливаем node на этом порту (окно в Windows Terminal по названию не найти) и окно
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-NetTCPConnection -LocalPort 5173 -State Listen -ErrorAction SilentlyContinue | ForEach-Object { Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue } | Where-Object { $_.ProcessName -eq 'node' } | Stop-Process -Force" >nul 2>&1
taskkill /FI "WINDOWTITLE eq Bina - site*" /T /F >nul 2>&1
echo 1/2 База, API, сайт Mini App, бот и парсер...
docker compose up -d
if errorlevel 1 (
    echo Ошибка docker compose. Пришлите текст выше.
    pause
    exit /b 1
)

echo.
echo 2/2 Туннель https://bina.test-realtybot.ru (отдельное окно, не закрывайте)
rem Уже запущен (автозапуск или прошлый запуск) — второй не нужен
tasklist /FI "IMAGENAME eq cloudflared.exe" 2>nul | find /I "cloudflared.exe" >nul
if errorlevel 1 (
    start "Bina - tunnel" %MIN% /d "%~dp0" cmd /k cloudflared tunnel run realtybot-dev
) else (
    echo    туннель Cloudflare уже запущен
)

rem TASK-124: российский туннель Tuna для владельца, если в .env задан TUNA_SUBDOMAIN
rem (провайдер владельца не пускает к Cloudflare; адрес — BOT_OWNER_MINI_APP_URL)
set "TUNA_SUBDOMAIN="
for /f "tokens=1,* delims==" %%a in ('findstr /b /c:"TUNA_SUBDOMAIN=" .env 2^>nul') do set "TUNA_SUBDOMAIN=%%b"
if not defined TUNA_SUBDOMAIN goto tunnels_done
tasklist /FI "IMAGENAME eq tuna.exe" 2>nul | find /I "tuna.exe" >nul
if errorlevel 1 (
    echo    + туннель Tuna для владельца ^(отдельное окно, не закрывайте^)
    start "Bina - tunnel RU" %MIN% /d "%~dp0" cmd /k tuna http 5173 --subdomain=%TUNA_SUBDOMAIN%
) else (
    echo    туннель Tuna уже запущен
)
:tunnels_done

echo.
docker compose ps
echo.
echo Готово. Через минуту откройте бота в Telegram или https://bina.test-realtybot.ru
echo Остановить всё: stop-bina.bat
if defined AUTO exit /b 0
pause
