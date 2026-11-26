class LegalTexts {
  static const String appName = "AutoClean Buddy";
  static const String companyName = "AutoClean Buddy Software";
  static const String lastUpdated = "Noviembre 2026";

  static const String eulaAndTerms = """
TÉRMINOS DE SERVICIO Y CONTRATO DE LICENCIA DE USUARIO FINAL (EULA)

1. ACEPTACIÓN DE LOS TÉRMINOS
Al descargar, instalar o utilizar AutoClean Buddy ("la Aplicación"), usted acepta quedar legalmente vinculado por el presente Contrato. Si no está de acuerdo con estos términos, no instale ni use la Aplicación.

2. CONCESIÓN DE LICENCIA
AutoClean Buddy le otorga una licencia limitada, personal, no exclusiva e intransferible para utilizar la Aplicación en sus dispositivos compatibles con el fin de optimizar el almacenamiento y eliminar archivos residuales.

3. FUNCIONAMIENTO Y EXENCIÓN TOTAL DE GARANTÍAS (PROVISIÓN "AS IS")
LA APLICACIÓN SE PROPORCIONA "TAL CUAL" Y "SEGÚN DISPONIBILIDAD", SIN GARANTÍAS DE NINGÚN TIPO, EXPRESAS O IMPLÍCITAS. 
Aunque la Aplicación incorpora un motor heurístico con reglas estrictas de exclusión y mecanismos de papelera nativa (Soft-Delete) diseñados para prevenir la pérdida de datos:
- El usuario reconoce que cualquier operación sobre el sistema de archivos conlleva riesgos inherentes.
- El usuario es el único responsable de mantener copias de seguridad (backups) actualizadas de sus datos esenciales.

4. LIMITACIÓN DE RESPONSABILIDAD
EN LA MEDIDA MÁXIMA PERMITIDA POR LA LEY APLICABLE, EN NINGÚN CASO EL DESARROLLADOR O LOS AFILIADOS DE AUTOCLEAN BUDDY SERÁN RESPONSABLES POR DAÑOS DIRECTOS, INDIRECTOS, INCIDENTALES, ESPECIALES O PUNITIVOS, INCLUYENDO LA PÉRDIDA DE DATOS, ARCHIVOS, BENEFICIOS O INTERRUPCIÓN DE LA ACTIVIDAD COMERCIAL DERIVADOS DEL USO O IMPOSIBILIDAD DE USO DE ESTA APLICACIÓN.

5. PUBLICIDAD Y MONETIZACIÓN
La versión gratuita de la Aplicación muestra publicidad provista por redes publicitarias de terceros (como Google AdMob). Estas redes pueden recopilar identificadores de dispositivo no personales conforme a sus respectivas políticas de privacidad.
""";

  static const String privacyPolicy = """
POLÍTICA DE PRIVACIDAD DE AUTOCLEAN BUDDY

Fecha de entrada en vigor: $lastUpdated

1. FILOSOFÍA DE PRIVACIDAD: CERO ACCESO A CONTENIDO PRIVADO
En AutoClean Buddy respetamos profundamente su privacidad. El motor de escaneo opera de manera 100% LOCAL en su dispositivo. 
- La Aplicación NO lee el contenido de sus documentos, fotografías privadas ni archivos personales.
- La Aplicación NO transmite, carga ni almacena en servidores externos los nombres, rutas o metadatos de los archivos presentes en su equipo.

2. INFORMACIÓN PROCESADA LOCALMENTE
El motor heurístico analiza únicamente metadatos del sistema de archivos (fechas de última modificación, extensiones de archivo, tamaños y atributos de directorio) estrictamente para clasificar archivos temporales y cachés huérfanas.

3. DATOS DE TELEMETRÍA Y PUBLICIDAD (REDES DE TERCEROS)
- Red Publicitaria (Google AdMob): Para mostrar anuncios relevantes en la versión gratuita, se emplean SDKs de terceros que pueden recopilar identificadores anónimos de publicidad del dispositivo (ej. Google Advertising ID / IDFA) de acuerdo con las normativas GDPR y CCPA.
- Telemetría de Fallos: La Aplicación puede registrar métricas agregadas anónimas sobre caídas de la app (crashes) para corregir errores de software.

4. DERECHOS DEL USUARIO Y CONTACTO
Usted puede revocar el acceso a carpetas o desinstalar la Aplicación en cualquier momento eliminando por completo los datos locales de configuración.
""";
}
