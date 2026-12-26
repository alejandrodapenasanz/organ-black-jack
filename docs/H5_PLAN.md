# H5 — Plan de ejecución y auditoría

**Documento de la base anterior V-025–027.** APP-014 recibió cambios solicitados. La entrega D-050 está en [H5_REFINEMENT](H5_REFINEMENT.md), V-030; APP-015 recibió CHANGES_REQUESTED. La entrega vigente D-051/D-052 está en [H5_CORRECTIONS](H5_CORRECTIONS.md), V-031–035, cierre V-036 y APP-016 APPROVED/D-053. H5 COMPLETED; H6 sin iniciar. Las afirmaciones de archivos intactos de esta base no incluyen la integración visual posterior de GameController.

Inicio 2026-10-22, encargo completo del usuario y referencia recibida. H4 aprobado APP-013/D-043, sin dependencias pendientes. Baseline .godot/h5-before.json: 107 fuentes H4 intactas; mismo único commit local y cambios anteriores preservados. Sin commit autorizado.

## Diagnóstico previo
casino_table.tscn contiene Node3D, CanvasLayer/TableUI y GameController; no hay mundo/cámara/luces/modelos. Cartas 2D CardView/HandView, UI de VBox/PanelContainer. Sistemas core, órganos, inventario/equipo, tienda y SaveCodec v2/SaveStore funcionan y se reutilizan.
Reconstruir representación visual, no reglas: mundo 3D, crupier, cámara, cartas/fichas/órgano, HUD y presentación de H4. Riesgos: carreras de tween/reanudar, ocultación indebida de carta, desbordamiento en móvil, doble liquidación o guardado accidental desde vistas. Presentación solo consume modelos; controlador mantiene secuencia y esperas.

## Fases y tareas permanentes
| Fase | IDs | Unidad y comprobación |
| --- | --- | --- |
| A | H5-T11/12/13 | Dirección, estructura 3D/HUD, cámara y renderer conservado; importar y capturar composición. |
| B | H5-T12/13 | Sala, mesa, lámpara, CRT, bandejas, maquinaria y materiales trabajados; comparar encuadre. |
| C | H5-T14 | Cirujano low-poly propio con rostro/prótesis/uniforme y movimientos; inspección de silueta. |
| D | H5-T16/17 | Cartas físicas, fichas, ojo y animaciones; validar identidad/oculta/recogida y mazo inmutable. |
| E | H5-T15 | HUD industrial y adaptación vertical; estados y acciones intactos. |
| F | H5-T15 | Taller/tienda/inventario/catálogo coherentes, navegación y transacciones preservadas. |
| G | H5-T17/18 | Audio, pulido, regresión H0–H4, capturas/revisión fidelidad, solicitud concreta de aceptación. |

Fases internas, no hitos nuevos. T11–18 se activaron antes de sus cambios. A–G implementadas y verificadas técnicamente V-025–027; H5 READY_FOR_REVIEW, APP-014 presentada entonces, posteriormente CHANGES_REQUESTED. Detalle en PROJECT_STATUS. Decisiones D-044–049 registran lo aprobado, sin aprobación artística implícita. Referencia observada en chat y contrastada con capturas; diferencias en H5_REVIEW. La aceptación de fidelidad sigue siendo del diseñador.

## Contrato visual
Casino01 contiene entorno y crupier; TablePresentation recibe snapshots de solo lectura de BlackjackEngine/OrganWagerSystem/Ability. Sin llamadas a pagos, mazo, inventario o compras desde mundo/cámara/audio. TableUI conserva controles/señales; espera retirada física antes de permitir siguiente apuesta. Cámara cancelable y retorno seguro independiente de resultado económico.
Assets propios generados con herramientas locales y atlas imagegen; licencias/procedencia explícitas. Códigos UID conservados. Cambiar diseño de pantalla no cambia SaveCodec v2 ni los datos H4.

