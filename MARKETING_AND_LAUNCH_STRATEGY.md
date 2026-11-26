# Guía Maestra de Lanzamiento, Publicación y Promoción
## AutoClean Buddy: Cómo Publicarla, Monetizar y Darla a Conocer

Esta guía contiene la hoja de ruta paso a paso para llevar **AutoClean Buddy** desde el código fuente hasta las manos de miles de usuarios en todo el mundo, generando ingresos con AdMob y posicionándola orgánicamente.

---

## 🚀 FASE 1: Disponibilidad Pública Inmediata (Día 1 - Costo Cero)

Antes de esperar aprobaciones en tiendas oficiales, puedes hacer pública la aplicación y permitir que cualquiera la descargue hoy mismo:

### 1. Alojar la Landing Page Gratuita en GitHub Pages
1. Sube tu proyecto a un repositorio en GitHub (ej: `https://github.com/TU_USUARIO/AutoCleanBuddy`).
2. Ve a **Settings > Pages** en el repositorio de GitHub.
3. En **Source**, selecciona `Deploy from a branch` y elige la carpeta donde está `web_landing/` (o crea una rama `gh-pages`).
4. ¡Listo! Tu página web estará online en `https://TU_USUARIO.github.io/AutoCleanBuddy/`:
   - Ya tienes tu URL pública de **Política de Privacidad** requerida por Google Play.
   - Ya tienes tu archivo **`app-ads.txt`** activo para AdMob.

### 2. Generar y Publicar los Archivos de Instalación Automáticamente
1. Con el archivo `.github/workflows/build_release.yml` que acabamos de crear, cada vez que hagas un tag de versión:
   ```bash
   git tag v1.0.0
   git push origin v1.0.0
   ```
2. Los servidores de GitHub compilarán automáticamente:
   - El archivo **APK** instalable para cualquier teléfono Android.
   - El archivo **AAB** listo para subir a Google Play.
   - El instalador en formato `.zip` para **Windows**.
3. Aparecerán listos para descargar en la sección **Releases** de tu repositorio.

---

## 📱 FASE 2: Publicación en Google Play Store

