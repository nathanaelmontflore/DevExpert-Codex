#requires -Version 7.4
[CmdletBinding()]
param([string]$CodexPath)
$ErrorActionPreference = 'Stop'
$scripts = Join-Path (Split-Path -Parent $PSScriptRoot) 'scripts'
$root = [IO.Directory]::CreateTempSubdirectory('devexpert-smoke-').FullName
$config = Join-Path $root 'config.toml'
$guidance = Join-Path $root 'AGENTS.md'
function Assert-Test([bool]$Condition, [string]$Message) {
    if (!$Condition) { throw $Message }
}
try {
    [IO.File]::WriteAllText($config, "model = `"gpt-6.2-sol`"`n")
    [IO.File]::WriteAllText($guidance, "# Existing guidance`r`nPreserve these bytes.`r`n")
    $original = (Get-FileHash -LiteralPath $guidance).Hash
    $settings = (Get-FileHash -LiteralPath $config).Hash
    $conflict = Join-Path $root 'agents/tester.toml'
    [void][IO.Directory]::CreateDirectory((Split-Path -Parent $conflict))
    [IO.File]::WriteAllText($conflict, '# existing role')
    $caught = $false
    try { & (Join-Path $scripts 'install.ps1') -CodexHome $root -CodexPath $CodexPath }
    catch { $caught = $_.Exception.Message -like 'Existing file would conflict*' }
    Assert-Test ($caught -and [IO.File]::ReadAllText($conflict) -eq '# existing role') 'Existing role was not protected.'
    [IO.File]::Delete($conflict)
    & (Join-Path $scripts 'audit.ps1') -CodexHome $root -CodexPath $CodexPath
    & (Join-Path $scripts 'install.ps1') -CodexHome $root -CodexPath $CodexPath
    Assert-Test (!(Test-Path -LiteralPath (Join-Path $root 'devexpert-codex'))) 'Preview wrote files.'
    & (Join-Path $scripts 'install.ps1') -CodexHome $root -CodexPath $CodexPath -Apply
    Assert-Test ((Get-ChildItem -LiteralPath (Join-Path $root 'agents') -Filter '*.toml').Count -eq 12) 'Wrong role count.'
    Assert-Test ((Get-FileHash -LiteralPath $config).Hash -eq $settings) 'Existing settings changed.'
    $role = Join-Path $root 'agents/tester.toml'
    $data = [IO.File]::ReadAllBytes($role)
    [IO.File]::AppendAllText($role, "`n# intentional test edit`n")
    $caught = $false
    try { & (Join-Path $scripts 'uninstall.ps1') -CodexHome $root -Apply }
    catch { $caught = $_.Exception.Message -like 'Local changes detected*' }
    Assert-Test ($caught -and [IO.File]::Exists($role)) 'Edited role was not protected.'
    [IO.File]::WriteAllBytes($role, $data)
    & (Join-Path $scripts 'uninstall.ps1') -CodexHome $root -Apply
    Assert-Test ((Get-FileHash -LiteralPath $guidance).Hash -eq $original) 'Instructions were not restored byte for byte.'
    Assert-Test (!(Test-Path -LiteralPath (Join-Path $root 'devexpert-plus.config.toml'))) 'Managed profile was not removed.'
    Assert-Test ((Get-FileHash -LiteralPath $config).Hash -eq $settings) 'Restore changed config.toml.'
    # A missing original instruction file must be restored as absent.
    $fresh = Join-Path $root 'fresh'
    & (Join-Path $scripts 'install.ps1') -CodexHome $fresh -CodexPath $CodexPath -Apply
    & (Join-Path $scripts 'uninstall.ps1') -CodexHome $fresh -Apply
    Assert-Test (!(Test-Path -LiteralPath (Join-Path $fresh 'AGENTS.md'))) 'Fresh install left its instructions behind.'
    Write-Output 'Smoke checks passed.'
} finally {
    $temp = [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetFullPath([IO.Path]::GetTempPath()))
    if ([IO.Path]::GetDirectoryName($root) -eq $temp -and
        [IO.Path]::GetFileName($root).StartsWith('devexpert-smoke-')) {
        [IO.Directory]::Delete($root, $true)
    }
}
