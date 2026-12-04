# DevExpert-Codex v1.1.0

[Lire en français](README.fr.md)

DevExpert-Codex is an independent, unofficial configuration for OpenAI Codex. It packages the DevExpert V1.1 Plus guidance, twelve specialist profiles and a separate Codex configuration profile. The guidance favors direct work, bounded delegation, targeted context and validation that matches the actual task.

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

The installer previews by default. Apply adds a marked block to global `AGENTS.md`, installs the agents and adds `devexpert-plus.config.toml`. Existing matching agent files, the named profile or an active global instructions override cause the installer to stop. It backs up existing instructions before editing them. Your existing `config.toml` is preserved. If the desktop client offers no named profile selector, choose GPT-6.2 Sol with medium effort and Standard speed manually. The two-thread native limit applies when the profile is active or when your own config sets it.

```powershell
pwsh -NoProfile -File ./scripts/uninstall.ps1
pwsh -NoProfile -File ./scripts/uninstall.ps1 -Apply
```

Uninstall restores the saved instructions and removes matching installed files. If tracked files were edited after installation, it stops so you can preserve and merge those edits. See the [technical and recovery guide](docs/technical.md).

## How it works

FAST uses zero subagents. STANDARD allows one, EXPERT allows two, and CRITICAL requires approval before a third. The four modes and the Context Optimizer, Quality Validator, Model Cost Guard and Execution Guard are behavioral instructions. Codex enforces the active profile’s concurrent thread limit independently.

The profile defaults to Sol at medium effort. Specialists use Sol, Terra or Luna with role-specific settings. The guidance asks permission before agent-initiated use of Astra or extra-high effort. It cannot change the active desktop model by itself or enforce a hard cost ceiling.

No credit savings are claimed. [Reproducible benchmarks](benchmarks/README.md) separate quality, elapsed time, token use, subscription allowance and charged credits. Run them only with a budget and authorization.
