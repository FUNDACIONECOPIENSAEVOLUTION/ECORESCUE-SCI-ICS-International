#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
ROOT="$(pwd -P)"
echo '=== ECORESCUE | Linux: instalacion y estacion operativa ==='
ask(){ local answer; read -rp "$1 [s/N]: " answer; [[ "$answer" =~ ^(s|si|yes|y)$ ]]; }
if [[ ! -f index.html || ! -f server.cjs || ! -f iniciar-red-linux.sh ]]; then
  echo 'Extraiga todo el ZIP antes de ejecutar.'; exit 1
fi
missing=()
command -v node >/dev/null || missing+=(nodejs)
command -v npm >/dev/null || missing+=(npm)
command -v mkcert >/dev/null || missing+=(mkcert)
command -v nmcli >/dev/null || missing+=(network-manager)
command -v curl >/dev/null || missing+=(curl)
command -v certutil >/dev/null || missing+=(libnss3-tools)
if (( ${#missing[@]} )); then
  echo "Dependencias necesarias: ${missing[*]}"
  if command -v apt-get >/dev/null && ask 'Autoriza instalar estos paquetes con apt? (requiere Internet y sudo)'; then
    sudo apt-get update
    sudo apt-get install "${missing[@]}"
  else
    echo 'Instale las dependencias y vuelva a ejecutar.'; exit 1
  fi
fi
if ! node -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 20 ? 0 : 1)'; then
  echo 'Se necesita Node.js 20 o superior. Instale una version LTS desde https://nodejs.org/ y vuelva a iniciar.'
  exit 1
fi
if [[ ! -f vendor/app.css || ! -f vendor/leaflet.js ]]; then
  ask 'Autoriza descargar dependencias npm y preparar la interfaz local?' || exit 0
  npm install --no-audit --no-fund
  npm run prepare:local
fi
if ask 'Crear acceso directo ECORESCUE en el escritorio y menu de aplicaciones?'; then
  mkdir -p "$HOME/.local/share/applications"
  desktop="$(xdg-user-dir DESKTOP 2>/dev/null || true)"
  [[ -n "$desktop" ]] || desktop="$HOME/Desktop"
  mkdir -p "$desktop"
  icon="$(find "$ROOT" -maxdepth 1 -type f -iname 'logo*.png' -print -quit)"
  # Use a stable wrapper in the user's home; escape paths without shell evaluation.
  mkdir -p "$HOME/.local/bin"
  wrapper="$HOME/.local/bin/ecorescue-start"
  printf '#!/usr/bin/env bash\nexec /bin/bash %q\n' "$ROOT/ABRIR-ECORESCUE.sh" > "$wrapper"
  chmod 700 "$wrapper"
  entry="$HOME/.local/share/applications/ecorescue.desktop"
  escaped="${wrapper//\\/\\\\}"
  escaped="${escaped//\"/\\\"}"
  escaped="${escaped//%/%%}"
  printf '[Desktop Entry]\nVersion=1.0\nType=Application\nName=ECORESCUE\nComment=Puesto de comando y red operativa\nExec="%s"\nIcon=%s\nTerminal=true\nCategories=Utility;\n' "$escaped" "${icon:-network-wireless}" > "$entry"
  chmod 755 "$entry"
  cp "$entry" "$desktop/ECORESCUE.desktop"
  chmod 755 "$desktop/ECORESCUE.desktop"
  echo 'Acceso directo creado. Si XFCE pregunta, revise y autorice el lanzador.'
fi
exec /bin/bash "$ROOT/iniciar-red-linux.sh"
