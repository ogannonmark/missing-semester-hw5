# Отчет по ДЗ 5

Я нарешал на **8** (уровень 10 — см. раздел 10, статус там указан честно)

Где что лежит:
- `starter/tools.py` — реализация `lookup_club_room`
- `starter/server.py` — регистрация инструмента рядом с `ping`
- `starter/Dockerfile` — образ сервера
- `logs/mcp_exchange.sh` — мои команды `curl` (initialize → initialized → tools/list → tools/call)
- `logs/localhost.txt` — полный вывод обмена с сервером на localhost
- `logs/docker.txt` — `docker run`, `docker ps` и тот же обмен с сервером в контейнере
- `test_output.txt` — вывод тестов

## 4. Готовый инструмент на localhost

Сервер: `cd starter && .venv/bin/python server.py --host 127.0.0.1 --port 8000`.
Заголовки: `Content-Type: application/json` и `Accept: application/json, text/event-stream` (транспорт Streamable HTTP требует оба типа в `Accept`), после инициализации — `MCP-Protocol-Version: 2025-11-25`.

- `initialize`: моя команда и ответ (сервер вернул версию `2025-11-25`)

```
curl--silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"curl-student","version":"1.0"}}}'
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 20:31:26 GMT
server: uvicorn
content-type: application/json
content-length: 275

{"jsonrpc":"2.0","id":1,"result":{"capabilities":{"prompts":{"listChanged":false},"resources":{"listChanged":false,"subscribe":false},"tools":{"listChanged":false}},"protocolVersion":"2025-11-25","serverInfo":{"name":"Клубное расписание","version":"0.1.0"}}}
```

- `notifications/initialized`: моя команда и HTTP-статус (HTTP 202, пустое тело, `content-length: 0`)

```
curl--silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --header 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","method":"notifications/initialized"}'
HTTP/1.1 202 Accepted
date: Sun, 20 Dec 2026 20:31:26 GMT
server: uvicorn
content-type: application/json
content-length: 0
```

- `tools/list`: моя команда и ответ

```
curl--silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --header 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 20:31:26 GMT
server: uvicorn
content-type: application/json
content-length: 767

{"jsonrpc":"2.0","id":2,"result":{"tools":[{"description":"Проверить связь с сервером","inputSchema":{"properties":{},"type":"object","title":"pingArguments"},"name":"ping","outputSchema":{"properties":{"result":{"title":"Result","type":"string"}},"required":["result"],"type":"object","title":"pingOutput"}},{"description":"Найти аудиторию клуба по точному идентификатору","inputSchema":{"properties":{"club_id":{"title":"Club Id","type":"string"}},"required":["club_id"],"type":"object","title":"lookup_club_roomArguments"},"name":"lookup_club_room","outputSchema":{"properties":{"result":{"title":"Result","type":"string"}},"required":["result"],"type":"object","title":"lookup_club_roomOutput"}}]}}
```

- `tools/call`: моя команда и ответ (`pong`)

```
curl--silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --header 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"ping","arguments":{}}}'
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 20:31:26 GMT
server: uvicorn
content-type: application/json
content-length: 131

{"jsonrpc":"2.0","id":3,"result":{"content":[{"text":"pong","type":"text"}],"isError":false,"structuredContent":{"result":"pong"}}}
```

- На что я посмотрел в `inputSchema`, чтобы выбрать аргументы: у `ping` схема `{"properties":{},"type":"object"}` — свойств нет и нет `required`, значит аргументы не нужны, передаю пустой объект `"arguments":{}`. У `lookup_club_room` в `properties` есть `club_id` типа `string`, и он указан в `required` — значит передаю `{"club_id":"orbit"}`.

## 6. Поиск аудитории на localhost

Реализация (`starter/tools.py`): перебираю `SCHEDULE` и возвращаю `room` при точном (регистрозависимом) совпадении `club_id`, иначе строку `Клуб не найден`. В `starter/server.py` добавлено `mcp.tool()(lookup_club_room)`.

- Вывод тестов:

```
test_all_clubs (test_lookup.LookupTests.test_all_clubs) ... ok
test_lookup_is_case_sensitive (test_lookup.LookupTests.test_lookup_is_case_sensitive) ... ok
test_unknown_club (test_lookup.LookupTests.test_unknown_club) ... ok
test_ping (test_ping.PingTests.test_ping) ... ok

----------------------------------------------------------------------
Ran 4 tests in 0.000s

OK
```

- Список инструментов после регистрации поиска: в ответе `tools/list` выше есть оба инструмента — `ping` и `lookup_club_room`.
- Мои вызовы для `orbit` и `ORBIT` и оба результата (оба `"isError":false`):

```
curl--silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --header 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"lookup_club_room","arguments":{"club_id":"orbit"}}}'
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 20:31:26 GMT
server: uvicorn
content-type: application/json
content-length: 135

{"jsonrpc":"2.0","id":4,"result":{"content":[{"text":"Б-204","type":"text"}],"isError":false,"structuredContent":{"result":"Б-204"}}}
```

