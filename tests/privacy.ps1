#requires -Version 7.4
$ErrorActionPreference = 'Stop'
$scanner = Join-Path (Split-Path -Parent $PSScriptRoot) 'scripts/privacy.ps1'
$root = [IO.Directory]::CreateTempSubdirectory('devexpert-privacy-test-').FullName
$git = (Get-Command git -CommandType Application | Select-Object -First 1).Source
function Invoke-TestGit([string[]]$Arguments) {
    $fixtureIdentity = 'user.email=fixture' + [char]64 + 'users.noreply.github.com'
    & $git -C $root -c init.templateDir= -c user.name=Fixture -c $fixtureIdentity @Arguments 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Fixture Git command failed.' }
}
function Assert-Finding([string]$Expected) {
    try { & $scanner -Repository $root | Out-Null }
    catch {
        if ($_.Exception.Message -like $Expected) { return }
        throw
    }
    throw 'Expected privacy finding was not raised.'
}
try {
    Invoke-TestGit @('init', '-b', 'main')
    $item = Join-Path $root 'notes.md'
    [IO.File]::WriteAllText($item, 'Ordinary documentation.')
    Invoke-TestGit @('add', 'notes.md')
    Invoke-TestGit @('commit', '--no-gpg-sign', '-m', 'Initial fixture')
    & $scanner -Repository $root
    $previousName = $env:GIT_COMMITTER_NAME
    $previousEmail = $env:GIT_COMMITTER_EMAIL
    try {
        $env:GIT_COMMITTER_NAME = 'GitHub'
        $env:GIT_COMMITTER_EMAIL = 'noreply' + [char]64 + 'github.com'
        Invoke-TestGit @('commit', '--allow-empty', '--no-gpg-sign', '-m', 'Platform merge fixture')
    } finally {
        $env:GIT_COMMITTER_NAME = $previousName
        $env:GIT_COMMITTER_EMAIL = $previousEmail
    }
    & $scanner -Repository $root
    $synthetic = 'gh' + 'p_' + ('x' * 30)
    [IO.File]::WriteAllText($item, $synthetic)
    Assert-Finding '*working file 1*'
    Invoke-TestGit @('add', 'notes.md')
    [IO.File]::WriteAllText($item, 'Ordinary documentation.')
    Assert-Finding '*indexed file 1*'
    Invoke-TestGit @('add', 'notes.md')
    $author = 'Fixture <' + 'fixture' + [char]64 + 'example.invalid>'
    Invoke-TestGit @('commit', '--allow-empty', '--no-gpg-sign', '--author', $author, '-m', 'Second fixture')
    Assert-Finding '*outside GitHub noreply*'
    Write-Output 'Privacy tests passed.'
} finally {
    $temp = [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetFullPath([IO.Path]::GetTempPath()))
    if ([IO.Path]::GetDirectoryName($root) -eq $temp -and
        [IO.Path]::GetFileName($root).StartsWith('devexpert-privacy-test-')) {
        Remove-Item -LiteralPath $root -Recurse -Force
    }
}
