# Отчет по ДЗ 5

Я нарешал на **8**

## 4. Готовый инструмент на localhost

### initialize

```bash
curl -si http://127.0.0.1:8000/mcp \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    -d '{"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {"protocolVersion": "2025-11-25", "capabilities": {}, "clientInfo": {"name": "ipr-client", "version": "1.0"}}}'
```

```
HTTP/1.1 200 OK
date: Tue, 22 Dec 2026 19:12:17 GMT
server: uvicorn
content-type: application/json
content-length: 275

{"jsonrpc":"2.0","id":1,"result":{"capabilities":{"prompts":{"listChanged":false},"resources":{"listChanged":false,"subscribe":false},"tools":{"listChanged":false}},"protocolVersion":"2025-11-25","serverInfo":{"name":"Клубное расписание","version":"0.1.0"}}}
```

- `notifications/initialized`

```bash
curl -si http://127.0.0.1:8000/mcp \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    -H 'MCP-Protocol-Version: 2025-11-25' \
    -d '{"jsonrpc": "2.0", "method": "notifications/initialized"}'
```

```
HTTP/1.1 202 Accepted
date: Tue, 22 Dec 2026 19:12:53 GMT
server: uvicorn
content-type: application/json
content-length: 0
```

### tools/list

```bash
curl -si http://127.0.0.1:8000/mcp \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    -H 'MCP-Protocol-Version: 2025-11-25' \
    -d '{"jsonrpc": "2.0", "id": 2, "method": "tools/list", "params": {}}'
```

```
HTTP/1.1 200 OK
date: Tue, 22 Dec 2026 19:13:12 GMT
server: uvicorn
content-type: application/json
content-length: 334

{"jsonrpc":"2.0","id":2,"result":{"tools":[{"description":"Проверить связь с сервером","inputSchema":{"properties":{},"type":"object","title":"pingArguments"},"name":"ping","outputSchema":{"properties":{"result":{"title":"Result","type":"string"}},"required":["result"],"type":"object","title":"pingOutput"}}]}}
```

### tools/call

У `ping` в `inputSchema` нет параметров, поэтому передаю `arguments: {}`.

```bash
curl -si http://127.0.0.1:8000/mcp \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    -H 'MCP-Protocol-Version: 2025-11-25' \
    -d '{"jsonrpc": "2.0", "id": 3, "method": "tools/call", "params": {"name": "ping", "arguments": {}}}'
```

```
HTTP/1.1 200 OK
date: Tue, 22 Dec 2026 19:13:39 GMT
server: uvicorn
content-type: application/json
content-length: 131

{"jsonrpc":"2.0","id":3,"result":{"content":[{"text":"pong","type":"text"}],"isError":false,"structuredContent":{"result":"pong"}}}
```



## 6. Поиск аудитории на localhost

Добавил функцию lookup_club_room в tools.py и зарегистрировал ее в server.py. Идентификаторы сравниваются с учетом регистра.

### Тесты

```bash
.venv/bin/python -m unittest discover -s tests -v
```

```
test_all_clubs (test_lookup.LookupTests.test_all_clubs) ... ok
test_lookup_is_case_sensitive (test_lookup.LookupTests.test_lookup_is_case_sensitive) ... ok
test_unknown_club (test_lookup.LookupTests.test_unknown_club) ... ok
test_ping (test_ping.PingTests.test_ping) ... ok

----------------------------------------------------------------------
Ran 4 tests in 0.001s

OK
```

### Проверка через MCP

Команды для получения списка инструментов и вызова поиска находятся в [check.sh](check.sh).

