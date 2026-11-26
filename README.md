# 🧹 AutoClean Buddy

> **El limpiador y optimizador de archivos multiplataforma amigable, seguro y con personalidad.**

AutoClean Buddy es una utilidad diseñada para ejecutarse 1 o 2 veces por semana de forma no intrusiva en Android, iOS, Windows y macOS. Cuenta con un motor heurístico en Rust con **cero falsos positivos** y una interfaz moderna en Flutter protagonizada por **Buddy**, una mascota animada que te acompaña en el mantenimiento de tu almacenamiento.

---

## 🌟 Características Principales

- **Mascota Acompañante Interactiva**: Buddy reacciona en tiempo real a cada fase (inspeccionando, barriendo, alertando y celebrando el espacio recuperado).
- **Seguridad Matemática (0 Falsos Positivos)**: Listas estrictas de no-tocabilidad que protegen el sistema operativo, decaimiento temporal de 7 días y filtros de extensiones sensibles.
- **Modo Inspección Previa (Dry Run)**: Revisa qué archivos se van a borrar y sus niveles de riesgo antes de tocar el disco.
- **Cuarentena y Papelera**: Nada se destruye sin posibilidad de retorno; recuperación garantizada.
- **Monetización Ética**: Integración con Google AdMob mediante banners adaptables no intrusivos, intersticiales con límite de frecuencia (capping) y anuncios bonificados opcionales para "Escaneo Turbo".

---

## 📁 Estructura del Proyecto

- **`app/`**: Cliente multiplataforma en Flutter (Android, iOS, Windows, macOS).
- **`core/`**: Motor heurístico de seguridad y escaneo desarrollado en Rust (`autoclean-core`).
- **`platform/`**: Daemons nativos y snippets para tareas en segundo plano (WorkManager, BGProcessingTask, LaunchAgent, Task Scheduler).
- **`web_landing/`**: Página web comercial completa (HTML/CSS) lista para publicar en GitHub Pages, con la **Política de Privacidad**, **Términos** y **`app-ads.txt`** de AdMob.
- **`store_metadata/`**:
  - `GOOGLE_PLAY_STORE_LISTING.md`: Textos oficiales ASO, categorías, declaraciones de privacidad y cuestionario de Seguridad de los Datos.
  - `ADMOB_PRODUCTION_SETUP.md`: Guía para cambiar de IDs de prueba a tus bloques de anuncios reales de AdMob.
- **`.github/workflows/build_release.yml`**: Pipeline CI/CD que compila automáticamente APKs para Android, AAB para Google Play y ZIP para Windows sin requerir SDKs en tu máquina.
- **`MARKETING_AND_LAUNCH_STRATEGY.md`**: Guía paso a paso de lanzamiento viral en TikTok, Reels, Reddit y Product Hunt.

---

## 🚀 Inicio Rápido

### Compilar y Descargar sin instalar herramientas locales:
1. Haz un commit y sube el repositorio a GitHub:
   ```bash
   git init
   git add .
   git commit -m "feat: AutoClean Buddy v1.0.0"
   git tag v1.0.0
   git push origin main --tags
   ```
2. GitHub Actions compilará automáticamente el **APK de Android** y el **ejecutable de Windows** en la pestaña **Releases**.

### Publicar la Web y Políticas de Privacidad:
1. Ve a **Settings > Pages** en tu repositorio de GitHub.
2. Selecciona la carpeta `web_landing/` como raíz de despliegue.
3. Tu web estará disponible al instante en `https://TU_USUARIO.github.io/AutoCleanBuddy/`.