## Verificación
Tras cada incremento: importación Godot real, prueba específica y captura cuando proceda. Después integración: suites H1–H4 afectadas y pruebas nuevas de mundo 3D, cámara, cartas físicas, recuperación y tamaños; no repetir modelos intactos sin motivo. Registrar versión, entorno, comandos, fallos/correcciones, imágenes y diferencias de fidelidad. No presentar compilación como validación visual ni Windows como móvil físico.


## Trazabilidad de entrega

| ID | Archivos/evidencia técnica | Aceptación restante |
| --- | --- | --- |
| H5-T11 | ART_DIRECTION, assets/README, D-044–049, diagnóstico inicial y comparación H5_REVIEW | Dirección aplicada/fidelidad del resultado |
| H5-T12 | CasinoEnvironment, SurgicalCamera, TableUI; encuadre/cámara/reducción y cinco tamaños en check_visual | Encaje visual y comodidad |
| H5-T13 | SurgicalMesh, casino_01, dos atlas, luz/CRT/bandejas; render y agrupado geométrico comprobados | Atmósfera/materiales |
| H5-T14 | DealerVisual/dealer, texturas de cirujano, idle/reparto/reacción; capturas | Calidad representativa del crupier |
| H5-T15 | OperatingTheme, TableUI, InventoryPanel, ShopPanel, OrganEmblem, WorkbenchPreview; check_ui/check_shop/H3/H4 review | Lenguaje visual y lectura |
| H5-T16 | CardVisual, OrganVisual, TablePresentation; identidad/oculta/once cartas/órganos/PUSH/reanudación | Lectura y presencia física |
| H5-T17 | Tweens, cámara, audios propios, ajustes; retirada/silencio/resultado neto y regresión | Ritmo y escucha subjetiva |
| H5-T18 | check_visual, visual_review, suites heredadas, VALIDATION y H5_REVIEW | Revisión manual y cierre expreso |

No se han cambiado los 49 archivos protegidos de modelos/controlador/recursos/escena principal/configuración respecto al inicio H5. La presentación física no guarda ni liquida; las preferencias visuales están separadas. Las vistas 2D previas se mantienen ocultas para conservar contratos y cobertura histórica. No se añaden servicios, plugins, autoloads ni mecánicas H6/H7.

## Archivos de la entrega H5

Comparación contra el baseline anterior a H5, no contra el único commit de H1 que también muestra cambios anteriores H2–H4:

- Modificados: scripts/ui/table_ui.gd, card_view.gd, inventory_panel.gd y shop_panel.gd; tests/check_shop.gd; .gitignore (caché Python).
- Nuevos scripts/visual: surgical_mesh.gd, casino_environment.gd, dealer_visual.gd, surgical_camera.gd, card_visual.gd, organ_visual.gd y table_presentation.gd, con sus UID.
- Nuevos scripts/ui: operating_theme.gd, organ_emblem.gd y workbench_preview.gd, con UID.
- Nuevas escenas: scenes/visual/casino_01.tscn, scenes/visual/dealer.tscn y tests/visual_review.tscn. casino_table.tscn y scenes/table_ui.tscn conservan su contenido H4; TableUI instala la presentación mediante composición.
- Pruebas/demo nuevas: tests/preview_casino.gd, check_visual_preview.gd, check_visual.gd y visual_review.gd, con UID.
- Assets nuevos: dos atlas, 53 texturas de cartas, fuente, CRT, tres marcos, cinco WAV y sus importadores; generador tools/generate_art.py y procedencia en assets/README.md.
- Seguimiento/diseño: PROJECT_STATUS, ROADMAP, GAME_DESIGN, DECISIONS, README, CHANGELOG, ART_DIRECTION y docs/VALIDATION, APPROVALS, H5_PLAN, H5_REVIEW.

No se modifican en H5 los 43 UID anteriores. Capturas, logs, scripts de auditoría y perfiles temporales están en .godot y no se versionan. Los modelos/sonidos representan datos H4; no incorporan nuevas mecánicas.
