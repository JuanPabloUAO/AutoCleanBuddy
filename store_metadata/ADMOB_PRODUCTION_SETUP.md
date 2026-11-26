# Checklist de Activación de Google AdMob para Producción

Para comenzar a monetizar y recibir ingresos reales de publicidad con AutoClean Buddy, debes reemplazar los **Test IDs** (identificadores de prueba) por tus identificadores reales creados en la consola de Google AdMob.

---

### Paso 1: Crear tu Cuenta de Google AdMob
1. Regístrate en [admob.google.com](https://admob.google.com/) con tu cuenta de Google.
2. Añade tu aplicación:
   - Plataforma: **Android**
   - ¿Está publicada en una tienda admitida?: Si aún no está en Google Play, selecciona **"No"** (la vincularás una vez aprobada).
   - Nombre de la app: **AutoClean Buddy**
3. Anota tu **App ID** de AdMob (formato: `ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY`).

---

### Paso 2: Crear los Bloques de Anuncios (Ad Units)

Crea 3 bloques de anuncios en la consola de AdMob:

1. **Banner Adaptable**:
   - Nombre: `AutoClean_Banner_Dashboard`
   - Formato: Banner
   - Tipo de anuncio: Texto, imagen y rich media
   - Obtendrás: `ca-app-pub-XXXXXXXXXXXXXXXX/BANNER_ID`

2. **Intersticial (Pantalla Completa)**:
   - Nombre: `AutoClean_Interstitial_CleanComplete`
   - Formato: Intersticial
   - **Límite de frecuencia (Frequency Capping)**: Recomienda configurar en AdMob: *Máximo 1 impresión cada 5 minutos* para evitar frustrar a los usuarios.
   - Obtendrás: `ca-app-pub-XXXXXXXXXXXXXXXX/INTERSTITIAL_ID`

3. **Bonificado / Recompensado (Rewarded Video)**:
   - Nombre: `AutoClean_Rewarded_TurboScan`
   - Formato: Bonificado
   - Recompensa: 1 "Escaneo Turbo Profundo"
   - Obtendrás: `ca-app-pub-XXXXXXXXXXXXXXXX/REWARDED_ID`

---

### Paso 3: Reemplazar los IDs en el Código Fuente

#### 1. En `app/lib/src/services/ad_service.dart`:
Cambia las constantes de prueba por tus IDs de producción:

```dart
// PRODUCCIÓN ADMOB IDS:
static const String _prodAndroidBannerId = 'ca-app-pub-XXXXXXXXXXXXXXXX/TU_BANNER_ID';
static const String _prodAndroidInterstitialId = 'ca-app-pub-XXXXXXXXXXXXXXXX/TU_INTERSTITIAL_ID';
static const String _prodAndroidRewardedId = 'ca-app-pub-XXXXXXXXXXXXXXXX/TU_REWARDED_ID';
```

#### 2. En `app/android/app/src/main/AndroidManifest.xml`:
Reemplaza el meta-data del App ID:

```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-XXXXXXXXXXXXXXXX~TU_APP_ID"/>
```

---

### Paso 4: Configurar `app-ads.txt` (IMPRESCINDIBLE)

> [!CRITICAL]
> Sin el archivo `app-ads.txt`, AdMob detendrá la publicación de anuncios y tus ingresos serán cero.

1. Abre `AutoCleanBuddy/web_landing/app-ads.txt`.
2. Edita la línea con tu Publisher ID de AdMob:
   ```txt
   google.com, pub-XXXXXXXXXXXXXXXX, DIRECT, f08c47fec0942fa0
   ```
3. Sube la carpeta `web_landing/` a **GitHub Pages** o tu dominio web.
4. En la consola de Google Play Console, asegúrate de que el campo **"Sitio web"** de la ficha de la tienda sea la URL de tu sitio (ejemplo: `https://tuusuario.github.io/AutoCleanBuddy`).
5. En Google AdMob, ve a **Aplicaciones > app-ads.txt** y verifica que el rastreador detecte el archivo en verde (`VERIFICADO`).
