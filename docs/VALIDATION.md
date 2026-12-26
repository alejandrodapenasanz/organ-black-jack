# Evidencia de validación

**Equivalencia de referencias futuras (D-038):** las evidencias V-001–V-018 siguientes conservan texto/numeración y significado históricos. Antiguo H5 → H6, H6 → H7, H7 → H8 (primera entrega visual adelantada a H5), H8 → H9. [Mapa vigente](ROADMAP_MIGRATION.md); no atribuir pruebas nuevas a esta reorganización.

## V-059 — H8-T15: condiciones y cola determinista

2026-10-25,Godot4.7.2 Windows headless. Importación h8x-queue-import sin errores. `--headless --path . --script res://tests/run_encounter_queue_tests.gd --log-file .godot/h8x-t15-queue.log`:20comprobaciones,0fallos/avisos finales. AND/OR/eventos puntuales, prioridad/cruces múltiples, cancelación sin consumir, rearme, no duplicados, marcas compartidas/descubrimiento al presentar, reversibilidad, fin, snapshot y candidato emitido único. Primera prueba omitía notificar la bajada al modelo; fixture corregido. Array tipado recursivo retenía script; sustituido por Resource con validación de tipo/ciclos, salida limpia.

T15 VERIFIED como componente autónomo; integración con EC/pipeline/UI y validación ampliada de persistencia corresponde a T16–18. No se afirma que el juego ya presente la cola. No nueva revisión visual ni perfil real. Pequeña validación de orden restaurado posterior se comprobará junto a siguiente unidad.

## V-058 — H8-T14: presión definitiva y rachas

2026-10-25,Godot4.7.2 Windows headless. Importación h8x-pressure-import salida0. `--headless --path . --script res://tests/<suite>.gd --log-file .godot/h8x-t14-<suite>.log`: run_pressure_rules_tests37,run_encounter_tests65,run_run_save_tests133,run_economy_tests1006;1241comprobaciones,0fallos finales/logs limpios. Primer fixture violaba reservas crecientes H6 y dejó run sin iniciar; corregido el fixture y repetida suite afectada.

Victoria/natural/racha2/3+,PUSHentrevictorias,derrota/naturalrival/órgano,clamp/deltaefectivo/ausencia de doble fuente,save/load/guardado v5 sin regalos. Fórmula aplicada tras liquidación del órgano/recibo antes de presentación. v6 añade metadatos de presión; copia previa y versiones antiguas compatibles. Sin visual nueva; cola/descubrimiento/retornos/conjuntos quedan T15–18. No perfil real. T14 VERIFIED,T15 IN_PROGRESS.

## V-057 — Auditoría y contratos de ampliación H8

2026-10-25. Encargo definitivo D-067 leído completo; AGENTS/estado/roadmap/diseño/aprobaciones y fuentes de blackjack, economía, órganos, runs, guardado, encuentros y presentación contrastados. HEAD único ab66892, sin remoto. Baseline .godot/h8-expansion-before.json idéntico a h8-ready-final.json. `python .godot/h8_expand_audit.py` verifica conservación de fuentes antes de implementar; sin nuevas suites de gameplay (código aún intacto).

T13 VERIFIED. Discrepancias: fórmula automática/rachas ausentes; consumo/descubrimiento de umbral prematuro, sin rearme/cola; límite8fases y prohibición de retorno; habilidad/oferta singular; indicador soloDEV y marcas reveladas; no arbitraje único/condiciones compuestas. Contratos y secuencia en docs/architecture/encounter-engine.md, reglas definitivas en docs/game-design/pressure-system.md. D-067 resuelve fórmula y sustituye restricciones de prototipo, APP-022 CHANGES_REQUESTED.111tareas; Q-H8-02 resuelta; H9/H10 no iniciados. T14 IN_PROGRESS.

## V-056 — H8-F: integración, regresión y revisión

2026-10-25. Godot4.7.2.stable.official.ed1daf0bf, Windows. Headless y render Mobile/D3D12 RTX4050; no móvil físico. Perfiles de prueba exclusivamente .godot o persistencia desactivada. El perfil personal no se abre. Importación final `--headless --path . --editor --import --quit --log-file .godot/h8-final-import.log`: salida0, sin errores.

Comando de modelo/UI headless: ejecutable de README con `--headless --path . --script res://tests/<suite>.gd --log-file .godot/h8-f-<suite>.log`. Todas las siguientes salidas0/logs sin errores ni avisos finales:

| Suite | Comprobaciones |
| --- | ---: |
| run_tests |5409|
| run_economy_tests / run_config_tests |1006 /26|
| run_organ_tests / run_inventory_tests |670 /108|
| run_save_tests / run_shop_tests / run_world_tests |619 /80 /27|
| run_encounter_tests / run_pressure_tests / run_phase_tests / run_offer_tests |65 /20 /48 /65|
| run_run_save_tests / check_encounter_recovery |133 /11|
| check_ui / check_resolution / check_organs |88 /836 /1406|
| check_inventory / check_shop / check_runs |116 /143 /75|
| check_run_recovery / check_world_hub / check_world_navigation / check_world_recovery |39 /114 /20 /47|
| check_h6_entry |22|
| check_encounter_process: prepare / accept / deal / resolve / verify |4 /4 /6 /5 /4|

Total11216 headless,0 fallos finales. Los cinco pasos `check_encounter_process` usan `-- --<paso>` en ese orden y en procesos independientes; fase/oferta visible, reserva, turno real y resultado persistidos sin replay. No sumar dos veces suites repetidas durante corrección. V-052–055 conservan evidencia incremental separada.

