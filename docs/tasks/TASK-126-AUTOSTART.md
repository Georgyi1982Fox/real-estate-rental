# TASK-126: Автозапуск приложения при входе в Windows

## Зачем
После перезагрузки компьютера (праздники, обновление Windows) Docker и туннели сами не
поднимались: туннели отвечали 1033 / «Туннель не найден», потом 502 — владелец думал, что
сломалось приложение. Теперь всё стартует само при входе в Windows.

## Как устроено
- `autostart-on.bat` кладёт в папку «Автозагрузка» пользователя
  (`%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup`) файл `bina-autostart.cmd`:
  `start "Bina - start" /min cmd /c ""<папка>\start-bina.bat" auto"`. Права администратора
  не нужны.
- `start-bina.bat auto`:
  - запускает Docker Desktop, если он не запущен, и ждёт до 5 минут;
  - `docker compose up -d`;
  - окна туннелей «Bina - tunnel» и «Bina - tunnel RU» — свёрнутыми;
  - в конце не ждёт нажатия клавиши.
- В любом режиме туннель не запускается второй раз, если `cloudflared.exe` / `tuna.exe` уже
  работает (ручной `start-bina.bat` после автозапуска не плодит окна).
- `autostart-off.bat` удаляет `bina-autostart.cmd`.

## Владельцу (один раз)
1. `.\update-bina.bat` (или подождать автообновление, TASK-125).
2. `.\autostart-on.bat`.
3. В Docker Desktop: Settings → General → «Start Docker Desktop when you sign in to your
   computer» (необязательно: `start-bina.bat` запустит Docker и сам).

Проверка: перезагрузить компьютер, войти, подождать 2–3 минуты — внизу на панели задач
свёрнутые окна «Bina - tunnel» и «Bina - tunnel RU», приложение открывается.
