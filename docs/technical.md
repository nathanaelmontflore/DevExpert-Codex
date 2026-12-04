# Technical and recovery guide

## What goes where

| Source | Destination in the selected Codex home |
|---|---|
| `config/AGENTS.md` | Marked block appended to global `AGENTS.md` |
| `config/config.example.toml` | `devexpert-plus.config.toml` |
| `agents/*.toml` | Twelve files in `agents/` |
| Installation metadata | `devexpert-codex/active.json` and a private backup directory under `devexpert-codex/` |

Scripts accept `-CodexHome`. Their default is the existing `CODEX_HOME` override or your user-level `.codex`. Existing `config.toml`, permissions, plugin and MCP configuration, auth and session history stay outside the installer’s write set. The example uses supported native settings. Select the named profile in a CLI session with `codex --profile devexpert-plus`. Review the effective settings in the client. A project profile, managed requirements or a higher-priority instruction file may affect what a session uses.

The PowerShell scripts target Windows and use the existing Codex executable. The TOML and Markdown files use portable relative names and UTF-8. For a manually managed installation on another operating system, review the payload, back up individual destination files, add the guidance to your own instructions and place the role files and named profile manually. The automated installation and recovery have been tested on Windows only.

## Validation and recovery

`audit.ps1` checks the package locally using an isolated temporary Codex home. It runs the native strict startup parser and inspects the model-visible input. No model turn is started. This validates the exported schema and discovery. Check the actual account for model access and the target session for effective settings. For isolated tests, pass an explicit disposable `-CodexHome`.

The installer refuses collisions and records SHA-256 hashes for each known file before publishing changes. Existing instructions, including their encoding and line endings, are retained as a byte prefix and saved separately. Each individual write is atomic. An interrupted multi-file operation may leave a mixture of original and installed files. The recovery record is created before the first managed write. Run the uninstaller in preview, then with `-Apply` to restore files that match either saved state. Backups and restoration records are retained.

If restoration reports an edited file, save a private copy and compare it with the original and the corresponding exported file. Merge your changes manually. For `AGENTS.md` you can remove the managed block using the start and end markers and preserve unrelated edits. To use the automated uninstaller after a manual merge, move the edited file to a safe location first and return the target to an exact recorded state. The original instructions backup is optional when no original existed. Do not edit the recovery manifest to make changed hashes pass.

The scripts reject reparse points along managed paths. A lock coordinates DevExpert scripts. Other applications can edit the same files independently, so close or pause Codex sessions that might edit the target while installing or restoring.

## Role settings

- **Sol, medium** for database, machine learning, performance, reviewer and trading.
- **Sol, high** for architecture, mathematics and defensive security.
- **Terra, medium** for routine DevOps, SEO and interface work.
- **Luna, medium** for targeted tests.
- Native `explorer` and `worker` remain available. Audit read-only behavior is guidance and uses the session’s permissions.

See the [Codex configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference) and [custom agent guide](https://learn.chatgpt.com/docs/agent-configuration/subagents).
