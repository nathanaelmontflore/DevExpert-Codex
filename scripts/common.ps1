#requires -Version 7.4
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$script:Project = Split-Path -Parent $PSScriptRoot
$script:Profile = 'devexpert-plus.config.toml'
$script:Names = @('architect','database','devops','machine_learning','mathematics',
    'performance','reviewer','security','seo','tester','trading','ui')
$script:Managed = @('AGENTS.md', $script:Profile) + @($script:Names | ForEach-Object { "agents/$_.toml" })
$script:Begin = '<!-- DevExpert-Codex managed start -->'
$script:End = '<!-- DevExpert-Codex managed end -->'
$script:Utf8 = [Text.UTF8Encoding]::new($false, $true)

function Resolve-DevHome([string]$Path) {
    if (!$Path) {
        $Path = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME '.codex' }
    }
    $resolved = [IO.Path]::GetFullPath($Path)
    $relative = [IO.Path]::GetRelativePath($script:Project, $resolved)
    if ($relative -eq '.' -or (!$relative.StartsWith('..\') -and !$relative.StartsWith('../') -and $relative -ne '..' -and ![IO.Path]::IsPathRooted($relative))) {
        throw 'Choose a Codex home outside this repository.'
    }
    Assert-DevPath $resolved
    return $resolved
}

function Assert-DevPath([string]$Path) {
    for ($cursor = $Path; $cursor; $cursor = [IO.Path]::GetDirectoryName($cursor)) {
        $item = Get-Item -LiteralPath $cursor -Force -ErrorAction SilentlyContinue
        if ($item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'A managed path or its ancestor is a filesystem link.'
        }
    }
}

function Read-DevBytes([string]$Path) {
    Assert-DevPath $Path
    if ([IO.Directory]::Exists($Path)) { throw 'A managed file path is occupied by a directory.' }
    if ([IO.File]::Exists($Path)) { return ,([IO.File]::ReadAllBytes($Path)) }
    return $null
}

function Get-DevHash([byte[]]$Bytes) {
    if ($null -eq $Bytes) { return $null }
    return [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($Bytes))
}

function Write-DevFile([string]$Path, [byte[]]$Bytes, [AllowNull()][object]$Expected) {
    $live = Get-DevHash (Read-DevBytes $Path)
    if ($live -cne $Expected) { throw 'A managed file changed during the operation.' }
    if ($null -eq $Bytes) {
        if ($null -ne $live) { [IO.File]::Delete($Path) }
        return
    }
    $dir = [IO.Path]::GetDirectoryName($Path)
    [void][IO.Directory]::CreateDirectory($dir)
    $pending = Join-Path $dir ('.devexpert-' + [Guid]::NewGuid().ToString('N') + '.tmp')
    try {
        $file = [IO.File]::Open($pending, 'CreateNew', 'Write', 'None')
        try { $file.Write($Bytes); $file.Flush($true) } finally { $file.Dispose() }
        if ((Get-DevHash (Read-DevBytes $Path)) -cne $Expected) {
            throw 'A managed file changed while staging its replacement.'
        }
        if ($null -eq $live) { [IO.File]::Move($pending, $Path) }
        else { [IO.File]::Replace($pending, $Path, [NullString]::Value) }
    } finally { if ([IO.File]::Exists($pending)) { [IO.File]::Delete($pending) } }
}

function Enter-DevLock([string]$Root) {
    $state = Join-Path $Root 'devexpert-codex'
    $lock = Join-Path $state 'operation.lock'
    Assert-DevPath $lock
    [void][IO.Directory]::CreateDirectory($state)
    return [IO.File]::Open($lock, 'OpenOrCreate', 'ReadWrite', 'None')
}

function Get-DevPackage {
    $package = @{
        'AGENTS.md' = Read-DevBytes (Join-Path $script:Project 'config/AGENTS.md')
        $script:Profile = Read-DevBytes (Join-Path $script:Project 'config/config.example.toml')
    }
    foreach ($name in $script:Names) {
        $relative = "agents/$name.toml"
        $package[$relative] = Read-DevBytes (Join-Path $script:Project $relative)
    }
    foreach ($relative in $script:Managed) {
        if (!$package[$relative] -or !$script:Utf8.GetString($package[$relative]).Trim()) {
            throw "Missing or empty package file: $relative"
        }
    }
    return $package
}

function Resolve-DevCodex([string]$CodexPath) {
    if ($CodexPath) {
        $explicit = [IO.Path]::GetFullPath($CodexPath)
        if (![IO.File]::Exists($explicit) -or [IO.Path]::GetExtension($explicit) -ne '.exe') {
            throw 'CodexPath must point to an existing Windows executable.'
        }
        return $explicit
    }

    $runtime = if ($env:LOCALAPPDATA) {
        Join-Path $env:LOCALAPPDATA 'OpenAI/Codex/bin'
    }
    $candidates = @(
        foreach ($process in Get-Process -Name codex,ChatGPT -ErrorAction SilentlyContinue) {
            $path = $process.Path
            if (!$path) { continue }
            if ($process.ProcessName -eq 'codex' -and (
                ($runtime -and $path.StartsWith($runtime + [IO.Path]::DirectorySeparatorChar,
                    [StringComparison]::OrdinalIgnoreCase)) -or $path -match '[\\/]WindowsApps[\\/]OpenAI\.Codex_')) {
                $path
            }
        }
        if ($runtime -and [IO.Directory]::Exists($runtime)) {
            Get-ChildItem -LiteralPath $runtime -Directory |
                ForEach-Object { Get-Item -LiteralPath (Join-Path $_.FullName 'codex.exe') -ErrorAction SilentlyContinue } |
                Sort-Object LastWriteTimeUtc -Descending |
                ForEach-Object FullName
        }
        $onPath = Get-Command codex.exe -CommandType Application -ErrorAction SilentlyContinue |
            Select-Object -First 1
        if ($onPath) { $onPath.Source }
        foreach ($process in Get-Process -Name ChatGPT -ErrorAction SilentlyContinue) {
            if ($process.Path -match '[\\/]WindowsApps[\\/]OpenAI\.Codex_') {
                $desktop = Split-Path -Parent $process.Path
                Join-Path $desktop 'resources/codex.exe'
                Join-Path $desktop 'resources/app.asar.unpacked/resources/codex.exe'
            }
        }
    )
    $resolved = $candidates | Where-Object { [IO.File]::Exists($_) } | Select-Object -First 1
    if (!$resolved) { throw 'Codex executable not found. Open Codex Desktop or pass -CodexPath.' }
    return $resolved
}

function Get-DevPromptContext([string]$CodexPath, [string[]]$ProfileArgs) {
    $lines = & $CodexPath @ProfileArgs debug prompt-input 'DevExpert compatibility check' 2>$null
    if ($LASTEXITCODE -ne 0) { throw 'Codex could not prepare the requested runtime context.' }
    $parsed = ($lines -join "`n") | ConvertFrom-Json -Depth 100
    return ($parsed | ConvertTo-Json -Depth 100 -Compress)
}

function Test-DevCompatibility([hashtable]$Package, [string]$CodexPath) {
    $CodexPath = Resolve-DevCodex $CodexPath
    $testHome = [IO.Directory]::CreateTempSubdirectory('devexpert-codex-').FullName
    $oldHome = $env:CODEX_HOME
    try {
        $env:CODEX_HOME = $testHome
        # Startup validation applies the export as a standalone config. The
        # packaged named profile uses the same TOML schema.
        Write-DevFile (Join-Path $testHome 'config.toml') $Package[$script:Profile] $null
        foreach ($name in $script:Names) {
            $relative = "agents/$name.toml"
            Write-DevFile (Join-Path $testHome $relative) $Package[$relative] $null
        }
        $guidance = if ($Package.ContainsKey('guidance')) { $Package.guidance } else { $Package['AGENTS.md'] }
        $guidePath = Join-Path $testHome 'AGENTS.md'
        Write-DevFile $guidePath $Package['AGENTS.md'] $null
        Push-Location -LiteralPath $testHome
        try {
            & $CodexPath app-server --strict-config --print-startup-config 2>$null | Out-Null
            if ($LASTEXITCODE -ne 0) { throw 'Codex rejected the example schema in strict mode.' }
            Write-DevFile (Join-Path $testHome $script:Profile) $Package[$script:Profile] $null
            $base = 'model = "gpt-6-luna"' + "`n" + 'model_reasoning_effort = "low"' +
                "`n[agents]`nenabled = false`n"
            $previous = Get-DevHash $Package[$script:Profile]
            Write-DevFile (Join-Path $testHome 'config.toml') ($script:Utf8.GetBytes($base)) $previous
            $inactive = Get-DevPromptContext $CodexPath @()
            $loaded = Get-DevPromptContext $CodexPath @('--profile', 'devexpert-plus')
            if ($inactive.Contains('spawn_agent') -or !$loaded.Contains('spawn_agent')) {
                throw 'The named profile did not enable delegation over the disabled base configuration.'
            }
            $firstLine = ($script:Utf8.GetString($guidance).TrimStart() -split '\r?\n' |
                Where-Object { $_ -eq '## DevExpert V1.1 Plus' } | Select-Object -First 1)
            if (!$firstLine -or !$loaded.Contains($firstLine) -or !$inactive.Contains($firstLine)) {
                throw 'DevExpert guidance is absent from a runtime context.'
            }
            if ($Package.ContainsKey('guidance')) {
                Write-DevFile $guidePath $guidance (Get-DevHash $Package['AGENTS.md'])
                $combined = Get-DevPromptContext $CodexPath @('--profile', 'devexpert-plus')
                if (!$combined.Contains($script:End)) {
                    throw 'The combined guidance was truncated before the end of the DevExpert block.'
                }
            }
            foreach ($name in $script:Names) {
                if ($loaded -notmatch ('(?:^|[^\w-]|\\n)' + [regex]::Escape($name) + '(?![\w-])')) {
                    throw "Role not exposed by Codex: $name"
                }
            }
        } finally { Pop-Location }
    } finally {
        $env:CODEX_HOME = $oldHome
        # Delete only the dedicated directory returned by CreateTempSubdirectory.
        $tempRoot = [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetFullPath([IO.Path]::GetTempPath()))
        if ([IO.Path]::GetDirectoryName($testHome) -eq $tempRoot -and
            [IO.Path]::GetFileName($testHome).StartsWith('devexpert-codex-')) {
            [IO.Directory]::Delete($testHome, $true)
        }
    }
}
