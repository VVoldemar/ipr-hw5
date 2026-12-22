#!/bin/bash

request() {
    curl -si http://127.0.0.1:8000/mcp \
        -H 'Content-Type: application/json' \
        -H 'Accept: application/json, text/event-stream' \
        -H 'MCP-Protocol-Version: 2025-11-25' \
        -d "$1"
    echo
}

request '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"ipr-client","version":"1.0"}}}'

request '{"jsonrpc":"2.0","method":"notifications/initialized"}'

request '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}'

request '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"lookup_club_room","arguments":{"club_id":"orbit"}}}'

request '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"lookup_club_room","arguments":{"club_id":"ORBIT"}}}'
