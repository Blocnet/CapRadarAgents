& {
  $ErrorActionPreference = 'Stop'
  $arch = $env:PROCESSOR_ARCHITEW6432
  if (-not $arch) { $arch = $env:PROCESSOR_ARCHITECTURE }
  if ($arch -ne 'AMD64' -or -not [Environment]::Is64BitOperatingSystem) { throw 'Plateforme LanBridge non supportée.' }
  $work = Join-Path ([IO.Path]::GetTempPath()) ('CapRadarLanBridge-' + [Guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $work -ErrorAction Stop | Out-Null
  try {
    $meta = (Invoke-WebRequest -UseBasicParsing -MaximumRedirection 0 -TimeoutSec 30 -Uri 'https://capradar.blocnet.fr/api/lanbridge-download/bootstrap/windows-x64').Content.Trim()
    if ($meta -cmatch '^([1-9][0-9]*) ([a-f0-9]{64}) ([1-9][0-9]*)$') {
      $seq = $Matches[1]; $expected = $Matches[2]; $size = [long]$Matches[3]
    } else { throw 'Métadonnées CapRadar invalides.' }
    if ($size -gt 18874368) { throw 'Taille invalide.' }
    $binary = Join-Path $work 'capradar-lanbridge.exe'
    $url = "https://github.com/Blocnet/CapRadarAgents/releases/download/capradar-lanbridge-r$seq/capradar-lanbridge-windows-x64.exe"
    Invoke-WebRequest -UseBasicParsing -MaximumRedirection 5 -TimeoutSec 180 -Uri $url -OutFile $binary
    if ((Get-Item -LiteralPath $binary).Length -ne $size -or (Get-FileHash -LiteralPath $binary -Algorithm SHA256).Hash.ToLowerInvariant() -cne $expected) { throw 'Intégrité du bootstrap invalide.' }
    & $binary install-public
    if ($LASTEXITCODE -ne 0) { throw 'Installation LanBridge en échec.' }
  } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
