#requires -Version 7.4
[CmdletBinding()]
param([string]$Repository = (Split-Path -Parent $PSScriptRoot))
. (Join-Path $PSScriptRoot 'common.ps1')

$root = [IO.Path]::GetFullPath($Repository)
$git = (Get-Command git -CommandType Application | Select-Object -First 1).Source
$top = & $git -C $root rev-parse --show-toplevel 2>$null
if ($LASTEXITCODE -ne 0 -or [IO.Path]::GetFullPath($top) -ne $root) {
    throw 'The target must be an accessible Git repository root.'
}

$private = '(?im)(?:[A-Z]:[\\/](?:Users|Documents)[\\/]|/(?:home|Users)/[\w.-]+/|-----BEGIN [^-]+PRIVATE KEY-----|\b(?:sk-(?:proj-)?|gh[pousr]_)[A-Za-z0-9_-]{20,}|\bBearer\s+[A-Za-z0-9_.-]{24,}|\beyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}|\bPassword\s*[:=]\s*["''][^"'']{12,}["''])'
$mail = '(?i)[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}'
$noreply = '(?i)^(?:[0-9]+\+)?[a-z0-9][a-z0-9-]*@users\.noreply\.github\.com$'
function Assert-DevPrivateText([string]$Text, [string]$Location) {
    if ($Text -match $private -or $Text -match $mail -or $Text.Contains([char]0)) {
        throw "Privacy finding in $Location. Content omitted."
    }
}

# NUL-delimited entries avoid misreading quoted or whitespace-bearing paths.
$rawIndex = (& $git -C $root ls-files --stage -z 2>$null) -join "`n"
if ($LASTEXITCODE -ne 0) { throw 'Cannot enumerate the Git index.' }
$entries = @($rawIndex.Split([char]0, [StringSplitOptions]::RemoveEmptyEntries))
if (!$entries.Count) { throw 'The Git index is empty.' }
$i = 0
foreach ($entry in $entries) {
    $i++
    if ($entry -notmatch '(?s)^100(?:644|755) [a-f0-9]{40,64} 0\t(.+)$') {
        throw "Unsupported Git entry at index position $i."
    }
    $relative = $Matches[1]
    Assert-DevPrivateText $relative "tracked path $i"
    if ($relative -match '(?i)(^|/)(?:\.env(?:\.[^/]+)?|auth\.json|credentials\.json|sessions|attachments|\.codex)(?:/|$)|\.(?:sqlite[^/]*|db|log|jsonl|pem|pfx|p12|key)$') {
        throw "Private-data file type at index position $i."
    }
    $full = [IO.Path]::GetFullPath((Join-Path $root $relative))
    if ([IO.Path]::GetRelativePath($root, $full).StartsWith('..')) { throw 'Git path escapes the repository.' }
    Assert-DevPath $full
    if (![IO.File]::Exists($full) -or ([IO.FileInfo]::new($full)).Length -gt 2MB) {
        throw "Tracked file $i is missing or exceeds the scanner limit."
    }
    Assert-DevPrivateText ($script:Utf8.GetString([IO.File]::ReadAllBytes($full))) "working file $i"
    $size = & $git -C $root cat-file -s (':' + $relative) 2>$null
    if ($LASTEXITCODE -ne 0 -or [long]$size -gt 2MB) { throw "Git blob $i cannot be scanned safely." }
    $blob = (& $git -C $root cat-file blob (':' + $relative) 2>$null) -join "`n"
    if ($LASTEXITCODE -ne 0) { throw "Cannot read Git blob $i." }
    Assert-DevPrivateText $blob "indexed file $i"
}

$refs = @('--all')
& $git -C $root rev-parse --verify HEAD 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) { $refs += 'HEAD' }
$rawCommits = (& $git -C $root log @refs --no-show-signature --no-notes -z '--format=%H%x00%an%x00%ae%x00%cn%x00%ce%x00%B' 2>$null) -join "`n"
if ($LASTEXITCODE -ne 0) { throw 'Cannot read local reachable commit metadata.' }
$fields = $rawCommits.Split([char]0)
if (($fields.Length - 1) % 6 -ne 0) { throw 'Unexpected commit metadata format.' }
$count = 0
for ($j = 0; $j -lt $fields.Length - 1; $j += 6) {
    $count++
    $committerIsGitHub = $fields[$j + 3] -ceq 'GitHub' -and
        $fields[$j + 4] -ceq ('noreply' + [char]64 + 'github.com')
    if ($fields[$j + 2] -notmatch $noreply -or ($fields[$j + 4] -notmatch $noreply -and !$committerIsGitHub)) {
        throw "Commit $count has an author or committer email outside GitHub noreply. Values omitted."
    }
    foreach ($offset in @(1, 3, 5)) {
        Assert-DevPrivateText $fields[$j + $offset] "metadata of commit $count"
    }
}
Write-Output "Git privacy audit passed: $i tracked worktree and index files, $count reachable commit records."
