#!/bin/sh
# Обмен с MCP-сервером через curl. Использование: sh mcp_exchange.sh [URL]
URL=${1:-http://127.0.0.1:8000/mcp}
H1='Content-Type: application/json'
H2='Accept: application/json, text/event-stream'
set -x
curl --silent --include "$URL" --header "$H1" --header "$H2" \
  --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"curl-student","version":"1.0"}}}'
echo
curl --silent --include "$URL" --header "$H1" --header "$H2" --header 'MCP-Protocol-Version: 2025-11-25' \
  --data '{"jsonrpc":"2.0","method":"notifications/initialized"}'
echo
curl --silent --include "$URL" --header "$H1" --header "$H2" --header 'MCP-Protocol-Version: 2025-11-25' \
  --data '{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
echo
curl --silent --include "$URL" --header "$H1" --header "$H2" --header 'MCP-Protocol-Version: 2025-11-25' \
  --data '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"ping","arguments":{}}}'
echo
curl --silent --include "$URL" --header "$H1" --header "$H2" --header 'MCP-Protocol-Version: 2025-11-25' \
  --data '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"lookup_club_room","arguments":{"club_id":"orbit"}}}'
echo
curl --silent --include "$URL" --header "$H1" --header "$H2" --header 'MCP-Protocol-Version: 2025-11-25' \
  --data '{"jsonrpc":"2.0","id":5,"method":"tools/call","params":{"name":"lookup_club_room","arguments":{"club_id":"ORBIT"}}}'
echo
