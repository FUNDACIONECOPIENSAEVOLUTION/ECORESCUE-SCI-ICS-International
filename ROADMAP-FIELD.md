# Field roadmap / Hoja de ruta operativa (v0.3.5)

## Implementado en código / Implemented in code
- Historial táctico local: instantáneas de capas y recursos, fecha/hora del dispositivo, responsable declarado, hitos, restauración, exportación JSON. No es auditoría inmutable; el navegador tiene cuota de almacenamiento. Exportar regularmente y no usar datos reales en el piloto.
- Acceso de un uso: invitación expira a los 30 minutos y se canjea por una credencial de sesión guardada en el navegador. Un segundo canje falla. No acredita identidad ni vincula criptográficamente el hardware: el mando debe verificar al primer receptor, proteger el enlace y revocar/reemitir si se pierde el dispositivo. La edición estática solo obtiene coordenadas manuales.
- Estados personales: preoperacional, en operación, descanso, apoyo, tránsito, fuera de servicio y solicitud de asistencia. SOS es un estado, no servicio de alarma garantizado.
- Cámara autorizada del dispositivo, compartir pantalla y reproducir vídeo local; captura a evidencia o pizarra. No hay conexión universal a drones ni retransmisión remota.
- Servidor Node con soporte TLS opcional: ECORESCUE_TLS_KEY y ECORESCUE_TLS_CERT deben apuntar a archivos locales de certificado y clave privada. Nunca subir claves al repositorio. El certificado debe ser confiable para cada teléfono y coincidir con la dirección/hostname. Una red Wi-Fi sin Internet puede transportar coordenadas si cliente y servidor son accesibles; mapas y bibliotecas CDN requieren conectividad actualmente.

## Fase 1: piloto de terreno
- Prueba Wi-Fi 2.4 GHz a 10, 25, 50, 100 m; medir pérdida, latencia y recuperación, con dos móviles, y GNSS bajo cielo abierto.
- Distribuir bibliotecas locales, mapas offline con licencias compatibles y aplicación Android si se necesita GNSS en segundo plano.
- Almacenamiento duradero (IndexedDB/servidor), bitácora de cambios de todo el incidente, recuperación automática, controles de roles y autenticación, cifrado, identificador único por persona, verificación de identidad y reemisión de credenciales.
- Pruebas de operación degradada, sincronización de posiciones diferidas y señalización de antigüedad; no depender de SOS digital como único canal.
- Cámaras: identificar protocolo del dron (SDK, RTSP, UDP u otro), adaptador local hacia WebRTC/MJPEG autorizado; conectar dron por interfaz Wi-Fi separada si su red no permite conexión simultánea al PMU. Registrar origen y hora de captura.

## Fase 2: ampliación financiable
- Red mesh y puntos de acceso portátiles; radio/LoRa con pasarelas y pruebas de cobertura; Internet móvil y satelital como transporte IP; energía de respaldo.
- Centro ejecutivo multiincidente, métricas agregadas, permisos por entidad, historial y cierre, datos minimizados, sin replicar información sanitaria innecesaria.
- Cartografía offline, capas de riesgo, zonas de descanso, rutas, gestión de recursos y visualización de cámaras autorizadas.
- Simulacros con varias entidades, capacitación y validación de seguridad, protección de datos y continuidad operativa.

## English
The operational pilot includes local tactical snapshots, expiring one-use invitations, participant statuses, device/screen/local video capture, and optional HTTPS. Local Wi-Fi can transport GNSS coordinates without Internet, subject to trusted certificates and network reachability. Offline assets/maps, resilient storage, identity verification, authenticated audit, drone-specific gateways and the multi-incident executive dashboard remain funding milestones.
