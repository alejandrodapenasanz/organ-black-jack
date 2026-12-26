# iOS — preparación H12

2026-11-04. **Bloqueado para compilación/firma/prueba:** entorno actual Windows, sin Mac/Xcode, templates iOS, dispositivo, Team ID, bundle ID ni provisioning. No existe IPA, archive o proyecto Xcode generado que se pueda declarar verificado.

Preset `iOS Development Draft`: arm64, export_project_only, versión borrador1.0.0/build1, team y bundle vacíos para impedir atribuir identidad inventada. Sin Game Center ni capacidad de red añadida; portrait y renderer existentes. Icono propio1024 configurado/aceptadoAPP-035, launch screen de marca y prueba física pendientes; revisar capacidades y manifest de privacidad del export final.

## Construcción en Mac

Instalar Godot4.7.2/templates y Xcode; configurar Team ID y bundle ID confirmados en copia local del preset. El exportador de iOS requiere macOS/Xcode y estos identificadores. [Godot4.7 iOS](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_ios.html).

```sh
python3 tools/release_preflight.py --platform ios --godot /ruta/a/Godot
mkdir -p exports/ios
/ruta/a/Godot --headless --path . --export-debug 'iOS Development Draft' exports/ios/organ-blackjack.zip --log-file .godot/ios-export.log
```

Comprobar salida y abrir el proyecto exportado en Xcode. Elegir equipo autorizado, bundle correcto y un iPhone de QA; resolver firma mediante la cuenta del propietario, sin guardar certificados/perfiles en Git. Ejecutar en dispositivo. Para distribución, Archive→Validate App→canal autorizado de App Store Connect/TestFlight después de aceptación. Los nombres de scheme/team/provisioning dependen del export real: no se inventa un comando `xcodebuild` con identidades inexistentes.

Consulta oficial2026-11-04: las subidas requieren Xcode26+/SDKiOS26+ desde28-04-2026; SDK de compilación y mínimo de dispositivo son conceptos diferentes. [Requisitos Apple](https://developer.apple.com/news/upcoming-requirements/). El mínimo de soporte del juego se decidirá con la matriz y medidas reales; no se deduce del mínimo permitido por la tienda.

Validar notch/Dynamic Island, home indicator, audio/interrupciones, pantalla bloqueada, segundo plano, memoria y cierre del proceso con guardado. Repetir Collar60/5/2, pausa explícita y abandono al reabrir; no inferirlo del simulador. Ejecutar la [matriz física](../testing/H12_TEST_PLAN.md) y adjuntar modelo/OS/build/logs. Probar iPad solo si se decide distribuir allí; no anunciar soporte sin QA.
