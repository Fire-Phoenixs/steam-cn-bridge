$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'test.ps1')
$infoSource = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'src\Bridge\AssemblyInfo.cs') -Raw
if ($infoSource -notmatch 'AssemblyFileVersion\("([0-9.]+)"\)') { throw 'Version missing.' }
$version = $Matches[1]
$dist = Join-Path $PSScriptRoot 'dist'
$stage = Join-Path ([System.IO.Path]::GetTempPath()) ('SteamCnBridge-package-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
try {
    $binary = Join-Path $stage 'binary'
    $source = Join-Path $stage 'source'
    New-Item -ItemType Directory -Path $binary,$source | Out-Null
    Copy-Item -LiteralPath (Join-Path $dist 'SteamCnBridge.exe') -Destination $binary
    foreach ($name in @('README.md','LICENSE','NOTICE.md')) { Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $binary }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'licenses') -Destination $binary -Recurse
    foreach ($name in @('src','tests','assets','licenses','app.manifest','bridge.manifest','build.ps1','test.ps1','package.ps1','README.md','LICENSE','NOTICE.md','.gitignore')) {
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $source -Recurse
    }
    $binaryZip = Join-Path $dist "SteamCnBridge-$version-win-x64.zip"
    $sourceZip = Join-Path $dist "SteamCnBridge-$version-source.zip"
    if (Test-Path -LiteralPath $binaryZip) { Remove-Item -LiteralPath $binaryZip }
    if (Test-Path -LiteralPath $sourceZip) { Remove-Item -LiteralPath $sourceZip }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::CreateFromDirectory($binary, $binaryZip, [System.IO.Compression.CompressionLevel]::Optimal, $false)
    [System.IO.Compression.ZipFile]::CreateFromDirectory($source, $sourceZip, [System.IO.Compression.CompressionLevel]::Optimal, $false)
    $lines = foreach ($file in @($binaryZip,$sourceZip)) {
        $hash = Get-FileHash -LiteralPath $file -Algorithm SHA256
        $hash.Hash.ToLowerInvariant() + '  ' + [System.IO.Path]::GetFileName($file)
    }
    $lines | Set-Content -LiteralPath (Join-Path $dist 'SHA256SUMS.txt') -Encoding ascii
    Get-Item -LiteralPath $binaryZip,$sourceZip | Select-Object Name,Length
}
finally {
    $resolved = [System.IO.Path]::GetFullPath($stage)
    $tempRoot = [System.IO.Path]::GetFullPath([System.IO.Path]::GetTempPath())
    if ($resolved.StartsWith($tempRoot, [System.StringComparison]::OrdinalIgnoreCase) -and [System.IO.Path]::GetFileName($resolved).StartsWith('SteamCnBridge-package-')) {
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
}
