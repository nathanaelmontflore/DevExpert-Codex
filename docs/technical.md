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

`audit.ps1` checks the standalone schema and activates the installed-by-name profile in an isolated Codex home. Its base file disables agents. A run without the named profile keeps delegation disabled and still loads the instructions. A run with `--profile devexpert-plus` must expose delegation and the twelve roles. The installer also checks that the end marker of combined guidance reaches the runtime. No model turn is started. This checks native profile selection, effective agent enablement and role discovery. Model availability, billing, Desktop profile selection and live subagent execution require separate evidence.

On Windows, automatic discovery checks the running desktop runtime, the local OpenAI Codex executable cache, PATH, and known packaged candidates of the running Desktop app. Explicit `-CodexPath` takes precedence. Some WindowsApps executables cannot be launched from a terminal. Use the existing local desktop runtime in that case. No application files are changed by discovery.

Run `audit.ps1 -RequireGit` from a checkout for release preparation to require the Git privacy checks. `privacy.ps1` also runs independently. It scans every tracked path and its worktree and index contents, along with author and committer fields and messages of all locally reachable commits. It fails on findings without printing their content. Files over 2 MiB, non-regular index entries and personal commit addresses require manual review. The scanner accepts the standard GitHub user noreply addresses and GitHub’s fixed service identity as the committer of GitHub merges. This pattern-based check cannot certify the absence of all private content or verify historical blob contents that are no longer in the index.

The installer refuses collisions and records SHA-256 hashes for each known file before publishing changes. Existing instructions, including their encoding and line endings, are retained as a byte prefix and saved separately. Each individual write is atomic. An interrupted multi-file operation may leave a mixture of original and installed files. The recovery record is created before the first managed write. Run the uninstaller in preview, then with `-Apply` to restore files that match either saved state. Backups and restoration records are retained.

If restoration reports an edited file, save a private copy and compare it with the original and the corresponding exported file. Merge your changes manually. For `AGENTS.md` you can remove the managed block using the start and end markers and preserve unrelated edits. To use the automated uninstaller after a manual merge, move the edited file to a safe location first and return the target to an exact recorded state. The original instructions backup is optional when no original existed. Do not edit the recovery manifest to make changed hashes pass.

The scripts reject reparse points along managed paths. A lock coordinates DevExpert scripts. Other applications can edit the same files independently, so close or pause Codex sessions that might edit the target while installing or restoring.

## Role settings

- **Sol, medium** for database, machine learning, performance, reviewer and trading.
- **Sol, high** for architecture, mathematics and defensive security.
- **Terra, medium** for routine DevOps, SEO and interface work.
- **Luna, medium** for targeted tests.
- Native `explorer` and `worker` remain available. Audit read-only behavior is guidance and uses the session’s permissions.
- Architect, reviewer and security are always read-only by role. Other profiles may implement only within an explicitly authorized non-audit assignment. A file assignment does not lift audit read-only guidance or sandbox restrictions.

## Localization

The current release ships one French instruction block and one file per role. An English edition could offer an install-time language choice and write exactly one instruction block and one file for each role. Matching role names, models and efforts would come from the same structured manifest, with only descriptions and instructions translated. Stable markers would permit a reviewed language change without appending a second block. Both languages should have the same limits and validation criteria, with a parity check in release tests. The installer would load only the selected locale; duplicating both languages in the model context would increase input and complicate updates.

See the [Codex configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference) and [custom agent guide](https://learn.chatgpt.com/docs/agent-configuration/subagents).
