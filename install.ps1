$ErrorActionPreference = "Stop"

$Repo = "RicardoMilos7/lines"
$InstallDir = if ($env:LINES_INSTALL_DIR) { $env:LINES_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "Programs\lines\bin" }
$Version = if ($env:LINES_VERSION) { $env:LINES_VERSION } else { "latest" }

$Arch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture
$Target = switch ($Arch) {
    "X64" { "x86_64-pc-windows-msvc" }
    "Arm64" { "aarch64-pc-windows-msvc" }
    default { throw "Unsupported architecture: $Arch" }
}

$Asset = "lines-$Target.zip"
$Url = if ($Version -eq "latest") {
    "https://github.com/$Repo/releases/latest/download/$Asset"
} else {
    "https://github.com/$Repo/releases/download/$Version/$Asset"
}

$TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("lines-install-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $TmpDir | Out-Null

try {
    $ZipPath = Join-Path $TmpDir $Asset
    Write-Host "Downloading $Asset ($Version)..."
    $Headers = @{}
    if ($env:GITHUB_TOKEN) {
        $Headers["Authorization"] = "Bearer $($env:GITHUB_TOKEN)"
    }
    Invoke-WebRequest -Uri $Url -Headers $Headers -OutFile $ZipPath
    Expand-Archive -Path $ZipPath -DestinationPath $TmpDir -Force
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    Copy-Item -Path (Join-Path $TmpDir "lines.exe") -Destination (Join-Path $InstallDir "lines.exe") -Force
    Write-Host "Installed lines.exe to $InstallDir\lines.exe"
} finally {
    Remove-Item -Recurse -Force -Path $TmpDir -ErrorAction SilentlyContinue
}
