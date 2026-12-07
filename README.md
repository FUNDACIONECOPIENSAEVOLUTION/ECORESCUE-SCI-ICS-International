# Inicio rápido multiplataforma / Cross-platform quick start (v0.3.9)

Descargue el ZIP completo y extráigalo en una carpeta permanente.

- **Windows 10/11:** doble clic en `ABRIR-ECORESCUE.bat`.
- **Linux Mint/Ubuntu:** abra una terminal en la carpeta extraída y ejecute `bash ABRIR-ECORESCUE.sh`. El asistente ofrece crear el acceso directo ECORESCUE en el escritorio y menú de aplicaciones. En XFCE puede ser necesario marcar el lanzador como confiable después de revisarlo.

Ambos asistentes solicitan permiso antes de instalar dependencias y confiar en una CA de pruebas dedicada. Linux usa NetworkManager para crear el hotspot con permiso explícito; Windows abre la configuración de zona móvil y requiere activación manual. Seleccione 2.4 GHz o 5 GHz según compatibilidad. Después del arranque HTTPS verificado, se abre la estación local en el navegador. Conecte el teléfono al SSID y use la invitación individual de esa estación. Para usar GPS y cámara web, los teléfonos de prueba necesitan confiar en la CA pública por un procedimiento autorizado; no comparta claves privadas. Mantenga abierta la terminal. ENTER detiene el servidor; apague el hotspot desde el sistema operativo. No mueva la carpeta después de crear el acceso directo.

**Pruebas:** sintaxis automatizada de los lanzadores en GitHub Actions; conexión física, permisos de certificados y cámaras en ambos sistemas pendientes de validación. Los lanzadores no son instaladores binarios firmados. Consulte [RED-OPERATIVA.md](RED-OPERATIVA.md).


