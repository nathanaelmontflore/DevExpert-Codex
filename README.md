# DevExpert-Codex v1.2.0

[Lire en français](README.fr.md)

DevExpert-Codex is an independent, unofficial configuration for OpenAI Codex. It packages the DevExpert V1.2 Plus guidance, twelve specialist profiles and a separate Codex configuration profile. The guidance favors direct work, bounded delegation, targeted context and validation that matches the actual task.

## Requirements

- Windows and PowerShell 7.4 or newer for the supplied scripts.
- An existing Codex executable with native custom agents, named configuration profiles and the current `[agents]` settings. Pass `-CodexPath` if it is outside your PATH.
- Access to GPT-6.2 Sol, GPT-6.1 Terra and GPT-6 Luna where those profiles are used. Local validation checks syntax and discovery. Actual model access depends on your account and client.

## Install and restore

```powershell
pwsh -NoProfile -File ./scripts/audit.ps1
pwsh -NoProfile -File ./scripts/install.ps1
pwsh -NoProfile -File ./scripts/install.ps1 -Apply
codex --profile devexpert-plus
```

The installer previews by default. Apply adds a marked block to global `AGENTS.md`, installs the agents and adds `devexpert-plus.config.toml`. Existing matching agent files, the named profile or an active global instructions override cause the installer to stop. It backs up existing instructions before editing them. Your existing `config.toml` is preserved.

### Using Codex Desktop on Windows

Run the installer from PowerShell 7.4. It looks for the running desktop runtime and local codex.exe first, then PATH and packaged candidates. If automatic detection cannot use your app installation, open Codex Desktop or pass the absolute path to its existing codex.exe with -CodexPath. No separate CLI is needed.

After installation, open a new chat. The global instructions and twelve role files are installed and discoverable independently of the named profile. An existing setting can still disable delegation. If your desktop interface has no profile selector, choose GPT-6.2 Sol with medium effort and Standard speed for the chat. The profile’s two-thread cap and subagent defaults only take effect when the profile is selected or when you set them separately in your own Codex config. The instructions still guide delegation in the chat.

```powershell
pwsh -NoProfile -File ./scripts/uninstall.ps1
pwsh -NoProfile -File ./scripts/uninstall.ps1 -Apply
```

Uninstall restores the saved instructions and removes matching installed files. If tracked files were edited after installation, it stops so you can preserve and merge those edits. See the [technical and recovery guide](docs/technical.md).

To upgrade an installation managed by the previous version, preview and restore it with the uninstaller first, then install this version. Backups remain in the selected Codex home.

## How it works

| Mode | Delegation | Benefit |
|---|---|---|
| FAST | 0 | Finish simple, low-risk work directly. |
| STANDARD | At most 1 per task | Add focused expertise when it helps typical fixes. |
| EXPERT | At most 2 per task | Divide independent work and separate implementation from review. |
| CRITICAL | Approval before the third | Add review for higher-risk work and retain oversight. |

| Agent | Contribution | Model · effort |
|---|---|---|
| `architect` | Structural design and trade-offs | Sol · high |
| `reviewer` | Independent review and regression risks | Sol · medium |
| `security` | Defensive authentication, authorization and secret review | Sol · high |
| `tester` | Targeted functional and regression tests | Luna · medium |
| `database` | SQL, migrations and data integrity | Sol · medium |
| `seo` | Search visibility, discovery and indexing | Terra · medium |
| `mathematics` | Proofs, statistics and Lean | Sol · high |
| `trading` | Backtest validation, bias and simulated risk | Sol · medium |
| `performance` | Bottlenecks and comparable measurements | Sol · medium |
| `machine_learning` | Training, inference and evaluation | Sol · medium |
| `devops` | Routine GitHub, Cloudflare and delivery work | Terra · medium |
| `ui` | Usability, responsive behavior and accessibility | Terra · medium |

The distributed guidance is French. The [localization plan](docs/technical.md#localization) describes how an English edition could substitute one language at install time.

The guidance asks permission before agent-initiated use of Astra or extra-high effort. It cannot change the active desktop model by itself or enforce a hard cost ceiling.

No credit savings are claimed. [Reproducible benchmarks](benchmarks/README.md) separate quality, elapsed time, token use, subscription allowance and charged credits. Run them only with a budget and authorization.
