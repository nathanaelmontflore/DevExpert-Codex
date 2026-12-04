#requires -Version 7.4
[CmdletBinding()]
param([string]$CodexHome, [string]$CodexPath)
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
$existing = @($script:Managed | Where-Object { $null -ne (Read-DevBytes (Join-Path $root $_)) })
if ($existing.Count) { Write-Output "Existing managed paths to check before applying: $($existing -join ', ')" }
if ($null -ne (Read-DevBytes (Join-Path $root 'AGENTS.override.md'))) { Write-Output 'Global instruction override detected.' }
Write-Output 'Local audit passed: Codex strict schema, instruction loading, 12 roles and basic package privacy scan.'