## Inicio rápido en Windows / Windows quick start (v0.3.8)
1. Descargue el ZIP actualizado desde [GitHub](https://github.com/FUNDACIONECOPIENSAEVOLUTION/ECORESCUE-SCI-ICS-International/archive/refs/heads/main.zip) y extraiga todos los archivos a una carpeta estable.
2. Abra **ABRIR-ECORESCUE.bat** con doble clic. Es un lanzador por lotes, no un EXE firmado. El asistente solicita autorización antes de instalar Node.js, mkcert o las dependencias y antes de crear un acceso directo con el logo de la Fundación.
3. Seleccione banda 2.4 o 5 GHz. El asistente abre la configuración oficial de zona móvil de Windows; el usuario debe establecer nombre, contraseña y activar la zona. Seleccione la IPv4 del adaptador operativo mostrado. No se fuerza el cambio de red ni se abre el firewall.
4. Para el piloto, confirme si autoriza instalar una CA local exclusiva de ECORESCUE en el PC. El asistente verifica HTTPS y abre el puesto de comando. En teléfonos de prueba autorizados se debe confiar en el certificado público de esa CA según el sistema operativo; nunca compartir las claves privadas, ignorar alertas TLS ni instalar CA de procedencia desconocida. Retirar la CA de prueba al finalizar (en el mismo contexto CAROOT, mkcert -uninstall; retirar también en los teléfonos).
5. Conecte el celular al SSID elegido, abra el enlace individual emitido por la estación local y active GPS/cámara con consentimiento. Mantenga abierta la ventana del servidor. ENTER detiene el servidor; Windows permite apagar el hotspot desde Configuración.

Keep the extracted directory in place so the desktop shortcut remains valid. The wizard assists with Windows hotspot settings; it does not automatically configure the physical adapter. The GitHub Pages site and local station have separate browser data: export JSON before switching. See [RED-OPERATIVA.md](RED-OPERATIVA.md) for details. Physical Windows/phone tests pending.

# ECORESCUE — SCI / ICS International
**Fundación Ecopiensa Evolution · Pilot v0.2 · 2026-12-07**

## Español
Aplicación multiinstitucional de coordinación de incidentes, en español e inglés, basada en el tablero original. Permite configurar tipo de organización, nombre, país, nivel territorial, región/seccional, estación/junta/comité/unidad, estructura personalizada, entidades participantes y comando único/unificado. Incluye personal, grupos, objetivos, pizarra con 22 fichas vectoriales, mapa de posiciones, registro de pacientes, bitácora, fotografías, JSON e impresión.

### Ejecutar
Con Node.js 20 o superior:
```sh
npm test
npm start
```
Abrir http://localhost:8080. No requiere instalar dependencias npm. Tailwind, Leaflet y las teselas de mapa requieren conectividad. Para compartir GPS entre celulares y el puesto de comando, publique el mismo servidor con HTTPS. GitHub Pages solo puede servir la edición estática/manual, no el API.

### GPS
1. Abrir Mapa GPS y pulsar Activar sala GPS.
2. Registrar la unidad; generar su enlace privado mediante Copiar URL en el diálogo NFC.
3. Abrir el enlace en el celular y pulsar activar GPS, aceptando el permiso del navegador.
4. El mapa consulta las posiciones cada cuatro segundos; la ubicación deja de mostrarse tras tres minutos sin actualización. Se puede detener el GPS o revocar el acceso de una unidad desde el mapa.
5. Guardar el incidente en JSON y cerrar la sala al terminar.

La sala y las invitaciones tienen credenciales aleatorias separadas; no publicar enlaces de unidades. Los datos de posición se conservan temporalmente en memoria del servidor y se pierden al reiniciar. Las salas expiran por inactividad de 24 horas. No se sincronizan datos de pacientes ni otros formularios; guárdelos mediante JSON. No utilizar datos reales durante el piloto. Para producción se requieren autenticación institucional, almacenamiento protegido, auditoría, políticas de retención, operación resiliente y validación de seguridad y procedimientos. No sustituye los canales oficiales de emergencia ni los formularios oficiales de cada país.

### Pruebas y despliegue
`npm test` prueba aislamiento entre salas, permisos por rol, validación de coordenadas, expiración de posiciones y revocación. Se comprobaron las funciones principales del servidor en un entorno JavaScript y la sintaxis de los scripts. Pendiente ejecutar la suite Node completa y las pruebas navegador/celular sobre HTTPS. No se ha verificado despliegue público. El alojamiento del servidor es independiente del repositorio de origen.

## English
Multi-agency incident coordination application. Configure organization type, name, country, regional level, branch, station, committee, team, custom structure, participating organizations and single/unified command. Includes command staff, groups, objectives, 22 vector tactical symbols, maps, patient register, activity log, photos, JSON backups and printing.

Run `npm test` and `npm start` using Node.js 20+, then open http://localhost:8080. No npm dependencies. Internet access is needed for external UI/map libraries. Host the Node server over HTTPS for multi-device GPS. Static GitHub Pages only supports manual operation.

Enable a GPS room, generate a private unit invitation via the NFC dialog, then open it on the phone and explicitly permit GPS. Position updates are polled every four seconds; stale locations expire after three minutes. Access can be revoked and rooms closed. Locations are held temporarily in server memory; restarting clears them. Rooms expire after 24 hours of inactivity. Patient and other incident form data remain local and can be backed up as JSON.

Pilot only: use fictional data. Production requires institutional authentication, protected storage, audit, retention policy, resilience and security/operational validation. Not a replacement for official emergency channels or official forms.

## Traceability
- Original application preserved, with institutional branding and backend removed from this edition.
- 22 custom SVG resource symbols; organization metadata included in exported incident files.
- Independent authenticated GPS API, manual fallback and bilingual interface.
- JavaScript syntax and isolated core logic checked; complete browser and mobile testing and public hosting pending.


## Seguimiento de gestión institucional / Institutional outreach
[Consultar tablero público de seguimiento](seguimiento-gestion.html). Resumen por entidad y estado; comprobantes y datos de contacto se conservan en el registro privado.
