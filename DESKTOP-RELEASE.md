# Distribución de escritorio ECORESCUE / Desktop distribution

## Piloto 0.4.0
El flujo [Build desktop pilot installers](../../actions/workflows/desktop-installers.yml) construye el instalador Windows x64 y el paquete Linux amd64, incorpora Node.js, las bibliotecas web locales y mkcert, y verifica el arranque del API empaquetado. Solo después de superar ambas compilaciones intenta publicar una versión preliminar con SHA-256 en Releases. Windows no necesita ejecutar PowerShell en el equipo del usuario. El instalador crea un programa gráfico, icono, menú y desinstalador; Linux instala una entrada de aplicaciones.

**Firma:** el piloto NO tiene firma Authenticode ni una firma de repositorio APT. El nombre AppPublisher es metadato, no identidad verificada. No deshabilite SmartScreen, políticas corporativas ni antivirus para instalarlo. Una política puede impedir su ejecución. Para distribución comercial, obtener una firma de código de una entidad reconocida en nombre de la Fundación, firmar el ejecutable y el instalador/desinstalador con sello de tiempo, verificar la firma y publicar los paquetes firmados. No almacenar claves privadas en GitHub. Consulte https://learn.microsoft.com/es-es/windows/apps/package-and-deploy/code-signing-options.

El certificado HTTPS local de mkcert es independiente de la firma del instalador: exclusivamente para un piloto controlado, previa autorización. No compartir claves privadas. La CA local instalada permanece hasta retirarla expresamente del almacén de confianza (usar mkcert -uninstall con CAROOT apuntando a la CA de ECORESCUE, y retirar también la CA de cada celular de pruebas). La desinstalación del programa no elimina automáticamente esta confianza. Para producción, usar una PKI institucional u otro mecanismo de confianza validado.

La estación Windows ofrece demostración local sin CA y modo HTTPS para red de campo. El usuario configura la zona móvil de Windows y elige su adaptador; Linux utiliza NetworkManager con confirmación. No abrir el puerto a Internet ni usar datos reales hasta completar validaciones físicas, de privacidad y de seguridad. Las salas remotas son temporales; exportar los incidentes antes de apagar. En la web pública no se puede activar una radio ni instalar sin intervención del usuario.

## English
Pilot packages are unsigned and may be blocked by platform policy. The Windows native GUI avoids PowerShell at runtime; the Linux package adds a desktop menu entry. Public-trust code signing is separate from the local test HTTPS CA. Physical field validation is pending.
