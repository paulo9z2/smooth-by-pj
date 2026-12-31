$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$version = (Select-String -Path (Join-Path $root 'Cargo.toml') -Pattern '^version = "([^"]+)"' | Select-Object -First 1).Matches.Groups[1].Value
if (-not $version) { throw 'Could not read workspace version.' }
$exe = Join-Path $root 'target\release\smooth.exe'
if (-not (Test-Path -LiteralPath $exe)) { throw 'Build target\release\smooth.exe first.' }
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$portable = Join-Path $dist "Smooth-$version-Portable-x64.zip"
$portableExe = Join-Path $dist "Smooth-$version-Portable-x64.exe"
$standalone = Join-Path $dist "Smooth-$version-Standalone-x64.exe"
$setup = Join-Path $dist "Smooth-$version-Setup-x64.exe"
$stage = Join-Path $dist '.stage'
if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
New-Item -ItemType Directory -Force -Path $stage | Out-Null
Copy-Item -LiteralPath $exe -Destination (Join-Path $stage 'smooth.exe')
Copy-Item -LiteralPath $exe -Destination $portableExe -Force
Copy-Item -LiteralPath $exe -Destination $standalone -Force
if (Test-Path -LiteralPath $portable) { Remove-Item -LiteralPath $portable -Force }
Compress-Archive -LiteralPath (Join-Path $stage 'smooth.exe') -DestinationPath $portable -CompressionLevel Optimal
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path -LiteralPath $csc)) { $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe' }
if (-not (Test-Path -LiteralPath $csc)) { throw 'The .NET Framework C# compiler is not installed.' }
if (Test-Path -LiteralPath $setup) { Remove-Item -LiteralPath $setup -Force }
& $csc /nologo /target:winexe /optimize+ /reference:System.Windows.Forms.dll "/out:$setup" "/resource:$exe,smooth.exe" (Join-Path $PSScriptRoot 'SetupBootstrapper.cs')
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $setup)) { throw 'Could not build the setup executable.' }
Remove-Item -LiteralPath $stage -Recurse -Force
$checksums = Get-FileHash -Algorithm SHA256 -LiteralPath $standalone, $portable, $setup, $portableExe
$checksums | ForEach-Object { "$($_.Hash)  $([System.IO.Path]::GetFileName($_.Path))" } | Set-Content -LiteralPath (Join-Path $dist 'SHA256SUMS.txt') -Encoding ASCII
$checksums | Select-Object Path,Hash
Get-Item -LiteralPath $standalone, $portable, $setup, $portableExe, (Join-Path $dist 'SHA256SUMS.txt') | Select-Object FullName,Length
