# Local LLM Workbench

[Читать по-русски](README.ru.md) · [MIT License](LICENSE)

Agent-native instructions for setting up or auditing local LLM environments on Windows and Apple Silicon macOS. A terminal-capable agent works through the repository with you. llama.cpp is the runtime, and OpenCode is the reference client.

**v1.1.0.** The documented workflows are experimental pending verification on target machines. See [compatibility](docs/COMPATIBILITY.md), [known limitations](docs/KNOWN_LIMITATIONS.md), and [release notes](release/notes-v1.1.0.md).

## Quick start

Give your agent a link to the repository or access to this local checkout, and use a prompt such as:

- **Install:** “Read AGENTS.md, inspect my hardware and existing setup, and propose a local LLM installation. Ask before making changes. Run the verification steps after setup.”
- **Audit:** “Follow AGENTS.md and audit my existing local LLM setup. Report compatibility, evidence and gaps. Keep the audit read-only.”
- **Update:** “Follow AGENTS.md and audit my existing setup. Prepare an update plan covering versions, backups and rollback.”
- **Optimize:** “Follow AGENTS.md and assess whether my local model can run faster within my memory budget. Propose measurements and a reversible change.”

For manual setup, follow [Install](workflows/install.md) and the [Windows](win/README.md) or [macOS](mac/README.md) guide. Choose a [model supported by llama.cpp](shared/model-selection.md) that fits your hardware and select any [optional MCP modules](modules/README.md#выбор-mcp) you need.

[Architecture](docs/ARCHITECTURE.md) · [Tasks](docs/TASKS.md) · [Acceptance](docs/ACCEPTANCE.md)
