param([Parameter(Mandatory=$true)][string]$IP,[ValidateSet('2.4','5','auto')][string]$Band='auto')
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw 'Instale Node.js 20+' }
if (-not (Get-Command mkcert -ErrorAction SilentlyContinue)) { throw 'Instale mkcert desde su repositorio oficial' }
if (-not (Test-Path vendor/app.css) -or -not (Test-Path vendor/leaflet.js)) {
  if ((Read-Host 'Se requieren dependencias de interfaz. Autoriza descargar e instalar localmente? [si/N]') -ne 'si') { exit }
  & npm.cmd install
  if ($LASTEXITCODE -ne 0) { throw 'Fallo npm install' }
  & npm.cmd run prepare:local
  if ($LASTEXITCODE -ne 0) { throw 'Fallo preparacion local' }
}
$parsed = [System.Net.IPAddress]::Parse($IP)
if ($parsed.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork -or $IP.StartsWith('127.')) { throw 'Indique IPv4 del adaptador del hotspot' }
if (-not (Get-NetIPAddress -AddressFamily IPv4 -IPAddress $IP -ErrorAction SilentlyContinue)) { throw 'La IP no pertenece al computador' }
$ssid = switch ($Band) {'2.4' {'ECORESCUE-OPERACIONES-24'} '5' {'ECORESCUE-OPERACIONES-5'} default {'ECORESCUE-OPERACIONES'}}
Write-Host "Configure y active manualmente el hotspot Windows con nombre $ssid y banda $Band (si está disponible)."
if ((Read-Host 'Confirma que esta IP pertenece al hotspot operativo? [si/N]') -ne 'si') { exit }
$dir=Join-Path $env:LOCALAPPDATA 'ECORESCUE-TLS'
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$cert=Join-Path $dir "$IP.pem"; $key=Join-Path $dir "$IP-key.pem"
if (!(Test-Path $cert) -or !(Test-Path $key)) { & mkcert -cert-file $cert -key-file $key $IP localhost 127.0.0.1; if ($LASTEXITCODE -ne 0) { throw 'No se pudo crear el certificado' } }
$env:PORT='8443';$env:ECORESCUE_BIND=$IP;$env:ECORESCUE_SSID=$ssid;$env:ECORESCUE_TLS_CERT=$cert;$env:ECORESCUE_TLS_KEY=$key
Write-Host "PMU y celulares: https://${IP}:8443"
Write-Host "CA publica para equipos de prueba autorizados: $(& mkcert -CAROOT)\rootCA.pem"
Write-Host 'No comparta rootCA-key.pem ni la clave del servidor. Ctrl+C detiene el servidor.'
& node server.cjs