```
curl--silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --header 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","id":5,"method":"tools/call","params":{"name":"lookup_club_room","arguments":{"club_id":"ORBIT"}}}'
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 20:31:26 GMT
server: uvicorn
content-type: application/json
content-length: 175

{"jsonrpc":"2.0","id":5,"result":{"content":[{"text":"Клуб не найден","type":"text"}],"isError":false,"structuredContent":{"result":"Клуб не найден"}}}
```

## 8. Контейнер на ВМ

Запускал на своем ноутбуке (macOS, Docker через Colima), это разрешено условием. Порт контейнера привязан только к `127.0.0.1:8000`, внутри контейнера сервер слушает `0.0.0.0:8000`.

- Мои команды сборки и запуска (из каталога `starter`):

```bash
docker build -t club-mcp .
docker run -d --name club-mcp -p 127.0.0.1:8000:8000 club-mcp
```

- Вывод одного сеанса: `docker ps`, список инструментов и вызов поиска с результатом (полностью — в `logs/docker.txt`):

```
$ docker build -t club-mcp .
$ docker run -d --name club-mcp -p 127.0.0.1:8000:8000 club-mcp
2241df37aa3945dbbae88ead8c142332436cd93b78383130215cb751123f0db8
$ docker ps
CONTAINER ID   IMAGE      COMMAND                  CREATED         STATUS         PORTS                      NAMES
2241df37aa39   club-mcp   "python server.py --…"   4 seconds ago   Up 4 seconds   127.0.0.1:8000->8000/tcp   club-mcp
$ sh logs/mcp_exchange.sh
+ curl --silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"curl-student","version":"1.0"}}}'
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 20:31:59 GMT
server: uvicorn
content-type: application/json
content-length: 275

{"jsonrpc":"2.0","id":1,"result":{"capabilities":{"prompts":{"listChanged":false},"resources":{"listChanged":false,"subscribe":false},"tools":{"listChanged":false}},"protocolVersion":"2025-11-25","serverInfo":{"name":"Клубное расписание","version":"0.1.0"}}}+ echo

+ curl --silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --header 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","method":"notifications/initialized"}'
HTTP/1.1 202 Accepted
date: Sun, 20 Dec 2026 20:31:59 GMT
server: uvicorn
content-type: application/json
content-length: 0

+ echo

+ curl --silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --header 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 20:31:59 GMT
server: uvicorn
content-type: application/json
content-length: 767

{"jsonrpc":"2.0","id":2,"result":{"tools":[{"description":"Проверить связь с сервером","inputSchema":{"properties":{},"type":"object","title":"pingArguments"},"name":"ping","outputSchema":{"properties":{"result":{"title":"Result","type":"string"}},"required":["result"],"type":"object","title":"pingOutput"}},{"description":"Найти аудиторию клуба по точному идентификатору","inputSchema":{"properties":{"club_id":{"title":"Club Id","type":"string"}},"required":["club_id"],"type":"object","title":"lookup_club_roomArguments"},"name":"lookup_club_room","outputSchema":{"properties":{"result":{"title":"Result","type":"string"}},"required":["result"],"type":"object","title":"lookup_club_roomOutput"}}]}}+ echo

+ curl --silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --header 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"ping","arguments":{}}}'
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 20:31:59 GMT
server: uvicorn
content-type: application/json
content-length: 131

{"jsonrpc":"2.0","id":3,"result":{"content":[{"text":"pong","type":"text"}],"isError":false,"structuredContent":{"result":"pong"}}}+ echo

+ curl --silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --header 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"lookup_club_room","arguments":{"club_id":"orbit"}}}'
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 20:31:59 GMT
server: uvicorn
content-type: application/json
content-length: 135

{"jsonrpc":"2.0","id":4,"result":{"content":[{"text":"Б-204","type":"text"}],"isError":false,"structuredContent":{"result":"Б-204"}}}+ echo

+ curl --silent --include http://127.0.0.1:8000/mcp --header 'Content-Type: application/json' --header 'Accept: application/json, text/event-stream' --header 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","id":5,"method":"tools/call","params":{"name":"lookup_club_room","arguments":{"club_id":"ORBIT"}}}'
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 20:31:59 GMT
server: uvicorn
content-type: application/json
content-length: 175

{"jsonrpc":"2.0","id":5,"result":{"content":[{"text":"Клуб не найден","type":"text"}],"isError":false,"structuredContent":{"result":"Клуб не найден"}}}+ echo
```

## 10. Вопрос ассистенту

- Название клиента и способ подключения к серверу на ВМ (без секретов): Claude Code (приложение Claude для macOS, вкладка Code). Сервер подключен как HTTP MCP-сервер через файл `.mcp.json` в корне репозитория: `http://127.0.0.1:8000/mcp`. Этот адрес ведет в контейнер `club-mcp` из раздела 8 (ноутбук используется вместо ВМ, поэтому SSH-туннель не нужен).
- Запись диалога или скриншоты: вопрос, имя вызванного инструмента, аргументы, результат, итоговый ответ: _дополняется (см. `logs/assistant_dialog.md`)_
