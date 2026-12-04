#requires -Version 7.4
[CmdletBinding()]
param([string]$CodexHome, [string]$CodexPath, [switch]$RequireGit)
. (Join-Path $PSScriptRoot 'common.ps1')

$root = Resolve-DevHome $CodexHome
$package = Get-DevPackage
foreach ($key in $package.Keys) {
    $text = $script:Utf8.GetString($package[$key])
    if ($text -match '(?im)(?:[A-Z]:[\\/](?:Users|Documents)[\\/]|/(?:home|Users)/[\w.-]+/|-----BEGIN [^-]+PRIVATE KEY-----|\b(?:sk-(?:proj-)?|gh[pousr]_)[A-Za-z0-9_-]{20,}|\bBearer\s+[A-Za-z0-9_.-]{24,})') {
        throw "Possible secret or personal path in package file: $key"
    }
}
Test-DevCompatibility $package $CodexPath
if ((Test-Path -LiteralPath (Join-Path $script:Project '.git')) -or $RequireGit) {
    & (Join-Path $PSScriptRoot 'privacy.ps1') -Repository $script:Project
} else {
    Write-Output 'Git privacy audit skipped because this copy has no .git metadata.'
}
$existing = @($script:Managed | Where-Object { $null -ne (Read-DevBytes (Join-Path $root $_)) })
if ($existing.Count) { Write-Output "Existing managed paths to check before applying: $($existing -join ', ')" }
if ($null -ne (Read-DevBytes (Join-Path $root 'AGENTS.override.md'))) { Write-Output 'Global instruction override detected.' }
Write-Output 'Local audit passed: Codex strict schema, named profile activation, instruction loading and 12 roles.'
