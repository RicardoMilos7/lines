#Requires -Version 7
<#
.SYNOPSIS
    End-to-end tests for the lines binary: exit codes, flags, binary-file skipping, symlinks and empty directories.

.DESCRIPTION
    Runs the given release build as a child process against small fixture trees created under the temp directory.
    Works on Windows and Linux with PowerShell 7 (pwsh). Build the binary first with `burdin build --release`.

.EXAMPLE
    pwsh -File tests/e2e.ps1 -Binary ./lines
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Binary
)

$ErrorActionPreference = 'Stop'
$Binary = (Resolve-Path -LiteralPath $Binary).Path
$Root = Join-Path ([System.IO.Path]::GetTempPath()) 'lines-e2e'
$script:Passed = 0
$script:Failed = 0
$script:Skipped = 0

# Runs the binary with `arguments` and returns its exit code, stdout and stderr.
function Invoke-Lines {
    param([string[]]$Arguments)
    $errFile = [System.IO.Path]::GetTempFileName()
    try {
        $stdout = (& $Binary @Arguments 2> $errFile) -join "`n"
        $code = $LASTEXITCODE
        $stderr = (Get-Content -LiteralPath $errFile -Raw)
        if ($null -eq $stderr) { $stderr = '' }
        return [pscustomobject]@{ Code = $code; Out = $stdout; Err = $stderr }
    }
    finally {
        Remove-Item -LiteralPath $errFile -Force -ErrorAction SilentlyContinue
    }
}

# Creates an empty directory for one case, replacing whatever an earlier run left there.
function New-Scratch {
    param([string]$Name)
    $dir = Join-Path $Root $Name
    if (Test-Path -LiteralPath $dir) { Remove-Item -LiteralPath $dir -Recurse -Force }
    New-Item -ItemType Directory -Path $dir | Out-Null
    return $dir
}

# Writes a text file, creating its parent directory first.
function Write-Fixture {
    param([string]$Path, [string]$Text)
    $parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    [System.IO.File]::WriteAllText($Path, $Text)
}

# A project with two Rust files, a Python file, a file holding a NUL byte, and a .gitignore that ignores target/.
function New-Project {
    param([string]$Base)
    Write-Fixture (Join-Path $Base 'a.rs') "fn a() {}`n// note`n`n"
    Write-Fixture (Join-Path $Base 'sub/b.py') "x = 1`n"
    Write-Fixture (Join-Path $Base 'sub/deep/c.rs') "fn c() {}`n"
    Write-Fixture (Join-Path $Base 'blob.rs') "bin`0ary`n"
    Write-Fixture (Join-Path $Base '.gitignore') "target/`n"
    Write-Fixture (Join-Path $Base 'target/t.rs') "fn t() {}`n"
}

function Assert-That {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw $Message }
}

function Assert-Contains {
    param([string]$Text, [string]$Needle)
    Assert-That $Text.Contains($Needle) "expected output to contain '$Needle', got:`n$Text"
}

function Assert-NotContains {
    param([string]$Text, [string]$Needle)
    Assert-That (-not $Text.Contains($Needle)) "expected output not to contain '$Needle', got:`n$Text"
}

function Assert-Exit {
    param($Result, [int]$Expected)
    Assert-That ($Result.Code -eq $Expected) "expected exit code $Expected, got $($Result.Code). stderr: $($Result.Err)"
}

# Runs one named case and reports it. A failing assertion (an exception) marks the case as failed.
# `-SkipOnWindows` skips the case on Windows; see the comment on the symlink case below.
function Test-Case {
    param([string]$Name, [scriptblock]$Body, [switch]$SkipOnWindows)
    if ($SkipOnWindows -and $IsWindows) {
        Write-Host "skip  $Name"
        $script:Skipped++
        return
    }
    try {
        & $Body
        Write-Host "ok    $Name"
        $script:Passed++
    }
    catch {
        Write-Host "FAIL  $Name"
        Write-Host "      $($_.Exception.Message)"
        $script:Failed++
    }
}