```
HTTP/1.1 200 OK
date: Tue, 22 Dec 2026 19:18:11 GMT
server: uvicorn
content-type: application/json
content-length: 275

{"jsonrpc":"2.0","id":1,"result":{"capabilities":{"prompts":{"listChanged":false},"resources":{"listChanged":false,"subscribe":false},"tools":{"listChanged":false}},"protocolVersion":"2025-11-25","serverInfo":{"name":"Клубное расписание","version":"0.1.0"}}}
HTTP/1.1 202 Accepted
date: Tue, 22 Dec 2026 19:18:11 GMT
server: uvicorn
content-type: application/json
content-length: 0


HTTP/1.1 200 OK
date: Tue, 22 Dec 2026 19:18:11 GMT
server: uvicorn
content-type: application/json
content-length: 767

{"jsonrpc":"2.0","id":2,"result":{"tools":[{"description":"Проверить связь с сервером","inputSchema":{"properties":{},"type":"object","title":"pingArguments"},"name":"ping","outputSchema":{"properties":{"result":{"title":"Result","type":"string"}},"required":["result"],"type":"object","title":"pingOutput"}},{"description":"Найти аудиторию клуба по точному идентификатору","inputSchema":{"properties":{"club_id":{"title":"Club Id","type":"string"}},"required":["club_id"],"type":"object","title":"lookup_club_roomArguments"},"name":"lookup_club_room","outputSchema":{"properties":{"result":{"title":"Result","type":"string"}},"required":["result"],"type":"object","title":"lookup_club_roomOutput"}}]}}
HTTP/1.1 200 OK
date: Tue, 22 Dec 2026 19:18:11 GMT
server: uvicorn
content-type: application/json
content-length: 135

{"jsonrpc":"2.0","id":3,"result":{"content":[{"text":"Б-204","type":"text"}],"isError":false,"structuredContent":{"result":"Б-204"}}}
HTTP/1.1 200 OK
date: Tue, 22 Dec 2026 19:18:11 GMT
server: uvicorn
content-type: application/json
content-length: 175

{"jsonrpc":"2.0","id":4,"result":{"content":[{"text":"Клуб не найден","type":"text"}],"isError":false,"structuredContent":{"result":"Клуб не найден"}}}
```

Для orbit получил Б-204, для ORBIT — Клуб не найден. В обоих случаях isError равен false.

## 8. Запуск в Docker

[Dockerfile](starter/Dockerfile)

### Сборка

```bash
cd starter
docker build --network=host -t ipr5 .
docker run -d --name ipr5 -p 127.0.0.1:8000:8000 ipr5
```

При сборке использовал --network=host из-за проблем с подключением к PyPI.

### Проверка

```bash
cd ..
docker ps --filter name=ipr5
bash check.sh
```

```
CONTAINER ID   IMAGE     COMMAND                  CREATED         STATUS         PORTS                      NAMES
b7aa5692d89b   ipr5      "python server.py --…"   5 minutes ago   Up 5 minutes   127.0.0.1:8000->8000/tcp   ipr5
HTTP/1.1 200 OK
date: Tue, 22 Dec 2026 19:28:42 GMT
server: uvicorn
content-type: application/json
content-length: 275

{"jsonrpc":"2.0","id":1,"result":{"capabilities":{"prompts":{"listChanged":false},"resources":{"listChanged":false,"subscribe":false},"tools":{"listChanged":false}},"protocolVersion":"2025-11-25","serverInfo":{"name":"Клубное расписание","version":"0.1.0"}}}
HTTP/1.1 202 Accepted
date: Tue, 22 Dec 2026 19:28:42 GMT
server: uvicorn
content-type: application/json
content-length: 0


HTTP/1.1 200 OK
date: Tue, 22 Dec 2026 19:28:42 GMT
server: uvicorn
content-type: application/json
content-length: 767

{"jsonrpc":"2.0","id":2,"result":{"tools":[{"description":"Проверить связь с сервером","inputSchema":{"properties":{},"type":"object","title":"pingArguments"},"name":"ping","outputSchema":{"properties":{"result":{"title":"Result","type":"string"}},"required":["result"],"type":"object","title":"pingOutput"}},{"description":"Найти аудиторию клуба по точному идентификатору","inputSchema":{"properties":{"club_id":{"title":"Club Id","type":"string"}},"required":["club_id"],"type":"object","title":"lookup_club_roomArguments"},"name":"lookup_club_room","outputSchema":{"properties":{"result":{"title":"Result","type":"string"}},"required":["result"],"type":"object","title":"lookup_club_roomOutput"}}]}}
HTTP/1.1 200 OK
date: Tue, 22 Dec 2026 19:28:42 GMT
server: uvicorn
content-type: application/json
content-length: 135

{"jsonrpc":"2.0","id":3,"result":{"content":[{"text":"Б-204","type":"text"}],"isError":false,"structuredContent":{"result":"Б-204"}}}
HTTP/1.1 200 OK
date: Tue, 22 Dec 2026 19:28:42 GMT
server: uvicorn
content-type: application/json
content-length: 175

{"jsonrpc":"2.0","id":4,"result":{"content":[{"text":"Клуб не найден","type":"text"}],"isError":false,"structuredContent":{"result":"Клуб не найден"}}}
```
