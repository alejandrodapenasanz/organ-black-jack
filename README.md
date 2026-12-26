# Organ Blackjack

Juego individual offline de blackjack quirúrgico en Godot4.7.2/GDScript, destinado a Android/iOS. Cuatro casinos, dieciséis rivales, siete familias de encuentros, taller y progresión persistente. H0–H11 COMPLETED; **H12 BLOCKED por plataformas**. GateA jugable en Windows; RC móvil y publicación pendientes de builds/pruebas físicas y aceptación. [Informe H12](docs/release/RELEASE_READINESS.md).

**Estado de esta instantánea:** incluye el desarrollo V2 del duelo contra banca común, bots y cartas especiales, además de la campaña anterior. V2 sigue IN_PROGRESS; las guías históricas siguientes describen la base aceptada y no certifican toda la interfaz nueva. [Diseño V2](docs/v2/V2_MASTER_DESIGN.md), [estado y pendientes](PROJECT_STATUS.md), [subida a GitHub y verificaciones](docs/GITHUB_UPLOAD.md). Este repositorio contiene el proyecto fuente, no un APK/IPA ni una versión móvil final.

## Orientarse y continuar

- **Agentes:** comenzar siempre por [AGENTS.md](AGENTS.md).
- **Estado, tarea activa y siguiente paso:** [PROJECT_STATUS.md](PROJECT_STATUS.md).
- **Hitos, IDs y aceptación:** [ROADMAP.md](ROADMAP.md).
- **Reglas, visión y preguntas pendientes:** [GAME_DESIGN.md](GAME_DESIGN.md).
- **Decisiones y sustituciones:** [DECISIONS.md](DECISIONS.md).
- **Cambios significativos:** [CHANGELOG.md](CHANGELOG.md).
- **Aprobaciones e instrucciones de revisión:** [docs/APPROVALS.md](docs/APPROVALS.md). H0/H1 ya cerrados; consultar antes de volver a solicitar una decisión.
- **H3 completado:** [docs/H3_PLAN.md](docs/H3_PLAN.md), arquitectura y matriz de 24 criterios verificados. APP-006/007/008 aprobadas; APP-005 rechazada. Aceptación y cierre registrados [APP-009](docs/APPROVALS.md#app-009--revisión-manual-y-cierre-de-h3).

No avanzar de hito sin autorización. `prompt_continuar.txt` contiene una instrucción breve para reanudar; los documentos y el código conservan el contexto real.

## Roadmap vigente

H0–H11 completados y aceptados. H11 World Expansion cerrado por APP-034/D-082; ocho tareas DONE. H12 con implementación técnica consolidada, bloqueado por plataformas, D-083/084; preparación y evidencia en docs/release/RELEASE_READINESS.md.

Los IDs previos permanecen; se cuenta por sección, no por prefijo. [Equivalencias históricas D-038 y vigentes D-058](docs/ROADMAP_MIGRATION.md). Diseño futuro en [ENCOUNTERS_PLAN](docs/ENCOUNTERS_PLAN.md); arquitectura y límites de la entrega en [H7_PLAN](docs/H7_PLAN.md). Dirección artística vigente: [ART_DIRECTION.md](ART_DIRECTION.md).

## Ejecutar el juego

1. Abrir `project.godot` en Godot 4.7.2 y pulsar **F5**: aparece el mapa3D. Seleccionar Taller → **ENTRAR AL TALLER** prepara cuerpo/tienda; Casino01 → **INICIAR RUN** inicia una sola run. Seleccionar por sí solo no entra. Si hay run activa guardada, se reanuda su fase exacta.
2. Iniciar run: breve presentación del rival y mesa de apuestas. Ajustar **− / +** y pulsar **REPARTIR**. Collar activa autorreparto tras comenzar el duelo; los demás encuentros esperan REPARTIR. Se muestran fichas, créditos, rival/reserva y estimación de extracción.
3. Opcional: **Apostar ojo** antes de repartir o durante tu turno libre después de ver cartas, incluso después de Pedir. Comprometerlo y **Consultar** son acciones diferentes. Antes de repartir puede retirarse la selección; después del compromiso no se cambia ni retira. Consultar revela la siguiente carta real una vez, sin consumirla.
4. **PEDIR / PLANTARSE**. Si aparece **RIESGO ×2**, decidir: aceptar roba inmediatamente una carta y una victoria ordinaria paga beneficio doble limitado por reserva; rechazar no roba ni penaliza. Naturales mantienen 3:2. No se permite otra acción mientras la oferta esté pendiente.
5. Resultado, beneficio neto y recogida: esperar. En manos ordinarias vuelve a apuestas con importe conservado/ajustado. Rival con reserva positiva inferior al mínimo obliga a apostar toda esa reserva. Cumplir el objetivo visible tras rivales 1–3 abre **CONTINUAR / EXTRAER**; jefe4 liquida y termina, sin quinto rival. Bankruptcy exige reserva cero; las otras familias muestran sus contratos propios.
6. **CONTINUAR** conserva todas las fichas y el orden del mazo; cambia rival y libera cooldowns. **EXTRAER** convierte solo beneficio neto positivo a créditos permanentes. La derrota por mínimo insuficiente no concede créditos y conserva los previos.
7. Ojo apostado: ganar conserva con cooldown; perder elimina; PUSH ordinario sortea50/50 y conservar no aplica cooldown; en la decisiva Last Organ conserva sin sorteo, manteniendo cooldown previo. No consultar no elimina el riesgo. Nueva run no repone órganos perdidos.
8. El mapa y las manos libres permiten **TALLER**, equipamiento y tienda. El maniquí usa cinco espacios reales; básicos gratis en espacios vacíos, sin habilidad ni apuesta. Solo el ojo especial tiene habilidad implementada. Durante una mano, inventario de consulta.
9. Tras derrota/extracción/victoria final, **VOLVER AL MAPA** conserva recibo, créditos y órganos restantes. Para otra run, seleccionar casino y confirmar. Fichas finales no se acumulan al nuevo capital; volver al mapa no paga otra vez.

Balance PROVISIONAL de Casino01: capital100, reservas40/100/150/200 y apuestas10–40 paso2; Casino02/03/04 tienen capital120/150/180 y máximos40/50/60. Conversión2 fichas netas por crédito, frecuencia ×2 25%. [Mediciones/configuración](docs/balance/world-progression.md). Sin compra de fichas ni premios de órganos por vencer.

Partidas anteriores se restauran como **MESA HEREDADA**. Entre manos/GAME OVER, **INICIAR RUN…** requiere confirmar abandonar sus fichas sin conversión, conservando copia, inventario, pérdidas y créditos.

Para revisión completa del mapa sin tocar tu perfil, abrir `tests/world_review.tscn`, seleccionar **WorldReview → Scenario 0**, dejar **Resume Saved** desmarcado y pulsar **F6**. [Guía H7: nueve escenarios y diez recorridos](docs/H7_REVIEW.md). La [demo H6](docs/H6_REVIEW.md) conserva sus ocho casos y navegación histórica. F5 usa perfil y mazo normales, sin controles DEV.

## Taller y tienda H4

Desde **Taller · Órganos → Catálogo y tienda**, entre manos o fuera de run sin órgano seleccionado, consulta artículos. **Elegir → Confirmar compra** descuenta una vez el precio mostrado y almacena una unidad; vuelve al taller para seleccionarla y equiparla. Comprar otra unidad requiere elegir de nuevo. **Volver → Volver** conserva apuesta/perfil. Durante el turno, Inventario permite consultar; equipo/tienda están bloqueados.

El ojo es COMMON: base 100, descuento configurado 25%, precio 75 créditos al estar descubierto y desbloqueado. Los cinco básicos son gratuitos desde espacios vacíos, sin habilidad ni venta. Solo el ojo tiene habilidad real; RARE/UNIQUE de pruebas no forman parte del catálogo normal.

La partida normal empieza con 0 créditos, separados de fichas. H6 añade obtención mediante extracción neta, utilizable en esta tienda. Para probar compras: abrir `tests/shop_review.tscn`, seleccionar **ShopReview → Scenario 0**, dejar **Resume Saved** desmarcado y ejecutar **F6**. En **Taller · Órganos → Catálogo y tienda**, pulsar **DEV · Añadir 300 créditos**. La demo es debug y usa perfiles aislados; no afecta al perfil normal y sus controles no están activos en F5. **F8 → Resume Saved → F6** reanuda el mismo caso. El recorrido de 20 pasos, los nueve casos y sus resultados están en [docs/H4_REVIEW.md](docs/H4_REVIEW.md); aceptación [APP-013](docs/APPROVALS.md#app-013--revisión-manual-y-cierre-de-h4).

## Presentación H5

La escena `scenes/visual/casino_01.tscn` se instancia en un SubViewport propio de TableUI: renderer Mobile/D3D12 conservado, escala interna 1/2 con nearest y HUD nítido fuera del mundo. `TablePresentation` observa motor/órganos y anima objetos; no liquida, extrae cartas ni cambia inventario. `SurgicalCamera` mantiene una sola transición cancelable y vuelve al encuadre general. El taller usa `AnatomicalStation`, ilustración 2D con cinco zonas interactivas, drag ratón/tacto y confirmación INSTALAR. Solo el catálogo conserva `WorkbenchPreview` para inspección 3D. `DealerAnatomy` modela rostro y continuidad de brazos/manos; `MedicalMonitor` actualiza los CRT a 10 Hz. La vista 2D anterior de las manos permanece oculta para conservar el contrato de presentación/controlador y sus pruebas; las cartas visibles son `CardVisual` 3D.

Desde mapa o mesa, **Ajustes** permite movimiento reducido, silencio, volúmenes separados de ambiente/efectos y límite30/60FPS. **Guía** ofrece14temas contextuales con progreso; **Créditos y licencias** funciona offline. Preferencias atómicas en `<ruta_del_perfil>.presentation.cfg`, sin alterar el JSON de gameplay. Escape/gesto Atrás recorre paneles o pausa la run; volver del fondo exige reanudar. El Collar mantiene su regla de abandono al cerrar el proceso. Se desactiva el dibujo del mundo oculto; mapa estático se redibuja solo al cambiar.

Para revisar H5, abrir `tests/visual_review.tscn`, seleccionar **VisualReview → Scenario 0** y pulsar F6. Los nueve escenarios y diez recorridos VIS se describen en [H5_REVIEW](docs/H5_REVIEW.md). Utiliza `.godot/h5-review`, separado tanto del perfil normal como de la demo H4. El catálogo normal sigue limitado al ojo especial y cinco básicos; esta demo histórica no recorre los cuatro casinos de producción. Esta demo conserva la mesa heredada para revisar H5; H6 usa su propia demo.

Assets y procedencia en [assets/README.md](assets/README.md); regeneración procedural con `python tools/generate_art.py`, sin paquetes externos. Los dos atlas imagegen se conservan como assets fuente y no los modifica ese generador.

## Guardado local y compatibilidad

Un perfil en `user://organ_profile.json`, guardado por operación aceptada. Solo el primer perfil recibe un ojo especial. JSON v10 para el mundo H11 (compatibilidad con esquemas anteriores) conserva encuentros/objetivo/presión/rachas/fases/conjuntos de habilidades y ofertas/cola/avisos y conserva ubicaciones desbloqueadas y perfil permanente, mano/mazo/compromiso/consulta/RNG y run: configuración congelada, reserva, fase, rival, oferta/robo obligatorio, pérdidas y recibos. Escritura temporal confirmada por renombrado y checksum; no es protección contra edición deliberada.

SaveCodec conserva compatibilidad v1–v9. H10 añade progreso y recibo de primera victoria; H11 registra configuración/progreso del mundo y restaura lobby v10 sin encuentro. H12 conserva el formato. Antes de migrar, GameController preserva copia `.v1-<sha256>.bak`, `.v2-<sha256>.bak` o `.v3-<sha256>.bak`–`.v6-<sha256>.bak`; mesa antigua pasa a LEGACY sin nueva economía. La migración comercial v1 mantiene APP-012: 0 créditos/compras, solo tipos poseídos/último órgano observables. Confirmar nueva run abandona fichas heredadas sin conversión y conserva perfil. Nada se paga o roba al decodificar.

Archivo inválido: recuperación explícita, sin regalos ni carga silenciosa de una copia antigua. **Reintentar** no crea perfil. **Crear perfil vacío… → Confirmar** conserva copia `.recovery-*`, sin especiales. Fallar escritura bloquea hasta reintentar guardar el estado ya calculado; no repite recompensas.

Pruebas/demos solo usan `.godot/` o desactivan persistencia; no leen/escriben el perfil normal. Fixtures anteriores conservan v2/v3 sin mundo. F5 restaura o migra sin reiniciar datos, concediendo solo Taller/Casino01 iniciales; no regala accesos posteriores. Run activa se reanuda; terminal abre mapa sin liquidar otra vez.

## World Hub y ubicaciones

WorldHub compone mapa/mesa/paneles sobre un único controlador/perfil. WorldMapView representa edificios físicos e iconos con cámara suave; selección abre panel contextual. WorldUnlocks usa créditos permanentes y guarda ID/pago juntos. Producción contiene Taller y cuatro casinos. Casino02/03/04 requieren completar el anterior y comprar acceso por75/150/250créditos; primeros bonus100/150/200 una sola vez, además del75 deCasino01. La demo históricaH7 conserva su catálogo de ensayo y acceso DEV por100; no define los precios actuales. [Arquitectura](docs/H7_PLAN.md), [cómo revisar](docs/H7_REVIEW.md).

`tests/check_h6_entry.gd` verifica la mesa H6 independiente y la configuración actual F5; no abre el perfil real.

## Mapa técnico

| Archivo/directorio | Responsabilidad |
| --- | --- |
| `world_hub.tscn`, `scripts/world/world_hub.gd` | Entrada F5, navegación derivada, transiciones y composición de un solo controlador/perfil. |
| `scripts/world/world_map_view.gd`, `world_marker_icon.gd` | Mundo3D, selección de edificios/iconos, cámara y áreas seguras. |
| `scripts/world/world_location.gd`, `world_catalog.gd`, `world_unlocks.gd`, `resources/world/` | Datos validados y desbloqueo único con créditos reales. |
| `tests/world_review.gd/.tscn`, `check_world_*.gd`, `run_world_tests.gd` | Demo aislada y pruebas de mapa/taller/runs/migración/desbloqueos. |
| `scenes/visual/`, `scripts/visual/` | Entorno, crupier, cámara, construcción/agrupado de mallas, cartas, órganos y presentación de solo lectura. |
| `scripts/ui/operating_theme.gd`, `organ_emblem.gd`, `workbench_preview.gd` | Tema industrial, emblemas anatómicos e inspección 3D reutilizable. |
| `scripts/ui/anatomical_station.gd`, `inventory_panel.gd` | Maniquí ilustrado 2D y entrada/confirmación sobre el equipo real. |
| `scripts/visual/dealer_anatomy.gd`, `medical_monitor.gd` | Geometría del crupier y CRT ambientales. |
| `assets/`, `tools/generate_art.py` | Texturas, cartas, fuente, marcos y audio propios; generador reproducible. |
| `tests/visual_review.gd/.tscn`, `check_visual.gd` | Demo H5 aislada, prueba de cámara/geometría/manos largas/estados físicos y reanudación, capturas. |
| `scripts/runs/`, `resources/runs/` | Configuración validada, economía exacta, flujo de run, oferta ×2 y codec v3. |
| `scripts/ui/run_panel.gd` | Inicio, introducción, riesgo, decisiones, migración y resumen industrial. |
| `tests/run_review.gd/.tscn`, `check_run_review.gd` | Ocho escenarios H6 y prueba del recorrido manual, cinco ventanas y capturas. |
| `tests/run_config_tests.gd`, `run_economy_tests.gd`, `run_run_save_tests.gd` | Configuración, conservación/flujo/riesgo y validación del snapshot H6. |
| `tests/check_runs.gd`, `check_run_recovery.gd`, `check_run_process.gd` | Integración, errores de escritura/migración y continuidad entre cuatro procesos. |
| `project.godot` | Escena principal y configuración de pantalla/renderizado. |
| `casino_table.tscn` | Raíz Node3D, CanvasLayer con la mesa y controlador. |
| `scenes/table_ui.tscn` | Controles de la mesa, cartas, apuesta, resultado y pantalla final. |
| `scripts/core/playing_card.gd` | Rango, palo, valor e identidad. |
| `scripts/core/deck.gd` | Mezcla, extracción sin reposición e inspección de siguiente carta; orden inyectable para pruebas. |
| `scripts/core/hand.gd` | Puntuación, ases, natural y sustitución técnica de cartas. |
| `scripts/core/blackjack_engine.gd` | Reglas, apuestas, saldo, estados y liquidación; RefCounted sin UI. |
| `scripts/systems/game_controller.gd` | Turnos, esperas, bloqueo de acciones y destino posterior al resultado. |
| `scripts/organs/organ_definition.gd`, `organ_instance.gd` | Datos de tipo como Resource y unidad con identidad/estado propios. |
| `scripts/organs/organ_inventory.gd`, `encounter_context.gd` | Inventario autoritativo con IDs/eventos y contexto de crupier consumido por RunSession. |
| `scripts/organs/organ_equipment.gd`, `organ_replacement_system.gd` | Compatibilidad/equipo y básicos reutilizables; reglas temporales en el controlador. |
| `scripts/systems/player_profile.gd`, `save_codec.gd`, `save_store.gd` | Perfil compartido, snapshots validados v1/v2/v3/v4, migración y almacenamiento local. |
| `scripts/ui/inventory_panel.gd`, `shop_panel.gd` | Taller/inventario y catálogo/tienda, navegación y confirmación; sin creación directa de unidades. |
| `scripts/organs/organ_catalog.gd`, `catalog_progress.gd` | Definiciones y progreso de tipos separados de unidades físicas. |
| `scripts/shop/organ_shop.gd`, `shop_pricing.gd`, `resources/shop_pricing.tres` | Validación/confirmación única de compras y política configurable de precio. |
| `tests/run_shop_tests.gd`, `check_shop.gd` | Modelos comerciales y UI/integración/recuperación con perfiles aislados. |
| `tests/shop_review.gd/.tscn`, `check_shop_review.gd` | Nueve casos F6 H4, recorrido completo y reanudación; suite del recorrido manual. |
| `tests/check_shop_process.gd`, `tests/fixtures/h3_profile_v1.json` | Compra/pérdida/básico/recompra entre cuatro procesos y migración de archivo H3 auténtico. |
| `scripts/organs/organ_wager_system.gd` | Selección, compromiso por mano y resolución única con RNG independiente para PUSH. |
| `scripts/organs/organ_ability_system.gd` | Consulta real del ojo, límite de uso y validación de turno/bloqueo. |
| `resources/organs/cybernetic_eye.tres` | Datos del único especial funcional: COMMON, base 100 créditos, habilidad peek real. |
| `scenes/organ_panel.tscn`, `scripts/ui/organ_panel.gd` | Icono, controles, estados, riesgos y feedback del ojo. |
| `scripts/ui/table_ui.gd` | Tema, presentación de datos, intención del usuario y animación de resultado/recogida. |
| `scripts/ui/hand_view.gd` | Entrada de cartas, disposición adaptable y prevención de reaparición tras retirada. |
| `scripts/ui/card_view.gd` | Vista 2D anterior, ahora oculta; conserva las pruebas y evita dibujar con tamaño cero. |
| `tests/run_tests.gd` | Reglas, economía, estados, simulación e integración. |
| `tests/check_ui.gd` | Eventos de ratón, layout, manos largas y capturas opcionales. |
| `tests/check_resolution.gd` | Resultado, recogida, apuesta siguiente, entradas repetidas y conservación de pagos/mazo. |
| `tests/run_organ_tests.gd` | Matriz H2-01–20, usos/naturales, RNG, identidad, casos inválidos y compromiso durante turno H2-T07. |
| `tests/check_organs.gd` | Integración con ratón, 14 escenarios (cinco con apuesta durante turno), tamaños de ventana, capturas y smoke de escena de revisión. |
| `tests/organ_review.tscn`, `tests/organ_review.gd` | Escena F6 exclusiva de desarrollo con nueve casos deterministas para revisión manual. |
| `tests/run_inventory_tests.gd`, `run_save_tests.gd` | Propiedad, compatibilidad, básicos, snapshots, invariantes y almacenamiento inválido. |
| `tests/check_inventory.gd`, `check_save_process.gd` | Integración UI/guardado y continuidad en procesos distintos, usando perfiles aislados. |
| `tests/inventory_review.tscn`, `inventory_review.gd`, `check_inventory_review.gd` | Ocho casos F6 de H3, reanudación de perfiles de prueba y suite que comprueba los recorridos. |

No hay plugins ni autoloads. Conservar los `.gd.uid`. `.godot/` contiene cachés, registros y capturas y está excluido por `.gitignore`. El estado real de Git se registra en PROJECT_STATUS; la presencia de `.gitignore` no implica un repositorio inicializado.

El versionado local inicial corresponde a D-015. La subida del estado actual a GitHub está autorizada por D-091/APP-041 en INF-T01: [alejandrodapenasanz/organ-black-jack](https://github.com/alejandrodapenasanz/organ-black-jack), público, rama `master`. Se conserva el historial y se excluye `.godot/` y las credenciales. Para abrir una copia, clonar el repositorio e importar `project.godot` con Godot 4.7.2; el editor regenerará la caché. Consultar [el registro de subida](docs/GITHUB_UPLOAD.md) y PROJECT_STATUS para la evidencia efectiva de publicación.

## Repetir comprobaciones

Desde la raíz en PowerShell, ajustar la ruta si cambia la instalación:

```powershell
$godotExe = 'C:\Users\aleja\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
& $godotExe --headless --path . --editor --import --quit
& $godotExe --headless --path . --script res://tests/run_tests.gd
& $godotExe --path . --script res://tests/check_dealer_visual.gd -- --capture
& $godotExe --headless --path . --script res://tests/check_visual.gd
& $godotExe --headless --path . --script res://tests/check_ui.gd
& $godotExe --headless --path . --script res://tests/check_resolution.gd
& $godotExe --headless --path . --script res://tests/run_organ_tests.gd
& $godotExe --headless --path . --script res://tests/check_organs.gd
& $godotExe --headless --path . --script res://tests/run_inventory_tests.gd
& $godotExe --headless --path . --script res://tests/run_save_tests.gd
& $godotExe --headless --path . --script res://tests/run_shop_tests.gd
& $godotExe --headless --path . --script res://tests/check_shop.gd
& $godotExe --headless --path . --script res://tests/check_shop_review.gd
& $godotExe --headless --path . --script res://tests/check_shop_process.gd -- --prepare
& $godotExe --headless --path . --script res://tests/check_shop_process.gd -- --resume
& $godotExe --headless --path . --script res://tests/check_shop_process.gd -- --repurchase
& $godotExe --headless --path . --script res://tests/check_shop_process.gd -- --verify
& $godotExe --headless --path . --script res://tests/check_inventory.gd
& $godotExe --headless --path . --script res://tests/check_inventory_review.gd
& $godotExe --headless --path . --script res://tests/check_save_process.gd -- --prepare
& $godotExe --headless --path . --script res://tests/check_save_process.gd -- --resume
& $godotExe --headless --path . --script res://tests/check_save_process.gd -- --verify
```

Importar registra clases globales; hacerlo si el proyecto no se ha abierto en el editor. Las suites imprimen sus comprobaciones y salen con 0 si pasan o 1 si fallan. Revisar también errores de parseo/runtime en la salida.

Para comprobar el renderizador y generar capturas:

```powershell
& $godotExe --path . --script res://tests/check_ui.gd -- --capture
& $godotExe --path . --script res://tests/check_resolution.gd -- --capture
& $godotExe --path . --script res://tests/check_organs.gd -- --capture
& $godotExe --path . --script res://tests/check_inventory.gd -- --capture
& $godotExe --path . --script res://tests/check_inventory_review.gd -- --capture
& $godotExe --path . --script res://tests/check_shop.gd -- --capture
& $godotExe --path . --script res://tests/check_shop_review.gd -- --capture
```

Imágenes: `.godot/preview-*.png`, `.godot/polish-*-result.png`, `*-collection.png`, `*-cleared.png` , `.godot/h2-t07-*.png` y `.godot/h3-*.png`, `.godot/h4-*.png`. Las pruebas de resolución/órganos aceleran tiempos sin capturas y conservan los tiempos de presentación normales con ellas. Puede añadirse `--log-file <ruta>` antes de `--`.

Los totales dependen de la suite y del modo; consultar la evidencia de la última ejecución en [docs/VALIDATION.md](docs/VALIDATION.md). No confundir pruebas de ventana/render con pruebas en Android/iOS físicos.

## Revisión manual de H2

En Godot, abrir `tests/organ_review.tscn`, seleccionar el nodo raíz **OrganReview** y escoger **Scenario** en el Inspector. Pulsar **F6** para ejecutar ese caso. Detener con **F8** antes de cambiarlo. Son fixtures de desarrollo: mazo completo conocido y semilla independiente de PUSH; F5 conserva la escena normal y su aleatoriedad.

Los resultados por caso y aceptación histórica están en [APP-004](docs/APPROVALS.md#app-004--revisión-manual-y-cierre-de-h2). Para probar la corrección H2-T07, empezar por **Consulta y victoria**: **Repartir → Apostar ojo → Consultar (4 ♣) → Pedir → Plantarse**. El saldo termina en 120, el ojo entra en cooldown y, tras recoger, se vuelve a apuestas sin seleccionar órgano. **DEV →** lo libera. También se conserva Apostar ojo → Repartir. Para comprobar la apuesta tras Pedir, reiniciar el caso: Repartir → Pedir (total 20) → esperar la animación → Apostar ojo → Plantarse; el ojo sigue en riesgo aunque no se consulte.

H2 conserva el cierre APP-004/D-028 del 2026-10-19; la corrección posterior H2-T07/D-029 está implementada, documentada y verificada en V-012. H3 está implementado y verificado técnicamente en V-014–017, COMPLETED por APP-009/D-037. H4 COMPLETED por APP-013/D-043, taller/tienda y revisión final verificados V-020–023; H5 COMPLETED, APP-016/D-053; H6 implementa runs y ×2 y está cerrado por APP-020/D-063; H7 cerrado por APP-021/D-065, H8 ampliado D-067 y cerrado por APP-023/D-068; H9 cerrado APP-027/D-073; H10 cerrado APP-031/D-078; H11 COMPLETED por APP-034/D-082; H12 sin iniciar. No hay habilidad de cerebro; móvil físico pendiente en H12.

Las cuatro fases de check_shop_process deben ejecutarse en el orden indicado, cada una en un proceso distinto; guardan en `.godot/h4-process/`. La procedencia del fixture v1 se documenta en [tests/fixtures/README.md](tests/fixtures/README.md). No lanzar fases de procesos en paralelo.

Las tres fases de check_save_process se ejecutan en procesos separados y en ese orden; guardan exclusivamente en `.godot/h3-process/`. check_inventory cubre UI real, múltiples equipados, fases de reanudación, GAME_OVER y recuperación explícita. H3 está cerrado por aceptación expresa APP-009/D-037; estas suites conservan su evidencia técnica.

## Revisión manual de H3

Abrir `tests/inventory_review.tscn`, seleccionar **InventoryReview → Scenario**, dejar **Resume Saved** desmarcado y pulsar **F6**. Ocho casos: inventario/equipo múltiple, consulta con 15/victoria, derrota/básico, ambos PUSH, GAME OVER, archivo inválido y blackjack sin órganos. Los pasos y saldos esperados están en [APP-009](docs/APPROVALS.md#app-009--revisión-manual-y-cierre-de-h3).

Para comprobar persistencia: **F8 → marcar Resume Saved → F6**, sin cambiar Scenario. Reanuda ese caso con cartas, consulta, compromiso, saldo y pérdidas conservados. Desmarcarlo reinicia deliberadamente el fixture. Los casos guardan solo en `.godot/h3-review/case-N.json`; no usan tu perfil normal. El caso 0 no guarda y utiliza cuatro especiales de prueba sin habilidad para visualizar los cinco espacios; no añade esos especiales al juego.

## Comprobaciones H6

Después de importar, con `$godotExe` definido como arriba:

```powershell
& $godotExe --headless --path . --script res://tests/run_config_tests.gd
& $godotExe --headless --path . --script res://tests/run_economy_tests.gd
& $godotExe --headless --path . --script res://tests/run_run_save_tests.gd
& $godotExe --headless --path . --script res://tests/check_runs.gd
& $godotExe --headless --path . --script res://tests/check_run_recovery.gd
& $godotExe --headless --path . --script res://tests/check_run_process.gd -- --prepare
& $godotExe --headless --path . --script res://tests/check_run_process.gd -- --accept
& $godotExe --headless --path . --script res://tests/check_run_process.gd -- --extract
& $godotExe --headless --path . --script res://tests/check_run_process.gd -- --verify
& $godotExe --headless --path . --script res://tests/check_run_review.gd
& $godotExe --path . --script res://tests/check_runs.gd
& $godotExe --path . --script res://tests/check_run_review.gd
```

Las cuatro fases de `check_run_process` se ejecutan en ese orden, en procesos separados; no lanzarlas en paralelo. Perfil `.godot/h6-process`, conversión 100 créditos por ficha **solo en ese fixture** para comprobar compra con créditos extraídos. Demo H6 y partida normal conservan la tasa provisional 2 fichas por crédito. Las suites renderizadas H6 guardan capturas automáticamente; [V-040](docs/VALIDATION.md#v-040--h6-integración-demo-y-regresión) registra resultados reales y límites.

## Pruebas focales H7

Usar el ejecutable `$godotExe` definido arriba, desde la raíz:

```powershell
& $godotExe --headless --path . --script res://tests/run_world_tests.gd
& $godotExe --headless --path . --script res://tests/check_world_map.gd
& $godotExe --headless --path . --script res://tests/check_world_hub.gd
& $godotExe --headless --path . --script res://tests/check_world_navigation.gd
& $godotExe --headless --path . --script res://tests/check_world_recovery.gd
& $godotExe --headless --path . --script res://tests/check_world_review.gd
& $godotExe --headless --path . --script res://tests/check_h6_entry.gd
foreach ($stage in @('prepare','shop','start','accept','extract','loss','verify')) {
    & $godotExe --headless --path . --script res://tests/check_world_process.gd -- "--$stage"
    if ($LASTEXITCODE -ne 0) { throw "Falló la etapa $stage" }
}
```

Omitir `--headless` en las suites de mapa/hub/navegación/revisión produce capturas reales. Perfiles exclusivamente `.godot/`. No es necesario repetir todo por cambios documentales; resultados/versiones/límites en V-048/049.

## H8 Encounter Engine

Abrir `tests/encounter_review.tscn`, seleccionar Scenario2, Resume Saved desmarcado y F6. [Guía actual H8X-01–12, capturas y límites](docs/H8_REVIEW.md), [arquitectura](docs/H8_PLAN.md), [esquema vigente](docs/architecture/encounter-config-schema.md), [matriz de pruebas](docs/testing/H8_TEST_PLAN.md). Scenario0 conserva mapa/bancarrota normal y Scenario1 el laboratorio anterior. APP-022 quedó CHANGES_REQUESTED; la entrega ampliada fue aceptada y cerrada por APP-023/D-068. H9 autorizado posteriormente D-069; revisión de familias en el apartado siguiente.

La base H8 usa presión universal0–100 con rachas aprobadas, barra/delta y avisos; H10 configura las habilidades/ofertas de producción descritas abajo. La demo2 configura umbrales10/30, retornos explícitos, dos habilidades y dos ofertas de ensayo. Mismos mazo, inventario, perfil y liquidador; no otro motor.

Suites nuevas: `run_pressure_rules_tests`, `run_encounter_queue_tests`, `run_transition_rules_tests`, `run_ability_set_tests`, `run_pipeline_rules_tests`, `run_h8_integrity_tests` y `check_pressure_presentation`. Ejecutar con `--headless --path . --script res://tests/<suite>.gd`; omitir `--headless` para las capturas de la última. Los comandos/resultados completos y limitaciones están en VALIDATION. El escenario y los procesos de prueba usan `.godot/`, nunca el perfil normal.


## H9: siete familias configurables

Bankruptcy, Forced Wager, Price of Freedom, Hand Countdown, Dismantlement, Last Organ y El Collar reutilizan blackjack/economía/órganos y el Encounter Engine. El Collar añade reloj60/5/2, pausa y abandono aprobados; los otros modos conservan reparto manual. SaveCodec8 migra1–7; no inventa otra cartera ni regala objetos. La base H9 conservaba los rivales Bankruptcy. F5 ahora carga Casino01 H10; partidas previas retienen su configuración guardada.

Abrir `tests/family_review.tscn`, elegir FamilyReview → Scenario0–6, Resume Saved desmarcado y F6. [Diez recorridos H9](docs/H9_REVIEW.md), [especificación](docs/milestones/H9_ENCOUNTER_FAMILIES.md), [arquitectura](docs/architecture/encounter-families.md), [matriz](docs/testing/H9_TEST_PLAN.md). La demo usa `.godot/h9-review`, aislada del perfil real. DEV prepara cartas explícitas de ensayo; nunca cambia probabilidades de producción.

Verificación reproducible (variable `$godotExe` anterior), ejecutar secuencialmente:

```powershell
python tools/validate_h9.py --godot $godotExe --mode headless
python tools/validate_h9.py --godot $godotExe --mode rendered
```

Runner opcional con Python estándar; scripts individuales siguen funcionando con `--headless --path . --script res://tests/<suite>.gd`. Logs/manifiestos/capturas en `.godot/`, excluidos de Git. El runner rechaza errores de script aunque el proceso termine con0. Suites nuevas `run_h9_*`, `check_h9_families`, `check_h9_collar`, `check_h9_process`; estado/resultados reales en PROJECT_STATUS y VALIDATION. Sin dispositivo móvil físico ni cierre inferido de aprobar reglas.

## H10: Casino 01 completo

F5→Casino01 desde mapa: Celador/Bankruptcy, Recaudador/Forced Wager, Carnicero/Dismantlement y Cirujano/Last Organ. Recursos en `resources/casino_01/`; `resources/runs/casino_01.tres` conserva configuración H6 para compatibilidad. Capital100 fichas, extracción2:1 sobre beneficio neto; bonus75 permanente solo primera victoria del jefe, sin desbloqueos futuros. Antes del jefe hace falta el ojo especial equipado real; puede extraerse si falta. Balance provisional.

F6 en `tests/casino_review.tscn`: mismo casino con perfil aislado y herramientas DEV de cartas, sin tocar el perfil real. [Diseño](docs/game-design/casino-01.md), [implementación/archivos](docs/milestones/H10_CASINO_01.md), [flujo](docs/architecture/casino-01-run-flow.md), [revisión y pruebas](docs/testing/H10_TEST_PLAN.md). Arte nativo propio, audio sintetizado provisional; límites y aceptación separados de las pruebas.

```powershell
python tools/validate_h10.py --godot $godotExe --mode headless
python tools/validate_h10.py --godot $godotExe --mode rendered
```

Incluye regresión H0–H9, cuatro procesos adicionales del jefe y64 runs medidas. Ejecutar modos secuencialmente. Logs/manifiestos/capturas en `.godot/`; `--only` repite suites afectadas. Estado de cierre y resultados en PROJECT_STATUS/docs/VALIDATION.

## World Expansion H11

Mapa inicial: taller yCasino01 gratis; Casino02/03/04 requieren completar el anterior y comprar acceso una vez. [Reglas y casinos](docs/game-design/world-expansion.md), [arquitectura](docs/architecture/world-locations.md), [mediciones](docs/balance/world-progression.md), [pruebas y revisión aislada](docs/testing/H11_TEST_PLAN.md). Ejecutar `python tools/validate_h11.py --godot <consola Godot> --mode headless` y luego `--mode rendered`; perfiles en `.godot/`. No ejecutar ambos simultáneamente.

## Validación y exportación H12

```powershell
$godotExe = 'RUTA_AL_CONSOLE_GODOT_4.7.2'
python tools/validate_h12.py --godot $godotExe --mode headless
python tools/validate_h12.py --godot $godotExe --mode rendered
python tools/audit_h12.py
python tools/release_preflight.py --platform android --godot $godotExe
python tools/release_preflight.py --platform ios --godot $godotExe
```

Ejecutar modos secuencialmente. Logs/manifiestos en `.godot`, nunca en Git. Preflight salida2 significa prerrequisitos ausentes, no build válida. [QA](docs/testing/H12_TEST_PLAN.md), [balance](docs/balance/H12_BALANCE_REPORT.md), [rendimiento medido](docs/performance/MOBILE_PERFORMANCE.md), [UX/accesibilidad](docs/ui/H12_UX_POLISH.md), [Android](docs/release/ANDROID_RELEASE.md), [iOS](docs/release/IOS_RELEASE.md). No cambiar nombre interno de aplicación sin plan de migración de `user://`.

Branding fuente en `assets/branding/organ_blackjack.svg`; rasterizar variantes con `Godot --headless --path . --script res://tools/generate_release_icons.gd`. Icono aceptado para v1.0 por APP-035/D-084; validación del launcher físico pendiente. Procedencia en [inventario](docs/art/FINAL_ASSET_INVENTORY.md).
