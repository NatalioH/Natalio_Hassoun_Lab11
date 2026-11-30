Add-Type -AssemblyName System.IO.Compression.FileSystem
$ErrorActionPreference = 'Stop'

$project = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$dist = Join-Path $project 'dist'
New-Item -ItemType Directory -Force $dist | Out-Null
$archive = Join-Path $dist 'source.zip'
$entries = @(
    'README.md'
    'user_guide.txt'
    'src/HelloWorld.cs'
    'src/helloworld.c'
    'packaging/windows/HelloWorld.wxs'
    'packaging/debian/control'
    'scripts/build-msi.ps1'
    'scripts/build-deb.sh'
    'scripts/build-source-zip.ps1'
)

$stream = [System.IO.File]::Open($archive, [System.IO.FileMode]::Create)
try {
    $zip = [System.IO.Compression.ZipArchive]::new($stream, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($entry in $entries) {
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $zip, (Join-Path $project $entry), $entry
            ) | Out-Null
        }
    } finally {
        $zip.Dispose()
    }
} finally {
    $stream.Dispose()
}
Get-Item -LiteralPath $archive | Select-Object Name, Length
