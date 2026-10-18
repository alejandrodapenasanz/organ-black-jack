# Evidencia de validación

Auditoría V-20261018, realizada el **2026-10-18 (Europe/Madrid)** sobre las fuentes identificadas abajo. V-001–V-006 se ejecutaron antes de existir repositorio Git. El versionado local posterior se sigue en H0-T04/PROJECT_STATUS, sin atribuir commits retroactivos a esas ejecuciones. Esta ficha conserva los resultados aunque se borre la caché; los logs completos y capturas son artefactos locales ignorados y regenerables.

## Entorno y alcance

- Windows, Godot `4.7.2.stable.official.ed1daf0bf`, ejecutable indicado en [README.md](../README.md).
- Renderer: D3D12 12_0, Forward Mobile, NVIDIA GeForce RTX 4050 Laptop GPU.
- Referencia 1080 × 1920; ventanas: 450 × 800, 360 × 640, 390 × 844, 768 × 1024 y 1280 × 720.
- Inspección: scripts core/controlador/UI, ambas escenas, tres suites, configuración, UID/importación pertinentes, README, prompt de continuación y archivos de configuración Git.
- En la auditoría inicial, `git rev-parse --show-toplevel`, `git status --short --branch` y `git log -5 --oneline`: “not a git repository”. Es evidencia histórica; la rectificación posterior autorizó Git local mediante D-015.
- Sin TODO/FIXME/HACK o stubs de implementación encontrados; se excluyó la frase española de la UI. No equivale a una prueba exhaustiva.
- Configuración efectiva consultada: `input_devices/pointing/emulate_mouse_from_touch=true`, salida 0. No se añadió el ajuste ni se probó tacto físico.

## Ejecuciones actuales

Desde la raíz del proyecto, con el ejecutable instalado. Comandos reproducibles en README; se añadió `--log-file` para registros locales.

| Evidencia | Comando / comprobación | Resultado real | Salida | Log local |
| --- | --- | --- | ---: | --- |
| V-001 | `--headless --path . --editor --import --quit` | Importación sin errores de script/escena observados. | 0 | `.godot/context-import.log` |
| V-002 | `--headless --path . --script res://tests/run_tests.gd` | 24 casos, 5409 comprobaciones, 0 fallos. Incluye 500 manos deterministas. | 0 | `.godot/context-rules.log` |
| V-003 | `--headless --path . --script res://tests/check_ui.gd` | 88 comprobaciones, 0 fallos; eventos de ratón, layout y escena. | 0 | `.godot/context-ui.log` |
| V-004 | `--headless --path . --script res://tests/check_resolution.gd` | 9 escenarios, 836 comprobaciones, 0 fallos. | 0 | `.godot/context-resolution.log` |
| V-005 | `--path . --script res://tests/check_resolution.gd -- --capture` | 9 escenarios, 863 comprobaciones, 0 fallos con renderer real; incluye 27 guardados de captura. | 0 | `.godot/context-render.log` |
| V-006 | Coherencia documental y comparación SHA-256 de fuentes. | 8 documentos, 9 hitos, 52 tareas, 10 decisiones, 12 preguntas (una resuelta) y 26 hashes; 0 inconsistencias detectadas. | 0 | `.godot/context-doc-check.log` |

V-004/005 cubren victoria, derrota, empate, blackjack, natural del crupier, dos naturales, exceso del jugador, game over y apuesta ajustada por saldo insuficiente. Comprueban contador/neto, bloqueos, retirada, duplicados, orden completo del mazo restante, retorno automático a BETTING, apuesta editable y reparto solo tras input.

## Rectificación y Git local — 2026-10-18

**V-007, preflight documental y de versionado:** ejecutado con salida 0, sin fallos. 8 documentos, 9 hitos, 52 tareas de hitos + INF-T01 (53 en total), 15 decisiones y 12 preguntas (1 resuelta, 4 parciales, 7 pendientes). Los 26 hashes previos coinciden. Se revisaron 39 archivos candidatos, incluidos los 11 UID y `icon.svg.import`; 19 exclusiones representativas efectivas, sin señales de secretos detectadas ni remotos. Registro local `.godot/rectification-check.log`; comprobador temporal `.godot/rectification_check.py`, sin dependencia nueva del juego. El índice se revisa antes de crear el commit y el resultado posterior se registra en H0-T04.

El comprobador temporal revisa D-011–D-015 y sus campos/ACCEPTED, D-009 PROPOSED, límites y estados H2, cuatro rivales H5, categorías/recompra H4/H6, IDs/contadores/enlaces, fuentes sin cambios, exclusiones y señales de secretos sin volcar sus valores. Se inspeccionan además las dependencias: contrato económico compartido H4/H5 sin exigir implementación mutua, identidad H2/H3 y recompensas hacia inventario H3/H6. Una búsqueda de patrones no garantiza ausencia absoluta de secretos.

