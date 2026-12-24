$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'build.ps1')
& (Join-Path $PSScriptRoot 'tests\payload.test.ps1') -Manager (Join-Path $PSScriptRoot 'dist\SteamCnBridge.exe') -Frontend (Join-Path $PSScriptRoot 'dist\BridgeHost.exe')
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$sources = @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'src') -Recurse -Filter '*.cs' | Sort-Object FullName | ForEach-Object FullName)
$testExe = Join-Path $PSScriptRoot 'dist\UnifiedCoreTests.exe'
$testSources = @((Join-Path $PSScriptRoot 'tests\Endfield.CoreTests.cs'), (Join-Path $PSScriptRoot 'tests\Neverness.CoreTests.cs'), (Join-Path $PSScriptRoot 'tests\AllTests.cs'))
& $compiler /nologo /target:exe /platform:x64 /optimize+ /utf8output /codepage:65001 /main:SteamCnBridge.TestsAll /reference:System.Windows.Forms.dll /reference:System.Drawing.dll /reference:System.Web.Extensions.dll /reference:System.Management.dll "/resource:$PSScriptRoot\assets\endfield-background.png,EndfieldSteamBridge.Background" "/resource:$PSScriptRoot\assets\nte-background.png,NTESteamBridge.Background" "/resource:$PSScriptRoot\licenses\Endfield.MIT.txt,EndfieldSteamBridge.License" "/resource:$PSScriptRoot\licenses\NTE.MIT.txt,NTESteamBridge.License" "/win32icon:$PSScriptRoot\assets\SteamCnBridge.ico" "/out:$testExe" @sources @testSources
if ($LASTEXITCODE -ne 0) { throw 'Test build failed.' }
& $testExe
if ($LASTEXITCODE -ne 0) { throw 'Tests failed.' }

# Node.js is optional for contributors; the released app does not require it.
$nodeCommand = Get-Command node -ErrorAction SilentlyContinue
if ($nodeCommand) {
    $scriptFixture = Join-Path $PSScriptRoot 'dist\launcher-scripts.test.json'
    & $testExe --export-scripts $scriptFixture
    if ($LASTEXITCODE -ne 0) { throw 'Script fixture export failed.' }
    & $nodeCommand.Source (Join-Path $PSScriptRoot 'tests\launcher-button.test.js') $scriptFixture
    if ($LASTEXITCODE -ne 0) { throw 'Launcher button tests failed.' }
} else {
    Write-Output 'Node.js not installed; launcher button scenarios skipped.'
}