Render real, mismo ejecutable sin `--headless`, ventanas ocultas mediante Start-Process. Logs `.godot/h8-f-<suite>-render.log`: check_encounter_review58, check_world_review80, check_world_hub126, check_run_review100. Total364,0 fallos finales. Cinco ventanas360×640,390×844,450×800,600×960,720×1280; nueve PNG H8 y capturas de las suites H6/H7. El render previo h8-f-render58 se conserva sin sumarlo de nuevo. [Capturas y pasos](H8_REVIEW.md#evidencia-real-disponible).

Inspección visual de mesa/presión, fase/habilidad, oferta360×640 y mesa recogida; recibo final450/175 y tienda100. Regresión cuatro rivales, extracción, derrota, órganos, créditos, taller/hub y reanudación. Datos ocultos/mazo/pagos no se modifican por la presentación. Eventos simulados de UI no equivalen a tacto físico. Sin evaluación nueva de audio ni rendimiento móvil.

Incidencias resueltas: botón DEV tapaba dial (recolocado); comprobador UI usaba Hand.size inexistente (corregido a cards().size y arrays visuales reales); check_h6_entry esperaba v4 para run con encuentro (fixture v4 explícito, migración v5 verificada); snapshot nativo de fase contenía StringName (normalizado a String, recuperación nativa válida); endurecido rechazo de umbrales olvidados y oferta en fase incompatible. Reejecuciones relevantes limpias; no se ocultan fallos iniciales. No cambios en resultados económicos esperados.

Auditoría `python .godot/h8_ready_audit.py`: fuentes previas/UID/AGENTS/prompt/arte preservados salvo adaptación H8 identificada;105 tareas,68DONE/74verificadas/37pendientes,66decisiones,22aprobaciones,26preguntas/15OPEN; enlaces y Git comprobados. Manifiesto final `.godot/h8-ready-final.json`; resumen de logs `.godot/h8-final-tests.json`. H8 READY_FOR_REVIEW,APP-022 pendiente, H9 NOT_STARTED. No commit/push/publicación. Aceptación del propietario aún no recibida.

## V-055 — H8-E: oferta opcional y mano decisiva DEV

2026-10-25. Godot4.7.2 Windows headless, importación h8-e-import salida0. Comandos V-053 prefijo h8-e: run_offer_tests65, run_phase_tests48, run_run_save_tests133;246 comprobaciones,0 fallos ni errores/avisos. Perfil DEV aislado, ningún guardado del propietario.

Oferta manual en fase2/presión30, tres marcadores de ensayo, reserva1; WIN/natural devuelve1+bonus1, LOSE consume1, PUSH devuelve1. Rechazo gratis; cancelación solo antes de repartir devuelve reserva; no repetición por crupier. Valores PROVISIONAL explícitos, sin efectos sobre fichas/créditos/órganos. Aceptar no reparte ni selecciona órganos; vincula la siguiente mano al BlackjackEngine existente. Se prueban validación/duplicados/reinicio y snapshots corruptos; restauración no resuelve de nuevo. T11 VERIFIED; modal y HUD pendientes de pruebas renderizadas T12.

## V-054 — H8-D: fases/habilidad y eventos ordenados

2026-10-25, Godot4.7.2 Windows headless. Importación h8-d-import salida0. Mismos comandos V-053 con prefijo de log h8-d: run_phase_tests48, run_pressure_tests20, run_encounter_tests65, run_run_save_tests133;266 comprobaciones,0 fallos finales ni avisos/fugas.

Primera ejecución detectó un método inexistente del fixture (corregido usando RunFixtures.settle) y referencias circulares de lambdas de habilidad (sustituidas por métodos conectados). Reejecución limpia. Transiciones dirigidas válidas/invalidas/repetidas/cíclicas; fases congeladas, duración por mano confirmada/cooldown/activación/desactivación/cierre y snapshots corruptos; eventos derivados salen en orden mediante cola. Ningún pago/mazo modificado. HUD D pendiente de render final, no nueva aceptación visual atribuida.

H8-T10 VERIFIED; T11 IN_PROGRESS. Coste10/duración2/cooldown1 y requisito30 son valores provisionales del laboratorio, no habilidades definitivas.

## V-053 — H8-C: presión y HUD

2026-10-25. Godot4.7.2, Windows, mismo ejecutable README. Importación headless salida0. `--headless --path . --script res://tests/<suite>.gd --log-file .godot/h8-c-<suite>.log`: run_pressure_tests20, run_encounter_tests65, run_run_save_tests133;218 comprobaciones,0 fallos. `--path . --script res://tests/check_encounter_review.gd --log-file .godot/h8-c-render.log`, ventana oculta, D3D12/Mobile RTX4050:16 comprobaciones,0 fallos. Logs limpios.

Capturas reales `.godot/h8-pressure-450.png` y `h8-pressure-390.png`, inspección visual: HUD/dial y mesa visibles, sin desbordamiento; botón DEV tapaba parte del dial, recolocado para siguiente render. Sin teléfono físico. Pruebas en .godot/h8-review-check exclusivamente.

Límites, consumo inválido atómico, eventos únicos, umbrales latched por encuentro, reset al siguiente rival, configuración congelada, guardado/reanudación silenciosa y ausencia de cambios de fichas/mazo. Perfil normal deshabilita presión; los ajustes20/umbrales30–70 son DEV provisionales, no reglas de Casino01. H8-T09 VERIFIED; H8-T10 IN_PROGRESS.

## V-052 — H8-B: encuentros, BANKRUPTCY y guardado

2026-10-25. Godot4.7.2.stable.official.ed1daf0bf, Windows headless. Importaciones h8-b-import/h8-b-save-import salida0 y sin errores. Ejecutadas con el ejecutable de README: `--headless --path . --script res://tests/<suite>.gd --log-file .godot/h8-b-<suite>.log`.

| Suite | Comprobaciones | Resultado |
| --- | ---: | --- |
| run_encounter_tests |65|0 fallos|
| run_run_save_tests |133|0 fallos|
| run_economy_tests |1006|0 fallos|
| run_save_tests |619|0 fallos|
| check_runs |75|0 fallos|
| check_world_hub |114|0 fallos|
| check_world_recovery |47|0 fallos|

Total2059, todas salidas0 y logs sin errores/avisos. Una ejecución económica anterior1006 se conserva en h8-b-economy.log sin sumarla de nuevo. Perfiles aislados de pruebas; no perfil normal. Esta unidad no acredita render ni teléfono físico.

BANKRUPTCY ya evalúa victoria/derrota fuera de RunSession; un objetivo sintético exclusivamente de prueba demuestra resultado independiente de reserva, sin implementar otro modo. Controlador registra mano activa/confirmación/aplicación, eventos únicos tras economía y órgano, terminal antes de recogida y entrega normalizada a run. La UI no paga. Cancelación solo modelo aislado antes de confirmar; no acción de abandono ni temporizador implementados.

RunEconomy/mazo/pagos conservados. Órgano emite señales después del compromiso/liquidación, sin cambiar reglas; ×2 emite después de su decisión/robo atómicos. Siete suites cubren natural/PUSH/pérdida/cooldown, cuatro rivales/extracción/hub, guardado/corrupción y migración. v5 guarda estado/journal acotado del encuentro; decodificar no emite eventos ni cobra. Copia de v3/v4 antes de migrar. Lobby/LEGACY siguen en formatos compatibles.

H8-T08 VERIFIED; siguiente T09. Presión/fases/habilidad/oferta/HUD DEV aún pendientes. V-051 auditor corregido para buscar aceptación en APPROVALS y no exigir una frase literal del encabezado de estado; no cambió aceptación del propietario.

## V-051 — H8-A: auditoría y contrato de migración

2026-10-25. Encargo D-066 leído, H7 cerrado APP-021/D-065 comprobado. Al iniciar,392 archivos idénticos a h7-closure-final; baseline .godot/h8-before.json. Inspección de RunSession/RunEconomy/BlackjackEngine/RunSaveCodec/GameController, órganos/consulta, guardado, WorldHub y RunPanel identifica bancarrota acoplada a reserva en progresión/validación y pagos síncronos anteriores a animación.

Plan concreto docs/H8_PLAN.md: objetivo BANKRUPTCY separado, controlador/eventos/transacción sin otro saldo, componentes y perfiles DEV sin reglas definitivas. H8-T07 VERIFIED; siguiente H8-T08. Nuevas clases base preparadas, todavía no se atribuye integración ni compilación. `python .godot/h8_audit_initial.py` comprueba365 archivos no Markdown previos intactos,66 decisiones y estado inicial, `git diff --check` satisfactorio. No se repiten suites H7 por auditar. No perfil real, commit ni H9.

## V-050 — H7: aceptación y cierre documental

2026-10-25, Windows. Respuesta expresa: «Apruebo APP-021: acepto y cierro H7; H8 sin iniciar». APP-021 APPROVED, D-065 ACCEPTED; H7 COMPLETED, cinco tareas H7-T06–10 DONE. H8–H12 NOT_STARTED. No se atribuyen ejecuciones manuales concretas adicionales a la respuesta de aceptación.

Al comenzar, los 392 archivos coincidían con `.godot/h7-ready-final.json`. Ejecutado `python .godot/h7_closure_audit.py`, salida 0: 27 documentos/enlaces/anclas; 105 tareas, 68 DONE/verificadas, 37 pendientes futuras y 0 bloqueadas; 65 decisiones, 21 aprobaciones, 26 preguntas (15 OPEN). Contadores por hito contrastados entre ROADMAP y PROJECT_STATUS. Tras añadir este registro se repite el auditor para verificar el estado documental final y actualizar `.godot/h7-closure-final.json`.

Solo documentación modificada: estado, roadmap, aprobación, decisiones, changelog, diseño, README, dirección artística, planes/revisiones, migración y esta validación. Los 365 archivos no Markdown y los 100 UID son idénticos a la entrega aceptada; AGENTS y prompt del usuario intactos. No se repiten suites Godot por cambiar aceptación. Evidencia V-048/049 permanece vigente: 393 comprobaciones renderizadas finales, 419 headless incrementales diferenciadas y 28 capturas, con sus límites originales.

`git diff --check` salida 0; avisos de normalización CRLF de archivos previos, sin modificar esos archivos. Mismo HEAD ab6689274ce94fdee742afd769fba91e12f262f4/master, sin remoto/commit nuevo ni cachés versionadas. Sin trabajo parcial ni pendientes del cierre H7. Sectores futuros sin contenido, balance/catálogo definitivo y móvil físico conservan su alcance futuro; cerrar H7 no autoriza implementarlos ni iniciar H8.

## V-049 — H7: importación, documentación y auditoría final

2026-10-25, Windows. Ejecutado `& $godotExe --headless --path . --editor --import --quit --log-file .godot/h7-ready-import.log`, Godot4.7.2.stable.official.ed1daf0bf: salida0, sin errores/avisos. No ejecuta el perfil normal. No se repiten las suites de V-048 porque sus logs completos y código siguen vigentes; se inspeccionan mapa/selección/taller/tienda/resultado y panel horizontal capturados.

`python .godot/h7_ready_audit.py`: salida0.27 documentos/enlaces/anclas,105 tareas únicas,63 DONE,64 decisiones,21 aprobaciones,26 preguntas(15 OPEN). APP-020 APPROVED, APP-021 PENDING, H6 COMPLETED. Se corrige una expectativa del auditor: APP-001/002 están en tabla histórica, no en encabezados; no se cambia el historial para satisfacer la prueba. Tras registrar H7-T10 VERIFIED/H7 READY_FOR_REVIEW se ejecuta con `--final` para comprobar68 verificadas/42 pendientes/0 bloqueadas y guardar `.godot/h7-ready-final.json`.

Integridad frente a `.godot/h7-resume-before.json`:348 fuentes previas no Markdown intactas;14 modificadas esperadas (entrada, mapa, datos y pruebas), nueva prueba check_world_navigation.gd/.uid y guía H7_REVIEW. Todos los99 UID previos conservados y100 actuales únicos. Core/mazo/runs/economía/órganos/tienda/codec y adaptadores existentes intactos en esta reanudación. AGENTS sin cambios; prompt_continuar.txt editado por el usuario antes de retomar y preservado contra baseline específico, sin atribuirlo al agente.

Cuatro logs render finales393,13 logs headless incrementales419 y28 PNG válidos; no sumar etapas como casos únicos. Regresión V-045 permanece vigente sin atribuir otra ejecución. `git diff --check` salida0; avisos CRLF de archivos anteriores conservados. Mismo HEAD ab6689274ce94fdee742afd769fba91e12f262f4/master, ningún remoto ni caché .godot versionada. Sin nuevo commit/publicación.

Discrepancias documentales corregidas: F5 ahora WorldHub/perfil normal v4, selección requiere confirmar, H6 cerrado y H7 autorizado; suspensión D-062 etiquetada histórica. Guía de nueve escenarios/diez recorridos y límites en H7_REVIEW. No queda trabajo técnico parcial ni bugs bloqueantes conocidos; aceptación manual/artística APP-021 pendiente, H8 sin iniciar. Sin dispositivo físico ni rendimiento móvil atribuibles a estas pruebas.

## V-048 — H7: mapa integrado, taller, navegación y continuidad

Ejecuciones de la reanudación D-064, contrastadas al retomar el 2026-10-25. Godot **4.7.2.stable.official.ed1daf0bf**, Windows; render Mobile/D3D12, NVIDIA RTX4050 Laptop. Todas las pruebas utilizan perfiles `.godot/`; no se abre ni modifica el perfil normal. H7-T07–09 VERIFIED; T10 completa guía/auditoría. H6 cerrado por APP-020.

Comando base desde la raíz: `& $godotExe --headless --path . --script res://tests/<suite>.gd --log-file .godot/<log>.log`, ejecutable de README. Para render se omite `--headless`; se lanzó con PowerShell `Start-Process -WindowStyle Hidden -PassThru -Wait`. Las etapas de continuidad usan `-- --prepare`, `--shop`, `--start`, `--accept`, `--extract`, `--loss`, `--verify`, en ese orden y en siete procesos distintos.

| Suite | Modalidad / comprobaciones | Log en .godot | Cobertura |
| --- | --- | --- | --- |
| check_world_map | D3D12 / 165 | h7-final-map-rendered.log | Geometría, iconos/edificios, ratón/tacto, enfoque, cinco ventanas y áreas seguras simuladas. |
| check_world_hub | D3D12 / 126 | h7-final-check_world_hub-rendered.log | Taller real, compra/equipo, acceso único, tres finales, guardado y paneles en cinco ventanas. |
| check_world_review | D3D12 / 80 | h7-final-check_world_review-rendered.log | Nueve escenarios F6, controles DEV aislados, run completa100→450, extracción175 y compra75→100. |
| check_world_navigation | D3D12 / 22 | h7-final-check_world_navigation-rendered.log | Entrada real, selección sin inicio, confirmación única, cancelar bloqueado, salida durante transición antes/después del comando. |
| check_world_recovery | headless / 47 | h7-resume-check_world_recovery.log | Copias v2/v3, legado/consulta, guardado fallido/reintento único, v4 corrupto y cinco cortes de reparto. |
| check_h6_entry | headless / 21 | h7-resume-check_h6_entry.log | casino_table independiente mantiene contrato H6; F5 ahora WorldHub; prueba no abre perfil normal. |
| check_world_process | headless / 52 (4+5+14+8+4+12+5) | h7-resume-process-{etapa}.log | Créditos300→225→125→325, unidad comprada/equipada, consulta real/×2, extracción única, pérdida/básico, acceso persistente entre siete procesos. |

**Última matriz renderizada: 393 comprobaciones, cero fallos.** Los cuatro logs completos terminan correctamente y no contienen errores/avisos. Se inspeccionaron capturas reales del mapa, selección de casino, taller/tienda y resultados. Cinco ventanas:360×640,390×844,450×800,768×1024,1280×720. 28 PNG actuales: mapa5, integración12, revisión9 y navegación2; inventario en H7_REVIEW. No vídeo nuevo ni revisión humana del audio afirmados.

Ejecuciones headless incrementales anteriores: mapa108 (`h7-resume-map.log`), integración109 (`h7-resume-hub.log`), demo62 (`h7-resume-check_world_review.log`, siete casos antes de ampliarla a nueve), navegación20 (`h7-navigation.log`). Junto con recuperación47, legado21 y procesos52 suman419 comprobaciones ejecutadas, sin fallos finales; no son419 casos únicos ni una suite final simultánea. El render posterior cubre las ampliaciones y los últimos ajustes visuales. Mapa render intermedio140 se conserva como evidencia histórica, sin sumarlo de nuevo.

Hallazgos corregidos: inferencia de tipo del evento de edificio; panel centrado tapaba la selección en vertical (ahora inferior); doble confirmación/cancelación durante transición; tipografía contextual. Pruebas finales limpias después de esos ajustes. Cerrar la escena antes del comando no crea una run; después reanuda la misma una sola vez.

Regresión H6/H3/H4 V-045 conservada:3658 comprobaciones de nueve suites, sin cambios actuales de core, economía, órganos, tienda, codec ni sus adaptadores. No se atribuye una nueva ejecución a evidencia anterior. La prueba de entrada heredada sí se adaptó al nuevo F5 y se ejecutó arriba.

Limitaciones: tacto y áreas seguras por eventos/simulación, sin Android/iOS físico ni medición de rendimiento móvil. Geometría/materiales del mapa provisionales autorizados; aceptación visual pendiente. Desbloqueo comercial usa acceso DEV al taller existente por100 PROVISIONAL; sectores reales sin contenido no cobran ni inventan casinos. Fuentes, arquitectura y recorrido en H7_PLAN/H7_REVIEW.

## V-047 — Cierre H6 y auditoría de reanudación H7

2026-10-24. APP-020 aprobada expresamente, D-063; diez tareas H6 DONE. Encargo H7 D-064 sustituye suspensión D-062. python .godot/h7_closure_audit.py: salida0,26 documentos/enlaces,105 tareas,63 DONE,64 decisiones,26 preguntas(15 OPEN). Todas las fuentes coinciden con h6-preclose-final; baseline h7-resume-before guardado. No se repiten suites por cambiar aceptación. git diff --check limpio; mismos HEAD/remotos. H7-T06 VERIFIED; siguiente T07 selección/panel/cámara. No H8/H9.

## V-046 — H6: auditoría documental y de integridad tras D-062

2026-10-24, Windows. `python .godot/h6_preclose_audit.py` ejecutado: salida0. Verifica 26 documentos/enlaces/anclas; 105 IDs de tareas únicos, 55 DONE y estados vigentes; 62 decisiones, 26 preguntas (16 OPEN); APP-020 PENDING y ausencia de solicitud de cierre H7. H6 único activo, H7 parcial detenido, H8–H12 NOT_STARTED. Tras registrar T07 VERIFIED se ejecutó con salida0 la misma auditoría con `--final` para comprobar contadores finales (67 verificadas, 50 pendientes, cero bloqueadas) y escribir `.godot/h6-preclose-final.json`.

Comparación con baseline anterior al master `.godot/h7-before.json`: **327 archivos no Markdown previos idénticos**, incluidos core/mazo/economía/runs/órganos/tienda/SaveStore/assets/escenas/project.godot y prompt; cinco fuentes previas modificadas por adaptadores optativos: PlayerProfile, SaveCodec, GameController, RunPanel y TableUI. No eliminaciones; UID anteriores intactos y99actuales únicos. AGENTS se comprueba aparte como Markdown sin alteración en esta unidad. Configuración F5 apunta a casino_table; mundo optativo desactivado; prototipo directo usa ruta aislada.

Once logs finales de regresión/entrada sin errores, importación limpia, tres PNG válidos e inspeccionados. `git diff --check` salida0; avisos de normalización CRLF de archivos previos conservados, no fallos de contenido. Mismo HEAD ab6689274ce94fdee742afd769fba91e12f262f4; ningún remoto/commit nuevo ni caché .godot versionada. No se afirma revisión manual del propietario, dispositivo físico ni aceptación de H6. Única acción pendiente: revisión APP-020 ya presentada.

<a id="v-045--h6-rectificación-de-alcance-y-regresión-2026-10-24"></a>
## V-045 — H6: rectificación de alcance y regresión (2026-10-24)

D-062 restituye H6 como único hito activo. F5 vuelve a casino_table; world_hub directo usa perfil de prueba .godot/h7-prototype. Su código anticipado se conserva detenido, no se borra ni se entrega como H6/H7 aprobado. No se continúa H7. Godot 4.7.2.stable.official.ed1daf0bf, Windows; D3D12 Mobile, RTX4050 para render. Perfil del jugador intacto.

Comando base: `Godot --headless --path . --script res://tests/SUITE.gd --log-file .godot/LOG.log`. Nueve suites existentes lanzadas antes de la aclaración terminaron sin errores/avisos finales; no se repiten después porque solo se restituye entrada y se aísla el prototipo:

| Suite | Log | Checks |
| --- | --- | ---: |
| run_run_save_tests | h7-reg-run_run_save_tests | 133 |
| run_save_tests | h7-reg-run_save_tests | 619 |
| check_runs | h7-reg-check_runs | 75 |
| check_run_recovery | h7-reg-check_run_recovery | 39 |
| check_inventory_review | h7-reg-check_inventory_review | 125 |
| check_shop_review | h7-reg-check_shop_review | 297 |
| check_resolution | h7-reg-check_resolution | 836 |
| check_organs | h7-reg-check_organs | 1406 |
| check_organ_sequences | h7-reg-check_organ_sequences | 128 |
| **Total regresión** | | **3658** |
| check_h6_entry | h6-entry-headless | 21 |
| check_h6_entry, sin --headless | h6-entry-rendered | 24 |

Total aplicable a H6 en esta unidad: **3679 headless y 24 renderizadas**, cero fallos finales. La primera prueba de entrada comparaba el botón con NUEVA RUN en vez del texto existente INICIAR NUEVA RUN: expectativa corregida; no se cambia la UI para cumplir el test. Ejecuciones finales de entrada salida0. Los nueve logs previos terminan con resumen0fallos; el envío posterior del usuario retiró las sesiones exec, por lo que se contrastaron los logs completos en disco sin inventar una segunda ejecución.

Prueba focal instancia la escena real de project.godot con ruta aislada: F5/H6, sin WorldHub/DEV; lobby sin run implícita; taller; intro; rechazo de doble inicio; primera apuesta manual; extracción/reanudación única; v3 conserva formato; v4 previo conserva IDs/créditos/recibo sin activar navegación del mapa. Se comprueba además que F6 directo del prototipo no usa el perfil normal.

Tres PNG reales a450×800, inspeccionados: .godot/h6-entry-start.png, h6-entry-table.png, h6-entry-receipt.png. Fixture reducido de10fichas/2rival, distinto del balance normal autorizado. Conservados H6_REVIEW y sus casos de100→450/+175; no afirmar balance definitivo ni móvil físico.

Evidencia anticipada separada: tests/world_review finalizó antes de detener H7 con 56 headless y65 renderizadas (.godot/h7-review-headless.log/h7-review-rendered.log), nueve PNG. Esto no completa T10 ni acepta H7; no se requiere continuar esa guía/cierre para H6. Sus capturas no se presentan como pantalla principal vigente.

Fuentes rectificadas: project.godot, world_hub.tscn (solo perfil de prototipo), expectativa de check_world_hub y nueva prueba check_h6_entry. Se actualizan estado/roadmap/decisión D-062/planes/readme/diseño/aprobaciones y H6_PRE_CLOSURE. No cambian reglas/economía/órganos/mazo. H5-T07 vuelve a revisión tras auditoría documental; APP-020 permanece PENDING.

## V-044 — H7-C/D: taller, navegación y persistencia — 2026-10-24

Godot 4.7.2.stable.official.ed1daf0bf, Windows; importación limpia `.godot/h7-hub-import.log`. Comando base `Godot --headless --path . --script res://tests/SUITE.gd --log-file .godot/LOG.log`. Ejecuciones finales:

| Suite | Log | Comprobaciones | Resultado |
| --- | --- | ---: | --- |
| run_world_tests | h7-run_world_tests | 27 | PASS |
| check_world_hub | h7-check_world_hub | 81 | PASS antes de ampliar geometría modal |
| check_world_recovery | h7-recovery | 47 | PASS |
| check_world_process, `-- --prepare`, `--shop`, `--start`, `--accept`, `--extract`, `--loss`, `--verify` en siete procesos secuenciales | h7-process-ETAPA | 4+3+12+8+3+9+5 = 44 | PASS |
| check_world_hub, sin --headless, D3D12 RTX 4050 | h7-hub-rendered | 103 | PASS final, añade geometría modal y capturas |

Total unidad: **199 headless / 103 renderizadas**, salidas 0 y sin errores finales. El headless de hub precede el último ajuste de altura modal; la ejecución renderizada sí cubre ese código y su ampliación. Doce capturas reales `.godot/h7-hub-*.png`: mapa, taller, información, cinco tamaños de confirmación (360×640,390×844,450×800,768×1024,1280×720), casino, extracción, derrota y jefe. Inspeccionadas mapa/taller/información/extracción y modal 390×844/1280×720. Modal demasiado alto corregido con ajuste al mínimo recalculado tras wrapping. Sin móvil físico.

Cobertura: inicio sin run, visitas al taller sin duplicación, compra/equipo persistentes, entrada única con introducción, no reparto automático, finales/retorno sin recompensa repetida, órgano perdido no restaurado, básico gratuito, créditos permanentes. Confirmación de desbloqueo DEV con destino taller real; fondos insuficientes, falta de contenido/precio, IDs inválidos/duplicados. Créditos+ID atómicos, bloqueo ante escritura fallida, reintento/reinicio sin segundo cobro. Copia byte por byte v2/v3, continuidad de carta consultada/compromiso, confirmación de abandono heredado, corrupción preservada y recuperación vacía explícita sin órgano regalado. Cinco cortes de reparto reanudados liquidan una sola vez. Siete procesos prueban compra/equipo/desbloqueo, apuesta tardía/X-RAY real, ×2, extracción, pérdida y persistencia.

Fallos del desarrollo de tests: nombres de fixtures/campos y tipado corregidos antes de ejecutar; expectativa de saldo heredado corregida a 90. Primer proceso intentó apostar ojo con oferta pendiente (acción bloqueada conforme a H6); se corrigió el recorrido: apostar/consultar a total13, pedir carta real, después aceptar oferta al llegar a17. No se cambió gameplay para satisfacer la prueba. No quedan errores finales conocidos de esta unidad.

Fuentes: nuevos WorldHub/WorldUnlocks/world_hub.tscn, project.godot (solo entrada), PlayerProfile/SaveCodec, GameController, RunPanel y TableUI. Casino_table, economía/mazo/órganos/tienda originales preservados. H7-T08/09 VERIFIED; H7-T10 pendiente de regresión/demo/aceptación. H6 sigue READY_FOR_REVIEW y no se inicia H8.

## V-043 — H7-B: mapa 3D independiente — 2026-10-24

Godot 4.7.2.stable.official.ed1daf0bf, Windows Mobile/D3D12 RTX 4050. `--headless --path . --editor --import --quit --log-file .godot/h7-map-import.log` limpio. Suite `--headless --path . --script res://tests/check_world_map.gd --log-file .godot/h7-map-headless.log`: 108 comprobaciones, cero fallos. Después de ajustar encuadre/iconos/rótulos se ejecutó la misma suite renderizada (sin --headless), `.godot/h7-map-rendered.log`: **113**, cero fallos y salida0, sin errores/avisos. Incluye los checks comunes y cinco capturas; el headless anterior no se presenta como una repetición del último ajuste.

Cuatro edificios físicos/configuraciones, créditos permanentes, destino inicial/estado no disponible/candado, controles sin solapes, toque simulado y detención del render al ocultar. Ventanas 360×640, 390×844, 450×800, 768×1024 y 1280×720. Capturas reales `.godot/h7-map-ANCHOxALTO.png`; 390×844 inspeccionada. Primera captura mostró espacio vacío excesivo e iconos sobre texto: distrito extendido y márgenes separados, reprobado. No imágenes generadas ni móvil físico. Sin plugins/assets externos.

Fuentes nuevas scripts/world/world_location, world_catalog, world_map_view, world_marker_icon, resources/world/world_map.tres y check_world_map. H7-T07 VERIFIED como mapa independiente; establecerlo en F5 y conexión real taller/casino aún pendientes H7-T08/09. Ninguna regla/pago/mazo/perfil anterior modificada por esta unidad. H7 no completado ni aceptado.

## V-042 — Auditoría y reorganización H7–H12 — 2026-10-24

Dos adjuntos master comparados mediante difflib: idénticos. Inspeccionados arranque, GameController, RunSession/economía, perfil/codec/almacenamiento, órganos, taller/maniquí/tienda y presentación/cámara. H6 conserva verificación V-037–041 y APP-020 PENDING; no se repiten pruebas Godot por cambios solo documentales. El master autoriza H7 antes de ese cierre, no acredita aceptación H6. No existe H6.5 ni H7 Encounter Engine anterior en fuentes; no se inventa historial.

`python .godot/h7_plan_audit.py`: salida 0, 25 documentos/enlaces/anclas, 105 tareas sin duplicados (55 DONE, 63 verificadas antes de promover H7-T06), 61 decisiones, 26 preguntas (10 resueltas/16 OPEN). Todos los archivos no documentales de `.godot/h7-before.json` intactos; mismo HEAD, git diff --check pasa con avisos CRLF previos. Reorganización conserva los 80 IDs anteriores y añade 25; progreso→H11, arte/móvil→H12, H7–H10 nuevos. D-058–061 distinguen autorización actual, reglas definitivas y diseño futuro; H8/H9 sin código. Después del check: H7-T06 VERIFIED (64 verificadas totales), H7-T07 IN_PROGRESS. No aprobación ni cierre de hito.

## V-041 — Auditoría final de entrega H6 — 2026-10-24

Ejecutado `python .godot/h6_ready_audit.py` en Windows, salida 0: 23 documentos/enlaces/anclas, 80 tareas sin IDs duplicados, 55 DONE/63 verificadas/25 pendientes/0 bloqueadas; 57 decisiones, 20 aprobaciones y 20 preguntas (10 resueltas, 10 OPEN). H0–H5 COMPLETED; H6 READY_FOR_REVIEW, contratos T01/T09 DONE y ocho tareas VERIFIED; APP-020 PENDING, H7–H9 NOT_STARTED. D-022 SUPERSEDED y APP-017–019 APPROVED coherentes.

Comparación contra `.godot/h6-before.json`: 27 archivos previos modificados, 38 nuevos, ninguno eliminado. Los 16 archivos no documentales previos modificados corresponden a integración H6 y aislamiento explícito de pruebas heredadas. Conservados 279 archivos protegidos, incluidos assets/artes, Deck/Hand, órganos, tienda, configuración del proyecto y prompt_continuar.txt del usuario; AGENTS intacto. 68 UID anteriores sin cambios, 85 actuales únicos y todas las fuentes con UID. Referencias locales de escenas/scripts/recursos existentes.

Logs V-040 comprobados: 11.071 headless + 314 D3D12 sin errores/avisos finales; importación limpia, 27 PNG reales válidos y cinco dimensiones correctas. Esta auditoría lee evidencia existente, no repite Godot. Se corrigieron dos expectativas del propio auditor: total real de UID 85 y orden histórico D-010/D-009; no eran fallos del proyecto ni motivaron cambios de fuentes.

Mismo HEAD `ab6689274ce94fdee742afd769fba91e12f262f4`, único commit, master, sin remoto/cachés versionadas/nuevo commit. `git diff --check` salida 0; avisos de normalización CRLF en prompt_continuar y tres suites heredadas, sin errores de whitespace. Manifiesto `.godot/h6-ready-final.json` registra hashes, cambios, tareas, logs y capturas. No queda código parcial ni verificación técnica pendiente conocida; aceptación de entrega/cierre pendiente APP-020. Balance definitivo, móvil físico y progresión H7 no se atribuyen a esta entrega.

<a id="v-040--h6-integración-demo-y-regresión"></a>
## V-040 — H6: integración, demo y regresión — 2026-10-23/24

H5-T02–08/T10 implementadas/verificadas técnicamente; T01/T09 contratos aceptados. H6 READY_FOR_REVIEW, aceptación APP-020 pendiente. Godot **4.7.2.stable.official.ed1daf0bf**, Windows; headless y render Mobile/D3D12 en NVIDIA RTX 4050 Laptop GPU. No cambia renderer ni arquitectura de H5.

Ejecutable: `C:\Users\aleja\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`. CWD `C:\dev\organ-black-jack`. Comando por suite: `& $godotExe --headless --path . --script res://tests/NOMBRE.gd --log-file .godot/LOG`. Para render, omitir `--headless`; procesos iniciados con ventana oculta. En `check_run_process`, añadir `-- --prepare`, `-- --accept`, `-- --extract`, `-- --verify` en cuatro invocaciones separadas y ordenadas. [Comandos completos README](../README.md#comprobaciones-h6).

Resultados finales (se cuenta solo la ejecución vigente de cada suite, no los reintentos):

| Fecha | Suite / modo headless | Comprobaciones | Log en `.godot/` |
| --- | --- | ---: | --- |
| 23/10 | run_config_tests | 26 | h6-config-tests.log |
| 24/10 | run_economy_tests | 1006 | h6-run_economy_tests-final.log |
| 23/10 | run_run_save_tests | 133 | h6-run_run_save_tests-final.log |
| 23/10 | run_save_tests | 619 | h6-legacy-save-tests.log |
| 23/10 | check_runs | 75 | h6-check-runs.log |
| 23/10 | check_run_recovery | 39 | h6-recovery-tests.log |
| 23/10 | check_run_process, cuatro fases | 2 + 7 + 5 + 11 | h6-process-prepare/accept/extract/verify.log |
| 24/10 | check_run_review | 84 | h6-review-tests.log |
| 24/10 | run_tests | 5409 | h6-run_tests-regression.log |
| 23/10 | check_ui | 88 | h6-ui-regression.log |
| 24/10 | check_resolution | 836 | h6-check_resolution-regression.log |
| 24/10 | check_organs | 1406 | h6-check_organs-regression.log |
| 24/10 | check_inventory / check_inventory_review | 116 / 125 | h6-check_inventory-regression.log / h6-check_inventory_review-regression.log |
| 23/10 | check_shop | 143 | h6-shop-regression.log |
| 24/10 | check_shop_review | 297 | h6-check_shop_review-regression.log |
| 24/10 | check_visual_refinement / check_dealer_visual | 158 / 58 | h6-check_visual_refinement-regression.log / h6-check_dealer_visual-regression.log |
| 24/10 | check_organ_sequences / check_visual | 128 / 300 | h6-check_organ_sequences-regression.log / h6-check_visual-regression.log |

Total **11.071 headless**, cero fallos, salidas 0; sin errores/avisos de scripts en logs finales. No se han repetido modelos de órganos/inventario/tienda intactos por rutina: se conserva su evidencia previa y se ejecutan integraciones afectadas. Los recuentos de algunas suites aumentan por verificaciones de la UI H5 respecto a registros históricos anteriores.

| Fecha | Suite / D3D12 | Comprobaciones | Capturas | Log |
| --- | --- | ---: | ---: | --- |
| 23/10 | check_runs | 86 | 11 | h6-runs-rendered.log |
| 24/10 | check_run_review | 100 | 16 | h6-review-rendered.log |
| 24/10 | check_organ_sequences | 128 | 0, sin flag de captura | h6-organ-sequences-rendered.log |

Total **314 renderizadas**, cero fallos y salidas 0. Ventanas 360×640, 390×844, 450×800, 768×1024 y 1280×720. Capturas reales en `.godot/h6-run-*.png` / `.godot/h6-review-*.png`, inventario/guía en [H6_REVIEW](H6_REVIEW.md#evidencias-reales-disponibles). Inspeccionados inicio, rival/elección, jefe, resumen, riesgo con total público, reposición y horizontal. No imágenes conceptuales, ni vídeo H6 nuevo afirmado. Las secuencias renderizadas conservan el comportamiento H5; tacto simulado, sin teléfono físico ni escucha humana del audio.

**Cobertura:** transferencias conservadas y cap para WIN/LOSE/PUSH/natural/×2; medias fichas/residual y ausencia de all-in jugador; fichas/mazo conservados entre cuatro rivales, sin quinto; decisión solo tras animación y cartas retiradas; extracción manual tras cada rival 1–3 y automática del jefe; doble clic/recogida/recibo rechazados. Run completa demo con balance normal 100→450, neto350→175 créditos y compra75→100. Órgano apostado antes/después del reparto, consulta real, pérdida/cooldown y ambos PUSH conservados. Inventario/maniquí 2D/taller/tienda/créditos compartidos.

**Persistencia:** snapshots en reparto, turnos, oferta pendiente/aceptada, consulta, resolución, recogida, introducción, decisión y finales; migración v2 con copia/hash y confirmación; escritura fallida bloquea y reintenta sin repetir premio. Cuatro procesos: consulta/oferta → robo obligatorio → extracción única → recarga/compra/derrota/nueva run; fixture con tasa 100/1 explícita, no producción. Pruebas solo en `.godot/`, nunca perfil normal. Cerrar no restaura pérdidas ni resortea PUSH/oferta.

**Fallos durante desarrollo resueltos:** configuración externa de reglas compartida corregida con copia explícita; normalización de enteros al leer JSON tras validar; transición de rival publicaba DECISION con índice nuevo y UI intentaba un quinto rival, corregida publicando INTRO antes de señales; ternario Array no tipado de demo corregido con `assign`. Una llamada de prueba usaba método inexistente `skip`; usa `finish` del controlador visual. Repeticiones posteriores limpias. Un intento del 23/10 no ejecutó Godot por fallo de revisión automática de permisos/límite; reintentos autorizados del 24/10 sí se ejecutaron. No se registra la llamada denegada como prueba.

**Fuentes:** scripts/runs, resources/runs, BlackjackEngine, SaveCodec, GameController, RunPanel/TableUI, TablePresentation/DealerVisual y casino_table. Nuevas suites/demo/RunFixtures H6; fixtures anteriores aíslan modo legado explícitamente. Deck/Hand, lógica de órganos/tienda, recursos/artes/shaders H5 y renderer conservados. Importación final `--headless --path . --editor --import --quit --log-file .godot/h6-final-import.log`, 24/10, salida0 sin errores; UID de nuevas fuentes generado. Auditoría documental/integridad se registra aparte en V-041.

## V-036 — Cierre documental de H5 por APP-016 — 2026-10-23

Respuesta expresa del usuario: «Apruebo APP-016: acepto las correcciones y cierro H5; H6 sin iniciar». APP-016 APPROVED, D-053 ACCEPTED; H5 COMPLETED, diecinueve tareas DONE. APP-014/015 CHANGES_REQUESTED conservadas como historial. H6–H9 NOT_STARTED; el cierre no autoriza otro hito ni commit/publicación.

Esta unidad solo actualiza documentación. Evidencia Godot V-025–035 conservada: últimas suites afectadas 697 headless, 577 renderizadas y 4 del vídeo, sin fallos finales. No ejecutadas de nuevo; fuentes sin cambios. La aprobación expresa acredita aceptación de entrega/cierre, no permite inventar pasos manuales particulares ni prueba móvil física.

Auditoría ejecutada: `python .godot/h5_closure_audit.py`, salida 0. 21 documentos/enlaces/anclas comprobados; 13 documentos modificados. 80 tareas: 53 DONE/verificadas, 27 pendientes, 0 bloqueadas; 53 decisiones, 16 aprobaciones y 20 preguntas coherentes. 295 archivos no Markdown y 68 UID idénticos a la entrega aceptada; código, assets, configuración, pruebas y prompt_continuar.txt intactos. Logs anteriores inspeccionados sin nueva ejecución Godot. Baseline `.godot/h5-closure-before.json`; manifiesto `.godot/h5-closure-final.json`.

Mismo único HEAD, rama master, sin remotos ni cachés versionadas; `git diff --check` satisfactorio. Aviso preexistente de normalización CRLF en prompt_continuar.txt preservado. Sin commit/publicación. Encabezados antiguos que aún describían H5 IN_PROGRESS o APP-014/015 pendientes se alinean con el cierre; las fichas históricas de validación y changelog conservan su significado original.

## V-035 — H5-T28: regresión y entrega conjunta — 2026-10-23

Entorno V-032–034: Godot 4.7.2.stable.official.ed1daf0bf, Windows Mobile/D3D12, RTX 4050 Laptop. Sin cambios de reglas, mazo, economía, catálogo, persistencia ni escena/configuración principal.

- Regresión renderizada existente: `--path . --script res://tests/check_visual.gd --log-file .godot/h5-model-check_visual.log -- --capture`, **332 comprobaciones, 0 fallos**, salida 0, sin errores/avisos. Cámara, once cartas, oculta/revelación, nueve escenarios y reanudaciones, WIN/LOSE/PUSH/natural/GAME OVER, consulta, pagos únicos, retirada y retorno a apuestas. Ejecutada después del crupier/inventario, antes del reajuste local CRT; este se verifica después con las 177 de V-034.
- Vídeo actual: `--path . --script res://tests/record_eye_sequence.gd --write-movie .godot/h5-model-eye.avi --fixed-fps 30 --log-file .godot/h5-model-movie.log`, **4 comprobaciones, 0 fallos**, salida 0, log limpio. AVI 450×800, 30 FPS, 262 fotogramas, 16.843.628 bytes. Cabecera y chunks de vídeo comprobados; fotogramas 50/100/150 extraídos sin editar e inspeccionados (transferencia/X-RAY/ojo sobre bandeja). No reproducción humana completa ni escucha inferida.
- Consolidado de última ejecución por suite afectada: **697 headless** (116 + 125 + 143 + 297 + 16), **577 renderizadas** (68 + 177 + 332), más **4** del recorrido AVI. Las 157 de inventario V-033 están incluidas en la suite ampliada de 177, no se suman dos veces. Fallos iniciales corregidos/reprobados en V-032/034; no se cuentan como pasadas.
- Inspección visual: cara frontal/tres cuartos, ambas manos, mesa normal, CRT, 390×844, maniquí 360×640, arrastre y fotogramas. [Guía H5_CORRECTIONS](H5_CORRECTIONS.md) enlaza evidencia, manual y diferencias. Pruebas táctiles mediante eventos; sin móvil físico.
- Muestra de 90 frames en check_visual: 16.66 ms/frame, 179 draws, 43180 primitivas; picos de transición hasta 87.58 ms. Medida anterior al último ajuste CRT; no benchmark móvil ni comparación final causal.

La matriz de modelos intactos V-030 se conserva sin repetirla. APP-016 PENDING; H5 READY_FOR_REVIEW, no COMPLETED; H6 sin iniciar.

Auditoría ejecutada: `python .godot/h5_model_audit.py`, salida 0. Veintiún documentos/enlaces/anclas, 80 tareas (34 DONE, 53 verificadas, 46 pendientes), 52 decisiones, 16 aprobaciones y 20 preguntas coherentes. Cincuenta archivos protegidos (core/órganos/tienda/sistemas/recursos/escena/configuración/AGENTS) y 67 UID previos idénticos al baseline; 68 UID actuales únicos. Asset 2D original intacto; once logs finales limpios, importación, 19 PNG y AVI verificados. Manifiesto `.godot/h5-model-final.json`.

Mismo único HEAD y rama, sin remoto ni caché versionada; `git diff --check` sin errores. Git avisa de futura normalización CRLF de `prompt_continuar.txt`: edición ajena detectada al reanudar y preservada, no un cambio de esta implementación. No commit/publicación. Diferencias respecto al baseline limitadas a ocho scripts de presentación/UI, dos pruebas, DealerAnatomy nuevo con UID, documentación y ese archivo ajeno.

## V-034 — H5-T26: CRT legibles y encuadre móvil — 2026-10-23

MedicalMonitor usa la fuente pixelada propia, ECG de mayor amplitud/grosor y pulso principal; terminal con figura, 67% y una línea de diagnóstico. Barrido/alertas decorativos sin RNG de gameplay. Pantallas 384×224 a 10 Hz, materiales unshaded y filtrado lineal; scanlines 0.04 en RetroSettings. CasinoEnvironment orienta/eleva los CRT para conservar ambos en pantallas altas y evitar hombros. No cambia renderer, luces ni resolución global.

Ejecutado en Windows/Godot 4.7.2.stable.official.ed1daf0bf, Mobile/D3D12 RTX 4050 Laptop: `--path . --script res://tests/check_visual_refinement.gd --log-file .godot/h5-model-crt-final.log -- --capture`: **177 comprobaciones, 0 fallos**, salida 0, sin errores/avisos. Matriz 360×640, 390×844, 450×800, 768×1024, 1280×720. Se amplía encuadre/tamaño efectivo de CRT; conserva arrastre/confirmación/guardado y dispositivos públicos. Modelo y RNG inmutables al animar, frecuencia acotada y pausa tras taller comprobados.

Primera ejecución ampliada: 177 comprobaciones, dos fallos por recorte en 390×844 (`h5-model-crt.log`). Tras recolocar, las aserciones pasaron pero inspección visual detectó hombro sobre señal; se elevaron ambos dispositivos y se repitió. Capturas finales `h5-model-clean-table.png`, `h5-model-displays-390x844.png` y ambos `h5-model-monitor-{0,1}.png` observadas: señales principales visibles, secundarios pequeños a distancia. No se exige leer cada diagnóstico desde la vista normal. Sin móvil físico; aceptación artística pendiente.

## V-033 — H5-T27: inventario anatómico 2D integrado — 2026-10-23

AnatomicalStation sustituye por completo el cuerpo/viewport 3D por TextureRect con `assets/ui/anatomical_body_v1.png`. Cinco regiones normalizadas, botones accesibles y emblemas vinculados a instancias reales. InventoryPanel conserva las operaciones H3/H4 y añade confirmación explícita tras seleccionar pieza/ranura. No cambios de modelo ni guardado.

Windows, Godot 4.7.2.stable.official.ed1daf0bf; render Mobile/D3D12 RTX 4050 Laptop. Ejecutable README, raíz del repo. Resultados finales sin fallos ni errores/avisos:

| Comando tras el ejecutable | Resultado | Log en .godot |
| --- | --- | --- |
| `--path . --script res://tests/check_visual_refinement.gd --log-file .godot/h5-model-inventory.log -- --capture` | 157 comprobaciones renderizadas | h5-model-inventory.log |
| `--headless --path . --script res://tests/check_inventory.gd` | 116 comprobaciones, 5 grupos | h5-model-check_inventory.log |
| `--headless --path . --script res://tests/check_inventory_review.gd` | 125 comprobaciones, 8 escenarios | h5-model-check_inventory_review.log |
| `--headless --path . --script res://tests/check_shop.gd` | 143 comprobaciones, 5 grupos | h5-model-check_shop.log |
| `--headless --path . --script res://tests/check_shop_review.gd` | 297 comprobaciones, 9 escenarios | h5-model-check_shop_review.log |
| `--headless --path . --script res://tests/check_save_process.gd -- --prepare`, luego `--resume`, luego `--verify` | 2 + 10 + 4 = 16 entre tres procesos | h5-model-save-{prepare,resume,verify}.log |

Capturas Godot reales `h5-model-mannequin-{360x640,390x844,450x800,768x1024,1280x720}.png`, `h5-model-drag-touch.png`, `h5-model-drag-mouse.png`. Inspeccionadas 360×640 y arrastre táctil; cuerpo completo ilustrado, equipo visible y bandeja accesible. Ratón y tacto mediante eventos reales de entrada; sin dispositivo móvil físico. Probados intercambio/retirada, incompatible, básico gratuito, confirmación, lectura durante mano, bandeja larga, persistencia y ausencia de duplicaciones. No aceptación artística inferida.

La revisión automática de permisos rechazó dos intentos por límite de servicio; no se ejecutaron. Tras reanudar, guardado sí ejecutado con los resultados anteriores; regresión visual conjunta todavía en curso al registrar esta unidad. No se contabilizan intentos fallidos como pruebas pasadas.

## V-032 — H5-T29: crupier esculpido y manos conectadas — 2026-10-23

Godot 4.7.2.stable.official.ed1daf0bf, Windows Mobile/D3D12, RTX 4050 Laptop. `--path . --script res://tests/check_dealer_visual.gd --log-file .godot/h5-model-dealer.log -- --capture`: **68 comprobaciones, 0 fallos**, salida 0, sin errores/avisos finales. Proceso con Start-Process -WindowStyle Hidden -Wait -PassThru; ejecutable de README. Importación previa limpia en h5-model-import.log.

DealerAnatomy construye cráneo/cara con puente nasal continuo, órbita/párpados/ojo humano, orejas y cicatriz grapada; materiales de piel sin fotografía de rostro. Brazos y palmas forman una malla continua por lado, cinco dedos cuyo origen queda dentro de esa palma; giro de reparto desde hombro fijo en vez de traslación del brazo fuera de la manga. DealerVisual conserva lente cibernética, máscara, torso, luces y cámara. SurgicalMesh acepta UV ausentes para superficies de color uniforme.

Prueba: diez orígenes de dedos dentro del volumen real de palma, cinco por mano, pivote de hombro fijo y retorno, orientación de triángulos con normales exteriores, cara sin textura fotográfica, ojos visibles en cinco tamaños y cuatro movimientos de cámara, snapshot económico/mazo/equipo intacto. Inspeccionadas capturas reales `.godot/h5-model-face-detail.png`, `face-three-quarter.png`, `hand-human.png`, `hand-mechanical.png` y `table-450x800.png`. El lateral permite comprobar volumen real de nariz/rasgos. Sigue siendo un personaje estilizado low-poly; no aceptación artística del usuario ni prueba móvil física.

Durante el desarrollo se corrigieron orientación de superficies y soporte de UV ausentes; la primera ejecución del inventario acabó sus aserciones pero tuvo errores de script en el agrupado, por lo que no se contabiliza como pasada. T27 y regresión conjunta aún en curso al completar esta unidad. Fuentes/modelos de gameplay intactos; no cierre H5 ni H6.

## V-031 — H5-T25: diagnóstico y corrección del rostro — 2026-10-23

**Alcance:** únicamente la siguiente tarea documentada H5-T25. Mask/puente nasal en DealerVisual; nuevo tests/check_dealer_visual.gd y UID. El nuevo asset anatómico se preparó antes de reanudar y permanece sin integrar. No cambios de core, sistemas/controladores, catálogo, economía, persistencia, cámaras, luces, renderer, escenas ni tests existentes. H5 IN_PROGRESS; T25 VERIFIED, T26–28 TODO. Aceptación artística/cierre pendientes, APP-015 CHANGES_REQUESTED.

**Diagnóstico:** primer plano renderizado, transformaciones locales/globales y aislamiento del material de mascarilla. Tres anillos elípticos completos de tela oscura daban apariencia de bozal e intersección con el rostro; no una malla de prótesis duplicada. Nariz adicional desalineada con la textura de cara y usando piel de extremidades. Corrección y recorrido manual en [H5_CORRECTIONS](H5_CORRECTIONS.md).

**Entorno:** Windows, Godot 4.7.2.stable.official.ed1daf0bf, Mobile/D3D12, NVIDIA RTX 4050 Laptop. Ejecutable de README, raíz C:/dev/organ-black-jack. Render con Start-Process -WindowStyle Hidden -PassThru -Wait; salida 0 en ambas suites. Capturas reales observadas: antes/después, cámara normal 360×640 y primer plano de prueba; lente y ojo humano visibles, sin pieza nasal saliente ni bozal oscuro. No se declara aceptación personal del propietario ni prueba física Android/iOS.

| Argumentos después del ejecutable | Resultado real | Log local |
| --- | --- | --- |
| `--headless --path . --editor --import --quit --log-file .godot/h5-fix-import.log` | Salida 0, importación limpia. | h5-fix-import.log |
| `--path . --script res://tests/check_dealer_visual.gd --log-file .godot/h5-fix-check_dealer_visual.log -- --capture` | 48 comprobaciones, 0 fallos, sin errores/avisos. | h5-fix-check_dealer_visual.log |
| `--path . --script res://tests/check_visual.gd --log-file .godot/h5-fix-check_visual.log -- --capture` | 332 comprobaciones, 0 fallos, sin errores/avisos. | h5-fix-check_visual.log |

**Cobertura:** máscaras/lente conservan geometría tras agrupado; rayos de cámara a ambos ojos no interceptados por máscara, encuadre en cinco tamaños (360×640, 390×844, 450×800, 768×1024, 1280×720), cuatro movimientos reales de cámara/reacción y retorno, snapshot completo de gameplay intacto. Regresión existente: manos largas de once cartas, oculta/revelación, animaciones de resultado/retirada, ojo real, nueve escenarios/reanudaciones, WIN/LOSE/PUSH/natural/GAME_OVER, pagos únicos y restauración de preferencias. Las suites de modelos intactos no se repiten; evidencia V-030 conservada, sin atribuirla como ejecución nueva.

**Rendimiento orientativo:** muestra estable de 90 frames en la suite: 16.66 ms/frame, 139 draws, 35620 primitivas a 450×800; picos de transición hasta 87.72 ms en los registros. No benchmark móvil ni comparación causal con otra entrega. No se modifica resolución ni iluminación.

**Incidencias de herramienta, resueltas:** primer inspector dentro del sandbox guardó captura pero emitió error al leer certificados. La solicitud posterior de escalada no se ejecutó por límite de uso del servicio de aprobación automática, sin veredicto de inseguridad. Tras la reanudación del usuario, la nueva solicitud fue autorizada y ejecutada. El inspector temporal cargó directamente un PNG para comprobar alpha y emitió aviso de exportación; no pertenece a producción. Importación y dos suites finales limpias. Los diagnósticos no se contabilizan como suites de aceptación.

**Evidencia/procedencia:** .godot/h5-fix-face-before.png, face-after.png, face-detail.png y table-{cinco tamaños}. La ilustración assets/ui/anatomical_body_v1.png no se presenta como screenshot. Sin commit/publicación; H6 sin iniciar. Baseline .godot/h5-fix-before.json.

**Auditoría ejecutada:** `python .godot/h5_t25_audit.py`, salida 0: 21 documentos/enlaces, 79 tareas (34 DONE, 49 verificadas, 45 pendientes), 51 decisiones y 15 aprobaciones coherentes. 50 archivos protegidos y 66 UID anteriores intactos, 67 UID actuales; ocho PNG comprobados, dos logs finales e importación limpios. Se corrigieron dos suposiciones del auditor: el baseline contenía un pycache ya ignorado (conservado) y las decisiones históricas no están todas ordenadas físicamente; se verifican IDs ordenados, sin cambiar su contenido. HEAD único intacto, sin remote ni cachés versionadas, git diff --check pasa. Manifiesto .godot/h5-t25-final.json. Ningún test Godot se repitió por estas correcciones documentales.

## V-030 — Refinamiento H5 y matriz final — 2026-10-23

H5-T19–24 implementadas y verificadas técnicamente. H5 READY_FOR_REVIEW, catorce tareas VERIFIED, aceptación/cierre APP-015 PENDING. H6 no iniciado. Entorno: Windows, Godot 4.7.2.stable.official.ed1daf0bf, Mobile/D3D12, RTX 4050 Laptop. Se usa el ejecutable de README desde C:/dev/organ-black-jack. No se afirma prueba física Android/iOS ni aceptación/escucha del propietario.

En la tabla, `nombre` significa `--path . --script res://tests/nombre.gd --log-file .godot/registro.log`; añadir `--headless` para ese modo. Render mediante Start-Process -WindowStyle Hidden -PassThru -Wait y `-- --capture`. Resultados finales: cero fallos y logs sin errores/avisos. Las cifras son las de cada ejecución indicada, no suma de reintentos.

| Suite / modo | Comprobaciones | Registro local |
| --- | ---: | --- |
| run_tests / headless, 24 casos | 5409 | h5-ref-final-run_tests.log |
| check_ui / headless, cinco tamaños | 88 | h5-ref-final-check_ui.log |
| check_resolution / headless, nueve escenarios | 836 | h5-ref-final-check_resolution.log |
| check_organs / headless, catorce escenarios | 1406 | h5-ref-final-check_organs.log |
| check_inventory / headless | 116 | h5-ref-final-check_inventory.log |
| check_shop / headless | 143 | h5-ref-final-check_shop.log |
| check_inventory_review / headless, ocho escenarios | 125 | h5-ref-final-check_inventory_review.log |
| check_shop_review / headless, nueve escenarios | 297 | h5-ref-final-check_shop_review.log |
| check_shop_process / cuatro procesos headless | 16 + 11 + 7 + 7 = 41 | h5-ref-process-shop-{prepare,resume,repurchase,verify}.log |
| check_save_process / tres procesos headless | 2 + 10 + 4 = 16 | h5-ref-process-save-{prepare,resume,verify}.log |
| check_visual_refinement / D3D12 | 118 | h5-ref-render-check_visual_refinement.log |
| check_organ_sequences / D3D12 | 136 | h5-ref-render-check_organ_sequences.log |
| check_visual / D3D12, nueve manos y reanudaciones | 332 | h5-ref-render-check_visual.log |
| record_eye_sequence / Movie Maker D3D12 | 4 | h5-ref-movie.log |

**Totales:** 8477 headless, 586 renderizadas y cuatro del recorrido grabado. Las fases de procesos se invocaron en orden con `-- --prepare`, `-- --resume`, `-- --repurchase` (solo tienda), `-- --verify`; cada fase en otro proceso. Importación final `--headless --path . --editor --import --quit --log-file .godot/h5-ref-final-import.log`, salida 0, limpia. Vídeo con `--path . --script res://tests/record_eye_sequence.gd --write-movie .godot/h5-ref-eye.avi --fixed-fps 30 --log-file .godot/h5-ref-movie.log`, salida 0.

**Cobertura:** CRT sin mutar snapshot/RNG, pausa/10 Hz/mipmaps; maniquí ratón/tacto, swipe vertical en bandeja aislada de 21 unidades sin seleccionar/equipar, mantener 180 ms para arrastrar, destinos sobre cuerpo y botones, equipo real, inválido inmutable, básico gratis, consulta bloqueada y persistencia. Totales públicos/oculta/ases/Hit/retirada, sin duplicación HUD, cinco tamaños y carcasas dentro de cámara. Once cartas sin taparlas ni solaparse. Apuesta y habilidad separadas, repetición de comandos bloqueada, carta X-RAY real y siguiente robo idéntico; WIN/LOSE/PUSH ambas ramas/cooldown, un sorteo y pago neto. Cierre durante apuesta/X-RAY y reapertura sin replay; cancelación y clic real OMITIR. Regresión de tienda, créditos, recompra, GAME OVER, recuperación y migración entre procesos.

**Revisión visual real:** inspeccionadas mesa/displays 360×640 y 450×800, maniquí y drag, once cartas, entrega/instrumento, X-RAY y acercamiento a ojo/mancha. Dos CRT capturados desde sus SubViewports. AVI real 450×800 a 30 FPS; no se afirma reproducción/escucha humana completa del vídeo. Archivos y pasos en H5_REFINEMENT. Se conservan capturas antes del refinamiento para comparación. No hay imágenes conceptuales presentadas como juego.

**Errores corregidos y reprobados:** preview de arrastre expandido por el layout; brillo insuficiente del maniquí; mancha bajo el suelo de bandeja; carcasa frontal fuera de encuadre; OMITIR visible pero interceptado por ContentMargin. Esta última prueba falló 1/136 antes del cambio de orden de capas y pasa 136/0 después. Las pruebas heredadas se adaptaron para esperar las secuencias entre acciones válidas; conservan sondas de doble input y pagos. Los helpers de scroll solo reciben descendientes reales.

**Rendimiento y límites:** CRT a 10 Hz, displays y maniquí bajo demanda, shader X-RAY temporal con cinco muestras, misma iluminación/renderer y agrupado estático. Muestra orientativa de escritorio: 16.65 ms por frame, 166 draw calls y 35644 primitivas en mesa 450×800; hubo procesos de verificación concurrentes y picos de transición, no benchmark móvil ni garantía de FPS. La fidelidad/ritmo/sonido siguen sujetos a APP-015. Sin plugins ni nuevos modelos de gameplay.

Auditoría ejecutada `python .godot/h5_ref_final_audit.py`, salida 0: 19 documentos/enlaces/anclas, 75 tareas (34 DONE, 48 verificadas, 41 pendientes), 50 decisiones y 15 aprobaciones coherentes. Conservados 49 archivos protegidos (modelos/recursos/configuración/escena/AGENTS) y 57 UID anteriores; 66 UID actuales. Diecinueve logs finales más importación limpios, 15 PNG válidos y AVI de 262 frames a 450×800/30 FPS. HEAD único y sin remotos, cachés excluidas, git diff --check pasa. Manifiesto .godot/h5-ref-final.json. Sin commit ni publicación.

## V-029 — H5-T21: maniquí y equipamiento interactivo

Windows, Godot 4.7.2 ed1daf0bf, Mobile/D3D12/RTX 4050. `--path . --script res://tests/check_visual_refinement.gd --log-file .godot/h5-ref-mannequin.log -- --capture`: **81 comprobaciones, 0 fallos**, salida 0, sin avisos. Incluye ratón y eventos ScreenTouch/ScreenDrag, cinco tamaños, guardar/equipar/sustituir, incompatible sin mutación, lectura durante mano, reanudar el perfil completo. Capturas reales del maniquí y arrastre revisadas. La revisión detectó preview sobredimensionado pese a 71 aserciones funcionales correctas; se añadió comprobación de tamaño y se corrigió el layout. Se mejoró la luz/material del soporte. No prueba en dispositivo táctil físico.

Regresión ejecutada con `--headless --path . --script res://tests/check_inventory.gd --log-file .godot/h5-ref-check_inventory.log`: 108/0; equivalente check_shop: 137/0. Ambas salida 0, sin avisos. Se adaptó ensure_control_visible solo a controles descendientes de la bandeja, conservando las aserciones. AnatomicalStation representa OrganEquipment; InventoryPanel emite las operaciones H3/H4 existentes y no conserva un inventario propio. Modelos y formato de guardado intactos. T21 VERIFIED técnicamente, pendiente aceptación artística conjunta.

## V-028 — H5-T19: claridad y monitores vivos

Godot 4.7.2.stable.official.ed1daf0bf, Windows Mobile/D3D12/RTX 4050. Importación `--headless --path . --editor --import --quit --log-file .godot/h5-ref-import.log`, salida 0. Ejecución `--path . --script res://tests/check_visual_refinement.gd --log-file .godot/h5-ref-monitors.log -- --capture`, salida 0: **12 comprobaciones, 0 fallos**, sin errores/avisos.

Mipmaps en ambos atlas y LINEAR_WITH_MIPMAPS, conservando PNG y pixelación del viewport. RetroSettings centraliza resolución, filtro y frecuencia/scanlines CRT. No había shader de grano/dithering. Dos pantallas 384×224 a 10 Hz con ECG/respiración/BPM y terminal separados, suspendidas detrás de inventario. Datos decorativos deterministas sin RNG de juego. Snapshot completo inmutable, frecuencia/pausa/reanudación y mipmaps comprobados. Capturas reales inspeccionadas: h5-ref-clean-table.png y h5-ref-monitor-0/1.png en .godot. Menos aliasing sobre cara/mesa y CRT con gráficos/números visibles. T19 VERIFIED entonces; maniquí/displays/secuencias se verifican después en V-029/030. Sin prueba física móvil ni modificación de PNG/modelos.

## V-027 — H5: presentación física, revisión visual y entrega — 2026-10-22

**Alcance:** H5-T11–18 implementados y verificados técnicamente, H5 READY_FOR_REVIEW. APP-014 PENDING para aceptación artística, escucha subjetiva y cierre expreso. H0–H4 conservan cierre; H6–H9 NOT_STARTED. No se atribuye aceptación personal al diseñador.

**Entorno:** Windows, Godot `4.7.2.stable.official.ed1daf0bf`, renderer Mobile/D3D12, NVIDIA GeForce RTX 4050 Laptop GPU. Mismo ejecutable de README y V-020. Desde la raíz, estos argumentos se pasan a Godot; render mediante Start-Process -WindowStyle Hidden -PassThru -Wait. Todas las ejecuciones finales de la tabla terminaron con salida 0, cero fallos y registros sin errores/avisos.

| Argumentos ejecutados | Resultado | Registro local |
| --- | --- | --- |
| --headless --path . --script res://tests/check_visual.gd --log-file .godot/h5-centered-headless.log | 267 comprobaciones; nueve casos y pruebas específicas | .godot/h5-centered-headless.log |
| --path . --script res://tests/check_visual.gd --log-file .godot/h5-centered-render.log -- --capture | 299 comprobaciones D3D12, incluidas 32 capturas | .godot/h5-centered-render.log |
| --headless --path . --script res://tests/check_ui.gd --log-file .godot/h5-centered-input.log | 88 comprobaciones de entradas y layout | .godot/h5-centered-input.log |
| --headless --path . --script res://tests/check_resolution.gd --log-file .godot/h5-verified-check_resolution.log | 9 escenarios, 836 comprobaciones | .godot/h5-verified-check_resolution.log |
| --headless --path . --script res://tests/check_shop.gd --log-file .godot/h5-ready-check_shop.log | 5 grupos, 137 comprobaciones | .godot/h5-ready-check_shop.log |
| --path . --script res://tests/check_shop.gd --log-file .godot/h5-ready-shop-render.log -- --capture | 5 grupos, 143 comprobaciones, seis capturas | .godot/h5-ready-shop-render.log |

Regresión de V-026: 8187 comprobaciones, logs h5-final-run_tests/check_organs/check_inventory/check_inventory_review/check_shop_review y las suites de UI/resolución indicadas. No se suman repeticiones como cobertura distinta. Modelos de órganos/tienda/inventario/guardado y continuidad entre procesos conservan V-020–023: 49 fuentes protegidas idénticas, no se presentan como nuevas ejecuciones H5. Las últimas modificaciones tras check_resolution/check_shop fueron el rótulo de apuesta durante manos largas, tipografía de botones de mesa y seguimiento del margen al redimensionar; comprobadas en check_ui/check_visual finales. Taller/tienda y secuencia de liquidación no cambiaron después de sus pruebas.

**Cobertura nueva:** cámara con cinco cues interrumpibles, retorno, reducción, silencio y preferencias separadas del perfil; controles y mundo dentro de cinco tamaños; agrupado de superficies indexadas/no indexadas sin perder triángulos. Mano de once cartas alcanzada mediante begin_hand/deal/hit en motor aislado, identidad real, disposición sin solapamientos, esquinas dentro de cámara y ninguna carta detrás del rótulo de apuesta. No se usa una mano ficticia sobre BETTING para esa captura.

Nueve casos verifican ocultación/revelación física, cartas visibles en pausa de resultado, vínculo del órgano por ID, geometría independiente tras agrupado, pérdida/cooldown/ambos PUSH, natural, GAME_OVER, recuperación H3 y mano sin órgano. Repetir render/result/deal durante liquidación no cambia snapshot económico/mazo/órganos. Recogida elimina ambas listas físicas; reabrir los nueve perfiles conserva saldo y no resucita cartas ni vuelve a pagar. Secuencia comercial con ratón: elegir/confirmar duplicado/equipar/consulta/pérdida/básico/recompra y reanudación, créditos 300 → 225 → 150; los botones Volver tienen texto que cabe en una línea.

**Hallazgos corregidos:**

- La primera expectativa de mute headless de V-026 exigía pausa aunque no había reproducción; corregida a silencio por pausa o stream detenido. Repeticiones finales pasan.
- Agrupar SurfaceTool con cilindros indexados y perfiles no indexados descartaba el delantal. Expansión explícita de triángulos con normales/UV y tratamiento de índices nulos; nueva prueba comprueba conservación. Un primer intento produjo SCRIPT ERROR por índices nulos: corregido antes de las ejecuciones finales, no se presenta ese registro como limpio.
- Selector de apuestas detrás de ContentMargin no recibía clics; se corrigió orden de capas. check_ui había fallado una comprobación y ahora pasa las 88.
- Fuente propia sin alias de menos/guion, botón Volver estrecho y navegación demasiado pequeña: alias/regeneración de fuente, anchos y fuente legible corregidos; capturas inspeccionadas.
- Captura inicial de once cartas seguía en BETTING y tapaba la mano con el selector. Fixture corregido a transiciones reales. Detectó además el rótulo APUESTA sobre una carta lateral; se desplaza a la pared superior cuando la mano ocupa los laterales y se verifica su separación. Los controles del fixture reflejan ahora el turno del crupier bloqueado.
+- La inspección posterior a 768×1024 detectó mundo desplazado respecto al HUD: el margen movía su padre sin modificar WorldArea. Se sigue sort_children de ContentMargin y se difiere la alineación hasta después del layout. Cinco nuevas comprobaciones de centrado, capturas corregidas y check_ui pasan; T12/T18 reabiertas y verificadas de nuevo antes de presentar APP-014.

**Inspección visual real del agente:** capturas de mesa a 360×640, 390×844, 450×800, 768×1024 y 1280×720; h5-case-0-turn.png (ojo/consulta y carta oculta), h5-case-2-result.png (WIN +20), h5-case-5-cleared.png (GAME_OVER), h5-eleven-cards.png (dos filas sin placa superpuesta), h4-shop-360x640.png y h4-workshop-after-loss.png. Imágenes locales en .godot; las de tienda conservan prefijo histórico h4. Se comprobaron composición, lectura, botones, manos, retirada y representación de estados. No se grabó vídeo ni se afirma revisión manual del usuario.

Comparación con la referencia recibida: mismos motivos y composición general de quirófano, lámpara, cirujano con implante, CRT, mesa y bandejas; geometría 3D iluminada y HUD independiente. Personaje más estilizado/menor densidad, menos microdetalle y luz menos contrastada; HUD reorganizado para controles H4. Diferencias explícitas en H5_REVIEW; **no se acredita fidelidad alta aceptada por pasar tests**. Los modelos básicos son representaciones sin nuevas habilidades. Audio es primera capa sintetizada, no mezcla final aceptada.

**Rendimiento medido:** ventana 450×800, muestra estable de 90 frames después de 0.5 s de asentamiento: 16.63 ms/frame en la ejecución final (16.67–16.68 en las anteriores), 111 draw calls y 32450 primitivas en RTX 4050. Capturas/carga/cambio de escena produjeron muestras TIME_PROCESS aproximadamente 21–82 ms; no se ocultan ni se confunden con el promedio estable. Shared materials, agrupado estático, resolución 3D reducida, un foco con sombra/dos rellenos y suspensión del viewport tapado. No es benchmark de Android/iOS, límite de memoria ni garantía de FPS móvil.

**Audio:** python .godot/h5_integrity.py, salida 0. Cinco WAV mono/22050 Hz, duración 0.13–6 s, pico máximo 7402/32767, sin clipping; bucle ambiente con diferencia de 145 unidades entre extremos. Eventos/silencio integrados y comprobados. No se ha escuchado subjetivamente la mezcla; H5-VIS-09 pide esa revisión al propietario.

**Documentación/entrega:** ART_DIRECTION, assets/README y generador explican procedencia; H5_PLAN traza ocho tareas; H5_REVIEW contiene diez recorridos exactos y diferencias. README, GAME_DESIGN, DECISIONS D-044–049, ROADMAP, PROJECT_STATUS, CHANGELOG y APP-014 sincronizados. Se corrige el estado que aún citaba V-024 o dejaba taller/matriz pendientes. Historial V-025/026 conservado, no reinterpretado como resultado final.

**Auditoría final ejecutada:** python .godot/h5_ready_audit.py, salida 0; manifiesto .godot/h5-ready-final.json. Dieciocho documentos con enlaces/anclas válidos, 69 tareas (34 DONE, 42 verificadas, 35 pendientes, 0 bloqueadas), diez hitos, 49 decisiones, 14 aprobaciones (APP-014 PENDING), 20 preguntas (5 resueltas/15 OPEN, 6 parciales). Once registros finales limpios y once capturas representativas presentes. 49 fuentes protegidas H4 y 43 UID previos intactos; 271 archivos no Markdown, 57 UID actuales, referencias de recursos válidas. Mismo único commit/rama, ningún remoto, cachés fuera de Git y git diff --check satisfactorio. El auditor inicial esperaba decisiones en orden físico numérico; se ajustó para respetar D-010/D-009 históricos sin reordenar ni cambiar IDs.

No cambia el perfil normal, no hace commit ni publica. APP-014 es el único paso pendiente para aceptar/cerrar H5; una petición de ajustes reabre su tarea correspondiente. Dispositivos físicos, tacto/áreas seguras/exportación y rendimiento móvil siguen H9.

## V-026 — Integración del taller y regresión H0–H4 — 2026-10-22

Godot 4.7.2, Windows. Comando por suite: Godot --headless --path . --script res://tests/NOMBRE.gd --log-file .godot/h5-final-NOMBRE.log.

| Suite ejecutada | Resultado |
| --- | --- |
| run_tests | 24 casos, 5409 comprobaciones |
| check_ui | 88 comprobaciones, cinco tamaños |
| check_resolution | 9 escenarios, 836 comprobaciones |
| check_organs | 14 escenarios, 1361 comprobaciones |
| check_inventory | 5 grupos, 108 comprobaciones |
| check_inventory_review | 8 escenarios, 104 comprobaciones |
| check_shop_review | 9 escenarios, 281 comprobaciones |

Total: 8187, cero fallos, salida 0 y sin errores/avisos finales. No se vuelven a ejecutar modelos aislados de tienda/guardado sin cambios; sus evidencias H4 siguen aplicando. Prueba check_shop adicional: 132 headless y 138 D3D12 con --capture, cinco resoluciones, salida 0; render limpio y tres capturas revisadas (móvil, horizontal y taller tras pérdida). Los textos pequeños detectados se ampliaron después; comparación final pendiente.

Diagnóstico anterior: logs h5-resolution-diagnostic mostraron AudioStreamWAV/PlaybackWAV aún retenidos al salir de headless, pese a las aserciones funcionales correctas. TablePresentation ya no solicita reproducción al servidor sin ventana y detiene/libera streams al salir. Las ejecuciones finales anteriores quedan limpias; no se ocultaron avisos ni se desactivó sonido en render.

python .godot/h5_integrity.py: salida 0; 49 fuentes protegidas H4 intactas. Cuatro fuentes previas UI cambian: table_ui, card_view, inventory_panel, shop_panel; el resto del desarrollo visual es nuevo. Cinco WAV propios, mono/22050 Hz, máximos 2439–7402 sobre 32767: sin clipping. No constituye escucha subjetiva.

tests/check_visual.gd añade verificación física; primera ejecución 249 comprobaciones, un fallo en expectativa de pausa cuando el servidor headless no reproduce. Expectativa corregida a silencio por pausa o reproducción detenida; repetición documentada posteriormente. Sin aceptación visual implícita ni prueba móvil física.

## V-025 — Primera integración visual H5 — 2026-10-22

Godot 4.7.2.stable.official.ed1daf0bf, Windows, Mobile/D3D12. Importación headless del editor limpia. tests/preview_casino.gd ejecutado headless y renderizado: 105 objetos directos, salida 0; primera captura del entorno inspeccionada.

Comando final: Godot --verbose --path . --script res://tests/check_visual_preview.gd --log-file .godot/h5-preview-render.log, mediante Start-Process oculto. Siete comprobaciones, cero fallos, salida 0, log sin errores/fugas. Cubre conexión a la presentación, dos cartas por mano/carta oculta, órgano físico tras compromiso, retirada completa y saldo final 80 sin otra liquidación. Perfil ShopReview aislado; no toca el perfil del jugador.

Antes, la variante headless pasó siete aserciones pero produjo errores p_size<=0 en CardView oculto y aviso ObjectDB. Se añadió guardia de tamaño, ocultación al recoger y liberación explícita de la escena en la prueba. El resultado renderizado final anterior no reproduce esos problemas. No afirmar que aquella ejecución headless estaba limpia ni que se ha repetido todavía.

Capturas .godot/h5-preview-betting.png, player.png y cleared.png. Inspeccionada player: entorno físico visible, crupier pequeño/esquemático y manos demasiado próximas; corrección artística pendiente. Taller aún no rediseñado. No es aceptación visual ni regresión completa. Móviles físicos no probados. Un intento de ejecución fue rechazado por límite temporal del servicio de revisión automática y no ejecutó Godot; el reintento final sí autorizado y ejecutado.

## V-024 — Cierre de H4 aprobado y comprobado — 2026-10-22

**Aprobación recibida:** «Apruebo APP-013: acepto y cierro H4; H5 sin iniciar». APP-013 APPROVED y D-043 ACCEPTED. H4 COMPLETED, sus cinco tareas DONE, sin pendientes ni bugs bloqueantes conocidos. No se atribuyen ejecuciones manuales específicas adicionales a la aceptación expresada.

**Ejecutado:** python .godot/h4_closure_audit.py, Windows, salida 0. Catorce documentos y enlaces comprobados; 69 tareas (34 DONE/verificadas, 35 pendientes, cero bloqueadas), diez hitos, 43 decisiones, 13 aprobaciones y 20 preguntas (5 resueltas, 15 OPEN; 6 parciales). H0–H4 COMPLETED, H5–H9 NOT_STARTED. APP-010–012 mantienen aprobación; no se repiten preguntas resueltas.

**Integridad:** los 107 archivos no Markdown y 43 UID del manifiesto .godot/h4-ready-final.json coinciden individualmente tras el cierre. No se modificaron código, escenas, recursos ni configuración. Fixture H3 conserva su SHA. Se comprueban los 16 logs finales existentes; no se vuelven a ejecutar suites Godot por cambios documentales. V-020–023 mantienen su evidencia y límites. Manifiesto final .godot/h4-closure-final.json, excluido de Git.

**Git:** git diff --check satisfactorio; mismo único commit ab6689274ce94fdee742afd769fba91e12f262f4, master, sin remotos. .godot ignorado y sin archivos versionados; no se crea commit ni se publica. Se conserva el trabajo previo H2/H3/H4.

**Archivos del cierre:** PROJECT_STATUS, ROADMAP, GAME_DESIGN, DECISIONS, CHANGELOG, README, docs/APPROVALS, H4_PLAN, H4_REVIEW y VALIDATION. Contadores, siguiente acción y ausencia de trabajo parcial actualizados. La guía queda como reproducción opcional, sin aceptación pendiente. Pruebas físicas móviles continúan H9; siguiente desarrollo H5 requiere autorización independiente.



## V-023 — H4-T05: demo, regresión y revisión final preparada

**Ejecuciones Godot: 2026-10-21. Consolidación documental y auditoría: 2026-10-22.** Windows, Godot 4.7.2.stable.official.ed1daf0bf; render Mobile/D3D12, NVIDIA GeForce RTX 4050 Laptop GPU. H4 READY_FOR_REVIEW, H4-T01 DONE y H4-T02–05 VERIFIED. Aceptación/cierre del diseñador PENDING APP-013; no hay reglas H4 por decidir ni fallos técnicos conocidos.

**Comandos ejecutados:** desde raíz, con el ejecutable de README. Todos terminaron con salida 0; logs finales sin errores/avisos.

| Argumentos | Resultado | Log local |
| --- | --- | --- |
| --headless --path . --script res://tests/check_shop_review.gd --log-file .godot/h4-review-headless.log | 9 escenarios, 281 comprobaciones, 0 fallos | .godot/h4-review-headless.log |
| --path . --script res://tests/check_shop_review.gd --log-file .godot/h4-review-render.log -- --capture | 9 escenarios, 284 comprobaciones, 0 fallos | .godot/h4-review-render.log |
| --headless --path . --script res://tests/run_tests.gd --log-file .godot/h4-final-blackjack.log | 24 casos, 5409 comprobaciones, 0 fallos | .godot/h4-final-blackjack.log |
| --headless --path . --editor --import --quit --log-file .godot/h4-ready-import.log | Importación final limpia | .godot/h4-ready-import.log |

Render ejecutado con Start-Process -WindowStyle Hidden -PassThru -Wait. Los tiempos de animación son los normales con --capture; el modo headless los acelera. El último import comprueba también el texto final del enum del Inspector: «Compra y recompra tras pérdida», único cambio cosmético posterior a las suites, sin variar escenarios ni lógica.

**Demo y cobertura:** tests/shop_review.tscn/gd, nueve escenarios deterministas con las reglas reales y PUSH 0.5 (solo se elige semilla). No edita el perfil normal: .godot/h4-review/case-N.json al ejecutar F6; la suite usa otro directorio único por ejecución. Resume Saved conserva el caso completo. Créditos iniciales 0 y acción DEV +300 explícita, debug/perfil aislado; no habilitada en F5.

check_shop_review comprueba mediante controles/clics: comprar a 75, confirmación duplicada sin segunda unidad/débito, almacenar/equipar comprado, apostar después de ver cartas y consultar la siguiente real; perder elimina unidad/equipo; básico gratuito sin habilidad/apuesta; recompra crea otra unidad con consulta funcional. Reabrir conserva snapshot completo, sin consulta/liquidación extra. Otros casos: descubrimiento separado de propiedad/desbloqueo; victoria y cooldown almacenado/reabierto/reequipado hasta cambio de crupier; ambas ramas PUSH, GAME_OVER con créditos y taller accesibles/reinicio sin regalo, migración v1 con consulta usada/copia, natural y mano sin órgano. Créditos 300 → 225 → 150 en el recorrido completo; fichas se liquidan aparte.

**Inspección visual realizada por el agente:** tres PNG 360×640, .godot/h4-review-receipt.png, h4-review-repurchased-query.png y h4-review-discovered-locked.png. Recibo/225 créditos/unidad almacenada, consulta 6 ♣ recuperada tras recompra y tipo descubierto todavía bloqueado/sin propiedad; controles dentro de la ventana y legibles. La guía aclara que SALDO TOTAL incluye la apuesta comprometida, manteniendo H1.

**Regresión:** run_tests se ejecutó porque faltaba evidencia de esta suite con la integración H4, aunque core no cambió. Incluye 500 rondas con semillas, reglas/naturales/ases, mazo/fichas, acciones fuera de fase, liquidación única y escena/controlador. Las suites de modelos y guardado V-020 y de UI/órganos/inventario/resoluciones V-021 ya verificadas no se repiten: sus fuentes permanecen idénticas. V-021 cubre cinco resoluciones Windows y seis capturas; V-022 añade 38 comprobaciones en cuatro procesos y archivo H3 auténtico.

**Entrega:** docs/H4_REVIEW.md contiene recorrido manual de 20 pasos y los nueve casos sin editar código; docs/H4_PLAN.md documenta arquitectura, archivos y 30 criterios H4-C01–30 trazados a evidencia. Estado/roadmap/diseño/decisiones/README/changelog/APP-013 sincronizados; la demora en reflejar demo/procesos terminados era documental.

**Auditoría final ejecutada el 2026-10-22:** python .godot/h4_ready_audit.py, salida 0. Catorce documentos/enlaces, 69 tareas (30 DONE, 34 verificadas, 39 pendientes, 0 bloqueadas), 42 decisiones, 13 aprobaciones (APP-013 PENDING) y 20 preguntas (5 resueltas, 15 OPEN; 6 parciales). H0–H3 COMPLETED, H4 READY_FOR_REVIEW y H5–H9 NOT_STARTED; matriz de 30 criterios y nueve etiquetas de escenarios coherentes con la guía.

Las 99 fuentes del baseline V-021 conservan su hash normalizado LF; se añaden ocho archivos no Markdown (demo, suites, UID y fixture), total 107 y 43 UID. Core, renderer/project.godot, casino_table.tscn, AGENTS y UID previos intactos respecto al inicio H4. SHA del fixture H3 idéntico al de V-022. Dieciséis logs finales limpios, capturas presentes, git diff --check satisfactorio, mismo único commit y sin remotos; .godot ignorado. Manifiesto .godot/h4-ready-final.json. Las primeras aserciones del auditor temporal se ajustaron para contar también APP-001/002 en su tabla histórica y reconocer el texto con negrita de 0.5; no eran fallos de código ni datos del juego.

**Límites:** no atribuir ejecución de tests nuevos el 2026-10-22 ni revisión personal al diseñador. No hay pruebas físicas Android/iOS, exportación ni rendimiento móvil (H9); no hay arte H5, runs/extracción H6 ni recompensas/casinos H7. Todo el alcance técnico H4 está terminado; solo queda revisión/aceptación APP-013. Sin commit ni publicación.



## V-022 — H4-T05: persistencia comercial entre procesos — 2026-10-21

Godot 4.7.2.stable.official.ed1daf0bf, Windows headless. Cuatro ejecuciones independientes, en orden, usando el ejecutable de V-020 desde la raíz:

- --headless --path . --script res://tests/check_shop_process.gd --log-file .godot/h4-process-prepare-final.log -- --prepare: **14 comprobaciones**, salida 0.
- Misma orden con resume: **10 comprobaciones**, salida 0.
- Misma orden con repurchase: **7 comprobaciones**, salida 0.
- Misma orden con verify: **7 comprobaciones**, salida 0.

**Total 38, sin fallos/avisos finales.** Cada proceso terminó antes de abrir el siguiente. Perfiles solo en .godot/h4-process/: compra y equipo → consulta comprometida → salir → reanudar → pérdida y básico → salir → recompra/equipo → salir → validar saldo, propiedad, equipo y registro; confirmación obsoleta no repite compra. Se compara el snapshot completo entre procesos, incluido mazo, cursor, fichas, RNG y consulta.

**Migración de archivo real H3:** nuevo tests/fixtures/h3_profile_v1.json conserva una copia exacta del anterior perfil aislado .godot/h3-process/profile.json. SHA-256 5c76269791468416efed8f8076e160726a63e6a49061cc2acca099a3665e2908; sobre/checksum válido. No contiene datos del jugador. Se migra mediante el controlador, conservando todos los campos v1 y una copia binaria anterior; sin inventar unidades/créditos/compras, sin repetir pérdida ni sorteo al reabrir v2. Procedencia y particularidad histórica de probability=0.0 en tests/fixtures/README.md: ese archivo solo se carga, sin jugar manos nuevas. Las partidas H4 de esta prueba y de la demo usan 0.5, controladas por semilla.

**Incidencias de pruebas resueltas:** primera ejecución falló porque export_enum no admite una coma dentro de una etiqueta; cambiado el texto del caso. La comparación entre un JSON recién leído y objetos tipados distinguía números float/int: se normaliza únicamente la comparación de prueba pasando ambos snapshots por JSON, con cotejo adicional Python que confirmó identidad de los campos antiguos. No se cambió el código de producción ni la migración. La ejecución incompleta se detuvo y se repitieron las cuatro fases; logs iniciales conservados.

**Archivos:** tests/shop_review.gd/.tscn, tests/check_shop_process.gd y UID, fixture/README. La demo se usa como fuente de datos deterministas; su revisión UI completa está en curso, no se atribuye aquí una validación visual. V-020/021 siguen vigentes, fuentes de producción intactas. Estado de aquel incremento: H4 IN_PROGRESS; la demo y matriz se terminaron después en V-023, arriba.

## V-021 — H4-T04, taller/tienda integrados — 2026-10-21

**Alcance:** siguiente tarea documentada H4-T04; modelos H4-T02/03 integrados. H4 IN_PROGRESS, T02/03/04 VERIFIED; no cierre ni inicio de H5. Reutiliza V-020 sin repetir sus suites de modelos/codec, que no cambiaron en esta unidad.

**Entorno:** Windows, Godot 4.7.2.stable.official.ed1daf0bf. Headless y render Mobile/D3D12 con NVIDIA GeForce RTX 4050 Laptop GPU; sin cambios de renderer. Perfiles aislados en .godot/h4-ui-<ticks>/, sin leer/escribir el perfil del jugador.

**Comandos reales:** ejecutable de V-020, desde raíz. Para importación: --headless --path . --editor --import --quit --log-file .godot/h4-import-ui-final.log, salida 0 limpia. Para cada suite headless: --headless --path . --script res://tests/<nombre>.gd --log-file <log>. Resultados:

| Suite | Comprobaciones | Log local | Resultado |
| --- | ---: | --- | --- |
| check_shop | 5 grupos, 132 | .godot/h4-check_shop-final.log | salida 0, sin fallos |
| check_ui | 88 | .godot/h4-check_ui-integration.log | salida 0, sin fallos |
| check_resolution | 9 escenarios, 836 | .godot/h4-check_resolution-integration.log | salida 0, sin fallos |
| check_organs | 14 escenarios, 1361 | .godot/h4-check_organs-integration.log | salida 0, sin fallos |
| check_inventory | 5 grupos, 108 | .godot/h4-check_inventory-integration.log | salida 0, sin fallos |
| check_inventory_review | 8 escenarios, 104 | .godot/h4-check_inventory_review-integration.log | salida 0, sin fallos |

**Renderizado:** --path . --script res://tests/check_shop.gd --log-file .godot/h4-check_shop-render-final.log -- --capture. Proceso iniciado con Start-Process -WindowStyle Hidden -PassThru -Wait; salida 0, **5 grupos/138 comprobaciones**, sin errores/avisos. Ventanas 360×640, 390×844, 450×800, 768×1024 y 1280×720. Seis PNG .godot/h4-shop-<ancho>x<alto>.png y .godot/h4-workshop-after-loss.png. El agente inspeccionó visualmente tienda 360×640, tienda 1280×720 y taller tras pérdida: navegación/confirmación dentro del panel, lista desplazable y básico mostrado sin habilidad. Esto no es aceptación del diseñador ni prueba de móvil físico.

**Cobertura:** clics reales mesa→taller→tienda→confirmación, precio/debito 75, doble confirmación y compra deliberada posterior, unidad almacenada, navegación/cancelación sin duplicar; saldo persistido y recarga completa. Desarrollo desactivado en perfil normal; concesión explícita 300/descubrir/desbloquear en perfil aislado, estados desconocido y bloqueado. Catálogo RARE/UNIQUE solo con fixtures sin nuevas habilidades; exclusivos no confirmables, básicos informativos sin compra.

Compra→equipar→apostar después de repartir→consultar próxima carta real sin consumir→perder→equipo vacío→básico gratuito→recompra→recuperar habilidad. Cartas retiradas, fichas/mazo conservan reglas; perfil consultado reabierto sin nueva consulta/liquidación. Bloqueo por selección/turno, inventario consultable durante turno; GAME_OVER conserva créditos y permite tienda. Nueva partida conserva compras, sin otro regalo. Migración real del controlador v1→v2 con copia idéntica; fallo de guardado después de comprar bloquea acciones y Reintentar guarda sin nuevo débito/instancia.

**Incidencias corregidas durante la unidad:** el primer import detectó inferencia insuficiente del tipo de rareza en ShopPanel; declaración String explícita, import final limpio. Primera prueba de navegación falló por clicar justo al redimensionar sin esperar layout; se esperan seis frames y pasa. Versiones anteriores de check_shop: 4 grupos/127 headless y 133 render, satisfactorias tras corregir la espera; la versión final añade el quinto grupo de categorías, 132/138. No se repiten las demás regresiones por ese cambio exclusivo de pruebas.

**Archivos:** scripts/ui/shop_panel.gd y UID, inventory_panel.gd, table_ui.gd, scripts/systems/game_controller.gd; tests/check_shop.gd y UID; documentación de seguimiento/diseño/uso. Scripts/core y recursos/política comercial V-020 intactos en esta unidad.

**Auditoría documental/integridad:** python .godot/h4_ui_audit.py, salida 0: 12 documentos y enlaces válidos, 69 tareas (30 DONE, 33 verificadas, 39 pendientes, cero bloqueadas), 42 decisiones y APP-010/011/012 APPROVED. Manifest .godot/h4-ui-audit.json: 99 archivos no Markdown; UID previos, scripts/core, project.godot, casino_table.tscn y AGENTS intactos respecto al baseline H4. Logs finales limpios; git diff --check pasa, mismo único commit ab6689274ce94fdee742afd769fba91e12f262f4 y sin remotos.

**Límites y siguiente unidad H4-T05:** escena F6 de revisión manual aún pendiente, matriz final y continuidad comercial con procesos separados; check_shop recarga la escena dentro de un proceso. El anterior check_save_process verifica H3, no se atribuye a compras H4. No se reejecutaron run_tests/run_inventory_tests/run_organ_tests/run_shop_tests/run_save_tests en esta unidad sin cambios de sus modelos; mantienen V-020 o evidencia previa. No hay prueba Android/iOS física. No solicitar cierre H4 todavía.


## V-019 — DOC-T03, reorganización documental del roadmap — 2026-10-21

**Alcance:** nuevo H5 visual aprobado, desplazamiento de hitos futuros y dirección artística propia, sin implementar gameplay ni arte. H3 sigue COMPLETED por APP-009/D-037; H4 conserva NOT_STARTED. H5–H9 NOT_STARTED. Decisión D-038 ACCEPTED; no requiere otra aprobación.

**Trazabilidad:** tabla en docs/ROADMAP_MIGRATION. Los 60 IDs previos de tareas conservan identidad/estado; se agregan DOC-T03 y H5-T11–18. Las preguntas mantienen sus 20 IDs; Q-H7-01 pasa a parcialmente resuelta por la dirección aprobada. El primer entorno 3D antes concentrado en H7 se entrega en H5 y se amplía en H8; economía/runs H6, casinos/recompensas H7 y móvil H9. No se elimina contenido ni se reciclan IDs.

**Verificación ejecutada:** `python .godot/roadmap_check.py`, Windows, salida 0. Once documentos, diez hitos, 69 tareas (29 DONE/verificadas, 40 pendientes, cero bloqueadas), 38 decisiones, nueve aprobaciones y 20 preguntas (15 OPEN, seis parcialmente resueltas). Comprobados IDs previos/ubicación actual, estados, contadores, enlaces y conservación exacta de los bloques históricos contra .godot/roadmap-before.json. Registro local .godot/roadmap-audit.json. La primera auditoría detectó un espacio al final de una línea nueva del roadmap; corregido y repetida satisfactoriamente. `git diff --check` final pasa.

**Integridad/Git:** las 80 fuentes de V-017/V-018 coinciden individualmente con el baseline; ningún archivo de scripts/tests/scenes/resources/configuración añadido, eliminado o modificado. Digest LF conservado `bedddaabc981a0c20ff11994aa4f767398b41adab8efc05259f5ab79b21754a9`. AGENTS y prompt_continuar intactos. Mismo HEAD `ab6689274ce94fdee742afd769fba91e12f262f4`, sin remotos ni commits; artefactos temporales en .godot ignorados. Pruebas Godot V-014–017 conservadas sin repetirlas por cambios documentales. DOC-T03 DONE; ningún desarrollo de H4/H5 iniciado.

**Archivos de esta unidad:** ROADMAP, PROJECT_STATUS, GAME_DESIGN, DECISIONS, CHANGELOG, README, docs/VALIDATION, docs/APPROVALS, docs/H3_PLAN y nuevo docs/ROADMAP_MIGRATION. AGENTS y prompt_continuar inspeccionados, sin referencias futuras que requieran cambios. Historial de decisiones D-001–037, aprobaciones APP-001–009, validaciones V-001–018 y entradas anteriores del CHANGELOG conservado.

**Conflictos tratados:** reparto primera entrega/ampliación artística, distinción entre una run con cuatro enfrentamientos y «cuatro runs», jefe jugable H6/recompensas H7/arte H8 y contrato económico H4/H6 sin ciclo de implementación. Gratuidad/habilidades de básicos, contabilidad y reglas de órganos no se reabren. Alcances definitivos de assets/audio se concretarán al iniciar sus hitos, sin bloquear esta documentación.

## V-018 — Registro y comprobación del cierre H3 — 2026-10-21

- **Aprobación:** «Apruebo APP-009: acepto y cierro H3; H4 sin iniciar», recibida el 2026-10-20 y ratificada el 2026-10-21. APP-009 APPROVED y D-037 ACCEPTED. H3 COMPLETED, H3-T01–07 DONE; H4–H8 NOT_STARTED.
- **Ejecutado:** `python .godot/h3_closure_check.py`, Windows, salida 0. Diez documentos, 60 tareas (28 DONE/verificadas, 32 pendientes, cero bloqueadas), 37 decisiones, 20 preguntas (15 OPEN) y nueve aprobaciones; estados, contadores, IDs y enlaces coherentes. `git diff --check` satisfactorio. Ningún bug bloqueante conocido.
- **Integridad:** las 80 fuentes de V-017 coinciden individualmente con el baseline `.godot/h3-closure-before.json`; digest LF `bedddaabc981a0c20ff11994aa4f767398b41adab8efc05259f5ab79b21754a9`. UID, código, escenas, pruebas y configuración intactos. No se repiten suites Godot; V-014–017 siguen vigentes. Manifest `.godot/h3-closure-final.json` ignorado por Git.
- **Archivos actualizados:** PROJECT_STATUS, ROADMAP, DECISIONS, GAME_DESIGN, README, CHANGELOG, docs/APPROVALS, docs/H3_PLAN y este registro. Trabajo previo conservado; mismo HEAD `ab6689274ce94fdee742afd769fba91e12f262f4`, sin remotos ni commit nuevo.
- **Pendientes H3:** ninguno. Aceptación del diseñador registrada sin atribuirle ejecuciones manuales específicas no relatadas. Pruebas móviles físicas continúan en su hito futuro; el cierre no inicia H4 ni autoriza publicación.

## V-017 — H3-T07, matriz y revisión final — 2026-10-20

**Alcance:** terminar todas las tareas técnicas/comprobaciones H3. Matriz de 24 criterios con funciones de test y evidencia en [H3_PLAN.md](H3_PLAN.md#matriz-h3-t07-consolidada); todos PASS en el alcance Windows. H3 READY_FOR_REVIEW, aceptación manual/cierre pendientes [APP-009](APPROVALS.md#app-009--revisión-manual-y-cierre-de-h3).

**Fuentes añadidas:** `tests/inventory_review.gd`, `.tscn`, `tests/check_inventory_review.gd` y dos UID. Ocho casos deterministas; perfil independiente por caso en `.godot/h3-review/`, opción Resume Saved para cierre/apertura manual. Caso de cinco espacios sin persistencia usa especiales de prueba sin habilidad y segundo ojo; no amplía catálogo ni altera producción. La suite usa otro directorio único por ejecución.

**Ejecuciones realizadas:** Windows, Godot `4.7.2.stable.official.ed1daf0bf`, ejecutable de README. Argumentos desde raíz del proyecto; todos con salida **0**, sin errores de scripts en sus logs.

| Argumentos | Resultado | Registro local |
| --- | --- | --- |
| `--headless --path . --editor --import --quit --log-file .godot/h3-review-import.log` | Importación correcta; UID de dos scripts generados. | `.godot/h3-review-import.log` |
| `--headless --path . --script res://tests/check_inventory_review.gd --log-file .godot/h3-review-headless.log` | Ocho escenarios, **104 comprobaciones, 0 fallos**. | `.godot/h3-review-headless.log` |
| `--path . --script res://tests/check_inventory_review.gd --log-file .godot/h3-review-render.log -- --capture` | Ocho escenarios, **107 comprobaciones, 0 fallos**, incluye tres capturas. D3D12/Forward Mobile/RTX 4050. | `.godot/h3-review-render.log` |

**Qué se comprobó:** la escena F6 real, selección UI de cada uno de los cinco tipos y apuesta de una sola instancia, pérdida únicamente del órgano elegido, 15 → consulta 4 ♣ → cierre/reapertura → Pedir 19 → victoria 120. Cooldown conservado al desequipar, cerrar, abrir y reequipar; otro crupier lo libera. Ambos PUSH al 0.5 real con semilla controlada, un solo sorteo, saldo 100; pérdidas/reemplazos no se deshacen al reanudar. GAME_OVER con cero fichas, reinicio conserva básico sin regalo. Archivo inválido permanece intacto tras reintento/reapertura. Caso sin órganos gana 120. Todos los casos jugables recogen las cartas y comparan el snapshot completo tras reabrir.

La nueva suite acciona señales y métodos; las pruebas de ratón físico simulado siguen V-016. En render usa tiempos normales. El agente inspeccionó `.godot/h3-review-five-slots.png`, `h3-review-query-15.png` y `h3-review-invalid.png` a 360×640: inventario desplazable, controles accesibles, consulta legible y recuperación explícita. No equivale a revisión del diseñador ni pruebas Android/iOS.

**Evidencia conservada:** las 75 fuentes de V-016 se contrastan sin cambios por SHA-256 LF con `.godot/h3-unit-final.json`. No se repiten modelos ni regresiones sobre las mismas fuentes. Siguen aplicando V-014 (108/670), V-015 (251) y V-016 (5409/88/836/1361, integración 108/118 y tres procesos 2+9+4), todas sin fallos finales. Las cinco resoluciones de V-016 y naturales H1/H2 mantienen esa evidencia.

**Documentación:** corregidos párrafos residuales de GAME_DESIGN que negaban inventario/guardado o dejaban abiertas reglas aprobadas. PROJECT_STATUS/ROADMAP, matriz, README, CHANGELOG y APP-009 sincronizados. No cambia ninguna decisión de gameplay. H3-T01 DONE, T02–07 VERIFIED; únicamente aceptación/cierre pendientes. Sin fallos técnicos conocidos, sin commit ni H4. Dispositivos físicos/exportación/rendimiento siguen H8.

**Auditoría final ejecutada:** `python .godot/h3_final_check.py`, salida 0. Diez documentos; 60 tareas (22 DONE, 28 verificadas, 38 pendientes, cero bloqueadas); 36 decisiones, 20 preguntas (15 OPEN), nueve aprobaciones. Enlaces, IDs, estados y contadores coherentes; matriz con 24 filas únicas y APP-009 PENDING. Logs finales sin errores. Los 21 UID previos a H3, núcleo blackjack, configuración y AGENTS intactos; UID nuevos presentes. HEAD sigue `ab6689274ce94fdee742afd769fba91e12f262f4`, sin remotos; `git diff --check` pasa y `.godot/` continúa excluido.

**Identificación de fuentes:** 80 archivos, SHA-256 LF según el método V-016: `bedddaabc981a0c20ff11994aa4f767398b41adab8efc05259f5ab79b21754a9`. Manifest local `.godot/h3-review-final.json`. Comparación individual satisfactoria de las 75 fuentes anteriores y únicamente cinco archivos nuevos de revisión (incluidos UID). Comprobador y manifest son artefactos locales ignorados, no dependencias del juego.

## V-015 — H3, codec y almacenamiento aislados — 2026-10-19

Windows, Godot 4.7.2, headless. Comando: --headless --path . --script res://tests/run_save_tests.gd --log-file .godot/h3-save-tests.log. Resultado final: **251 comprobaciones, 0 fallos, salida 0**, sin errores runtime en el log final. Incluye cada fase, consulta con 15/carta exacta, liquidaciones/naturales/PUSH, pérdidas/básicos/cooldown, archivos ausentes/interrumpidos/corruptos y recuperación vacía. Se corrigieron un error inicial de sintaxis, arrays de fixtures no tipados y conversión float/int JSON; las primeras ejecuciones no se contabilizan como satisfactorias. Evidencia aislada, anterior a integrar la mesa.

## V-016 — H3-T05/06, integración verificada — 2026-10-20

Godot 4.7.2 en Windows. Importación --headless --path . --editor --import --quit: salida 0, sin errores. Scripts con --headless --path . --script res://tests/<suite>.gd:

| Suite | Resultado final registrado | Log local |
| --- | --- | --- |
| run_tests | 24 casos / 5409 comprobaciones, 0 fallos | .godot/h3-resume-rules.log |
| check_ui | 88 comprobaciones, 0 fallos | .godot/h3-resume-check_ui.log |
| check_resolution | 9 escenarios / 836 comprobaciones, 0 fallos | .godot/h3-resume-check_resolution.log |
| check_organs | 14 escenarios y smoke F6 / 1361 comprobaciones, 0 fallos | .godot/h3-resume-check_organs.log |
| check_inventory (cinco grupos) | 108 comprobaciones, 0 fallos; incluye carga desde cada corte de reparto, crupier y GAME_OVER | .godot/h3-integration.log |
| check_save_process, tres procesos distintos | --prepare: 2; --resume: 9; --verify: 4 comprobaciones, todas sin fallos | .godot/h3-process-*.log |

Todos esos procesos terminaron con salida 0 y logs finales sin errores. Las primeras pasadas de UI/resolución/review mostraron referencias al antiguo nodo Footer: fueron corregidas hacia InventoryAction y repetidas; aquellas pasadas con runtime errors no se consideran válidas pese a su salida 0. Las fixtures desactivan persistencia o usan rutas bajo .godot; no emplean el perfil real.

Render final D3D12/Forward Mobile/RTX 4050: check_inventory -- --capture, **cinco grupos/118 comprobaciones/0 fallos** (incluye diez capturas), salida 0. Inspeccionadas imágenes finales del inventario 360×640, selector de corazón fixture con objetivo táctil de 132 unidades, y recuperación confirmada; inspección anterior adicional de inventario 390×844 y 1280×720, consulta con 15 y básico tras pérdida. Ventanas 450×800 y 768×1024 también comprobadas automáticamente. Selector, cabecera y botón Inventario quedan dentro del viewport real con varios equipados. La versión anterior de cuatro grupos dio 81 comprobaciones; queda sustituida por esta ejecución final.

**Unidad terminada:** carga desde DEALING (0, 1, 2 y 3 cartas), PLAYER_TURN, DEALER_TURN, RESOLUTION, BETTING y GAME_OVER; cartas retiradas no reaparecen. Compromiso y consulta sobreviven cierre real; resultado de PUSH y pago no se repiten. Inventario y básico sobreviven Nueva partida sin especial nuevo. Archivo corrupto preservado y confirmación de perfil vacío comprobadas con ratón; fallo de escritura bloquea acciones y reintento conserva la operación. Los tres procesos de persistencia usan -- --prepare, -- --resume y -- --verify, secuencialmente.

Dos llamadas previas no se ejecutaron por límite del revisor automático, sin rechazo por riesgo; se retomaron mediante el mismo mecanismo y pasaron. Importación final --headless --path . --editor --import --quit, salida 0, log .godot/h3-final-import.log, genera UID de suites nuevas. No quedan ejecuciones pendientes de esta unidad. H3-T07 conserva consolidación de matriz y aceptación manual; Android/iOS no probados. Los modelos V-014/015 intactos no se repitieron.

**Auditoría documental e integridad de la unidad:** `python .godot/h3_unit_check.py`, salida 0: diez documentos, 60 tareas (22 DONE, 27 verificadas, 38 pendientes, 0 bloqueadas), 36 decisiones, 20 preguntas (15 OPEN), ocho aprobaciones, enlaces locales y resúmenes coherentes. Los 21 UID anteriores a H3, `scripts/core/`, `project.godot` y AGENTS coinciden con el baseline inicial; UID nuevos presentes. Mismo HEAD local y ningún remoto; `git diff --check` sin errores y `.godot/` excluido.

Fuentes de la unidad: **75 archivos** en scripts/tests/scenes/resources más project.godot, casino_table.tscn, icon.svg e icon.svg.import. SHA-256 conjunto **`b16e3b530a4c9df872cec8d06207c4da00ee2043ba0e85eb9852634a18b7a713`**: orden por ruta POSIX, cada ruta UTF-8 + NUL + contenido con CRLF normalizado a LF + NUL. Manifest local regenerable `.godot/h3-unit-final.json`; no sustituye Git ni se incluye en él. Comparar este digest antes de repetir pruebas de fuentes intactas.

## V-014 — H3, primera unidad de modelos — 2026-10-19

Windows, Godot `4.7.2.stable.official.ed1daf0bf`, headless. Ejecutable local indicado en README. Comandos: `--headless --path . --editor --import --quit`, seguido de `--headless --path . --script res://tests/run_inventory_tests.gd` y `res://tests/run_organ_tests.gd` con `--log-file .godot/h3-<suite>.log`. Salidas 0: importación sin errores; inventario **108 comprobaciones/0 fallos**; regresión H2 **28 casos/670 comprobaciones/0 fallos**.

Cubre eventos e identidad, reconstrucción atómica, compatibilidad/equipamiento múltiple, seleccionar cada tipo aprobado como único órgano por mano, pérdida/cooldown y reutilización de básicos sin habilidad ni apuesta. Fuentes: OrganInventory, OrganDefinition, OrganEquipment, OrganReplacementSystem, PlayerProfile, OrganWagerSystem, cinco recursos básicos y nueva suite. El controlador/UI y la persistencia aún no están integrados en esta unidad; no acredita juego completo ni revisión visual.

Auditoría V-20261018, realizada el **2026-10-18 (Europe/Madrid)** sobre las fuentes identificadas abajo. V-001–V-006 se ejecutaron antes de existir repositorio Git. El versionado local posterior se sigue en H0-T04/PROJECT_STATUS, sin atribuir commits retroactivos a esas ejecuciones. Esta ficha conserva los resultados aunque se borre la caché; los logs completos y capturas son artefactos locales ignorados y regenerables.

## Entorno y alcance

La evidencia de H2 del 2026-10-19 está en **V-010** al final. Las secciones V-001–V-009 y sus hashes conservan auditorías históricas; no describen ausencia actual de órganos ni autorizaciones posteriores.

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

## V-009 — Combate, economía, riesgo y aprobaciones (2026-10-19)

**Alcance:** DOC-T01, exclusivamente documental. Revisados AGENTS, GAME_DESIGN, DECISIONS, ROADMAP, PROJECT_STATUS, CHANGELOG, README, esta ficha y nuevo docs/APPROVALS. Antes se conservaban cuatro documentos con anotaciones del commit/cierre; el baseline tomó ese estado real, no una restauración de HEAD. No se reabrieron H0/H1 ni se alteró la ficha/alcance de H2.

**Comando ejecutado en Windows/PowerShell:** `python .godot/check_combat_docs.py`; salida **0**, **0 fallos**. Ejecuta también el comprobador documental previo y contrasta `.godot/combat-doc-before.json`. Comprobadores/manifest/logs son artefactos temporales ignorados, no dependencias nuevas ni código del juego. Resultado local: `.godot/combat-doc-check.log`.

- **9 documentos**, **9 hitos**, **57 tareas** (55 de hitos + INF-T01 + DOC-T01); 13 DONE/verificadas, 44 pendientes, 0 bloqueadas. IDs anteriores conservados, estados/detalles/contadores/enlaces contrastados; H0/H1 COMPLETED, H2–H8 NOT_STARTED.
- **24 decisiones**, incluidas D-017 SUPERSEDED por D-021 y relación inversa, D-018–D-021/D-024 ACCEPTED; D-009/D-022/D-023 PROPOSED. **20 preguntas:** 1 resuelta y 19 OPEN (5 parciales, 14 pendientes). APP-001/002 documentan aprobaciones ya recibidas, sin solicitudes nuevas.
- Revisados los contratos de cuatro rivales, saldos, mínimo excepcional, solvencia, derrota tras animaciones, extracción neta y ×2 en fichas. Aritmética/conservación comprobadas en **6 ejemplos de tabla** y presencia del **ejemplo de natural limitado 30 → 25**. No son pruebas de una mecánica implementada; H5 aún no existe en código.
- **31 archivos no documentales** comparados por SHA-256 antes/después, incluidos código, pruebas, escenas, assets, UID, importación y configuración: intactos. Los **26 hashes históricos** siguen coincidiendo. Fichas H0, H1 y H2 del roadmap idénticas al baseline; planificación de H5 ampliada sin iniciar el hito.
- `git rev-parse HEAD` y `git rev-list --count HEAD`: mismo `ab6689274ce94fdee742afd769fba91e12f262f4`, **1 commit**. Sin cambios preparados ni remotos. Diff limitado a Markdown; único archivo nuevo no ignorado: docs/APPROVALS. `git diff --check`: salida 0. Ningún commit nuevo ni publicación.

**Hallazgo de trazabilidad:** `rg` en todos los Markdown/textos del proyecto y `git grep` en HEAD no encontraron el antecedente de ×2 en créditos. El propio encargo actual describe la decisión histórica y su reemplazo; se registra D-017 como reconstrucción explícita, sin fecha/ID originales inventados, sustituida por D-021. Las preguntas especiales (redondeo, mínimos límite, empate/desafío, natural ×2) se conservan OPEN; no se necesitaron respuestas para documentar las reglas confirmadas.

**Límites:** no se ejecutaron Godot ni nuevas pruebas de gameplay; las evidencias V-001–V-005 anteriores siguen aplicando al prototipo intacto. La auditoría valida documentos y ausencia de cambios, no la implementación futura de economía, riesgo o cerebro.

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

## V-010 — Implementación y verificación técnica de H2 — 2026-10-19

**Alcance al presentar V-010:** H2-T01–06; D-025/026 y APP-003/D-027 aprobadas. H2 quedó READY_FOR_REVIEW hasta la aceptación APP-004. Posteriormente el usuario la aprobó: H2 COMPLETED por D-028, registro del cierre en V-011. H0/H1 conservan su cierre y H3–H8 no se inician.

**Entorno real:** Windows, `4.7.2.stable.official.ed1daf0bf`; D3D12 12_0, Forward Mobile, NVIDIA GeForce RTX 4050 Laptop GPU. Renderer, `project.godot` y `casino_table.tscn` sin cambios. Ejecutable y comandos base en README; se añade `--log-file` antes de `--` para conservar el registro. Importación final de clases ejecutada con acceso normal a ajustes de Godot, salida 0 sin errores de scripts.

| Comando / comprobación realizada | Resultado | Salida | Registro local |
| --- | --- | ---: | --- |
| `--headless --path . --editor --import --quit` | Clases nuevas y escenas cargadas, sin errores de script/escena. | 0 | `.godot/h2-import-full.log` |
| `--headless --path . --script res://tests/run_tests.gd` | Regresión H1: 24 casos, 5409 comprobaciones, 0 fallos; incluye 500 manos. | 0 | `.godot/h2-run_tests.log` |
| `--headless --path . --script res://tests/check_ui.gd` | Regresión de layout/ratón H1: 88 comprobaciones, 0 fallos, repetida tras ampliar botón de ojo. | 0 | `.godot/h2-final-check_ui.log` |
| `--headless --path . --script res://tests/check_resolution.gd` | Regresión H1: 9 escenarios, 836 comprobaciones, 0 fallos. | 0 | `.godot/h2-check_resolution.log` |
| `--headless --path . --script res://tests/run_organ_tests.gd` | 24 casos, 279 comprobaciones, 0 fallos; incluye H2-01–20 y casos adicionales. | 0 | `.godot/h2-final-run_organ_tests.log` |
| `--headless --path . --script res://tests/check_organs.gd` | 9 escenarios + smoke de escena F6, 794 comprobaciones, 0 fallos. | 0 | `.godot/h2-final-check_organs.log` |
| `--path . --script res://tests/check_organs.gd -- --capture` | Mismos escenarios con D3D12 y tiempos normales de reparto/resultado: 818 comprobaciones, 0 fallos, incluidos 24 guardados de captura. | 0 | `.godot/h2-review-render.log` |
| `python .godot/h2_doc_check.py` | 9 documentos, 9 hitos, 57 tareas, 27 decisiones, 20 preguntas, 4 aprobaciones; enlaces, estados, contadores y referencias coherentes. | 0 | `.godot/h2-doc-audit.json` |
| `git diff --check`, inspección de raíz/estado/historial/remotos/UID y fuentes H1 | Sin errores de whitespace; único HEAD original y sin remotos. 11 UID anteriores conservados; 21 UID en total. Núcleo, cartas/animación de reparto, suites H1, configuración y raíz de escena intactos. | 0 | Resultado de auditoría anterior; estado real en PROJECT_STATUS. |

**Cobertura reproducible del modelo:**

- H2-01–03: jugar sin órgano, comprometer una unidad disponible, rechazar dos y cambios durante mano. No hay riesgo/consulta/sorteo al no comprometer órgano.
- H2-04–06: peek devuelve la siguiente carta real, Hit recibe el mismo objeto y se compara el orden completo restante frente a un mazo de control. Consultar no extrae ni reordena.
- H2-07–11: victoria conserva en cooldown ligado al encuentro; no puede seleccionarse; otro crupier la libera; derrota elimina y no se recupera cambiando crupier.
- H2-12–16: ambos PUSH con semillas independientes deterministas al 0.5 real; favorable sin cooldown, misma unidad reutilizable ante el mismo crupier; desfavorable elimina. Ambas ramas devuelven fichas normales; sin órgano no hay RNG.
- H2-17–19: liquidación repetida devuelve resultado previo sin nueva mutación/sorteo, token antiguo no liquida otra mano, cooldown sobrevive a múltiples manos y otra mano no restaura pérdidas.
- H2-20 más suites H1: contabilidad/resultados/mazo equivalentes con y sin ojo. Casos extra: una consulta, inputs inválidos/busy, no activación/naturales, probabilidad configurable 0.0/1.0 e identidad sin reutilización.

**Integración y visual:** eventos reales de ratón sobre botones, incluyendo dobles clics, más llamadas repetidas al controlador durante reparto/resultado/recogida. Verificados compromiso único, carta consultada y siguiente Hit, segunda consulta bloqueada, resultado/feedback de órgano, efectivo económico único, cartas visuales eliminadas, vuelta directa a BETTING sin reparto, apuesta monetaria conservada, órgano deseleccionado y GAME_OVER por fondos insuficientes. El control DEV no modifica dinero/mazo ni resucita órganos. Nueva partida crea otra partida y otra instancia de prueba.

Ventanas comprobadas: **360 × 640, 390 × 844, 450 × 800, 768 × 1024 y 1280 × 720**. Controles y textos del panel dentro de sus límites, sin tapar cartas/acciones; botón del ojo de 132 píxeles lógicos (44 a 360 × 640). Capturas `.godot/h2-*.png` revisadas por el agente: disponible/seleccionado, peek, PUSH favorable y desfavorable, natural/cooldown, mesa vacía tras recogida, cooldown liberado y fin de partida con órgano perdido. Las capturas de resultado se toman durante interpolación del saldo; no confundir una cifra intermedia con el saldo económico final comprobado por las suites. Se hicieron 24 guardados; el nombre de cooldown liberado se reutiliza entre escenarios.

**Incidencias encontradas y resueltas, sin ocultar ejecuciones fallidas:**

1. Primera importación restringida: avisos del almacén de certificados y error al guardar ajustes de editor fuera del workspace; no errores de clases. Repetida con acceso normal autorizado, salida 0 sin esos errores (`h2-import-full.log`).
2. Primera integración H2: error runtime por asignar Array sin tipo desde una expresión condicional a Array[StringName]. Esa ejecución tuvo 53 fallos y salida 1 (`h2-organ-ui-headless.log`). Se corrigió creando el array tipado y agregando el ID explícitamente. La repetición pasó 754 comprobaciones (`h2-organ-ui-headless-fixed.log`); luego se añadieron comprobaciones de tamaño táctil y smoke F6 hasta las 794 actuales.
3. Render inicial: 778 comprobaciones; tras ampliar botón y smoke: 818. La ejecución visual final conserva los tiempos normales de reparto H1 (las anteriores aceleraban el reparto para integración). Todos los resultados finales indicados en la tabla son posteriores a las correcciones pertinentes.

**Identificación de las fuentes H2:** digest SHA-256 agregado con finales de línea normalizados a LF: `aab15eeaabb97f26b44771099aa8351c75bb3e7797ea413e785f204ffe102988`. Incluye **50 archivos**: todos los archivos de scripts/, tests/, scenes/, resources/ más project.godot, casino_table.tscn, icon.svg e icon.svg.import, ordenados por ruta POSIX. Para cada uno se concatena `ruta UTF-8 + NUL + contenido LF + NUL`; se calcula SHA-256 de la concatenación. No incluye documentación ni cachés. El comprobador temporal `.godot/h2_doc_check.py` reproduce el digest; no es dependencia del juego. Los hashes previos arriba se conservan como evidencia histórica H1.

**Límites:** aceptación del usuario recibida después en APP-004/D-028; no sustituye pruebas Android/iOS/tacto físico/áreas seguras/exportación o rendimiento móvil, que siguen pendientes. No hay guardado, tienda, inventario/equipamiento completo, cerebro, ×2 ni progresión real de crupieres. Scene F6 es una fixture de desarrollo con mazo/semilla conocidos, no una mecánica de recuperación; partida normal F5 mantiene su RNG real. No repetir pruebas por rutina mientras no cambien las fuentes.

## V-011 — Registro y verificación del cierre H2 — 2026-10-19

- **Origen:** respuesta expresa «Apruebo APP-004: acepto y cierro H2; H3 sin iniciar», registrada en APP-004 APPROVED y D-028 ACCEPTED. H2 COMPLETED, seis tareas DONE; H0/H1 conservan sus cierres y H3–H8 NOT_STARTED.
- **Comprobación ejecutada:** `python .godot/h2_closure_check.py`, Windows, salida **0**, sin fallos. Nueve documentos, nueve hitos, 57 tareas (19 DONE/verificadas, 38 pendientes, cero bloqueadas), 28 decisiones, 20 preguntas y cuatro aprobaciones; IDs, referencias, enlaces, estados y contadores coherentes. Registro local `.godot/h2-closure-audit.json`; baseline previo `.godot/h2-closure-before.json`.
- **Integridad:** los 50 archivos de fuentes conservan el digest LF de V-010: `aab15eeaabb97f26b44771099aa8351c75bb3e7797ea413e785f204ffe102988`. Conservados los 21 UID, incluidos los 11 originales; ningún cambio de scripts, escenas, pruebas, recursos o configuración durante el cierre. No se repitieron suites Godot: la evidencia V-010 sigue aplicando a esas mismas fuentes.
- **Git:** raíz e historial contrastados; único HEAD `ab6689274ce94fdee742afd769fba91e12f262f4`, sin remotos y sin commit nuevo. `git diff --check` salida **0**; solo aviso informativo de normalización CRLF/LF en ROADMAP, sin error. Cachés no versionadas; trabajo anterior conservado.
- **Archivos actualizados por este cierre:** PROJECT_STATUS, ROADMAP, DECISIONS, GAME_DESIGN, CHANGELOG, README, docs/APPROVALS y docs/VALIDATION. AGENTS y los cambios de implementación previos no se modificaron en esta unidad.
- **Pendiente:** nada del cierre H2. H3 requiere un nuevo encargo autorizado; límites móviles H8 y ausencia de guardado H3 siguen registrados. No se solicita de nuevo APP-003/004 ni se atribuyen pruebas de dispositivos a esta aceptación.

## V-012 — H2-T07: apuesta del órgano después del reparto — 2026-10-19

**Origen y alcance:** el usuario detecta que solo se permite apostar antes del reparto y solicita poder hacerlo también al decidir si pedir otra carta. D-029 corrige el contrato: selección previa opcional o primer compromiso durante PLAYER_TURN libre, incluso tras un Hit que no termine el turno. Comprometer y Consultar siguen separados; la unidad ya comprometida no se puede retirar ni sustituir. Se conserva APP-004 como cierre histórico, sin atribuir al usuario una revisión manual posterior de esta corrección ni iniciar H3.

**Implementación contrastada:** `OrganWagerSystem.can_commit_during_turn()` valida fase, bloqueo, token de mano, ausencia de otro compromiso y disponibilidad. `commit_during_turn()` solo compromete esa unidad. El controlador distingue selección previa de compromiso durante turno; el panel ofrece Apostar ojo cuando procede e indica que compromete inmediatamente. No se modifica el motor blackjack, pagos, mazo, escenas ni animaciones. La resolución existente por token sigue liquidando una sola vez.

**Entorno:** Windows, Godot `4.7.2.stable.official.ed1daf0bf`, D3D12 12_0 / Forward Mobile / NVIDIA GeForce RTX 4050 Laptop GPU. Ejecutable de README. Ejecuciones con acceso normal a ajustes locales de Godot; todas terminaron con salida **0**, sin errores de scripts ni avisos en los seis registros. No se repitió importación porque no hay nuevas clases ni recursos.

| Argumentos del ejecutable (desde la raíz) | Resultado | Registro local |
| --- | --- | --- |
| `--headless --path . --script res://tests/run_organ_tests.gd --log-file .godot/h2-t07-run_organ_tests.log` | 28 casos, 670 comprobaciones, 0 fallos. | `.godot/h2-t07-run_organ_tests.log` |
| `--headless --path . --script res://tests/check_organs.gd --log-file .godot/h2-t07-check_organs.log` | 14 escenarios + smoke F6, 1361 comprobaciones, 0 fallos. | `.godot/h2-t07-check_organs.log` |
| `--headless --path . --script res://tests/run_tests.gd --log-file .godot/h2-t07-run_tests.log` | 24 casos, 5409 comprobaciones, 0 fallos; incluye 500 manos. | `.godot/h2-t07-run_tests.log` |
| `--headless --path . --script res://tests/check_ui.gd --log-file .godot/h2-t07-check_ui.log` | 88 comprobaciones, 0 fallos. | `.godot/h2-t07-check_ui.log` |
| `--headless --path . --script res://tests/check_resolution.gd --log-file .godot/h2-t07-check_resolution.log` | 9 escenarios, 836 comprobaciones, 0 fallos. | `.godot/h2-t07-check_resolution.log` |
| `--path . --script res://tests/check_organs.gd --log-file .godot/h2-t07-render.log -- --capture` | D3D12: 14 escenarios + smoke F6, 1404 comprobaciones, 0 fallos; 43 capturas guardadas. | `.godot/h2-t07-render.log` |
| `python .godot/h2_t07_check.py` y `git diff --check` | Documentación coherente, fuentes/UID protegidos, registros sin errores; salida 0. Aviso Git de normalización CRLF/LF en ROADMAP, sin error de whitespace. | `.godot/h2-t07-audit.json` |

**Regresión añadida:** cuatro casos del modelo cubren compromiso tras reparto/Hit, consulta exclusivamente manual, bloqueos en todas las fases prohibidas y durante animación, token incorrecto, cooldown/pérdida, falta de órgano, compromiso duplicado/segundo órgano/retiro. Se comparan saldo y pago con una mano sin órgano y el orden completo del mazo restante; victoria, derrota y ambas ramas PUSH sin consultar conservan reglas y liquidación única. Naturales inmediatos sin selección previa dejan el ojo disponible y no sortean; los naturales con selección previa siguen cubiertos por los casos existentes.

**Integración:** se conservan nueve escenarios previos y se añaden cinco `late-*`: consulta/victoria, derrota sin consulta/GAME_OVER, PUSH favorable, PUSH desfavorable y compromiso tras pedir carta. Eventos de ratón reales y llamadas repetidas comprueban Apostar ojo con las cartas en mesa, bloqueo durante reparto/Hit, compromiso inmediato sin consulta automática, activación separada, carta consultada recibida al pedir y ausencia de doble pago/sorteo. Resultado/recogida dejan todos los contenedores de cartas vacíos; vuelta a BETTING sin repartir automáticamente, o GAME_OVER sin fondos. Smoke F6 actualizado para repartir antes de apostar.

**Render y revisión visual del agente:** 14 escenarios renderizados con los tiempos normales de reparto/resultado, ventanas 360 × 640, 390 × 844, 450 × 800, 768 × 1024 y 1280 × 720; controles dentro de límites y sin superponerse a cartas/acciones. Inspeccionadas las capturas `.godot/h2-t07-late-loss-game-over-can-wager.png`, `h2-t07-late-push-keep-can-wager.png`, `h2-t07-late-after-hit-peek.png` y `h2-t07-late-push-keep-cleared.png`: botón disponible con mano visible, riesgo legible, consulta real tras un Hit y mesa vacía con reparto manual. Las capturas y registros son temporales ignorados por Git.

**Archivos de esta corrección:** `scripts/organs/organ_wager_system.gd`, `scripts/systems/game_controller.gd`, `scripts/ui/organ_panel.gd`, `tests/run_organ_tests.gd`, `tests/check_organs.gd`; GAME_DESIGN, DECISIONS, README, ROADMAP, PROJECT_STATUS, CHANGELOG, docs/APPROVALS y este registro. Se preservan otros cambios preexistentes sin commit.

**Integridad y seguimiento:** nueve documentos, nueve hitos, 58 tareas (20 DONE/verificadas, 38 pendientes, cero bloqueadas), 29 decisiones, 20 preguntas y cuatro aprobaciones históricas; enlaces/IDs/estados/contadores comprobados. Once UID originales intactos, 21 en total; núcleo, suites H1, configuración y escena principal coinciden con HEAD. Sin nuevos commits/remotos; HEAD sigue `ab6689274ce94fdee742afd769fba91e12f262f4`. Digest LF de los 50 archivos según el método de V-010: `ff6602d9ced124c571f2fedae1d497facb147c400958b554023db7cfba175b66`. Reproducible con el comprobador temporal `.godot/h2_t07_check.py`; no es dependencia del juego.

**Límites y pendientes:** ninguna incidencia técnica pendiente de H2-T07. La evidencia corresponde a Windows/headless/render/ratón y revisión de capturas del agente; no prueba Android/iOS físicos, tacto, áreas seguras, exportación ni rendimiento móvil. No se han añadido otras mecánicas ni iniciado H3. La guía manual del caso está actualizada en README; la nueva corrección no se presenta como revisión manual ya realizada por el usuario.

## V-013 — DOC-T02: decisión de sustituciones orgánicas básicas — 2026-10-19

- **Alcance:** registro de D-030 ACCEPTED y actualización del diseño y criterios H3/H4. Gratuito, mismo tipo corporal, sin habilidad ni restauración del especial; otro especial necesario para recuperar la habilidad. Ejemplo del ojo documentado. Básicos apostables y acceso exacto al taller siguen OPEN. Lógica en H3 y taller completo en H4, ambos sin iniciar; no se atribuye implementación a la aprobación de reglas.
- **Inspección de código:** `OrganInventory.lose()` elimina la unidad especial; `OrganDefinition` distingue tipo, parte corporal y habilidad; `OrganAbilitySystem` habilita el efecto por `ability_id`. Solo existe el recurso del ojo cibernético; no hay reemplazo básico, equipamiento ni taller implementados. Esta inspección no es una nueva ejecución de gameplay.
- **Comprobación documental ejecutada:** `python .godot/doc_t02_check.py`, Windows/PowerShell/Python estándar, salida **0**. Nueve documentos, nueve hitos, 59 tareas (21 DONE/verificadas, 38 pendientes, cero bloqueadas), 30 decisiones, 20 preguntas y cuatro aprobaciones históricas; IDs, estados, enlaces y contadores coherentes. Q-H3-01 pasa a parcialmente resuelta: 17 preguntas OPEN, seis parcialmente resueltas. Registro `.godot/doc-t02-audit.json`; baseline `.godot/doc-t02-before.json` con 63 archivos antes del cambio.
- **Integridad:** solo siete documentos modificados respecto al baseline: DECISIONS, GAME_DESIGN, ROADMAP, PROJECT_STATUS, CHANGELOG, docs/APPROVALS y este registro. Los 50 archivos de fuentes conservan el digest LF de V-012, `ff6602d9ced124c571f2fedae1d497facb147c400958b554023db7cfba175b66`; 21 UID conservados, incluidos los 11 de HEAD. Scripts, escenas, pruebas, recursos y configuración intactos. El comprobador es temporal, ignorado por Git y no es dependencia del juego.
- **Git:** raíz/estado/historial contrastados; HEAD único `ab6689274ce94fdee742afd769fba91e12f262f4`, sin remotos ni commit nuevo. `git diff --check` salida **0**, solo aviso de normalización CRLF/LF de ROADMAP. Trabajo preexistente preservado; cierres H0/H1/H2 intactos.
- **Pruebas y límites:** no se repitieron suites Godot porque no cambió código; V-012 conserva su evidencia sobre las mismas fuentes y Godot 4.7.2. No se afirma haber probado reemplazos ni taller. DOC-T02 termina sin pendientes documentales; decisiones OPEN, implementación H3/H4 y pruebas móviles físicas siguen pendientes en sus tareas.


## V-020 — H4: catálogo, compras y migración de guardado

Fecha: 2026-10-21, Windows, Godot 4.7.2.stable.official.ed1daf0bf, headless. H4 autorizado D-039; APP-010/011/012 aceptadas. No cierra el hito.

Ejecutable: C:\\Users\\aleja\\Downloads\\Godot_v4.7.2-stable_win64.exe\\Godot_v4.7.2-stable_win64_console.exe. Comandos desde raíz, prefijados por ese ejecutable:
- --headless --path . --editor --import --quit --log-file .godot/h4-import-model.log: salida 0, clases/UID importados.
- --headless --path . --script res://tests/run_shop_tests.gd --log-file .godot/h4-run_shop_tests-final.log: salida 0, **80 comprobaciones**, cero fallos/avisos finales.
- --headless --path . --script res://tests/run_inventory_tests.gd --log-file .godot/h4-run_inventory_tests.log: salida 0, **108 comprobaciones**, cero fallos.
- --headless --path . --script res://tests/run_organ_tests.gd --log-file .godot/h4-run_organ_tests.log: salida 0, **28 casos/670 comprobaciones**, cero fallos.
- --headless --path . --script res://tests/run_save_tests.gd --log-file .godot/h4-run_save_tests.log: salida 0, **619 comprobaciones**, cero fallos.

Cobertura: estados separados, COMMON/RARE/exclusivos con fixtures, descuento/redondeo, fondos, bloqueo/descubrimiento, confirmación repetida/reentrante/obsoleta y precio cambiado, compra almacenada e IDs únicos, pérdidas conservando registro, básicas fuera de venta. Guardado de créditos/compras/pérdidas/equipo, migración v1 en cada fase/resultado sin tocar cartas/cursor/RNG/fichas/compromiso/consulta, recarga v2 sin volver a migrar, perfil vacío y copia v1 verificada/reintentable.

Incidencia resuelta: la primera suite de tienda pasó 80 comprobaciones pero retuvo recursos por un callback de prueba que capturaba el servicio. Se desconecta explícitamente; segunda ejecución termina limpia. No se oculta el aviso inicial (.godot/h4-run_shop_tests.log).

Límites: no se ha comprobado aún la UI de tienda/taller ni la migración mediante controlador completo. Sin nueva validación renderizada ni dispositivos Android/iOS. Fuentes cubiertas: scripts/organs/organ_catalog.gd, catalog_progress.gd, organ_inventory.gd, organ_definition.gd; scripts/shop/; PlayerProfile, SaveCodec, SaveStore y recursos comerciales. No es aceptación manual H4.


## V-037 — H6: recursos de casino y crupieres (2026-10-23)

Godot 4.7.2.stable.official.ed1daf0bf, Windows headless. Comandos: `--headless --path . --editor --import --quit --log-file .godot/h6-config-import.log` y `--headless --path . --script res://tests/run_config_tests.gd --log-file .godot/h6-config-tests.log`. Importación limpia; prueba final 26 comprobaciones, cero fallos, salida 0. Primer intento detectó recursos de reglas externos compartidos en las copias; corregido con copy_configuration y repetición limpia. No mutación de archivos de balance durante la prueba.

Cobertura: cuatro rivales ordenados, referencias visuales existentes, reglas S17/3:2 sin condiciones ocultas, capital/apuestas/tasa/probabilidad válidos, rechazo de configuraciones defectuosas y aislamiento de copia. Fuentes: scripts/runs/run_casino_config.gd, run_dealer_definition.gd, run_blackjack_rules.gd, resources/runs/*.tres y tests/run_config_tests.gd. Balance PROVISIONAL. No prueba visual ni integración de runs todavía; H5 conserva V-036.

## V-038 — H6: economía, run y riesgo (2026-10-23)

Godot 4.7.2.stable.official.ed1daf0bf, Windows headless. Importación `--headless --path . --editor --import --quit --log-file .godot/h6-model-import.log` limpia. `--headless --path . --script res://tests/run_economy_tests.gd --log-file .godot/h6-economy-tests.log`: 964 comprobaciones, cero fallos. Primer intento de la nueva suite tuvo un error de acceso a Hand.cards; corregido a cards() antes de la ejecución satisfactoria. `--headless --path . --script res://tests/run_tests.gd --log-file .godot/h6-core-regression.log`: 24 casos/5409 comprobaciones, cero fallos, salida 0.

Fuentes: RunEconomy/RunSession/RunRiskOffer, extensión optativa BlackjackEngine, tests/run_economy_tests.gd. Cobertura: conservación, límites y residuales (incluidas medias fichas), natural 11 → 16,5, duplicados, RNG ×2 independiente y robo real obligatorio, rechazo/PUSH/derrota/natural, cuatro rivales, extracción manual/automática única, nuevo capital, cooldown y pérdidas reales sin reposición. La UI normal aún usa mesa heredada; guardado y presentación H6 pendientes. No evidencia visual nueva atribuida a esta unidad.


## V-039 — H6: continuidad económica v3 (2026-10-23)

Godot 4.7.2.stable.official.ed1daf0bf, Windows headless. Importación limpia `.godot/h6-save-import.log`. Comandos `--headless --path . --script res://tests/run_run_save_tests.gd --log-file .godot/h6-run-save-tests.log` y `--headless --path . --script res://tests/run_save_tests.gd --log-file .godot/h6-legacy-save-tests.log`: 133 y 619 comprobaciones, cero fallos finales, salidas 0. Primeras ejecuciones detectaron que JSON lee números como float: normalizados tras validar integridad de enteros, sin redondear economía. Recibos y listas de pérdidas sobreviven el roundtrip exacto.

Cobertura: lobby, cuatro cortes del reparto, natural liquidado/recogido, cuatro crupieres, introducciones, extracción automática/manual única, RNG/oferta/consulta/robo obligatorio, ambos PUSH, derrota, pérdidas y créditos previos, escritura atómica real en perfil de tests, rechazo de corrupción, mesa H5 conservada y confirmación de inicio sin conversión. Fuentes RunSaveCodec, SaveCodec, run_run_save_tests y RunFixtures. No se ha validado todavía el controlador/HUD ni la migración desde F5; no se modifica el perfil normal. Los escritores sin contexto de run conservan v2 por compatibilidad de fixtures y mesas antiguas.

## V-060 — H8-T16: fases con retorno y habilidades múltiples

2026-10-26, Windows, Godot4.7.2.stable.official.ed1daf0bf, headless. Componentes/adaptadores VERIFIED; no atribuir todavía ejecución del pipeline T17 ni UI T18.

Comando por suite: `Godot_v4.7.2-stable_win64_console.exe --headless --path C:/dev/organ-black-jack --script res://tests/<suite>.gd --log-file .godot/h8x-t16-<suite>.log`.

| Suite | Comprobaciones finales | Resultado |
| --- | ---: | --- |
| run_transition_rules_tests | 11 | 0 fallos |
| run_ability_set_tests | 21 | 0 fallos |
| run_phase_tests | 50 | 0 fallos |
| run_run_save_tests | 133 | 0 fallos |

Total215; todos salida0 y sin errores/fugas. Importación headless con salida0, `.godot/h8x-effects-import.log`. Durante la unidad también pasaron encounter65 y queue20; no se suman como regresión final posterior a todos los cambios. Los fallos iniciales fueron una ruta de fixture incorrecta y una asignación Array no tipada en EncounterDefinition; corregidos y reproducidas suites afectadas. La prueba antigua de prohibición de ciclos se adapta a D-067: retornos explícitos válidos, no duplicación de IDs/visitadas.

Cobertura: prioridades/desempate/fallback, retorno explícito y token por mano; duración/cooldown/permanencia, conflictos, no coste duplicado, fracaso atómico de lote, condiciones de evento/validez, múltiples habilidades en controlador y snapshot silencioso. Sin nueva economía, órgano, renderer ni ejecución móvil. T17 integrará arbitraje automático tras ofertas, T18 validará presentación y persistencia completa.

## V-061 — H8-T17: ofertas y pipeline integrado

2026-10-26, Windows, Godot4.7.2.stable.official.ed1daf0bf, headless. Mismo comando de V-060, scripts/logs `run_pipeline_rules_tests`57, `run_run_save_tests`133 y `run_economy_tests`1006 con prefijo `.godot/h8x-t17-`. Total1196, todos salida0/sin fallos ni errores. `run_offer_tests`65 y `run_phase_tests`50 también pasan antes de las últimas extensiones; no se suman como regresión final. Importación `.godot/h8x-pipeline-import.log`, salida0.

Prueba nueva inicialmente reutilizaba demasiadas cartas del mismo rango en fixture; corregido a rangos alternos, sin cambiar reparto de producción. La restauración de cola detectó candidatos DEV anteriores a la nueva mano con token antiguo; se reasignan al comenzar la resolución sin ejecutar efectos. Últimas ejecuciones limpias.

Cobertura: resultado→presión→recogida→efectos→ofertas→fase; bloqueo, prioridad de ofertas, créditos reservados una vez, rechazo gratuito, PUSH reintegrado sin resolver objetivo, repetición configurada, reanudación silenciosa, terminal cancela pendientes sin descubrimiento, feedback finito, atomicidad de lote, alternativa legítima sin mano/insolvencia, modificador futuro con liquidador existente y resultado explícito antes de bancarrota sin regalar reserva al continuar.

Después de estas suites se añade reevaluación terminal de decisión manual y continuidad de migración v3/v4; se verificarán en T18. No ejecución renderizada de esta unidad ni dispositivo físico. H8 no cerrado; UI, guardado endurecido, regresión final y revisión permanecen pendientes.

## V-062 — H8-T18 parcial: presión visible y recuperación

2026-10-26, Godot4.7.2.stable.official.ed1daf0bf, Windows; headless y Mobile/D3D12 RTX4050. `check_pressure_presentation.gd`:22headless y31renderizadas, sin fallos finales. Logs `.godot/h8x-pressure-ui-headless.log` y `h8x-pressure-ui-rendered.log`. Ejecución renderizada mediante Start-Process -WindowStyle Hidden, argumentos `--path C:/dev/organ-black-jack --script res://tests/check_pressure_presentation.gd --log-file .godot/h8x-pressure-ui-rendered.log`.

Cinco ventanas360×640,390×844,450×800,768×1024,1280×720; nueve PNG `.godot/h8x-pressure-{initial,result,notice,360x640,390x844,450x800,768x1024,1280x720,phase-reduced}.png`. Inspección real del agente: primer HUD tapaba el rostro, corregido trasladándolo a franja independiente sobre la escena; repetición31 limpia y captura initial posterior inspeccionada. No se atribuye a estas capturas una prueba física móvil. La última reducción de texto de habilidades se incluirá en la revisión visual final.

VERSION7 reserva validación estricta del esquema final, manteniendo migración de5/6 intermedios. `run_h8_integrity_tests`32, `run_pipeline_rules_tests`58, `run_run_save_tests`133 y `run_pressure_rules_tests`37 pasan con logs `.godot/h8x-t18-<suite>.log`. Cubren campos obligatorios, continuidad de mano activa5/6 sin pago/robo, reversible/descubrimiento/avisos y caducidad. Se detectó un fallo en decode directo sin JSON: Arrays de StringName no eran aceptados como String; corregidos snapshots. Repeticiones posteriores: check_encounter_recovery11, check_encounter_review52 y pipeline58, limpias.

Cambios de fixtures existentes responden al nuevo bloqueo real por avisos y a D-067: se espera finalización de presentación antes de otra acción; fórmulas arbitrarias antiguas se rechazan y producción ahora tiene presión. No se eliminan expectativas económicas. Suite inicial UI falló por texto “Rechazo” frente a “Rechazar”; presentación aclara “Rechazar: sin coste” cuando corresponde. Un export_enum de la nueva demo rechazó coma/colon en su etiqueta: corregida antes de la ejecución limpia.

Esta es evidencia parcial T18: regresión completa/documentación/auditoría final y aceptación H8 aún pendientes. No equivale a READY_FOR_REVIEW ni cierre.

## V-063 — H8-T18: integración final de la ampliación D-067

2026-10-26. Godot4.7.2.stable.official.ed1daf0bf, Windows; headless y renderer Mobile/D3D12, RTX4050. **11419 comprobaciones headless en37 procesos y405 renderizadas en5 procesos, todas con0 fallos y salida0.** Son comprobaciones, no casos únicos; no se suman V-056 ni ejecuciones parciales V-060–062. Manifiesto de logs `.godot/h8x-final-tests.json`.

Comando headless por suite: `Godot_v4.7.2-stable_win64_console.exe --headless --path C:/dev/organ-black-jack --script res://tests/<suite>.gd --log-file .godot/<log>`. Renderizadas: mismo comando sin `--headless`, lanzado con `Start-Process -WindowStyle Hidden -PassThru -Wait`. Ejecutable en `C:/Users/aleja/Downloads/Godot_v4.7.2-stable_win64.exe/`. Los cinco procesos de continuidad usan `check_encounter_process.gd -- --prepare`, luego `--accept`, `--deal`, `--resolve`, `--verify`.

| Modo | Log en .godot/ | Comprobaciones | Resultado |
| --- | --- | ---: | --- |
| headless | h8x-final-check_encounter_recovery.log | 20 | 0 fallos |
| headless | h8x-final-check_organs.log | 1406 | 0 fallos |
| headless | h8x-final-check_resolution.log | 836 | 0 fallos |
| headless | h8x-final-check_run_recovery.log | 39 | 0 fallos |
| headless | h8x-final-check_run_review.log | 84 | 0 fallos |
| headless | h8x-final-check_runs.log | 75 | 0 fallos |
| headless | h8x-final-check_shop.log | 143 | 0 fallos |
| headless | h8x-final-check_world_hub.log | 114 | 0 fallos |
| headless | h8x-final-check_world_navigation.log | 20 | 0 fallos |
| headless | h8x-final-check_world_recovery.log | 47 | 0 fallos |
| headless | h8x-final-check_world_review.log | 71 | 0 fallos |
| headless | h8x-final-process-accept.log | 4 | 0 fallos |
| headless | h8x-final-process-deal.log | 6 | 0 fallos |
| headless | h8x-final-process-prepare.log | 5 | 0 fallos |
| headless | h8x-final-process-resolve.log | 5 | 0 fallos |
| headless | h8x-final-process-verify.log | 4 | 0 fallos |
| headless | h8x-final-run_ability_set_tests.log | 22 | 0 fallos |
| headless | h8x-final-run_config_tests.log | 26 | 0 fallos |
| headless | h8x-final-run_economy_tests.log | 1006 | 0 fallos |
| headless | h8x-final-run_encounter_queue_tests.log | 20 | 0 fallos |
| headless | h8x-final-run_encounter_tests.log | 65 | 0 fallos |
| headless | h8x-final-run_h8_integrity_tests.log | 40 | 0 fallos |
| headless | h8x-final-run_inventory_tests.log | 108 | 0 fallos |
| headless | h8x-final-run_offer_tests.log | 65 | 0 fallos |
| headless | h8x-final-run_organ_tests.log | 670 | 0 fallos |
| headless | h8x-final-run_phase_tests.log | 49 | 0 fallos |
| headless | h8x-final-run_pipeline_rules_tests.log | 58 | 0 fallos |
| headless | h8x-final-run_pressure_rules_tests.log | 37 | 0 fallos |
| headless | h8x-final-run_pressure_tests.log | 21 | 0 fallos |
| headless | h8x-final-run_run_save_tests.log | 133 | 0 fallos |
| headless | h8x-final-run_save_tests.log | 619 | 0 fallos |
| headless | h8x-final-run_shop_tests.log | 80 | 0 fallos |
| headless | h8x-final-run_tests.log | 5409 | 0 fallos |
| headless | h8x-final-run_transition_rules_tests.log | 11 | 0 fallos |
| headless | h8x-final-run_world_tests.log | 27 | 0 fallos |
| headless | h8x-t18-check_h6_entry.log | 22 | 0 fallos |
| headless | h8x-t18-check_encounter_review.log | 52 | 0 fallos |
| rendered | h8x-final-check_encounter_review-rendered.log | 61 | 0 fallos |
| rendered | h8x-final-check_run_review-rendered.log | 100 | 0 fallos |
| rendered | h8x-final-check_world_hub-rendered.log | 126 | 0 fallos |
| rendered | h8x-final-check_world_review-rendered.log | 80 | 0 fallos |
| rendered | h8x-final-pressure-rendered.log | 38 | 0 fallos |

Importación final `--headless --path C:/dev/organ-black-jack --editor --import --quit --log-file .godot/h8x-final-import.log`, salida0, sin errores/advertencias. Los dos logs con prefijo t18 se conservan: no se repitieron por renombrar evidencia. La regresión protege blackjack, economía, órganos, inventario, tienda, créditos, guardado, navegación/mundo y transiciones. Los cambios de tests responden a D-067/bloqueo por avisos, sin eliminar comprobaciones de contabilidad. Cobertura por requisito P/F/H/M/E/G en [H8_TEST_PLAN](testing/H8_TEST_PLAN.md).

La prueba final de recuperación (20 comprobaciones) provoca un fallo real de escritura al reconocer un aviso: permanece busy, conserva el archivo previo, rechaza otra mano y reintenta el mismo saldo/cursor sin repetir pagos. Se corrigió el desbloqueo incondicional tras esperar la presentación. La integridad final incluye fases/habilidades/ofertas y referencias, limpieza temporal, apuesta fija y migración de ofertas canceladas v5 sin inventar aceptaciones. La fase inicial aplica sus efectos/activaciones al entrar; el pipeline posterior sigue admitiendo una sola transición por resolución. Esquema7 estricto; migraciones previas conservadas.

Evidencia visual:11 PNG reales `h8x-pressure-{initial,result,notice,360x640,390x844,450x800,768x1024,1280x720,phase-reduced}.png` y `h8x-offers-{priority,second}.png`. Se inspeccionaron mesa, franja de presión, fase/habilidades, ofertas y móvil360×640. Cinco tamaños citados en los nombres; la cámara conserva cara/cartas visibles, HUD separado del mundo. Movimiento reducido instantáneo; SEGUIR y doble aceptación comprobados con controles reales. Sin nuevo audio ni temporizador H9. No dispositivo móvil físico, rendimiento móvil medido ni aceptación artística atribuida al agente.

No fallos técnicos bloqueantes conocidos. Ninguna prueba usa el perfil real; arte/renderer, UID e historial previo se preservan. T18 VERIFIED; T12 prepara auditoría/documentación de revisión. H8 no cerrado y H9/H10 no iniciados.

## V-064 — H8-T12: auditoría final y preparación de revisión

2026-10-26, Windows. `python .godot/h8x_ready_audit.py` y modo `--final`: salida0. Verifica35 documentos/enlaces/anclas,111 tareas únicas,68 DONE/80 verificadas/43 pendientes/0 bloqueadas;67 decisiones,23 aprobaciones y26 preguntas(14 OPEN). APP-022 CHANGES_REQUESTED conservada; APP-023 PENDING. H8 READY_FOR_REVIEW con12 tareas VERIFIED,0 DONE; H9–H12 NOT_STARTED.

Comparación normalizada LF con `.godot/h8-expansion-before.json`:390 fuentes previas no Markdown intactas,28 adaptadas;126 UID previos intactos y143 actuales únicos. AGENTS/prompt, core, RunEconomy/RunRiskOffer, órganos, tienda, assets, renderer y escenas base preservados. Archivos y hashes finales en `.godot/h8x-ready-final.json`. Lista revisable de modificaciones/creaciones en H8_PLAN; no se confunde el diff acumulado desde H1 con esta ampliación.

Logs de V-063 e importación revisados,42 ejecuciones/11824 comprobaciones sin fallos finales y11 PNG válidos. No nueva ejecución Godot en esta auditoría documental; se conserva su evidencia real. `git diff --check` satisfactorio, solo advertencias conocidas de futura normalización CRLF en archivos anteriores; no se reescribe el prompt del usuario. Mismo HEAD ab6689274ce94fdee742afd769fba91e12f262f4/master, sin remoto/commit nuevo ni cachés versionadas.

Discrepancias corregidas: encabezados aún referían APP-022 pendiente, fórmula/prohibición de retornos/modelos singulares del prototipo y15 preguntas OPEN. La entrega vigente usa D-067/APP-023 y14 OPEN; los registros V-056/solicitudes anteriores siguen etiquetados como historia. Guía de12 recorridos y matriz P/F/H/M/E/G completas. Sin implementación parcial ni bug técnico bloqueante conocido; falta únicamente aceptación/revisión del propietario para cerrar H8. No dispositivo físico móvil ni aceptación inferida.

## V-065 — H8: cierre autorizado e integridad documental

2026-10-26, Windows. Respuesta expresa a APP-023 registrada en D-068; H8 COMPLETED y doce tareas DONE, H9–H12 NOT_STARTED. `python .godot/h8_closure_audit.py`, salida0: auditoría de35 documentos/enlaces/anclas (16 documentos actualizados),111 tareas únicas,80 DONE/verificadas/31 pendientes/0 bloqueadas,68 decisiones,23 aprobaciones y26 preguntas(14 OPEN). APP-023 APPROVED; APP-022 CHANGES_REQUESTED conservada como historial.

Comparación con `.godot/h8x-ready-final.json`:452 archivos no Markdown y143 UID sin cambios; AGENTS y prompt conservados. Solo documentación modificada, sin nuevos archivos de producción o pruebas. Logs de V-063 (11419 headless/405 renderizadas,0 fallos finales) revisados y vigentes; ninguna suite Godot nueva atribuida a este cierre, al no cambiar el código aceptado. No se atribuye al propietario ejecución manual ni móvil físico.

`git diff --check` satisfactorio; advertencias CRLF conocidas de archivos previos, no errores. Mismo HEAD ab6689274ce94fdee742afd769fba91e12f262f4/master, sin remoto, commit nuevo ni cachés versionadas. Manifiesto `.godot/h8-closure-final.json`. No queda trabajo, prueba ni confirmación pendiente del alcance H8; H9 requiere autorización nueva.

## V-066 — H9: cobertura Bankruptcy y contratos de Hand Countdown

2026-10-26, Godot4.7.2.stable.official.ed1daf0bf, Windows headless. Ejecutable/entorno anteriores conservados. Comando `--headless --path C:/dev/organ-black-jack --script res://tests/<suite>.gd --log-file .godot/<log>`. Importaciones h9-initial-import.log y h9-family-import.log, salida0.

- h9-t01-run_h9_bankruptcy_tests.log:46 comprobaciones/0 fallos; h9-t01-run_economy_tests.log:1006/0. Reserva/cap/natural/×2/residual/recibo único y regresión económica; anterior al contrato de familias siguiente.
- h9-countdown-run_h9_countdown_tests.log:45/0; h9-countdown-run_run_save_tests.log:133/0; h9-countdown-run_h8_integrity_tests.log:40/0; h9-countdown-run_pipeline_rules_tests.log:58/0. Todos salida0. Cuenta atrás WIN/LOSS/PUSH/natural, última mano, agotamiento, duplicados, ajustes declarados, snapshots y rechazo de corrupción.
- Primer intento countdown falló por asignación de Array ternario no tipado en el test; proceso detenido por script exacto, fixture corregida con assign y repetición45 limpia. No era un fallo de liquidación.

SaveCodec8 añade configuración familiar explícita y token de modificadores; acepta versiones anteriores. Factory permite solo familias implementadas, no scripts de JSON. Presión/fases/economía comparten el motor real. UI anuncia tope de ganancias por reserva; Countdown mantiene objetivo durante resultado. No comprobación renderizada ni móvil físico todavía. Estas unidades no completan H9; faltan cinco familias, integración y regresión final.

## V-067 — Price of Freedom y regresión afectada

Ejecuciones de la sesión previa a la interrupción, registradas al reanudar el2026-10-27. Godot4.7.2.stable.official.ed1daf0bf, Windows headless. Comando por suite: `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/<suite>.gd --log-file .godot/h9-price-<suite>.log`.

| Suite | Comprobaciones | Fallos finales |
| --- | ---: | ---: |
| run_h9_freedom_tests |58|0|
| run_economy_tests |1006|0|
| run_tests |5409 (24 casos)|0|
| run_run_save_tests |133|0|
| run_pipeline_rules_tests |58|0|

Pago en fichas o créditos, fondos exactos/excedentes/insuficientes, pago antes del primer reparto, pago tras victoria, seguir jugando y perder capacidad de salida, PUSH, modificadores anunciados, continuidad/extracción y rechazo de recibos duplicados. Incluye saldo de fichas cero con crédito suficiente: no derrota prematura, salida voluntaria aún válida. Los primeros ensayos descubrieron transición al mismo estado y validadores que solo contemplaban manos liquidadas; corregidos y repetidos con salida0, sin errores de script finales. Acciones imprescindibles antes dentro de assert se separan de la aserción para preservar ejecución en release; no se afirma una exportación release probada.

Archivos cubiertos: familia Price/Factory/Objective, BlackjackEngine.refresh_family_betting, RunEconomy/RunSession/RunSaveCodec/SaveCodec/EncounterSaveCodec. HUD/controlador adaptados; aún sin verificación renderizada de esta familia. Fixtures aislados, perfil real intacto. No cerrar H9 con esta evidencia parcial.

## V-068 — Forced Wager

2026-10-27, Godot4.7.2 Windows headless, importación salida0. Comando `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/<suite>.gd --log-file .godot/h9-forced-<suite>.log`.

Resultados: run_h9_forced_tests84; run_h9_freedom_tests58; run_h9_countdown_tests45; run_encounter_tests65; run_h8_integrity_tests40. Todos salida0,0 fallos, sin errores de script finales. Primera ejecución detectó conversión JSON float/int al validar outcomes; se valida entero y normaliza antes de comparar. También se corrigió un fixture que agotaba el rango10 del mazo; sin cambiar reglas.

Cobertura: WIN/LOSS consumen, PUSH repite, secuencia Y meta económica, objetivo alcanzado antes/después de los escalones, importe fijo/aumentable, órgano elegido explícitamente, ausencia sin alternativa derrota, alternativa declarada, PUSH de órgano conservado/reintento, requisitos futuros cambiados sin tocar compromiso actual, snapshots de reparto/resolución/recogida y rechazo de doble consumo. UI adaptada pero revisión renderizada pendiente. Modelos económicos/ópticos sin cambios de pagos ni mazo. V-067 sigue siendo regresión de blackjack; no se repite sin nuevo cambio en core.

## V-069 — Dismantlement y ofertas compartidas

2026-10-27, Godot4.7.2 Windows headless. Importación limpia. Comando por suite `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/<suite>.gd --log-file .godot/h9-dismantle-<suite>.log`. Dismantlement68, ofertas65, pipeline58, Forced84: salida0,0 fallos y sin errores de script finales. Primer ensayo detenido por asignación Array tipada en fixture; corregido con assign y repetido.

Comprueba bloqueo por dependencias, decisivas consentidas, LOSS/PUSH reintentables, extracción única, consecuencias H8, objetivo cumplido con reserva remanente, ausencia de recompensa implícita, recompensa de catálogo explícita una sola vez incluso al reabrir, LOSS crítico si no se permite reintento, rechazo de ciclos/oferta ausente/recompensa desconocida/tokens falsos. Snapshots aceptados antes/después de reparto/liquidación/recogida; recompensas enlazadas a victoria y contador real de inventario. No duplica economía ni inventario. UI/progreso escritos; render final pendiente.

## V-070 — Last Organ y APP-026

2026-10-27, Godot4.7.2 Windows headless. Importación limpia. `--headless --path . --script res://tests/run_h9_last_organ_tests.gd --log-file .godot/h9-last-tests.log`:86 comprobaciones,0 fallos. Regresión afectada con prefijo .godot/h9-last-: run_organ_tests670, run_save_tests619, run_inventory_tests108, run_h9_dismantlement_tests68, run_h9_forced_tests84, run_offer_tests65; todos salida0 y sin errores de script.

Decisiva WIN/LOSS/PUSH y reintento, pérdida crítica anterior, ausencia/no disponibilidad inicial rechazadas, selección explícita, cancelación antes del reparto, no sustitución de unidad. APP-026: WIN anterior deja cooldown, decisiva permite arriesgar ese mismo órgano sin habilidad, PUSH conserva cooldown sin RNG, WIN conserva y permite continuar run. Snapshots antes/después de comprometer/liquidar/recoger, continuidad a Bankruptcy y pruebas existentes de cooldown/guardado preservadas. Política por mano congelada y validada contra Last Organ/oferta/órgano reales. Cancelación indeterminada se probará con la infraestructura Collar. No revisión renderizada aún.

## V-071 — Cancelación autoritativa, infraestructura Collar

2026-10-27, Godot4.7.2 Windows headless, importación limpia. `--headless --path . --script res://tests/run_h9_cancellation_tests.gd --log-file .godot/h9-cancellation-tests.log`:70 comprobaciones,0 fallos finales. Regresión prefijo .godot/h9-cancel-: run_tests5409, run_run_save_tests133, run_h9_last_organ_tests86, run_h9_countdown_tests45, run_h8_integrity_tests40; salida0 sin errores de script.

Cancelación en cada punto del reparto y turno, reembolso exacto y único, órgano sin sorteo ni cooldown nuevo, cartas consumidas no rebobinadas, mano cancelada no consume Countdown, siguiente mano usa otro token, una cancelada no puede liquidarse tarde ni una confirmada cancelarse. Snapshot con reparto parcial recogido/otra mano válida; cola H8 sigue abierta para muerte súbita. No es una acción pública de abandono libre; API interna para Collar y pruebas. Temporizadores/pausa/abandono aún pendientes, sin afirmar Collar terminado.

## V-072 — El Collar: reloj, pausa e integración visual

2026-10-27, Godot4.7.2.stable.official.ed1daf0bf, Windows; render Mobile/D3D12 RTX4050, renderer conservado. Modelo run_h9_collar_tests76; check_h9_collar inicial28 headless/32 renderizadas y ampliación37 headless:0 fallos finales. Logs .godot/h9-collar-tests.log, h9-collar-ui-headless.log, h9-collar-ui-render.log y h9-entry-check_h9_collar.log. Comandos --headless --path . --script res://tests/<suite>.gd --log-file .godot/<log>; render sin --headless, Start-Process oculto.

Verifica 5.2s de espera real hasta auto-STAND y2.1s hasta autorreparto;60s/timeout mediante intervalos deterministas, cancelación durante reparto y resultado ya confirmado, pausa/reanudación, abandono al reabrir, X-RAY sin consumo de carta y tiempo continuo, segundo plano y cancelación de secuencia. Primer ensayo UI tuvo5 fallos por ancla negativa de tiempo tratada como centinela; se separó el intervalo inyectable del reloj monotónico y se repitió sin fallos. Cuatro capturas reales h9-collar-{paused,clock,sudden,terminal}.png; inspeccionadas pausa y muerte súbita, reloj visible y mesa recogida. No móvil físico ni rendimiento móvil medido.

La integración adicional de configuración/recibos sigue en curso; esta evidencia no cierra H9 ni declara su regresión final.

## V-073 — Integración de familias y casos cruzados

2026-10-27, Godot4.7.2 Windows headless. run_h9_integrity_tests:104 comprobaciones/0 fallos y sin errores de script, log .godot/h9-integrity-tests.log. Price58, Forced84 y Last86 pasan con prefijo h9-entry-. Rechazo explicado de precios inalcanzables sin mutación; cancelación del crítico con cooldown sin RNG, continuación tras devolución a otro rival, ambas ramas reales del PUSH50/50, muerte súbita/PUSH/derrota/insolvencia, rechazo de familia nueva etiquetada v7, oferta incompatible con apuesta fija, componente opcional y desactivación de habilidad H8 por extracción. Primer ensayo de integridad tuvo dos aserciones por rangos agotados en fixture, corregidas; la salida0 sola no se trató como éxito.

2026-10-28: T08 entra en integración final con demo F6 y escenarios DEV; esa prueba aún en curso, no atribuida a V-073 como superada.

## V-074 — H9: regresión headless completa y procesos reales

2026-10-28, Godot4.7.2.stable.official.ed1daf0bf, Windows headless. Importación limpia en .godot/h9-final-import.log. Comando: `python tools/validate_h9.py --godot <ejecutable README> --mode headless`, seguido de `--only check_shop_process` tras corregir su comparación de migración. Manifiesto reproducible .godot/h9-final-headless.json:13333 comprobaciones,0 fallos finales; comandos/logs/salidas por ejecución. El runner comprueba errores/advertencias además de exit code y asserts.

Cobertura:28 suites de modelos,20 UI headless, Collar con60.2s de espera real y26 procesos independientes de guardado/tienda/run/mundo/H8/Collar. Los modelos incluyen las siete familias y104 casos cruzados; UI familias176 con cinco tamaños y recorridos WIN→terminal→reabrir→extraer. Collar41 comprueba5/2/60 segundos reales, pausa/foco/X-RAY, cancelación de animaciones, devolución y abandono. Sus tres procesos producen3/5/5 comprobaciones: cierre durante turno pausado, derrota única y segunda reapertura sin repetición.

Primera pasada: check_shop_process --prepare detectó la nueva clave vacía decisive_policy al comparar con el archivo H3 original. Se añade comprobación explícita de que la migración no inventa contrato, y se excluye solo ese campo nuevo de la comparación de campos históricos. Cuatro fases repetidas17/11/7/7, todas limpias. Archivo H3 original, respaldo byte por byte, cartas/RNG/saldos/inventario y comparación exacta anterior conservados. No se cambiaron datos económicos para hacer pasar el test.

No render acreditado por esta pasada; se ejecuta a continuación por separado para evitar compartir perfiles simultáneamente. Perfiles aislados .godot/, sin móvil físico, exportación release ni cambio del perfil real. H9 sigue abierto hasta documentación/auditoría/revisión final.

## V-075 — H9: render final, continuidad y evidencia completa

2026-10-28, Godot4.7.2 Windows Mobile/D3D12 RTX4050. `python tools/validate_h9.py --godot <ejecutable README> --mode rendered`; después repetición dirigida de check_h9_families/check_run_review por el ajuste de continuidad. Siete ejecuciones finales:familias202, Collar41, presión38, encuentro61, run100, world_hub126, world_review80; total648/0 fallos. Capturas reales H9:24 de familias y4 Collar, cinco tamaños360×640/390×844/450×800/768×1024/1280×720. Inspeccionadas metas/escalones, ofertas, pago Freedom, reloj/pausa/muerte súbita/mesa vacía y decisión de continuidad; no imágenes conceptuales.

La inspección de Last Organ detectó validación de cooldown antes del cambio de rival: preflight ahora anticipa la liberación H3 existente sin liberarlo anticipadamente ni permitir crítico inicialmente no elegible. El test nuevo detectó además contrato anterior confundido con la decisiva del siguiente Last Organ; se distingue mediante start_after_hand. Prueba114 de integridad y dirigidas Last86/Price58/run_save133/H8integrity40/UI176/run84 pasan sin errores. Agregado headless final13343,0 fallos; siete renders finales648,0 fallos. Las dos comprobaciones adicionales de UI se ejecutaron renderizadas: continuación habilitada y siguiente reserva Collar igualada al saldo real. Total13991 comprobaciones en82 ejecuciones finales.

Primeros fallos y correcciones se conservan en V-066–074; solo los logs finales limpios forman el agregado. Manifiestos .godot/h9-final-headless.json y h9-final-rendered.json con comandos exactos. Importación final limpia. No móvil físico, exportación release, benchmark móvil ni nueva prueba de audio atribuida; no perfil real ni mazo de producción modificados por fixtures.

## V-076 — H9: auditoría de entrega

2026-10-28. `python .godot/h9_audit.py` verifica integridad, documentación y evidencias; modo --ready comprueba además estados/contadores y solicitud APP-027.46 documentos/enlaces/anclas,112 tareas únicas,80 DONE/89 verificadas/32 pendientes/0 bloqueadas,72 decisiones,27 aprobaciones y26 preguntas(13 OPEN). H9 READY_FOR_REVIEW, nueve tareas VERIFIED; aceptación pendiente. H10–H12 NOT_STARTED.

Comparación normalizada LF con .godot/h9-before.json:427 fuentes previas conservadas,24 adaptadas;143 UID anteriores preservados/166 actuales únicos. AGENTS, assets, escenas base y project.godot/renderer intactos. prompt_continuar.txt cambió por el propietario durante la sesión: inspeccionado y conservado, hash independiente; no se presenta como cambio propio ni como idéntico al baseline. Archivos detallados en H9_ENCOUNTER_FAMILIES; manifiesto .godot/h9-ready-final.json.

Auditoría de75 logs headless/7 renderizados,13343+648 comprobaciones finales limpias y28 PNG válidos; no se ejecutan otra vez por documentación. git diff --check sin errores (advertencias CRLF previas conocidas), mismo HEAD ab6689274ce94fdee742afd769fba91e12f262f4/master, sin remotos, commit nuevo ni cachés versionadas. Sin implementación parcial ni bug técnico bloqueante conocido. Solo aceptación expresa pendiente; se recomienda commit local del punto estable cuando se autorice.

## V-077 — Cierre H9 y auditoría inicial H10

2026-10-29, Windows. Aprobación expresa APP-027/D-073. Baseline `.godot/h10-before.json` compara las546 fuentes con `.godot/h9-ready-final.json` antes de editar código; resultados de comparación en salida de `.godot/h10_checkpoint.py`. Git master/ab6689274ce94fdee742afd769fba91e12f262f4 sin remotos. Godot `--version`:4.7.2.stable.official.ed1daf0bf. Assets sin GLB/GLTF/FBX/BLEND/OBJ importados; personajes geométricos propios H5, no modelos Meshy que sustituir. H9 nueve tareas DONE; no repetir suites por cierre documental. H10 autorizado por separado D-074; APP-028/029/030 aprobadas.

## V-078 — Primera integración del modelo H10

2026-10-29, Godot4.7.2 Windows headless. Comando: ejecutable README `--headless --path . --script res://tests/run_h10_tests.gd --log-file .godot/h10-model.log`. Resultado:989 comprobaciones,0 fallos. Configuración cuatro familias no DEV; victoria completa/repetida, extracción1/2/3, derrota1/2/3/4, asignación del ojo por unidad real, ausencia con extracción, snapshots JSON9/bonus75/anti-repetición y corrupción. Datos de cartas deterministas solo en pruebas, no producción.

Primeras ejecuciones detectaron tipado de arrays del fixture, conversión numérica JSON del nuevo recibo y validación anterior GAME_OVER que confundía máximo positivo con apuesta legal. Se corrigen y repite suite. El decoder ahora usa normalize_bet para comprobar financiación real por debajo del mínimo; reglas económicas intactas. Importación sin errores de código tras nueva presentación; no acredita todavía revisión render ni audio escuchado. Pendiente matriz ampliada, procesos, regresión H0–H9 y ventanas móviles.

## V-079 — Continuidad H10 y recuperación de recompensa

2026-10-30, Windows/Godot4.7.2 headless. `python tools/validate_h10.py --godot <exe README> --mode headless --only run_h10_tests check_h10_casino check_h10_process` (ejecutadas en grupos). Finales: modelo1312/0, UI151/0 y prepare61/resolve5/collect6/verify6, cuatro procesos78/0. Manifiesto `.godot/h10-final-headless.json`, logs por suite. UI usa hub real/configuración H10/perfil aislado, doble clic, cinco tamaños, cuatro victorias, retorno al mapa, reabrir, y fallo de escritura exactamente al registrar primer bonus; reintento sin duplicar créditos/órganos. Modelo cubre PUSH de Forced Wager y decisiva Last Organ con reapertura sin sorteo.

La prueba separada detectó referencias a avisos ya retirados por `queue.finish()` antes de colección. Se limpia su presentación junto a la cola al confirmar terminal, conservando resultado económico/órgano. Se verifican snapshots antes y después de colección. Correcciones adicionales: config JSON malformada rechazada sin excepción, definición crítica nula validada, datos de bonus configurables en mapa, diálogo coherente del auxiliar y cancelación de gestos al reducir movimiento. Regresión completa pendiente, no atribuida a esta unidad. Render previo H10 (2026-10-29):167 comprobaciones/0 fallos en D3D12,19 PNG; nueva ejecución pendiente por cambios relevantes. Ningún dispositivo físico ni valoración auditiva.

## V-080 — Regresión completa H0–H10 y medición de balance

2026-10-30, Windows/Godot4.7.2.stable.official.ed1daf0bf, headless. `python tools/validate_h10.py --godot <exe README> --mode headless`; luego `--only run_h10_balance_tests` tras corregir inicialización de seed. Resultado final27457 comprobaciones/0 fallos en82 ejecuciones, manifiesto `.godot/h10-final-headless.json`. Incluye28 modelos H0–H9,2 H10,21 UI, Collar de reloj real y30 procesos de continuidad. Las suites H0–H9 suman13345checks en esta ejecución (check_h9_families tiene dos comprobaciones condicionales más que el manifiesto anterior); H10:1312 modelo,12549 balance,173 UI y78 procesos. Compatibilidad H6/H8 espera8 explícitamente, no el máximo9 exclusivo del contenido nuevo. Sin otras adaptaciones de assertions para ocultar regresiones.

64 runs sobre mazos estándar barajados, sin elegir cartas:12 victorias finales, sin bloqueo ni guardado inválido. La primera medición evidenció que300 iteraciones truncaban una run legal; límite2000 no cambia reglas. Seed se aplica ahora a Deck nuevo ordenado, no a la permutación aleatoria inicial. Medianas superiores de manos35/54/8/6 por rival, colas221/161/17/7; datos/política/límites en docs/balance/casino-01-balance.md. No se promete el objetivo hipotético4–8/8–12 manos ni se fuerza el mazo.

Importación final `Godot --headless --path . --editor --import --quit --log-file .godot/h10-final-import.log`: salida0, sin errores/avisos, UID nuevos generados. Revisión por render aún en curso. No dispositivo físico, benchmark móvil ni escucha crítica.

## V-081 — Render real, revisión de capturas y términos de ofertas

2026-10-30, Windows/Godot4.7.2 Mobile/D3D12, NVIDIA RTX4050 Laptop. `python tools/validate_h10.py --godot <exe README> --mode rendered`:8 suites; tras simplificar texto de ofertas Currency.NONE, repetidas solo check_h10_casino/check_h9_families/check_encounter_review (y headless run_offer_tests/estas UI). Manifiestos finales:27461 headless en82 ejecuciones y848 renderizadas en8,0 fallos/avisos. Logs `.godot/h10-final-*.log`; no nueva corrida completa atribuida a la corrección de texto.

20 PNG H10 reales, cinco ventanas360×640/390×844/450×800/768×1024/1280×720. Inspección visual por el agente: cuatro siluetas, máscara/brazo/ojo del jefe, componente retirado, HUD, oferta decisiva y botones, resultados y mapa completado. Texto antiguo de depósito0 confundía la oferta sin moneda adicional; ahora muestra consecuencias reales y ACEPTAR OFERTA. No cambian costes/reglas. Ventana menor revisada también con oferta del jefe abierta. Capturas en .godot; sin dispositivo físico ni exportación release.

Clips cargables/duración/mute comprobados, presentación sin mutación de perfil; no se afirma escucha crítica. Regresión de cámara/órganos/cartas/avisos y movimiento reducido limpia. Sin bug técnico bloqueante conocido. Arte propio y mezcla provisional sometidos a aceptación APP-031.

## V-082 — Auditoría de entrega H10

2026-10-30. `python .godot/h10_audit.py --ready`: comprueba documentación/enlaces/anclas,112 tareas únicas/89 DONE/94 verificadas/23 pendientes/0 bloqueadas,77 decisiones,31 aprobaciones y26 preguntas(12 OPEN). H10 READY_FOR_REVIEW, cinco VERIFIED; APP-031 PENDING. Fuentes anteriores modificadas únicamente según alcance,166 UID anteriores intactos, sin cambios de núcleo blackjack/economía/órganos/Workshop, assets previos, AGENTS/prompt, escenas protegidas o renderer. Manifiestos/logs finales y20 PNG verificados. Resultados exactos de documentos/fuentes/UID actuales en `.godot/h10-ready-final.json`.

Git master/ab6689274ce94fdee742afd769fba91e12f262f4, sin remotos; `git diff --check` satisfactorio. Diff acumulado H1–H9 preservado, ningún nuevo commit ni caché versionada. Documentación discrepante de H9/H10 actualizada, historial conservado; ninguna aprobación de entrega inventada. No implementación parcial pendiente; siguiente acción APP-031, H11/H12 sin iniciar.

## V-083 — Cierre aprobado de H10 e integridad documental

2026-10-30, Windows. Respuesta expresa «CIERRA H10», APP-031 APPROVED/D-078 ACCEPTED. `python .godot/h10_closure_audit.py` comprueba59 documentos/enlaces/anclas,112 tareas únicas,94 DONE/verificadas,18 pendientes futuras,0 bloqueadas,78 decisiones,31 aprobaciones y26 preguntas(12 OPEN). H10 COMPLETED, cinco tareas DONE, H11/H12 NOT_STARTED.

Comparación con `.godot/h10-ready-final.json` y baseline de cierre: código, recursos, pruebas y175 UID intactos; solo documentación cambia. AGENTS/prompt y diff acumulado preservados. Manifiesto `.godot/h10-closure-final.json`. Misma rama master/HEAD ab6689274ce94fdee742afd769fba91e12f262f4, sin remotos, `git diff --check` satisfactorio (avisos CRLF preexistentes sin reescritura de fuentes). Ninguna caché versionada ni commit nuevo.

Manifiestos/logs V-080/081 conservan27461 comprobaciones headless y848 renderizadas con0 fallos; no nuevas ejecuciones Godot ni pruebas móviles/escucha por este cierre. Arte y carácter provisional de balance/audio aceptados dentro del hito; no se amplía alcance. Sin trabajo parcial ni aceptación H10 pendiente. Próxima acción: esperar un nuevo encargo autorizado.

## V-084 — H11: requisitos y persistencia base, 2026-10-30

Godot4.7.2.stable.official.ed1daf0bf, Windows, headless. Comando por script: `Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/<script>.gd --log-file .godot/<log>.log`. Ejecutados `run_world_tests`27, `run_h11_world_tests`19, `run_config_tests`26, `run_run_save_tests`133, `run_h10_tests`1312:1517 comprobaciones,0 fallos finales. Logs `h11-foundation-world.log`, `h11-world.log` y `h11-foundation-run_*.log`.

La primera prueba H11 detectó lobby v10 rechazado por exigir encuentro; se permite solo LOBBY/LEGACY validado, manteniendo validación estricta de runs. JSON representa fases como números flotantes: se normalizan tras comprobar entero. Eliminada referencia circular del script al tipar la colección recursiva como Resource, igual que EncounterCondition. Ejecución final sin warnings/leaks. Comprueba AND/OR, flags, conteo, referencias/ciclos, fondos y requisito, compra repetida, compatibilidad básica. No prueba todavía nuevas runs, arte, UI, móvil físico ni expansión completa. H6-T01 DONE por auditoría/APP-032/033; H11-T02 sigue en curso.

## V-085 — H11: contenido, navegación y balance, 2026-10-30

Godot4.7.2 Windows. Comando base V-084, scripts `run_h11_content_tests`3075, `check_h11_world`552 headless/592 renderizado D3D12, `run_h11_balance_tests`33851. Cero fallos finales en estos scripts. Logs `.godot/h11-content.log`, `h11-ui-headless.log`, `h11-ui-rendered.log`, `h11-balance.log`. Las ejecuciones UI usan perfil aislado `.godot/h11-ui`;37PNG únicos (40 escrituras de captura) en `.godot/h11-*.png`. Victoria/extracción1–3/derrota en12 rivales; repetición/reapertura de bonus; mapa→cuatrocasinos→mapa→taller→Casino01; compra doble y fallo real de escritura con recuperación. Cinco ventanas, botones del mapa sin solapamiento; diálogo ES/EN y fallbackCAT. El reloj Collar de esta prueba usa el adaptador de tiempo del modelo; la prueba de reloj real H9 se ejecutará con la regresión.

Balance:192 runs con mazo52 sembrado (64/casino), plantarse17, mínimo requerido, aceptar ofertas, pago de libertad explícito cuando hay fondos; sólo ojo crítico. Collar avanza5s por mano liquidada en simulación. Datos completos `.godot/h11-balance.json`. Resultados no son tasa universal ni garantía de balance final. No dispositivo físico ni escucha crítica. Revisión visual en curso: rótulo THE OPERATING ROOM fijo detectado; H11-T03 sigue IN_PROGRESS hasta corregir y verificar. Importación2 código1 sin diagnóstico no se considera validada. Falta regresión completa y continuidad de procesos, no cierre H11.

## V-086 — H11: integración orgánica y procesos, 2026-10-30

`python tools/validate_h11.py --godot <Godot4.7.2 consola> --mode headless --only run_h11_shop_tests check_h11_process`:66 checks de comercio y369 en10 procesos,435/0. Logs/manifiesto `.godot/h11-final-headless*`. Compra75/básico/equipo por ID conserva historia; fixtures COMMON/RARE/UNIQUE mantienen categorías sin añadir órganos reales. Cadena completa01→02→03→04 con compra única, mano Forced interrumpida, ojo crítico en reparto/liquidación separados, premios100/150/200 y3 flags, Collar reabierto/abandonado y nuevo intento. Repetición no concede bonus.

`run_h11_balance_tests.gd -- --aggressive`:6359/0 adicionales a33851/0 de política mínima.384 runs total; mazos52 sembrados. Política máxima completa02/03/04 en9/2/4 de64 semillas; mínima0/0/1. Duraciones y límites documentados sin atribuir balance final.

Correcciones de título de mesa y encuadre horizontal verificadas por `check_h11_world` renderizado598/0 y posteriormente headless558/0;37PNG únicos. Fallo real de escritura de bonus100 preserva archivo previo y reintento no repite cartera/flag/recibo. Revisión visual de las12 apariencias y mapas de ambos aspectos. Se añade posteriormente texto narrativo al seleccionar ubicación superada: pendiente regresión final de UI. Regresión en marcha detecta check_world_navigation usando sector retirado: fixture H7 conserva criterio original; pendiente repetir. No se presenta fallo intermedio como resultado final.

## V-087 — H11: regresión y entrega técnica final, 2026-10-30

Godot4.7.2.stable.official.ed1daf0bf Windows, Mobile/D3D12 RTX4050 Laptop. **71763 comprobaciones headless en98 ejecuciones y1447 D3D12 en9; cero fallos finales**; manifiestos `.godot/h11-final-headless.json` y `h11-final-rendered.json`, cada entrada con comando/log/salida. `python tools/validate_h11.py --godot <consola Godot> --mode headless|rendered`. Regresión H0–H10 completa, incluida prueba de reloj real Collar y procesos anteriores. Se conservan las mediciones H11 de V-085/086, cuyo gameplay/parámetros no cambiaron; se incorporan al manifiesto con motivo explícito, no se atribuye una nueva ejecución. Después de las correcciones se repiten sólo configuración, mundo, contenido, navegación y UI afectados. Suite nueva final:23 requisitos,3075 contenido,66 comercio,369 en10 procesos,40210 balance,559 UI headless/599 D3D12.

El fallo intermedio check_world_navigation buscaba el antiguo sector02; usa ahora world_map_h7 como fixture y conserva sus20 aserciones. Producción H11 verificada separadamente. Se cubren escenas ajenas/metadata ausente, ubicación nula sin excepción, flags/recibos, rutas reales y requisitos, fallos de escritura de compra y bonus, retorno a Casino01, catálogo/pérdida/equipo, cinco ventanas sin solapamientos,37 PNG únicos. Capturas revisadas de doce personajes, tres escenarios, mapa vertical/horizontal y paneles. Cabecera de casino y encuadre corregidos; no se ocultan fallos anteriores.

Importación final: `Godot --headless --path . --editor --import --quit --log-file .godot/h11-final-import.log`, salida0, sin errores/avisos; resultado/comando en `h11-final-import-result.json`. Corrige la evidencia incompleta de importación2. Demo: `Godot --headless --path . res://tests/world_expansion_review.tscn --quit-after 12 --log-file .godot/h11-review-smoke.log`, salida0 sin avisos. No perfil real, dispositivos físicos, escucha crítica ni exportación. No nuevas familias/órganos/renderer, no H12.

## V-088 — Auditoría de entrega H11

2026-10-30, `python .godot/h11_audit.py`, salida0. 72 documentos/enlaces/anclas,114 tareas únicas,95 DONE/102 verificadas/19 pendientes/0 bloqueadas,81 decisiones,34 aprobaciones,26 preguntas(12 OPEN). H11 READY_FOR_REVIEW, APP-034 PENDING; H0–H10 COMPLETED, H12 NOT_STARTED. Contadores alineados con roadmap.

Baseline `.godot/h11-before.json`:511 fuentes no Markdown anteriores intactas y24 adaptadas dentro del alcance. Los175 UID previos y todos los assets anteriores intactos;184 UID actuales únicos, ningún script sin UID. Se conservan AGENTS, prompt del usuario, project.godot, escenas base, núcleo/economía, configuración Casino01 y perfil real; fuentes nuevas permitidas y documentación enlazada. `git diff --check` satisfactorio (avisos de normalización CRLF heredados, sin error). Mismo master/ab6689274ce94fdee742afd769fba91e12f262f4, sin remoto ni nuevo commit, caché no versionada.

Manifiestos finales comprobados:98 ejecuciones/71763 checks headless,9/1447 D3D12,0 fallos/avisos;37 PNG válidos. Importación final salida0 y logs limpios. Resultado/hashes `.godot/h11-ready-final.json`. Reejecución de la auditoría tras esta anotación documental actualiza el manifiesto sin repetir pruebas Godot. No convierte evidencia técnica en aprobación de cierre.

## V-089 — Reanudación y vigencia de evidencia H11, 2026-11-01

Inspección Git, AGENTS/estado/roadmap/decisiones/aprobaciones y comparación SHA256 normalizando CRLF con `.godot/h11-ready-final.json`:639 archivos idénticos,0 nuevos antes de anotar. Baseline de esa entrega conservada en `.godot/h11-ready-20261030.json`. Master/ab6689274ce94fdee742afd769fba91e12f262f4, sin remotos ni commit nuevo. El diff acumulado no es trabajo nuevo de esta reanudación.

H6-T05 verifica el seguimiento final y devuelve su estado técnico VERIFIED. No cambio de código/assets/pruebas/renderer/perfil real. Actualizados PROJECT_STATUS y etiqueta documental del plan; APP-034 sigue PENDING. La auditoría `python .godot/h11_audit.py` vuelve a comprobar documentos/enlaces/contadores y los logs existentes; no ejecuta Godot ni atribuye nuevas pruebas a los71763+1447 resultados previos. Próxima acción exclusivamente aceptación/cierre APP-034 o ajustes del propietario; H12 no autorizado.

## V-090 — Aceptación y cierre documental de H11, 2026-11-01

Respuesta expresa del usuario: «Si, cerreamos h11». APP-034 APPROVED/D-082 ACCEPTED, H11 COMPLETED, ocho tareas DONE. La comparación previa con `.godot/h11-ready-final.json` confirma 639 archivos idénticos y ningún archivo nuevo. Baseline de bytes antes del cierre: `.godot/h11-closure-before.json`; entrega aceptada conservada sin sobrescribir.

Windows/PowerShell, `python .godot/h11_closure_audit.py`, salida 0. Auditoría de 72 documentos/enlaces/anclas, 114 tareas únicas, 102 DONE/verificadas, 12 pendientes y 0 bloqueadas; 82 decisiones, 34 aprobaciones, 26 preguntas (12 OPEN futuras). Estados y contadores por hito alineados entre ROADMAP y PROJECT_STATUS. H0–H11 COMPLETED; H12 NOT_STARTED con once tareas TODO, INF-T01 TODO separada.

Los 567 archivos no Markdown permanecen idénticos al manifiesto aceptado y byte a byte respecto al inicio del cierre; 184 UID únicos conservados. AGENTS intacto. Solo documentación de aceptación/estado actualizada, sin cambiar código, escenas, recursos, assets, pruebas, renderer o perfil real. `git diff --check` satisfactorio, mismo master/ab6689274ce94fdee742afd769fba91e12f262f4 y sin remotos, nuevo commit ni cachés versionadas. Resultado/hashes en `.godot/h11-closure-final.json`; una segunda auditoría tras esta anotación actualiza el manifiesto final.

Evidencia técnica previa comprobada en manifiestos y logs: 98 ejecuciones/71763 comprobaciones headless y 9/1447 D3D12 con Godot 4.7.2.stable.official.ed1daf0bf; cero fallos/avisos finales, 37 PNG válidos e importación salida 0. No se vuelve a ejecutar Godot por el cierre documental ni se atribuyen pruebas manuales adicionales al usuario. Se aceptan la presentación entregada y el carácter provisional del balance/audio; siguen declarados los límites de escucha crítica, móvil físico y exportación.

## V-091 — Auditoría inicial H12 y baseline, 2026-11-01

Windows/Godot4.7.2.stable.official.ed1daf0bf/Python3.13.15. Importación salida0 sin errores en `.godot/h12-baseline-import.log`. RunnerH11 con LABEL=h12-baseline, modo headless:65404 checks,0 fallos; `.godot/h12-baseline-final-headless.json` contiene cada comando/log/salida. Incluye H0–H11 y continuidad/Collar real; no incluye política agresiva6359checks. Código anterior conservado durante ejecución.

`python tools/audit_h12.py`:77assets,0referencias literales rotas; evil.gd y missing_dialogues son fixtures negativos identificados. Sin APIs de red/proceso externas en scripts auditados. SDK/JDK/adb/Xcode ausentes, templates vacío. Baseline639archivos `.godot/h12-before.json`. No perfil real ni exportación.

Benchmark real `Godot --path . --script res://tests/measure_h12_performance.gd -- --before`:7checks/0fallos, D3D12/RTX4050/450×800,1s calentamiento y3s/mínimo180frames por escena. `.godot/h12-performance-before.json`. Primer intento contó2nodos creados al primer acceso al taller; fixture corregido calentando antes,25ciclos estables. Intento inicial conservado `*-before-initial.*`. Métricas CPU tempranas descartadas por monitor aún mostrando carga. Sin mediciónGPU/energía/móvil.

## V-092 — Preferencias, guía y UX H12, 2026-11-01

Importación de clases salida0, `.godot/h12-import-1.log`. `validate_h12.py --mode headless --only run_h12_preferences_tests check_h12_release`:18+34checks/0fallos antes de ampliación posterior. Preferencias heredadas/incompletas, fallo real de escritura/reintento/conservación, audio/tutorial durables sin tocar save,5ventanas/insets, pausa/back/suspensión/reanudación y liquidación única. Se preserva el diagnóstico exploratorio de ConfigFile corrupto y la corrección del fixture que no cerraba FileAccess antes de leer; fixture final prueba documento incompleto aceptado sintácticamente.

H12-B008: centrado calculado desde ancho exterior y área útil estrecha causaba realimentación de mínimo y crash11 al redimensionar a1280×720. Centrado corregido usando ancho útil, mismo caso pasa. Logs de fallos `.godot/h12-release-first/second/third.log` conservados. Error posterior del helper de navegación corregido esperando también `_transitioning`, sin cambiar reglas para la prueba.

Incrementales heredadas `.godot/h12-increment-final-headless.json`:158visual+559mundo+41Collar=758checks/0. Render real terminado después del checkpoint:599H11+42H12=641checks/0 en `.godot/h12-final-rendered.json`, cinco ventanas y8capturas H12. Menú360×640 y mesa390×844 inspeccionados visualmente. No equivale todavía a regresión final.

Medición posterior `.godot/h12-performance-after.json`/log:7checks/0,25ciclos taller con1081nodos antes/después. Mapa81→37draw calls al no redibujar mundo estático. Mesas alrededor8.33ms por frame en este escritorio; sin inferencia de rendimiento móvil. Las preferencias30/60 son metas seleccionables, no certificación. Preparación de exportador: introspección de opciones nativas realizada en editor; el primer intento fuera del editor fue rechazado y terminó, no build. Cierre prematuro del helper de introspección generó avisos editoriales; no se presenta como validación de exportación.

## V-093 — Reanudación de H12 y ampliación de QA, 2026-11-04

Leídos AGENTS/estado/roadmap/aprobaciones, Git master/ab66892 sin remotos,278entradas antes de nuevos cambios. Snapshot SHA256 `.godot/h12-resume-20261104.json`; historial de prueba conservado. Corregida codificación del último checkpoint y descripción obsoleta de tarea activa, sin atribuir pruebas nuevas a esa corrección.

Controles de navegación/encuentro/inventario/guía elevados a132px lógicos (44px a360/1080); ampliada prueba de insets de taller/tienda. `validate_h12.py --mode headless --only check_h12_release`:39checks/0fallos. Añadidas al runner cuatro suites omitidas anteriormente; check_world_map usa fixtureH7 original como check_world_navigation, mundo actual sigue verificado aparte. Regresión completa/render posteriores pendientes.

## V-094 — Regresión headless y balance H12, 2026-11-04

`python tools/validate_h12.py --godot <Godot4.7.2console> --mode headless`:103ejecuciones/65986checks/0fallos. Ampliación final `--only run_h12_balance_tests check_h12_release`:33663balance+41UI (sustituye39UI), manifiesto combinado104ejecuciones/99651checks/0fallos. Windows headless; comandos/logs/salidas en `.godot/h12-final-headless.json`. Licencias offline leídas desde Engine y preferencias sin alterar gameplay. No se atribuye render ni móvil a este resultado.

384runs con32semillas×4casinos×3políticas, mazos y RNG sembrados independientemente;117129ms en la primera ejecución,0runs truncadas/0fallos. Replay idéntico adicional; snapshots válidos cada25manos/final. Máximo2241manos, política mínimaCasino04 pierde32/32; no cambios de parámetros ni afirmación de balance óptimo. Informe `docs/balance/H12_BALANCE_REPORT.md`. Segunda ejecución motivada por integración del runner conserva resultados; no se suma como768runs distintas.

Paquete inicial `--export-pack "Android Development" exports/h12-content.zip`, salida0:411entradas,8536205bytes sin comprimir, cuatroJSON dinámicos, sin tests/tools/docs/clasesDEV. `check_h12_pack.gd` externo desde `.godot/h12-pack-smoke` con `--main-pack` absoluto:12checks/0fallos. Sin acceso al perfil real. Mensaje de exportador Android «Unable to open Android build-tools directory» por toolchain ausente; no se oculta ni se considera APK. Paquete posterior requerido por nuevos iconos/licencias.

Preflight Android/iOS salida2 esperada: solo engine disponible; faltan SDK/JDK/templates/Gradle/identidad/firma y Mac/Xcode/Team/bundle. No build instalable ni dispositivo. Iconos propios SVG rasterizados en Godot sin dependencias externas, inspección visual del PNG1024; aprobación/launcher físico pendientes.

## V-095 — Render, contenido exportado y medición posterior, ejecutados2026-11-04

`python tools/validate_h12.py --godot <Godot4.7.2console> --mode rendered`: **10ejecuciones/1500checks/0fallos**. Windows/D3D12/RTX4050. Incluye familias202, Collar41, presión38, encuentro61, run100, hub126, world80, Casino01200, H11mundo599 y H12release53. Manifiesto `.godot/h12-final-rendered.json`, salida0 de cada proceso, sin ERROR/WARNING. Las dos capturas adicionales guía/licencias no añaden ramas headless; los41checks funcionales conservan V-094.

Doce capturas reales H12: cinco tamaños de ajustes, mapa, mesa con insets, taller/tienda con insets, pausa, guía y licencias. Inspección visual del agente: ajustes360 y1280, mesa390, taller, tienda, guía, licencias y pausa; controles fijos visibles y texto largo desplazable. Sin tacto físico ni atribución de revisión manual al propietario. Mismo caso de crashB008 pasa. Importación final Godot4.7.2 salida0, sin ERROR/WARNING; mensaje de SDK Android ausente separado de errores de script.

IconoSVG propio, PNG1024 opaco y capas adaptativas432 generadas con Godot; marca dentro de zona central del foreground, monocroma con espacios negativos para conservar ojo. No imagen de tienda final ni launcher físico probado. Proyecto conserva nombre interno, renderer/escena; cambia referencia de icono. Atlas/cartas/arte anterior intactos.

Export Androiddebug **ejecutado y fallido**, salida1: faltan android_debug.apk/android_release.apk, JDK, SDK/platform-tools/adb/build-tools/apksigner. Log `.godot/h12-android-build.log`, sin APK válido; no simular éxito ni exportar AAB/IPA con identidades ficticias. Comandos/códigos en `.godot/h12-export-results.json`. Los presets usan opciones contrastadas con exportadores4.7.2; Team ID está excluido intencionadamente del volcado de opciones, clave confirmada en documentación oficial iOS.

`--export-pack "Android Development" exports/h12-content.zip` actualizado tras licencias/iconos: salida0;419entradas,8516155bytes ZIP/8617780descomprimidos, SHA256 `16431c8eed57114aa20461311b5450b0d4d3524eb1e9e7bef0c6d5649f1f6fe9`. Sin tests/tools/docs/credenciales/clasesDEV; cuatroJSON dinámicos presentes. Ejecución aislada `--main-pack <ZIP> --script <check_h12_pack.gd absoluto>`:12checks/0fallos; snapshot de juego solo en memoria. No es APK/AAB/IPA.

Repetición de benchmark tras cambios de ajustes:7checks/0,1085nodos antes/después25ciclos. `.godot/h12-performance-after-20261104.json`/log conserva cargas9.8–15.6s y medianas de mesas6.3–13.5ms, variación respecto aNov1; no se oculta ni se considera prueba de rendimiento móvil. La causa requiere contraste separado; no afirmar cargas breves con esta muestra. Siguiente V-096 registra el contrasteNov6.

## V-096 — Reanudación, APP-035 y auditoría consolidada, 2026-11-06

AGENTS/estado/roadmap/aprobaciones/Git releídos. Master/ab6689274ce94fdee742afd769fba91e12f262f4, sin remotos ni procesos Godot/Python pendientes al reanudar; snapshot689archivos `.godot/h12-resume-20261106.json`. La documentación dejaba render/pack pendientes pese a V-095 completado; se reconcilia con manifiestos/logs, sin repetir99651headless/1500render. APP-035 APPROVED, respuesta literal «Apruebo APP-035: recursos actuales e icono para v1.0», D-084; no equivale a cierre H12, escucha o pruebas físicas.

Preflight reejecutado mediante subprocess y códigos reales comprobados: Android2/iOS2, faltan herramientas/identidades; no nuevas builds. Auditoría de fuentes422archivos/82assets/0referencias rotas; no APIs de red/proceso en producción, dos fixtures negativos reconocidos. Opciones Android coinciden con exportador local; opciones iOS públicas coinciden, team_id excluido del volcado por diseño y confirmado en fuente oficial.

Benchmark repetido por variación no resuelta, sin otros Godot/tests activos: `Godot --path . --script res://tests/measure_h12_performance.gd --log-file .godot/h12-performance-after.log -- --after`,7checks/0. Último JSON: mapa37draws, mesas206/194/200/190, ajustes76;1085nodos antes/después; memoria136026886→136402776bytes tras25ciclos (+375890bytes). Cargas462–572ms, intervalos de evento0.54–0.56ms en mesas. No cambio de producción entre las muestrasNov4/06; no atribuir esa diferencia a optimización ni confundir frame_post_draw con FPS de pantalla/GPU. Los tres resultados y límites están en MOBILE_PERFORMANCE. No repetir para seleccionar una cifra favorable.

`python tools/audit_release.py`, salida0:87documentos/enlaces/anclas,119tareas únicas/112DONE/verificadas/7pendientes/5BLOCKED;84decisiones/35aprobaciones,194UID únicos y184anteriores intactos. Baseline639:618archivos intactos,21adaptados; modelos core/encuentros/órganos/run/tienda/guardado, recursos y assets anteriores no Markdown protegidos. Validación exige manifest completo (104headless/10render), logs limpios y ZIP sin DEV/secretos. `git diff --check` sin errores; avisos CRLF de archivos previos no implican modificación de sus bytes. Resultado/hashes `.godot/h12-delivery-audit.json`. Sin commit/remoto/perfil real/publicación.

H12 BLOCKED:10tareas DONE,5plataformaBLOCKED y1distribuciónTODO. H0–H11 siguenCOMPLETED; GateA Windows, B/C pendientes. Q-H7-01 resuelta para v1.0; Q-H8-01 sigue pendiente de equipos/matriz. Documentos obligatorios y NEXT_ACTION/INTERRUPTED_WORK sincronizados; no código parcial ni suites pendientes de escritorio. Las pruebas H12-M01–10 siguen NOT RUN en móvil.


## V-097 ? N?cleo competitivo v2, 2026-11-11

Windows, Godot4.7.2.stable.official.ed1daf0bf. Importaci?n `--headless --path . --editor --import --quit --log-file .godot/v2-import.log`: salida0, sin errores de scripts; aviso preexistente Android build-tools ausente. `--headless --path . --script res://tests/run_competitive_round_tests.gd --log-file .godot/v2-round-tests.log`: salida0,4402comprobaciones/0fallos. Dos manos/banca S17, WIN/WIN, LOSS/LOSS, WIN/LOSS, PUSH, naturales,21no natural, cancelaci?n por agotamiento, privacidad/copia de datos, rechazos y500rondas reproducidas con conservaci?n f?sica. Archivos competitive_round.gd y suite; reuse core sin cambios. No prueba todav?a duelo econ?mico, bots, cartas completas, guardados/UI ni m?vil f?sico.


## V-098 ? Duelo, cat?logo y bots, 2026-11-11

Godot4.7.2/Windows headless, `--path . --script res://tests/run_duel_tests.gd --log-file .godot/v2-duel-tests-fixed.log`:14319checks/0fallos, salida0. Compra/equipo/l?mites, ventanas ocho cartas, defensa/privacidad, banca independiente,60duelos con tres pol?ticas por observaci?n, conservaci?n econ?mica y replay JSON entre fases. Primera ejecuci?n detect? asignaci?n Array?Array[String] en pol?tica; corregida, log fallido `.godot/v2-duel-tests.log` conservado. No integraci?n de perfil/UI/m?vil atribuida a esta suite. Par?metros y arte siguen prototipo. C?digo nuevo independiente a?n no accesible por F5.


## V-099 ? Persistencia competitiva y compatibilidad, 2026-11-11

Windows/Godot4.7.2 headless: `--path . --script res://tests/check_duel_save.gd --log-file .godot/v2-save-tests-final.log`:347checks/0fallos, salida0. Wrapper11 contiene payload cl?sico validado sin reinterpretarlo; backup por hash, candidato aislado, replay/p?rdida juntos, fallo real de rename a directorio y reintento sin doble compra, progreso/estad?sticas/abandono, modos y paridad. Fixtures exclusivos user://v2-save-tests; no perfil personal. Fallos previos detectaron inferencia de tipo en test y necesidad de roundtrip JSON para validar StringName heredados; corregidos. Regresi?n `--script res://tests/run_save_tests.gd --log-file .godot/v2-legacy-save-regression.log`:619checks/0fallos/salida0. No acredita todav?a render/UI ni proceso independiente/dispositivo.

## V-100 — INF-T01: instantánea para GitHub, 2026-12-26

Windows/PowerShell, Godot `4.7.2.stable.official.ed1daf0bf`. Copia aislada de los archivos versionables en `.godot/github-checkout`, inicialmente sin caché Godot; no se modifica la producción. Ejecutable: el indicado en README. Comandos desde la raíz:

```powershell
& $godotExe --headless --path .godot/github-checkout --editor --import --quit
& $godotExe --headless --path .godot/github-checkout --script res://tests/run_tests.gd
& $godotExe --headless --path .godot/github-checkout --script res://tests/run_competitive_round_tests.gd
& $godotExe --headless --path .godot/github-checkout --script res://tests/run_duel_tests.gd
```

Importación salida0, sin ERROR/WARNING. Suites: núcleo/integración clásica 24 casos/5409 comprobaciones; ronda competitiva 4402; duelo/cartas/bots 14319. Total **24130 comprobaciones, 0 fallos**, tres salidas0, sin ERROR/WARNING. Logs locales `.godot/github-import.log`, `github-core.log`, `github-round.log`, `github-duel.log`; comandos, versión y resultados en `.godot/github-tests.json`. Para reproducir fuera de este workspace, usar una copia nueva del repositorio y sustituir `--path` por su ruta; no requiere los helpers temporales.

Revisión de publicación: 723 archivos iniciales (204 UID), 12755031 bytes; después se añade `docs/GITHUB_UPLOAD.md`, total724archivos/12763287bytes antes de las anotaciones finales. `.godot/github_review.py` revisa inventario, tamaños y patrones de claves/tokens/URLs autenticadas tanto en el contenido como en el historial Git; cero coincidencias y cero rutas sensibles versionables detectadas. Ningún archivo alcanza50MiB; mayor asset3499678bytes. Es una búsqueda acotada, no una garantía absoluta. `git diff --check` inicial salida0. Al incluir archivos antes no versionados, `git diff --cached --check` detecta30archivos con línea vacía final preexistente; se conservan sus bytes y se comprueba por separado `git -c core.whitespace=-blank-at-eof diff --cached --check`. Los avisos CRLF tampoco implican cambios de los bytes locales. La comparación SHA256 con el inventario inicial confirma que no se ha modificado ningún archivo previo fuera de los ocho documentos de seguimiento actualizados.

Publicación: `gh repo create alejandrodapenasanz/organ-black-jack --public --source . --remote origin` y push de master, salidas0. Commit de código `48c4b2cb5019589c5b78638f3f4c90d5db3d4793`, conservando ab66892. `git rev-parse HEAD` coincide con `git ls-remote origin refs/heads/master`; API de árbol GitHub sin truncar y `git ls-tree -r HEAD` contienen los mismos724blobs/204UID, sin `.godot/`. `gh repo view` confirma PUBLIC/master; `git status --porcelain` vacío después del push. `git -c core.whitespace=-blank-at-eof diff --cached --check` salida0; se conservan las30líneas vacías finales preexistentes señaladas arriba. Informe `.godot/github-published.json`; INF-T01 DONE. El cierre posterior solo cambia documentos y conserva el código probado.

Cobertura: importabilidad sin caché, core/controlador/mesa, núcleo y duelo independientes. No se repiten regresión completa, render, QA de interfaz V2, guardados entre procesos ni móvil físico; los límites anteriores siguen vigentes. No cambios de gameplay, renderer, assets o perfiles. [Destino, autorización y resultado de publicación](GITHUB_UPLOAD.md).