Test-Case 'counts a project and prints the language table as csv' {
    $base = New-Scratch 'count'
    New-Project $base
    $r = Invoke-Lines '--format', 'csv', $base
    Assert-Exit $r 0
    Assert-Contains $r.Out 'language,files,lines,code,comments,docs,blanks,bytes,percent'
    Assert-Contains $r.Out 'Rust,2,'
    Assert-Contains $r.Out 'Python,1,'
}

Test-Case 'exits 1 for a missing path' {
    $base = New-Scratch 'missing'
    $r = Invoke-Lines (Join-Path $base 'nope')
    Assert-Exit $r 1
    Assert-Contains $r.Err 'path does not exist'
}

Test-Case 'exits 2 for an unknown option' {
    $r = Invoke-Lines '--bogus'
    Assert-Exit $r 2
    Assert-Contains $r.Err 'unknown option'
}

Test-Case 'exits 2 for an unknown format' {
    $base = New-Scratch 'format'
    $r = Invoke-Lines '--format', 'xml', $base
    Assert-Exit $r 2
    Assert-Contains $r.Err 'unknown format'
}

Test-Case 'prints the version and exits 0' {
    $r = Invoke-Lines '--version'
    Assert-Exit $r 0
    Assert-That $r.Out.StartsWith('lines ') "expected 'lines <version>', got: $($r.Out)"
}

Test-Case 'prints help and exits 0' {
    $r = Invoke-Lines '--help'
    Assert-Exit $r 0
    Assert-Contains $r.Out 'Usage:'
}

Test-Case 'reports an empty directory with no source files and exits 0' {
    $base = New-Scratch 'empty'
    $r = Invoke-Lines $base
    Assert-Exit $r 0
    Assert-Contains $r.Out 'No recognized source files found.'
}

Test-Case '-f lists files and -a adds the ignored ones' {
    $base = New-Scratch 'all'
    New-Project $base

    $plain = Invoke-Lines '-f', $base
    Assert-Exit $plain 0
    Assert-Contains $plain.Out 'a.rs'
    Assert-NotContains $plain.Out 't.rs'

    $all = Invoke-Lines '-a', '-f', $base
    Assert-Exit $all 0
    Assert-Contains $all.Out 't.rs'

    $plainCsv = Invoke-Lines '--format', 'csv', $base
    Assert-Contains $plainCsv.Out 'Rust,2,'
    $allCsv = Invoke-Lines '--format', 'csv', '-a', $base
    Assert-Contains $allCsv.Out 'Rust,3,'
}

Test-Case 'skips files that contain NUL bytes' {
    $base = New-Scratch 'binary'
    New-Project $base
    $r = Invoke-Lines '-f', $base
    Assert-Exit $r 0
    Assert-Contains $r.Out 'a.rs'
    Assert-NotContains $r.Out 'blob.rs'
}

# On Windows, Burdin's fs.canonicalize and metadata do not resolve symlinks, so `lines -L` cannot follow them there.
# Remove the skip once https://github.com/RicardoMilos7/burdin/issues/1289 is fixed.
Test-Case 'follows symbolic links only with -L and counts a cycle once' -SkipOnWindows {
    $base = New-Scratch 'links'
    $tree = Join-Path $base 'tree'
    $outside = Join-Path $base 'outside'
    Write-Fixture (Join-Path $tree 'inner/x.rs') "fn x() {}`n"
    Write-Fixture (Join-Path $outside 'o.rs') "fn o() {}`n"
    # A link back to the scan target is a cycle. A link to a directory outside the target is followed only with -L.
    New-Item -ItemType SymbolicLink -Path (Join-Path $tree 'inner/loop') -Target $tree | Out-Null
    New-Item -ItemType SymbolicLink -Path (Join-Path $tree 'linked') -Target $outside | Out-Null

    $plain = Invoke-Lines '--format', 'csv', $tree
    Assert-Exit $plain 0
    Assert-Contains $plain.Out 'Rust,1,'

    $follow = Invoke-Lines '-L', '--format', 'csv', $tree
    Assert-Exit $follow 0
    Assert-Contains $follow.Out 'Rust,2,'
}

Write-Host ''
Write-Host "$script:Passed passed, $script:Failed failed, $script:Skipped skipped"
if (Test-Path -LiteralPath $Root) { Remove-Item -LiteralPath $Root -Recurse -Force }
if ($script:Failed -gt 0) { exit 1 }
