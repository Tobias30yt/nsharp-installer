param(
    [Parameter(Mandatory = $true)][ValidatePattern('^v[0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.-]+)?$')][string]$ReleaseTag,
    [switch]$InstallExtension,
    [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$ProductRoot = Join-Path $env:LOCALAPPDATA 'Programs\NSharp\NSDK'
$BinPath = Join-Path $ProductRoot 'bin'
$KitVersion = $ReleaseTag.Substring(1)
$ArchiveName = "NSDK-$KitVersion-windows-x86_64.zip"
$ReleaseBase = "https://github.com/Tobias30yt/nsharp-releases/releases/download/$ReleaseTag"

function Set-UserPath([bool]$Add) {
    $current = [Environment]::GetEnvironmentVariable('Path', 'User')
    $entries = @($current -split ';' | Where-Object { $_ -and $_.TrimEnd('\') -ine $BinPath.TrimEnd('\') })
    if ($Add) { $entries += $BinPath }
    [Environment]::SetEnvironmentVariable('Path', ($entries -join ';'), 'User')
}

function Find-VSCode {
    $command = Get-Command code -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    $candidates = @(
        (Join-Path $env:LOCALAPPDATA 'Programs\Microsoft VS Code\bin\code.cmd'),
        (Join-Path $env:ProgramFiles 'Microsoft VS Code\bin\code.cmd'),
        (Join-Path ${env:ProgramFiles(x86)} 'Microsoft VS Code\bin\code.cmd')
    )
    foreach ($candidate in $candidates) { if (Test-Path $candidate) { return $candidate } }
    return $null
}

function Download-ReleaseAsset([string]$Uri, [string]$Destination) {
    $curl = Get-Command curl.exe -ErrorAction SilentlyContinue
    if (-not $curl) { throw 'Windows curl.exe is required to download the SDK release over HTTPS.' }
    & $curl.Source --fail --location --silent --show-error --retry 3 --output $Destination $Uri
    if ($LASTEXITCODE -ne 0) { throw "HTTPS download failed with curl exit code $($LASTEXITCODE): $Uri" }
}

if ($Uninstall) {
    $extensionMarker = Join-Path $ProductRoot '.vscode-extension-installed'
    if (Test-Path $extensionMarker) {
        $code = Find-VSCode
        if ($code) { & $code --uninstall-extension 'Tobias30yt.nsharp-language-support' | Out-Null }
    }
    Set-UserPath $false
    Remove-Item -LiteralPath $ProductRoot -Recurse -Force -ErrorAction SilentlyContinue
    exit 0
}

$work = Join-Path ([IO.Path]::GetTempPath()) ('nsharp-install-' + [guid]::NewGuid().ToString('N'))
if ($InstallExtension -and -not (Find-VSCode)) { throw 'VS Code was selected, but no VS Code installation was found.' }
$stage = Join-Path $work 'stage'
$backup = "$ProductRoot.previous"
New-Item -ItemType Directory -Path $work, $stage -Force | Out-Null
try {
    $archive = Join-Path $work $ArchiveName
    $checksumFile = "$archive.sha256"
    Download-ReleaseAsset "$ReleaseBase/$ArchiveName" $archive
    Download-ReleaseAsset "$ReleaseBase/$ArchiveName.sha256" $checksumFile
    $expected = ((Get-Content -LiteralPath $checksumFile -Raw).Trim() -split '\s+')[0].ToLowerInvariant()
    $actual = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($expected -notmatch '^[0-9a-f]{64}$' -or $actual -ne $expected) { throw 'The downloaded NSDK archive failed SHA-256 verification.' }

    Expand-Archive -LiteralPath $archive -DestinationPath $stage -Force
    $payload = Join-Path $stage 'NSDK'
    if (-not (Test-Path (Join-Path $payload 'bin\nsdk.py'))) { throw 'The downloaded release does not contain a valid NSDK package.' }

    if (Test-Path $backup) { Remove-Item -LiteralPath $backup -Recurse -Force }
    if (Test-Path $ProductRoot) { Move-Item -LiteralPath $ProductRoot -Destination $backup }
    try { Move-Item -LiteralPath $payload -Destination $ProductRoot }
    catch {
        if (Test-Path $backup) { Move-Item -LiteralPath $backup -Destination $ProductRoot }
        throw
    }
    if (Test-Path $backup) { Remove-Item -LiteralPath $backup -Recurse -Force }
    Set-UserPath $true

    if ($InstallExtension) {
        $code = Find-VSCode
        if (-not $code) { throw 'VS Code was not found. Install VS Code and run code --install-extension with the VSIX in the NSDK extensions folder.' }
        $vsix = Get-ChildItem -LiteralPath (Join-Path $ProductRoot 'extensions') -Filter '*.vsix' -File | Select-Object -First 1
        if (-not $vsix) { throw 'The NSDK release does not contain its VS Code extension package.' }
        & $code --install-extension $vsix.FullName --force
        if ($LASTEXITCODE -ne 0) { throw "VS Code extension installation failed with exit code $LASTEXITCODE." }
        Set-Content -LiteralPath (Join-Path $ProductRoot '.vscode-extension-installed') -Value 'Tobias30yt.nsharp-language-support' -Encoding ASCII
    }
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}
