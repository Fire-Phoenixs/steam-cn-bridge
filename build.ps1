$ErrorActionPreference = 'Stop'
$compiler = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (!(Test-Path -LiteralPath $compiler)) { throw 'Requires Windows x64 with .NET Framework 4.8.' }
$output = Join-Path $PSScriptRoot 'dist'
New-Item -ItemType Directory -Force -Path $output | Out-Null
$sources = @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'src') -Recurse -Filter '*.cs' | Sort-Object FullName | ForEach-Object FullName)
if ($sources.Count -lt 10) { throw 'Unified sources are incomplete.' }
$common = @(
    '/nologo', '/target:winexe', '/platform:x64', '/optimize+', '/utf8output', '/codepage:65001', '/main:SteamCnBridge.Program',
    '/reference:System.Windows.Forms.dll', '/reference:System.Drawing.dll', '/reference:System.Web.Extensions.dll', '/reference:System.Management.dll',
    "/win32icon:$PSScriptRoot\assets\SteamCnBridge.ico",
    "/resource:$PSScriptRoot\licenses\Endfield.MIT.txt,EndfieldSteamBridge.License",
    "/resource:$PSScriptRoot\licenses\NTE.MIT.txt,NTESteamBridge.License"
)
# Steam starts the asInvoker frontend. It selects the adapter from its installed
# path or the SteamAppID. The manager embeds this one file under both adapters' names.
& $compiler @common /define:BRIDGE_FRONTEND "/win32manifest:$PSScriptRoot\bridge.manifest" "/out:$output\BridgeHost.exe" @sources
if ($LASTEXITCODE -ne 0) { throw 'Frontend build failed.' }
& $compiler @common "/win32manifest:$PSScriptRoot\app.manifest" `
    "/resource:$PSScriptRoot\assets\endfield-background.png,EndfieldSteamBridge.Background" `
    "/resource:$PSScriptRoot\assets\nte-background.png,NTESteamBridge.Background" `
    "/resource:$output\BridgeHost.exe,EndfieldSteamBridge.Frontend" `
    "/resource:$output\BridgeHost.exe,NTESteamBridge.Frontend" `
    "/out:$output\SteamCnBridge.exe" @sources
if ($LASTEXITCODE -ne 0) { throw 'Manager build failed.' }
Write-Output "Built $output\SteamCnBridge.exe"
