# Organ Blackjack

Prototipo de blackjack individual para móvil en Godot 4.x/GDScript. La versión auditada y los resultados actuales están en [docs/VALIDATION.md](docs/VALIDATION.md). La mesa provisional 2D se presenta sobre la escena 3D existente.

## Orientarse y continuar

- **Agentes:** comenzar siempre por [AGENTS.md](AGENTS.md).
- **Estado, tarea activa y siguiente paso:** [PROJECT_STATUS.md](PROJECT_STATUS.md).
- **Hitos, IDs y aceptación:** [ROADMAP.md](ROADMAP.md).
- **Reglas, visión y preguntas pendientes:** [GAME_DESIGN.md](GAME_DESIGN.md).
- **Decisiones y sustituciones:** [DECISIONS.md](DECISIONS.md).
- **Cambios significativos:** [CHANGELOG.md](CHANGELOG.md).

No avanzar de hito sin autorización. `prompt_continuar.txt` contiene una instrucción breve para reanudar; los documentos y el código conservan el contexto real.

## Ejecutar el juego

1. Abrir/importar `project.godot` en Godot.
2. Pulsar **F5**, o abrir `casino_table.tscn` y pulsar **F6**.
3. Ajustar apuesta con **− / +**, pulsar **Repartir** y jugar con **Pedir / Plantarse**.
4. Tras resultado y recogida, ajustar la siguiente apuesta y pulsar **Repartir**. No se reparten cartas automáticamente.
5. Al agotarse las fichas suficientes aparece fin de partida; **Nueva partida** inicia una partida independiente.

Las reglas, importes y significado del saldo están documentados una sola vez en GAME_DESIGN. No hay guardado de partida en el prototipo.

## Mapa técnico

| Archivo/directorio | Responsabilidad |
| --- | --- |
| `project.godot` | Escena principal y configuración de pantalla/renderizado. |
| `casino_table.tscn` | Raíz Node3D, CanvasLayer con la mesa y controlador. |
| `scenes/table_ui.tscn` | Controles de la mesa, cartas, apuesta, resultado y pantalla final. |
| `scripts/core/playing_card.gd` | Rango, palo, valor e identidad. |
| `scripts/core/deck.gd` | Mezcla, extracción sin reposición e inspección de siguiente carta; orden inyectable para pruebas. |
| `scripts/core/hand.gd` | Puntuación, ases, natural y sustitución técnica de cartas. |
| `scripts/core/blackjack_engine.gd` | Reglas, apuestas, saldo, estados y liquidación; RefCounted sin UI. |
| `scripts/systems/game_controller.gd` | Turnos, esperas, bloqueo de acciones y destino posterior al resultado. |
| `scripts/ui/table_ui.gd` | Tema, presentación de datos, intención del usuario y animación de resultado/recogida. |
| `scripts/ui/hand_view.gd` | Entrada de cartas, disposición adaptable y prevención de reaparición tras retirada. |
| `scripts/ui/card_view.gd` | Dibujo de anversos/reversos sin texturas externas. |
| `tests/run_tests.gd` | Reglas, economía, estados, simulación e integración. |
| `tests/check_ui.gd` | Eventos de ratón, layout, manos largas y capturas opcionales. |
| `tests/check_resolution.gd` | Resultado, recogida, apuesta siguiente, entradas repetidas y conservación de pagos/mazo. |

No hay plugins ni autoloads. Conservar los `.gd.uid`. `.godot/` contiene cachés, registros y capturas y está excluido por `.gitignore`. El estado real de Git se registra en PROJECT_STATUS; la presencia de `.gitignore` no implica un repositorio inicializado.

El versionado autorizado por D-015 es local. GitHub se sigue en INF-T01 y requiere autorización independiente para repositorio remoto/remote/push. Nombre y correo del autor se configuran solo en este repositorio. Tras el primer commit habrá una anotación documental de su hash y verificación: no se crea otro commit únicamente para que contenga su propia referencia. Consultar PROJECT_STATUS antes de interpretar ese diff esperado como trabajo de gameplay pendiente.

## Repetir comprobaciones

Desde la raíz en PowerShell, ajustar la ruta si cambia la instalación:

```powershell
$godotExe = 'C:\Users\aleja\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
& $godotExe --headless --path . --editor --import --quit
& $godotExe --headless --path . --script res://tests/run_tests.gd
& $godotExe --headless --path . --script res://tests/check_ui.gd
& $godotExe --headless --path . --script res://tests/check_resolution.gd
```

Importar registra clases globales; hacerlo si el proyecto no se ha abierto en el editor. Las suites imprimen sus comprobaciones y salen con 0 si pasan o 1 si fallan. Revisar también errores de parseo/runtime en la salida.

Para comprobar el renderizador y generar capturas:

```powershell
& $godotExe --path . --script res://tests/check_ui.gd -- --capture
& $godotExe --path . --script res://tests/check_resolution.gd -- --capture
```

Imágenes: `.godot/preview-*.png` y `.godot/polish-*-result.png`, `*-collection.png`, `*-cleared.png`. La prueba de resolución acelera tiempos sin capturas y conserva los tiempos de presentación normales con ellas. Puede añadirse `--log-file <ruta>` antes de `--`.

Los totales dependen de la suite y del modo; consultar la evidencia de la última ejecución en [docs/VALIDATION.md](docs/VALIDATION.md). No confundir pruebas de ventana/render con pruebas en Android/iOS físicos.
