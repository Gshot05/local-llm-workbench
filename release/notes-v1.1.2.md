# Local LLM Workbench v1.1.2

- Опциональный ComfyUI MCP закреплён на v0.1.2, коммит `6e9161fce028a8cbb8ab1fa22c8d238b9082aee4`. Ссылки на артефакты Windows x64 и macOS Apple Silicon и их SHA-256 указаны в инструкции. [Релиз Comfy MCP Go](https://github.com/Gshot05/comfy-mcp-go/releases/tag/v0.1.2) · [Инструкция](../modules/mcp/comfy.md#подключение-и-переход-со-старого-mcp).
- `COMFY_MCP_GPU_LOCK_ID` опционален. Значение `default` используется при отсутствии параметра. Экземпляры MCP под одной учётной записью ОС, работающие с общим GPU, используют один ключ.
- Агент подбирает пороги VRAM для генерации и возврата LLM раздельно по замерам на целевом оборудовании. После обновления проверяет сохранение PNG и ответ восстановленной LLM. [Подбор порогов](../modules/mcp/comfy.md#подбор-порогов-vram).
- 10 декабря 2026 года на существующей Windows-сборке с RTX 3060 проверен Comfy MCP Go v0.1.2. OpenCode показал подключение, ComfyUI сохранил PNG 1024×1024, после генерации роутер снова показал состояние LLM `loaded`.

Для действующей сборки используйте [Reconfigure](../workflows/reconfigure.md). Статус остаётся **Experimental**. Бинарник macOS ARM64 собран на Windows, нативный запуск на Mac в выпуске upstream не проверен.
