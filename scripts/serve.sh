#!/usr/bin/env bash

PORT=8080
WEB_ROOT="$(cd "$(dirname "$0")/../web" && pwd)"

echo "[INFO] bashdrop web server starting on port $PORT"

# هر اتصال TCP رو به این block می‌فرستیم
socat TCP-LISTEN:$PORT,reuseaddr,fork SYSTEM:"echo 'HTTP/1.1 200 OK\r\nContent-Type: text/html\r\n\r\n'; cat $WEB_ROOT/index.html"
