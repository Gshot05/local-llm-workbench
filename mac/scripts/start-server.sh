#!/bin/sh
set -eu

if [ "$#" -lt 2 ] || [ "$#" -gt 4 ]; then
    printf 'Usage: sh start-server.sh LLAMA_SERVER MODEL_GGUF [PORT] [CONTEXT_SIZE]\n' >&2
    exit 2
fi

server_path=$1
model_path=$2
port=${3-8080}
context_size=${4-4096}

if [ ! -f "$server_path" ] || [ ! -x "$server_path" ]; then
    printf 'LLAMA_SERVER must point to a local executable.\n' >&2
    exit 2
fi

case "$server_path" in
    */*) ;;
    *) server_path=./$server_path ;;
esac

case "$model_path" in
    *.gguf) ;;
    *)
        printf 'MODEL_GGUF must point to a .gguf file.\n' >&2
        exit 2
        ;;
esac
if [ ! -f "$model_path" ] || [ ! -r "$model_path" ]; then
    printf 'MODEL_GGUF must point to a readable local file.\n' >&2
    exit 2
fi

case "$port" in
    ''|*[!0-9]*)
        printf 'PORT must be an integer from 1 to 65535.\n' >&2
        exit 2
        ;;
esac
if ! { [ "$port" -ge 1 ] && [ "$port" -le 65535 ]; }; then
    printf 'PORT must be an integer from 1 to 65535.\n' >&2
    exit 2
fi

case "$context_size" in
    ''|*[!0-9]*)
        printf 'CONTEXT_SIZE must be a positive integer.\n' >&2
        exit 2
        ;;
esac
if ! { [ "$context_size" -ge 1 ] && [ "$context_size" -le 2147483647 ]; }; then
    printf 'CONTEXT_SIZE must be a positive integer in the runtime range.\n' >&2
    exit 2
fi

if /usr/sbin/lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
    printf 'Port %s already has a listener. Select a free port.\n' "$port" >&2
    exit 1
fi

exec "$server_path" --model "$model_path" --alias workbench-local --host 127.0.0.1 \
    --port "$port" --ctx-size "$context_size" --parallel 1