**Git previo al commit:** Git `2.54.0.windows.1` disponible; no existía repo en proyecto/padres ni autor configurado. El usuario facilitó nombre/correo y se configuraron solo localmente. El repo vacío inicial quedó bajo `CodexSandboxOffline`; Git desde la cuenta del usuario rechazó su propietario. El intento de cambiar propietario con Set-Acl no tuvo permiso. Se verificó ausencia de refs/objetos, se preservó ese bootstrap en `.godot/git-bootstrap-sandbox` y se inicializó de nuevo bajo `ALEJANDRO\aleja`. Git funciona sin excepciones globales de confianza y sin remotos. No se perdió historial ni se instalaron herramientas. La apertura del login en navegador fue solicitada por el usuario y no conecta ni publica el proyecto.

**Verificación posterior al commit:** H0-T04/PROJECT_STATUS registrará hash real, `git rev-parse HEAD`, `git rev-list --count HEAD`, autor, `git fsck --full`, contenido versionado/UID/exclusiones y ausencia de remotos. No se declarará DONE antes de esas comprobaciones. El hash y los estados posteriores se anotarán después, quedando un diff documental explícito sin un segundo commit solo para autorreferenciar el hash.

No se vuelven a ejecutar las suites Godot durante esta rectificación documental si los hashes permanecen iguales; V-001–V-005 siguen siendo evidencia previa, no nuevas ejecuciones.

## Revisión visual

Se inspeccionaron las capturas actuales `polish-win-collection.png`, `polish-win-cleared.png`, `polish-blackjack-result.png` y `polish-game-over-cleared.png` de V-005: pila central, mesa vacía con selector y Repartir, natural con cambio neto y fin de partida después de retirar cartas. Están en `.godot/`. Revisión de capturas y render automatizado no equivalen a aceptación del usuario ni a pruebas móviles.

## Diferencias con informes anteriores

Los 5407 checks y 97 de interfaz citados históricamente no son el resultado headless de hoy: las suites actuales producen 5409 y 88. `check_ui.gd` con capturas añade comprobaciones de guardado; no comparar su total directamente con headless. Esta auditoría no atribuye 97 a una ejecución no realizada. Resolución tiene nueve escenarios; los informes de ocho corresponden a una iteración anterior.

## Límites

- Aceptación formal de cierre H1 obtenida después de las pruebas, el 2026-10-18: D-010. No autoriza H2 ni equivale a validación móvil.
- Sin Android/iOS físicos, áreas seguras, tacto físico, APK/IPA, firmas ni mediciones de rendimiento móvil.
- No hay guardado ni gameplay H2–H8 que pueda declararse verificado.
- No se cambió código para que las pruebas pasaran. V-006 comprobó IDs únicos y referencias, estados permitidos y consistentes, conteos de todos los hitos, enlaces/anchors locales, decisiones sustituidas, NEXT_ACTION/INTERRUPTED_WORK y hashes de fuentes. Se utilizó Python estándar como comprobador temporal de auditoría en `.godot/`; no es una dependencia del juego ni se necesita para ejecutarlo. La comprobación de coherencia se repite al actualizar estados, sin repetir las suites de gameplay si no cambia su código.

## Identificación de las fuentes auditadas

SHA-256 de juego/pruebas/configuración. No reemplaza un commit; identifica a qué archivos corresponde la evidencia. Al cambiarlos, registrar nueva auditoría o precisar qué pruebas siguen siendo aplicables.

| Archivo | SHA-256 |
| --- | --- |
| `scripts/core/blackjack_engine.gd` | `9bd912b5770a68faa5562051f164560258e469f1cdcbb33106dda6c0c90acb35` |
| `scripts/core/deck.gd` | `f9e64daa14bc7e66653e79fbbd9bce8e2614d8c4965aaab7d50c4d4c736b495b` |
| `scripts/core/hand.gd` | `bf78d42f002062bcb63458291d9a232b81c6baaf125160e6a5b11436d0e95e99` |
| `scripts/core/playing_card.gd` | `78ce47319afa0aeef7cad9251c2d001bd336cf492d3c60aff59085f661a07eb2` |
| `scripts/systems/game_controller.gd` | `214af17a5fcccae029b4a8874621e6f524610236d6986ac3ba03a975bbe059a0` |
| `scripts/ui/card_view.gd` | `055f266a55a74d0b443ab2278d3d5f44d2f04ce86f2e5ec6715b4c93f2ba261c` |
| `scripts/ui/hand_view.gd` | `5710451e299098a9b39f5dd737383d93e384ac83546860f2407dcd82334a0bc3` |
| `scripts/ui/table_ui.gd` | `87a728439a552cbe3d774e56bb9bbb80219858fdfced0365a087c9778f81b209` |
| `tests/check_resolution.gd` | `7ffdd1e076cca7141f53c5fc1c92b5c44b2b16a40017554dbd6f290b3658eea2` |
| `tests/check_ui.gd` | `0029aa936ea76c42bb65e60e8d957bd5756837f0b0aaf49bc60c3c2b8c020499` |
| `tests/run_tests.gd` | `9d937758c292703dd27f6c0f5c655f1205d101287fe16512f2dc5f616dc65187` |
| `scenes/table_ui.tscn` | `bf4c422e02c0b062b710612410a1289ccf7225d96933224cbc5459bfe8f39b90` |
| `project.godot` | `86a32321b4e03013849598274bd189ea193be07677ff52dbf0d498a318880dd4` |
| `casino_table.tscn` | `05c9c278e7e9757b75132b024044e411f63349c8f4d9026b33c0e9afb2f9bd0e` |