### 1. Requisitos Previos
- Cuenta de desarrollador de Google Play (pago único de $25 USD en [play.google.com/console](https://play.google.com/console)).
- Los textos de la ficha técnica listados en `store_metadata/GOOGLE_PLAY_STORE_LISTING.md`.
- El archivo `app-release.aab` generado por el workflow de GitHub.

### 2. Superar el requisito de pruebas cerradas (20 Testers)
> [!NOTE]
> Para cuentas personales de desarrollador creadas recientemente, Google Play exige realizar una prueba cerrada con **al menos 20 testers durante 14 días** antes de habilitar el botón de publicación a producción.

**Estrategia para conseguir los 20 testers en 48 horas:**
- **Comunidad Reddit r/AndroidClosedTesting**: Es un subreddit colaborativo donde miles de desarrolladores prueban apps mutuamente. Publicas tu enlace de Google Group y consigues los 20 testers rápidamente.
- **Grupos de amigos y familiares**: Crea un enlace de invitación de prueba interna desde Play Console.

### 3. Checklist de Envío a Revisión
- [ ] Subir el archivo `.aab` firmado.
- [ ] Configurar la URL de Privacidad: `https://TU_USUARIO.github.io/AutoCleanBuddy/privacy.html`.
- [ ] Rellenar la sección de **Seguridad de los datos** conforme a `GOOGLE_PLAY_STORE_LISTING.md`.
- [ ] Marcar "Contiene anuncios: Sí".
- [ ] Enviar a revisión. (El tiempo habitual de aprobación de Google es de 2 a 5 días hábiles).

---

## 📣 FASE 3: Estrategia de Marketing Viral ("Darla a Conocer")

El mercado de los limpiadores de archivos está saturado de apps con mala reputación (interfaces llenas de alarmas falsas, avisos de virus fraudulentos y rastreo invasivo). 

**Tu ventaja competitiva única (USP):**
> *"AutoClean Buddy es el primer limpiador honesto, de código transparente, que no te espía, no consume batería y tiene una adorable mascota que te acompaña."*

### 1. Plantillas de Lanzamiento en Redes y Comunidades

#### 📌 Lanzamiento en Reddit (r/androidapps, r/SideProject, r/FlutterDev)
**Título:** *I was tired of shady, spammy cleaner apps, so I built AutoClean Buddy: an honest, open-source cleaner with a cute companion mascot.*
```text
Hey everyone!

Like many of you, I've always hated mainstream phone cleaning utilities. They are usually filled with fake "YOUR PHONE HAS 10 VIRUSES" warnings, drain battery with aggressive background services, and upload questionable analytics to shady servers.

I decided to build an alternative: AutoClean Buddy.
- 100% local analysis (zero cloud uploads, zero telemetry on your files).
- Heuristic safety engine with zero false positives (never touches system files, 7-day time-decay verification).
- Smart background scheduler that only runs 1-2 times a week when your phone is idle.
- Buddy: an animated virtual companion that makes device maintenance cheerful and transparent.

It's free, has an inspection/dry-run mode before touching any files, and is built with Flutter and Rust.
Would love to hear your feedback!
Landing & download: [Enlace a tu landing/Releases]
```

---

### 2. Guiones para Videos Cortos (TikTok / Instagram Reels / YouTube Shorts)

El formato que mejor funciona de forma orgánica es el de **contraste visual**:

#### 🎬 Video 1: "Apps de limpieza normales VS AutoClean Buddy"
- **Segundos 0-3 (Hook)**: Pantalla dividida o corte rápido mostrando una app genérica llena de popups rojos con alertas de "¡Batería dañada!".
- **Segundos 4-10**: Texto en pantalla: *"¿Por qué todas las apps de limpieza parecen un virus?"*.
- **Segundos 11-25**: Muestras la pantalla limpia de AutoClean Buddy. Se ve a Buddy animado parpadeando, escaneando el almacenamiento y diciendo *"¡Encontré 2.4 GB de caché vieja! ¿La barremos?"*.
- **Segundos 26-30 (Llamada a la acción)**: *"Limpia tu teléfono sin engaños ni espionaje. AutoClean Buddy ya disponible."*

#### 🎬 Video 2: "¿Cuánta basura acumuló tu teléfono este mes?"
- Muestra el contador de archivos del Escaneo Turbo liberando 3 GB de archivos temporales de WhatsApp y navegadores.
- Destaca que Buddy no borra nada sin permiso y ofrece modo cuarentena.

---

### 3. Lanzamiento en Product Hunt
- Publica en [Product Hunt](https://www.producthunt.com) un martes o miércoles a las 00:01 PST.
- **Tagline**: *A friendly, private, and honest device cleaner companion.*
- **Thumbnail**: GIF animado de Buddy sonriendo y barriendo.
- Invita a tu comunidad y contactos a apoyar el lanzamiento.

---

## 💰 FASE 4: Maximización de Ingresos (Monetización Inteligente)

Para ganar dinero de forma sostenible sin que los usuarios desinstalen la app por exceso de anuncios:

1. **Banner Inferior (Adaptive Banner)**:
   - Se muestra en la pantalla de inicio mientras el usuario revisa el almacenamiento. Genera ingresos pasivos por impresiones (eCPM constante).
2. **Intersticial con Límite de Frecuencia (Capping)**:
   - El código ya incluye un enfriamiento: **solo se muestra tras completar una limpieza efectiva**, y con un mínimo de 3 minutos de descanso. Nunca interrumpe al usuario durante un escaneo o navegación.
3. **Anuncio Recompensado ("Escaneo Turbo")**:
   - Es el formato con el eCPM más alto (entre $5 y $25 USD por cada 1000 vistas). Los usuarios eligen voluntariamente ver un video de 15 segundos para desbloquear un escaneo profundo en busca de archivos duplicados.
4. **Suscripción Buddy PRO**:
   - Ofrece eliminar todos los anuncios y desbloquear temas visuales para Buddy por una pequeña cuota mensual ($0.99 USD) o compra única ($4.99 USD).
