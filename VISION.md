# ECORESCUE Vision — v0.3.6

## Uso operativo (piloto)
El PMU activa una sala con servidor Node.js. Registre un participante o indicativo de cámara en los recursos y genere un enlace de un solo uso. El teléfono abre ese enlace y pulsa **Compartir cámara**, acepta el permiso y puede detener la transmisión en cualquier momento. En el PMU, pestaña **Cámaras**, pulse Buscar fuentes, seleccione el emisor y pulse Ver fuente. Puede capturar la imagen a evidencias o a la pizarra. No se captura audio.

La versión inicial transmite un fotograma JPEG aproximadamente cada tres segundos, no vídeo continuo ni grabación. Solo el mando autenticado de la misma sala puede recibir las imágenes. Los fotogramas se almacenan temporalmente en memoria, se descartan tras 20 segundos y al revocar o detener la fuente. Las capturas seleccionadas quedan en el registro local exportable. Esta es una base de reconocimiento, no una garantía de vigilancia ni un sustituto de la coordinación de campo.

## Drones y cámaras Wi-Fi
En el computador o una pasarela autorizada con Python 3 y FFmpeg:
```
python3 camera-bridge.py
```
En Windows también puede usarse `py camera-bridge.py`. Introduzca la invitación privada sin abrirla antes (es de un solo uso), y la dirección de vídeo que indique el fabricante, por ejemplo un flujo RTSP, HTTP/MJPEG o UDP compatible con FFmpeg. No inventar IP, puerto o ruta. El puente solicita confirmación de autorización y no transmite audio. En equipos con protocolo propietario se debe obtener el SDK o usar la aplicación del fabricante y compartir su pantalla (p. ej., ventana de visualización del móvil). El puente está programado, pero todavía no probado con el dron de la Fundación.

## Red de campo
- Dron o cámara → Wi-Fi de la fuente → pasarela local → red del incidente → servidor ECORESCUE.
- Si el dron crea su propia red, puede requerirse un segundo adaptador Wi-Fi o Ethernet para conservar la conexión al puesto de mando.
- Un teléfono y el PMU pueden utilizar la misma red local sin Internet si el servidor es alcanzable y hay HTTPS confiable en los dispositivos. Las bibliotecas CDN/mapas aún requieren Internet en la versión actual.
- Internet móvil o satelital también transporta las imágenes. En enlaces limitados priorizar GPS y mensajes; desactivar cámaras si se congestiona la red.
- GitHub Pages no ejecuta el API: cámara local y captura de pantalla están disponibles según permisos del navegador; recepción remota exige ejecutar el servidor.
- No publicar invitaciones, no compartir cámaras sin consentimiento. Para despliegue real, proteger el acceso al servidor, validar identidad del emisor y permisos institucionales.

## English
Vision pilot supports consent-based mobile camera snapshots, authorized incident-scoped viewing, local camera/screen/video and evidence capture. The FFmpeg bridge supports compatible RTSP, UDP and HTTP/MJPEG inputs; vendor-specific drone protocols require an adapter. Frames are refreshed roughly every three seconds; this is not continuous video. Remote functionality needs a running, trusted HTTPS server; the static GitHub Pages site cannot provide the API. Physical device integration remains to be tested.
