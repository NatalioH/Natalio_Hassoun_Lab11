param(
    [string] $WixBin,
    [string] $Csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
)

$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$build = Join-Path $project 'build/windows'
$dist = Join-Path $project 'dist'
New-Item -ItemType Directory -Force $build, $dist | Out-Null

$candle = if ($WixBin) { Join-Path $WixBin 'candle.exe' } else { 'candle.exe' }
$light = if ($WixBin) { Join-Path $WixBin 'light.exe' } else { 'light.exe' }
$exe = Join-Path $build 'helloworld.exe'
$object = Join-Path $build 'HelloWorld.wixobj'
$msi = Join-Path $dist 'helloworld_Natalio_Hassoun.msi'

Write-Host 'Compiling the Windows console app with csc.exe'
& $Csc /nologo /target:exe /optimize+ /platform:anycpu "/out:$exe" (Join-Path $project 'src/HelloWorld.cs')
if ($LASTEXITCODE -ne 0) { throw "csc failed with exit code $LASTEXITCODE" }

Write-Host 'Compiling HelloWorld.wxs with WiX candle.exe'
& $candle -nologo "-dBinDir=$build" "-dProjectDir=$project" -out $object (Join-Path $project 'packaging/windows/HelloWorld.wxs')
if ($LASTEXITCODE -ne 0) { throw "candle failed with exit code $LASTEXITCODE" }

Write-Host 'Linking the MSI with WiX light.exe'
& $light -nologo -spdb -out $msi $object
if ($LASTEXITCODE -ne 0) { throw "light failed with exit code $LASTEXITCODE" }
Get-Item -LiteralPath $msi | Select-Object Name, Length
