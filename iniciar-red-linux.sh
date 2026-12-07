#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for tool in nmcli node mkcert curl; do command -v "$tool" >/dev/null || { echo "Falta $tool. Consulte RED-OPERATIVA.md"; exit 1; }; done
if [[ ! -f vendor/app.css || ! -f vendor/leaflet.js ]]; then
  echo "Se necesitan descargar dependencias npm de interfaz (una vez, con Internet)."
  read -rp "¿Autoriza la descarga e instalación local? [si/N]: " INSTALL
  [[ "$INSTALL" == si ]] || exit 0
  command -v npm >/dev/null || { echo "Falta npm para preparar la interfaz"; exit 1; }
  npm install && npm run prepare:local
fi
# Dedicated development CA; never distribute the private key.
export CAROOT="$HOME/.ecorescue-tls/CA"
mkdir -p "$CAROOT"
chmod 700 "$HOME/.ecorescue-tls" "$CAROOT"
echo "La CA exclusiva de prueba permite confiar en certificados de ECORESCUE."
echo "Solo para equipos controlados; nunca comparta la clave privada."
read -rp "¿Autoriza instalar esta CA local en el PC para HTTPS? [si/N]: " TRUST
[[ "$TRUST" == si ]] || exit 0
mkcert -install
echo "Adaptadores disponibles:"
nmcli -f DEVICE,TYPE,STATE device status
read -rp "Nombre del adaptador Wi-Fi (ej. wlp2s0): " DEV
[[ "$(nmcli -g GENERAL.TYPE device show "$DEV")" == wifi ]] || { echo "No es Wi-Fi"; exit 1; }
read -rp "Banda [2.4/5]: " BAND
case "$BAND" in 2.4) NM_BAND=bg; SSID=ECORESCUE-OPERACIONES-24;; 5) NM_BAND=a; SSID=ECORESCUE-OPERACIONES-5;; *) echo "Banda inválida";exit 1;; esac
echo "Activar el punto de acceso puede desconectar el Wi-Fi actual. La banda depende del adaptador y regulación local."
read -rp "¿Autoriza activar $SSID? [si/N]: " OK
[[ "$OK" == si ]] || exit 0
if nmcli -t -f NAME connection show | grep -Fxq "$SSID"; then
  [[ "$(nmcli -g 802-11-wireless.mode connection show "$SSID")" == ap ]] || { echo "Perfil existente no es AP; no se modifica"; exit 1; }
  [[ "$(nmcli -g 802-11-wireless.ssid connection show "$SSID")" == "$SSID" ]] || exit 1
  [[ "$(nmcli -g 802-11-wireless.band connection show "$SSID")" == "$NM_BAND" ]] || exit 1
  [[ "$(nmcli -g 802-11-wireless-security.key-mgmt connection show "$SSID")" =~ ^(wpa-psk|sae)$ ]] || { echo "Perfil no seguro"; exit 1; }
  nmcli --ask connection up "$SSID" ifname "$DEV"
else
  read -rsp "Clave Wi-Fi privada (12 a 63 caracteres): " PW; echo
  [[ ${#PW} -ge 12 && ${#PW} -le 63 ]] || { echo "Longitud inválida"; exit 1; }
  nmcli device wifi hotspot ifname "$DEV" con-name "$SSID" ssid "$SSID" band "$NM_BAND" password "$PW"
  unset PW
fi
KEYMGMT="$(nmcli -g 802-11-wireless-security.key-mgmt connection show "$SSID")"
if [[ ! "$KEYMGMT" =~ ^(wpa-psk|sae)$ ]]; then nmcli connection down "$SSID"; echo "Adaptador no ofrece WPA; se detuvo la red."; exit 1; fi
IP="$(nmcli -g IP4.ADDRESS device show "$DEV" | head -n1 | cut -d/ -f1)"
[[ "$IP" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "No hay IPv4 en el AP"; exit 1; }
mkdir -p "$HOME/.ecorescue-tls"; chmod 700 "$HOME/.ecorescue-tls"
CERT="$HOME/.ecorescue-tls/field-$IP.pem"; KEY="$HOME/.ecorescue-tls/field-$IP-key.pem"
if [[ ! -f "$CERT" || ! -f "$KEY" ]]; then mkcert -cert-file "$CERT" -key-file "$KEY" "$IP" localhost 127.0.0.1; fi
chmod 600 "$KEY"
echo "Red: $SSID"
echo "URL del PMU y celulares: https://$IP:8443"
echo "CA pública para equipos de prueba autorizados: $(mkcert -CAROOT)/rootCA.pem"
echo "No comparta rootCA-key.pem ni la clave del servidor. Ctrl+C detiene el servidor."
echo "Para apagar Wi-Fi: nmcli connection down $SSID"
URL="https://$IP:8443"
PORT=8443 ECORESCUE_BIND="$IP" ECORESCUE_SSID="$SSID" ECORESCUE_TLS_KEY="$KEY" ECORESCUE_TLS_CERT="$CERT" node server.cjs &
PID=$!
trap 'kill "$PID" 2>/dev/null || true' EXIT
trap 'exit 130' INT TERM
READY=no
for attempt in $(seq 1 20); do
  kill -0 "$PID" 2>/dev/null || { echo "Servidor detenido inesperadamente."; exit 1; }
  if curl --noproxy '*' --cacert "$CAROOT/rootCA.pem" --fail --silent --max-time 2 "$URL/api/local-info" >/dev/null; then READY=si; break; fi
  sleep 1
done
[[ "$READY" == si ]] || { echo "No se pudo verificar HTTPS. No ignore advertencias TLS."; exit 1; }
if command -v xdg-open >/dev/null; then xdg-open "$URL" >/dev/null 2>&1 & fi
echo "Estacion activa. Abra Red operativa > Activar sala > Invitar participante."
echo "Mantenga esta terminal abierta. ENTER detiene el servidor."
read -r _
echo "Para apagar el hotspot: nmcli connection down $SSID"

