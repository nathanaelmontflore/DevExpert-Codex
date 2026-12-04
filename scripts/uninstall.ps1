#requires -Version 7.4
[CmdletBinding()]
param([string]$CodexHome, [switch]$Apply)
. (Join-Path $PSScriptRoot 'common.ps1')

$root = Resolve-DevHome $CodexHome
$state = Join-Path $root 'devexpert-codex'
$manifest = Join-Path $state 'active.json'
$lock = if ($Apply) { Enter-DevLock $root } else { $null }
try {
    $bytes = Read-DevBytes $manifest
    if ($null -eq $bytes) { throw 'No active DevExpert-Codex installation was found.' }
    $record = $script:Utf8.GetString($bytes) | ConvertFrom-Json -AsHashtable
    if ($record.schema -ne 1 -or $record.backup -cnotmatch '^[0-9a-f]{32}$' -or
        $record.files.Count -ne $script:Managed.Count) { throw 'Invalid recovery record.' }
    $backup = Join-Path $state $record.backup
    Assert-DevPath $backup
    $archive = Join-Path $backup 'restored.json'
    if ($null -ne (Read-DevBytes $archive)) { throw 'A restoration record already exists at the backup destination.' }
    $original = Read-DevBytes (Join-Path $backup 'original-AGENTS.md')
    $live = @{}
    foreach ($relative in $script:Managed) {
        $entry = $record.files[$relative]
        $expected = if ($relative -eq 'AGENTS.md') { Get-DevHash $original } else { $null }
        if (!$entry -or $entry.installed -cnotmatch '^[A-F0-9]{64}$' -or $entry.before -cne $expected) {
            throw "Invalid recovery data for $relative"
        }
        $live[$relative] = Get-DevHash (Read-DevBytes (Join-Path $root $relative))
        if ($live[$relative] -cne $entry.installed -and $live[$relative] -cne $entry.before) {
            throw "Local changes detected in $relative. Preserve and merge the file before restoring."
        }
    }
    if (!$Apply) { Write-Output 'Restore preview passed. Use -Apply to restore.'; return }
    foreach ($relative in $script:Managed) {
        if ($live[$relative] -ceq $record.files[$relative].before) { continue }
        $target = Join-Path $root $relative
        if ($relative -eq 'AGENTS.md') { Write-DevFile $target $original $live[$relative] }
        else { Write-DevFile $target $null $live[$relative] }
    }
    [void][IO.Directory]::CreateDirectory($backup)
    [IO.File]::Move($manifest, $archive)
    Write-Output 'Previous files restored. Backup and restoration record retained.'
} finally { if ($lock) { $lock.Dispose() } }
