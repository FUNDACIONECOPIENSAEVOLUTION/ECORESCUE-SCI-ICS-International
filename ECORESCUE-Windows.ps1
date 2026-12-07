$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$Host.UI.RawUI.WindowTitle = 'ECORESCUE - Estacion operativa'
function Ask([string]$Question) { (Read-Host "$Question [s/N]") -match '^(s|si|yes|y)$' }
function Refresh-Path {
  $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User') + ';' + $env:Path
}
function Need-Tool([string]$Name,[string]$Id,[string]$Official) {
  if (Get-Command $Name -ErrorAction SilentlyContinue) { return }
  Write-Host "Falta $Name. Sitio oficial: $Official" -ForegroundColor Yellow
  if ((Get-Command winget.exe -ErrorAction SilentlyContinue) -and (Ask "Autoriza instalar $Name mediante WinGet ($Id)?")) {
    & winget.exe install --id $Id --exact --source winget
    if ($LASTEXITCODE -ne 0) { throw "WinGet no completo la instalacion de $Name" }
    Refresh-Path
  }
  if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
    if (Ask 'Abrir la pagina oficial para instalacion manual?') { Start-Process $Official }
    throw "Instale $Name y vuelva a abrir ECORESCUE. Puede necesitar cerrar esta ventana."
  }
}
function Desktop-Link {
  if (-not (Ask 'Crear acceso directo ECORESCUE en el escritorio?')) { return }
  $icon = Join-Path $PSScriptRoot 'ECORESCUE.ico'
  try {
    Add-Type -AssemblyName System.Drawing
    $logo = Get-ChildItem -LiteralPath $PSScriptRoot -Filter 'logo*.png' | Select-Object -First 1
    if ($logo) {
      $source = [System.Drawing.Image]::FromFile($logo.FullName)
      $bmp = New-Object System.Drawing.Bitmap 64,64
      $g = [System.Drawing.Graphics]::FromImage($bmp)
      $g.Clear([System.Drawing.Color]::White)
      $ratio=[Math]::Min(58.0/$source.Width,58.0/$source.Height)
      $w=[int]($source.Width*$ratio);$h=[int]($source.Height*$ratio)
      $g.DrawImage($source,[int]((64-$w)/2),[int]((64-$h)/2),$w,$h)
      $handle=$bmp.GetHicon()
      $ico=[System.Drawing.Icon]::FromHandle($handle)
      $file=[System.IO.File]::Create($icon)
      try { $ico.Save($file) } finally { $file.Dispose(); $ico.Dispose(); $g.Dispose(); $bmp.Dispose(); $source.Dispose() }
    }
  } catch { Write-Host 'No se pudo generar el icono; se usara el de Windows.' }
  $desktop=[Environment]::GetFolderPath('Desktop')
  $shell=New-Object -ComObject WScript.Shell
  $lnk=$shell.CreateShortcut((Join-Path $desktop 'ECORESCUE.lnk'))
  $lnk.TargetPath=Join-Path $PSScriptRoot 'ABRIR-ECORESCUE.bat'
  $lnk.WorkingDirectory=$PSScriptRoot
  if (Test-Path -LiteralPath $icon) { $lnk.IconLocation="$icon,0" }
  $lnk.Description='ECORESCUE - Puesto de comando y red operativa'
  $lnk.Save()
}
try {
  Write-Host '==================================================' -ForegroundColor Cyan
  Write-Host ' ECORESCUE | Instalacion y arranque de la estacion' -ForegroundColor Cyan
  Write-Host '==================================================' -ForegroundColor Cyan
  Write-Host 'No se instala nada ni se modifica la red sin su autorizacion.'
  Need-Tool 'node.exe' 'OpenJS.NodeJS.LTS' 'https://nodejs.org/'
  $major=[int]((& node.exe -p 'process.versions.node.split(".")[0]').Trim())
  if ($major -lt 20) { throw 'Actualice Node.js a una version LTS de 20 o superior.' }
  Need-Tool 'mkcert.exe' 'FiloSottile.mkcert' 'https://github.com/FiloSottile/mkcert/releases'
  if (!(Test-Path 'vendor/app.css') -or !(Test-Path 'vendor/leaflet.js')) {
    if (!(Ask 'Descargar dependencias npm y preparar la interfaz local?')) { exit 0 }
    & npm.cmd install --no-audit --no-fund
    if ($LASTEXITCODE -ne 0) { throw 'Fallo la descarga de dependencias' }
    & npm.cmd run prepare:local
    if ($LASTEXITCODE -ne 0) { throw 'Fallo la preparacion de interfaz' }
  }
  Desktop-Link
  Write-Host '1 = 2.4 GHz (alcance); 2 = 5 GHz (capacidad); 3 = automatico'
  $bandChoice=Read-Host 'Seleccione banda [1]'
  $ssid=switch ($bandChoice) {'2' {'ECORESCUE-OPERACIONES-5'} '3' {'ECORESCUE-OPERACIONES'} default {'ECORESCUE-OPERACIONES-24'}}
  Write-Host "Configure la zona movil de Windows con nombre $ssid y una clave privada robusta."
  Write-Host 'Seleccione la banda en Windows si el adaptador la admite y active la zona.'
  if (Ask 'Abrir ahora configuracion de zona movil Wi-Fi?') { Start-Process 'ms-settings:network-mobilehotspot' }
  if (!(Ask 'Ya configuro y encendio el punto de acceso?')) { Write-Host 'Vuelva a abrir el asistente cuando este listo.'; exit 0 }
  $ips=@(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notmatch '^(127\.|169\.254\.|0\.)' -and $_.AddressState -eq 'Preferred' })
  if (!$ips.Count) { throw 'No se detectan direcciones IPv4 disponibles.' }
  for ($i=0;$i -lt $ips.Count;$i++) { Write-Host ("{0}: {1} - {2}/{3}" -f ($i+1),$ips[$i].InterfaceAlias,$ips[$i].IPAddress,$ips[$i].PrefixLength) }
  Write-Host 'Seleccione la IP del adaptador de la zona movil, no la de su red domestica.'
  $n=0
  if (![int]::TryParse((Read-Host 'Numero de adaptador'),[ref]$n) -or $n -lt 1 -or $n -gt $ips.Count) { throw 'Seleccion invalida.' }
  $ip=$ips[$n-1].IPAddress
  if (!(Ask "Confirma que $ip pertenece a la zona operativa $ssid?")) { exit 0 }
  $dir=Join-Path $env:LOCALAPPDATA 'ECORESCUE-TLS'
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $env:CAROOT=Join-Path $dir 'CA'
  New-Item -ItemType Directory -Force -Path $env:CAROOT | Out-Null
  $cert=Join-Path $dir "$ip.pem";$key=Join-Path $dir "$ip-key.pem"
  if (!(Test-Path $cert) -or !(Test-Path $key)) {
    & mkcert.exe -cert-file $cert -key-file $key $ip localhost 127.0.0.1
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo generar el certificado local' }
  }
  Write-Host 'La CA de prueba es exclusiva de ECORESCUE. Instalarla permite confiar en certificados emitidos por ella.'
  Write-Host 'Solo para equipos controlados; no comparta la clave privada de la CA.'
  if (!(Ask 'Autoriza instalar la CA local de ECORESCUE en este PC para HTTPS?')) { exit 0 }
  & mkcert.exe -install
  if ($LASTEXITCODE -ne 0) { throw 'No se pudo instalar la CA de prueba' }
  $url="https://$($ip):8443"
  $env:PORT='8443';$env:ECORESCUE_BIND=$ip;$env:ECORESCUE_SSID=$ssid;$env:ECORESCUE_TLS_CERT=$cert;$env:ECORESCUE_TLS_KEY=$key
  Write-Host "RED: $ssid" -ForegroundColor Green
  Write-Host "DIRECCION: $url" -ForegroundColor Green
  Write-Host "CA publica para el celular autorizado: $(Join-Path $env:CAROOT 'rootCA.pem')"
  Write-Host 'No transfiera rootCA-key.pem ni archivos *-key.pem.'
  Write-Host 'Si el firewall pregunta, autorice solo la red privada de operaciones.'
  $proc=Start-Process -FilePath (Get-Command node.exe).Source -ArgumentList 'server.cjs' -WorkingDirectory $PSScriptRoot -PassThru -NoNewWindow
  try {
    $ready=$false
    for($i=0;$i -lt 20;$i++){
      if ($proc.HasExited) { throw 'El servidor se cerro. Revise los mensajes.' }
      try { $info=Invoke-RestMethod -Uri "$url/api/local-info" -TimeoutSec 2; if ($info.ok -and $info.localAssets) {$ready=$true;break} } catch {}
      Start-Sleep -Milliseconds 500
    }
    if (!$ready) { throw 'No se pudo verificar HTTPS. No ignore errores de certificado.' }
    Start-Process $url
    Write-Host 'Estacion activa. Conecte el celular a la red y abra la misma direccion.'
    Write-Host 'En el navegador: Red operativa > Activar sala > Invitar participante.'
    Write-Host 'Mantenga esta ventana abierta. Presione ENTER para apagar el servidor.'
    [void](Read-Host)
  } finally { if (!$proc.HasExited) { Stop-Process -Id $proc.Id } }
  Write-Host 'Servidor detenido. Apague la zona movil desde Configuracion si ya no se necesita.'
} catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 }
