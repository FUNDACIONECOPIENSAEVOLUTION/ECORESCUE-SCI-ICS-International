# ECORESCUE — Red operativa local / Local field network (v0.3.7)

## Objetivo
El computador actúa como servidor de operaciones y los celulares se conectan a su punto de acceso Wi-Fi. La página pública de GitHub ofrece configuración y descarga; no puede encender radios, instalar programas ni escanear redes desde el navegador. El componente local se ejecuta por decisión del operador. No se detecta todo el vecindario Wi-Fi: el sistema identifica participantes registrados mediante invitaciones individuales.

## 1. Preparación con Internet (una vez)
Descargar el repositorio ZIP desde GitHub, extraerlo o clonar con git. Instalar Node.js 20+ desde https://nodejs.org/ y mkcert desde https://github.com/FiloSottile/mkcert (versión correspondiente al SO). Revisar el código antes de ejecutarlo. Los scripts solicitan autorización para instalar las dependencias npm locales si faltan. También puede preparar manualmente:
```sh
npm install
npm run prepare:local
npm test
```
El preparador genera CSS y copia Leaflet localmente. No descarga cartografía de OpenStreetMap para uso offline. Sin Internet, la interfaz, pizarra, GPS y cámara local pueden funcionar si la red y los permisos están operativos; el fondo cartográfico puede no estar disponible.

## 2. Windows
Configuración > Red e Internet > Zona con cobertura inalámbrica móvil. Editar nombre: ECORESCUE-OPERACIONES-24 (2.4 GHz) o ECORESCUE-OPERACIONES-5 (5 GHz). Usar una clave privada robusta. Elegir banda si Windows y el adaptador lo permiten y activar la zona. Windows puede requerir una conexión compartible; si no permite iniciar sin Internet, usar un router portátil o Linux.
En PowerShell, desde la carpeta extraída:
```powershell
Get-NetIPAddress -AddressFamily IPv4 | Format-Table InterfaceAlias,IPAddress
```
Identificar la IPv4 del adaptador de la zona móvil (no la dirección de la red doméstica). Ejemplo exclusivamente si esa IP aparece en el equipo:
```powershell
.\iniciar-red-windows.ps1 -IP 192.168.137.1 -Band 5
```
El script verifica que la IP sea local, solicita confirmación y crea certificado para esa dirección. No altera automáticamente la configuración Wi-Fi ni el firewall. Si Windows solicita permiso de red para Node, limitarlo a la red privada de operaciones; si hay bloqueo, un administrador debe autorizar TCP 8443 solo desde la subred del hotspot. No abrir el puerto a Internet. Si las políticas de ejecución de PowerShell bloquean el script, revisar su procedencia y ejecutar de acuerdo con la política del equipo; no deshabilitar controles globales.

## 3. Linux Mint
```sh
bash iniciar-red-linux.sh
```
Elegir adaptador y banda (2.4 o 5 GHz). Confirmar la creación del hotspot y definir contraseña de al menos 12 caracteres. El script verifica perfil y seguridad; puede desconectar la conexión Wi-Fi previa. Necesita NetworkManager, Node.js, npm y mkcert. Una tarjeta puede no admitir modo AP, 5 GHz en modo AP o bandas simultáneas. Si falla 5 GHz, seleccionar 2.4 GHz o usar otro adaptador. No modificar el dominio regulatorio para eludir restricciones.
Para detener: Ctrl+C en terminal y desactivar el perfil con nmcli connection down ECORESCUE-OPERACIONES-24 (o -5).

## 4. HTTPS y teléfonos
El script imprime la dirección HTTPS y la ubicación de la CA pública de desarrollo. La clave privada de CA y la del servidor NO deben compartirse ni subir a GitHub. Usar certificados emitidos por una CA institucional en despliegue real. Solo en equipos de prueba controlados, con autorización del propietario, puede instalarse temporalmente la CA pública de mkcert, comprobando su procedencia por un canal confiable y retirándola al acabar. La compatibilidad de confianza depende del SO y navegador. No ignorar advertencias TLS. Cámara y GPS web requieren contexto seguro. Consultar https://github.com/FiloSottile/mkcert#mobile-devices.
En Android: conectarse al SSID elegido, aceptar permanecer en red sin Internet cuando corresponda, abrir la dirección HTTPS indicada en Chrome. En el PC abrir exactamente la misma dirección IP y puerto, no la página pública. Guardar previamente cualquier operación de GitHub Pages mediante JSON y cargarla en la estación local; los orígenes tienen almacenamiento independiente.
En Red operativa, comprobar estación y activar sala. Registrar un participante, generar enlace privado y entregarlo únicamente a él. Abrir enlace en el teléfono, activar GPS o Compartir cámara y otorgar permisos. Buscar cámaras en el PMU. La detección muestra emisores autorizados, no todos los teléfonos asociados al Wi-Fi. Las invitaciones de prueba tienen limitaciones de identidad y el servidor guarda salas en memoria; no usar datos reales.

## 5. Cámaras de red y drones
Un dispositivo que cree su propio Wi-Fi puede requerir otro adaptador o Ethernet. Usar camera-bridge.py con la fuente autorizada compatible FFmpeg y una invitación nueva. No buscar cámaras de terceros sin permiso. El piloto utiliza imágenes cada ~3 segundos; la banda de 5 GHz no aumenta por sí sola la frecuencia de actualización. WebRTC y vídeo continuo son objetivos posteriores.

## English
The public page guides voluntary installation. Windows hotspot is configured in OS settings; Linux helper requests approval before creating its AP. Choose 2.4 or 5 GHz if supported. Prepare local UI assets once online. Run Node over trusted HTTPS on the hotspot's IPv4, connect phones to that network, and open the same server address on every device. Register participants and issue individual invitations; cameras are shared only after consent. Offline basemaps, production PKI and multi-device field validation remain pending.
