# macOS · Apple Silicon

Минимальный сценарий имеет статус Experimental. Выполняйте вместе с [Install](../workflows/install.md). Для существующей установки начните с [Audit](../workflows/audit.md).

## Диагностика

```sh
sw_vers
uname -m
sysctl -n machdep.cpu.brand_string hw.physicalcpu hw.logicalcpu hw.memsize
system_profiler SPDisplaysDataType
df -h .
command -v llama-server
command -v opencode
lsof -nP -iTCP:8080 -sTCP:LISTEN
memory_pressure
sysctl vm.swapusage
vm_stat
```

Используйте arm64-терминал. Запустите df в выбранном каталоге для установки и модели. Если команда lsof не показывает listener, она может завершиться с кодом 1. При найденном listener проверьте процесс и предложите свободный порт. Снимите давление памяти и swap до запуска и под нагрузкой.

## llama.cpp и модель

1. Выберите arm64 из [релизов llama.cpp](https://github.com/ggml-org/llama.cpp/releases) либо [формулу Homebrew](https://formulae.brew.sh/formula/llama.cpp), если Homebrew уже доступен и установка согласована. Распакуйте официальный runtime в отдельный каталог или выполните согласованную установку формулы. Запишите версию. Проверьте обнаружение Metal и размещение буферов по логу сервера.
2. Выберите текстовый instruct GGUF по [рекомендациям](../shared/model-selection.md). Учитывайте Unified Memory и окно контекста. Подставьте путь к модели и runtime, если он вне PATH. Пример работает в текущем терминале.

```sh
llama_server=llama-server
model_path='/path/to/model.gguf'
"$llama_server" --version
"$llama_server" --help
"$llama_server" --list-devices
"$llama_server" --model "$model_path" --alias workbench-local --host 127.0.0.1 --port 8080 --ctx-size 4096 --parallel 1
```

Для базового foreground-запуска можно использовать [shell-скрипт](scripts/README.md). Начальные параметры собраны в [конфигурации macOS](configs/README.md).

## Проверки

Из второго терминала после окончания загрузки вызовите локальный API. Блок зависит от порта и alias из примера.

```sh
endpoint=http://127.0.0.1:8080
curl -fsS --max-time 10 "$endpoint/health" &&
curl -fsS --max-time 10 "$endpoint/v1/models" &&
curl -fsS --max-time 120 "$endpoint/v1/chat/completions" \
  -H 'Content-Type: application/json' \
  --data '{"model":"workbench-local","messages":[{"role":"user","content":"What is 2 + 2? Reply with the number."}],"temperature":0,"max_tokens":32}'
```

Проверьте status ok, ID workbench-local и ответ 4 в message.content. Повторите memory_pressure, sysctl vm.swapusage и vm_stat под характерной нагрузкой. При устойчивом росте swap или повышенном давлении уменьшите контекст или размер модели по [бюджету памяти](../shared/memory-budget.md). При 503 проверьте состояние загрузки. При отсутствии Metal сверьте архитектуру процесса, поставку runtime и сообщения о GPU. Для OpenCode примените [настройку и проверку клиента](../shared/opencode.md). Запускайте его в foreground в отдельном терминале.

Остановите свой foreground-процесс сервера через Ctrl+C и проверьте, что его listener исчез. Если сервер нужен клиенту при передаче окружения, перезапустите его по согласованному плану.

## Unified Memory

Снимите memory pressure и swap до запуска. На короткой пробе проверьте по логу, какие веса, KV и буферы размещены в Metal. Затем повторите замеры на согласованном контексте при обычных фоновых приложениях. Пиковые оценки по одному снимку дополняйте наблюдением во времени.

При ухудшении pressure сначала проверьте контекст и число слотов. Если рабочий контекст обязателен, сравните меньший GGUF или совместимый тип KV и проверьте качество. Повторите тот же запрос после изменения одного параметра. Для выбора итоговой конфигурации примените [бюджет памяти](../shared/memory-budget.md) и [критерии стабильности](../shared/optimization.md#критерии-стабильности).

## Существующая установка

1. В ходе [Audit](../workflows/audit.md) найдите действующий `opencode.jsonc` или `opencode.json`, локальные инструкции агентов и файлы запуска. Сверьте порт и alias runtime с `baseURL` и `modelID` клиента. Учитывайте резервы под системные инструкции, схемы инструментов и ответ в рамках фактического окна сервера.
2. Если OpenCode показывает интерфейс и не принимает ввод, проверьте, запущен ли TUI на переднем плане в терминале. Если API отвечает, но клиент не генерирует, проверьте ID в `/v1/models`, конфликт конфигураций и фактическую генерацию через прямой API.
3. Если старый launcher использует lock-каталог и файлы PID, перед остановкой сверяйте процесс, время старта и принадлежность конкретному запуску. При сохранении lock после неполной остановки сначала проверьте процессы и listener. Вызов `opencode service stop` затрагивает сервис клиента. Уточните, какие другие сессии его используют, прежде чем включать этот вызов в процедуру.
4. Если старый запуск использует `--offline` вместе с загрузкой по имени, проверьте наличие подходящего GGUF в локальном кэше. При необходимости укажите абсолютный путь к проверенному локальному файлу по примеру выше.

Сверенный пример прежней сборки описан в [инвентаризации](../docs/HISTORICAL_INVENTORY.md#сверка-файлов-macos). Размер окна и набор MCP выбираются для текущей машины и задачи.
