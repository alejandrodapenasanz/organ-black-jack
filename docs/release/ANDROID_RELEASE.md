# Android — preparación H12

2026-11-04, Godot4.7.2.stable.official.ed1daf0bf, Windows. **Sin APK/AAB instalable generado ni prueba física.** El preflight encuentra ausentes JDK, SDK, templates, Gradle y firma/identidad de distribución. La exportación de contenido ZIP sí se ejecuta y se prueba por separado; no es una build Android.

## Presets entregados

`export_presets.cfg`: Android Development, APK debug arm64 con identificador exclusivamente de QA `org.example.organblackjack.dev`; Android Distribution Draft, AAB/Gradle arm64 y targetSDK36. El identificador de distribución queda vacío hasta que el propietario lo concrete. Versiones de trabajo1.0.0-dev.1/1 y borrador1.0.0/1, sin número publicado. Proyecto portrait, renderer Mobile intacto. No se cambia `application/config/name`: cambiarlo puede cambiar `user://` y ocultar un perfil anterior.

Permisos de Internet/red/almacenamiento desactivados; verificar manifest fusionado del binario final. Icono propioSVG/PNG1024 y capas adaptativas432 configurados; APP-035 aprobada; prueba de launcher pendiente. Splash de marca final pendiente.

## Preparar una máquina de construcción

1. Instalar templates exactamente4.7.2, OpenJDK17 y Android SDK. Godot recomienda platform-tools35+, build-tools35.0.1, platform35, cmdline-tools, CMake3.10.2.4988404 y NDK28.1.13356709. Añadir platform36 para el target de tienda. Configurar Java SDK Path / Android SDK Path en Editor Settings. [Documentación Godot4.7](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html).
2. Para AAB, Project→Install Android Build Template; confirmar identificador de publicación, versionCode y marca. No reutilizar la identidad QA.
3. Proporcionar keystore de distribución fuera del repositorio. Godot admite `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` y `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`; inyectar localmente, no escribir secretos en comandos, logs ni Git. [Opciones de entorno oficiales](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html#environment-variables).
4. Ejecutar preflight. Es deliberadamente conservador y solo detecta rutas estándar/env; si SDK/JDK están únicamente en ajustes del editor, contrastar manualmente. No certifica versión de Java, integridad de clave ni QA.

```powershell
$godotExe = 'RUTA_AL_CONSOLE_GODOT_4.7.2'
python tools/release_preflight.py --platform android --godot $godotExe
New-Item -ItemType Directory -Force -Path exports/android | Out-Null
& $godotExe --headless --path . --export-debug 'Android Development' exports/android/organ-blackjack-dev.apk --log-file .godot/android-debug.log
& $godotExe --headless --path . --export-release 'Android Distribution Draft' exports/android/organ-blackjack.aab --log-file .godot/android-release.log
adb devices
adb install -r exports/android/organ-blackjack-dev.apk
```

Verificar cada código de salida antes del paso siguiente. Instalar únicamente en el equipo de pruebas identificado, con la firma correcta; no desinstalar una app con partidas reales para resolver errores de firma. Confirmar funcionamiento offline, audio, notch, gesto volver, pausa/foco, matar/reabrir proceso, guardado y cargas según [plan](../testing/H12_TEST_PLAN.md). Medir thermal/memoria/FPS con modelo/OS/hash del APK. Validar AAB con bundletool, permisos, firma, arm64 y alineación de bibliotecas para páginas16KB; no basta con que exporte.

## Requisitos de publicación consultados

Consulta oficial2026-11-04: nuevas apps/actualizaciones de móvil requieren API36 desde31-08-2026. [Google Play target API](https://developer.android.com/google/play/requirements/target-sdk). Comprobar otra vez al enviar. La compatibilidad de páginas16KB debe validarse en el binario y entorno correspondiente. [Guía Android16KB](https://developer.android.com/guide/practices/page-sizes).

Cuenta Play Console, firma, identificador, ficha, privacidad, clasificación, pruebas internas y autorización de publicación pendientes. No se ha creado cuenta, clave privada, remoto ni publicación.
