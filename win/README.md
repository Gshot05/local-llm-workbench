# Windows

Минимальный сценарий имеет статус Experimental. Выполняйте вместе с [Install](../workflows/install.md). Для существующей установки первым шагом служит [Audit](../workflows/audit.md).

## Диагностика

```powershell
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, OSArchitecture, TotalVisibleMemorySize, FreePhysicalMemory
Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, NumberOfLogicalProcessors
Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion
Get-PSDrive -PSProvider FileSystem | Select-Object Name, Used, Free
Get-Command llama-server, opencode -ErrorAction SilentlyContinue | Select-Object Name, Source
Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue |
    Select-Object LocalAddress, LocalPort, OwningProcess
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
    nvidia-smi --query-gpu=name,driver_version,memory.total,memory.used,memory.free --format=csv
}
```

Поля памяти Win32_OperatingSystem выводятся в КиБ. Для NVIDIA считайте VRAM по nvidia-smi. При занятом 8080 определите процесс через Get-Process -Id, согласуйте свободный порт и обновите адрес в командах и клиенте. Существующий listener продолжает работу.

## llama.cpp и модель

1. С [официальных релизов llama.cpp](https://github.com/ggml-org/llama.cpp/releases) выберите сборку под архитектуру и backend. CUDA требует совместимого драйвера NVIDIA и библиотек из выбранного выпуска. Для другой видеокарты проверьте подходящий backend или CPU-сборку. Распакуйте выбранный комплект в отдельный согласованный каталог. Проверьте версию, справку, доступные устройства и лог первого запуска.
2. Подберите текстовый instruct GGUF по [рекомендациям](../shared/model-selection.md). Подставьте абсолютные пути и рассчитанный контекст. Пример запускает сервер в текущем терминале.

```powershell
$llamaServer = 'C:\path\to\llama-server.exe'
$modelPath = 'C:\path\to\model.gguf'
& $llamaServer --version
& $llamaServer --help
& $llamaServer --list-devices
& $llamaServer --model $modelPath --alias workbench-local --host 127.0.0.1 --port 8080 --ctx-size 4096 --parallel 1
```

GPU offload уточняйте по фактическому логу размещения и бюджету VRAM. При необходимости подберите поддерживаемое значение --n-gpu-layers и измерьте нагрузку. Для MoE в сборках с --n-cpu-moe можно измерить перенос экспертов части слоёв в RAM. Учтите дополнительную нагрузку CPU и RAM. Значение из старых снимков не переносится автоматически.

Для базового foreground-запуска можно использовать [PowerShell-скрипт](scripts/README.md). Стартовые значения перечислены в [конфигурации Windows](configs/README.md).

## Проверки

Из второго PowerShell после окончания загрузки выполните следующее. Блок рассчитан на адрес и alias из примера.

```powershell
$endpoint = 'http://127.0.0.1:8080'
$health = Invoke-RestMethod -Uri "$endpoint/health" -TimeoutSec 10 -ErrorAction Stop
if ($health.status -ne 'ok') { throw 'Server is not ready.' }
$inventory = Invoke-RestMethod -Uri "$endpoint/v1/models" -TimeoutSec 10 -ErrorAction Stop
if ('workbench-local' -notin $inventory.data.id) { throw 'Model alias is missing.' }
$request = @{
    model = 'workbench-local'
    messages = @(@{ role = 'user'; content = 'What is 2 + 2? Reply with the number.' })
    temperature = 0
    max_tokens = 32
} | ConvertTo-Json -Depth 4
$response = Invoke-RestMethod -Method Post -Uri "$endpoint/v1/chat/completions" -ContentType 'application/json' -Body $request -TimeoutSec 120 -ErrorAction Stop
$response.choices[0].message.content
```

Ответ должен содержать ожидаемое значение 4. Пустой ответ, неожиданный ответ, другой ID или ошибка API считаются непройденной проверкой. После короткой проверки повторите замер с характерной нагрузкой и проверьте RAM/VRAM по командам диагностики. Остановите свой foreground-процесс через Ctrl+C и подтвердите освобождение listener тем же Get-NetTCPConnection. Для OpenCode примените [настройку и проверку клиента](../shared/opencode.md).

## Частые проблемы

| Симптом | Проверка и действие |
| --- | --- |
| 503 или пустой список моделей | Проверьте официальный ответ health и сообщения загрузки в терминале. Для router-установки дополнительно проверьте состояние нужной модели. Дождитесь загрузки в пределах согласованного времени. |
| Ошибка DLL или устройство CUDA не найдено | Сверьте архитектуру, backend выбранного пакета, версию драйвера и комплект библиотек выпуска. Используйте справку и лог именно запущенной сборки. |
| OOM на GPU при свободной RAM | Сверьте фактическое размещение KV и слоёв. Снижайте offload, контекст или batch по одному за раз и контролируйте перенос нагрузки в RAM. |
| RAM исчерпана при свободной VRAM | Проверьте заявленный и фактический размер модели, offload, CPU MoE и другие приложения. Сократите требования или подберите меньший GGUF по [бюджету памяти](../shared/memory-budget.md). |
| Порт занят | Узнайте владельца listener и выберите свободный порт. Согласуйте остановку уже работающего сервера отдельно при необходимости. |
| Сервер отвечает, OpenCode выдаёт ошибку | Сверьте фактический ID из `/v1/models`, порт, путь `/v1` и активный проектный конфиг. Проверьте генерацию напрямую, затем через [OpenCode](../shared/opencode.md). |
