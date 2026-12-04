#requires -Version 7.4
[CmdletBinding()]
param([string]$CodexHome, [string]$CodexPath, [switch]$Apply)
. (Join-Path $PSScriptRoot 'common.ps1')

$root = Resolve-DevHome $CodexHome
$package = Get-DevPackage
$state = Join-Path $root 'devexpert-codex'
$manifest = Join-Path $state 'active.json'
$lock = if ($Apply) { Enter-DevLock $root } else { $null }
try {
    if ($null -ne (Read-DevBytes $manifest)) { throw 'An installation or recovery record already exists. Run uninstall first.' }
    if ($null -ne (Read-DevBytes (Join-Path $root 'AGENTS.override.md'))) { throw 'Global AGENTS.override.md would take precedence.' }
    foreach ($relative in $script:Managed | Where-Object { $_ -ne 'AGENTS.md' }) {
        if ($null -ne (Read-DevBytes (Join-Path $root $relative))) {
            throw "Existing file would conflict: $relative"
        }
    }
    $original = Read-DevBytes (Join-Path $root 'AGENTS.md')
    $existing = if ($null -eq $original) { '' } else { $script:Utf8.GetString($original) }
    if ($existing -match '(?im)^##\s+DevExpert\b' -or $existing.Contains($script:Begin)) {
        throw 'An existing DevExpert section requires a manual merge.'
    }
    $newline = if ($existing.Contains("`r`n")) { "`r`n" } else { "`n" }
    $separator = if ($null -ne $original -and $original.Length) { $newline + $newline } else { '' }
    $block = $script:Utf8.GetString($package['AGENTS.md']).TrimEnd() -replace '\r?\n', $newline
    $tail = $script:Utf8.GetBytes($separator + $script:Begin + $newline + $block + $newline + $script:End + $newline)
    $installed = [byte[]]($original + $tail)
    $package.guidance = $installed
    Test-DevCompatibility $package $CodexPath
    if (!$Apply) {
        Write-Output 'Preview passed. Would install a named profile, twelve agents and a marked guidance block. Use -Apply to write.'
        return
    }
    $id = [Guid]::NewGuid().ToString('N')
    $backup = Join-Path $state $id
    if ($null -ne $original) {
        Write-DevFile (Join-Path $backup 'original-AGENTS.md') $original $null
    }
    $package['AGENTS.md'] = $installed
    $before = Get-DevHash $original
    $records = [ordered]@{}
    foreach ($relative in $script:Managed) {
        $records[$relative] = @{
            before = if ($relative -eq 'AGENTS.md') { $before } else { $null }
            installed = Get-DevHash $package[$relative]
        }
    }
    $record = @{ schema = 1; backup = $id; files = $records }
    Write-DevFile $manifest ($script:Utf8.GetBytes(($record | ConvertTo-Json -Depth 5))) $null
    foreach ($relative in $script:Managed) {
        Write-DevFile (Join-Path $root $relative) $package[$relative] $records[$relative].before
    }
    Write-Output 'Installed DevExpert-Codex v1.1.0. Use the devexpert-plus profile to activate its settings.'
} finally { if ($lock) { $lock.Dispose() } }
