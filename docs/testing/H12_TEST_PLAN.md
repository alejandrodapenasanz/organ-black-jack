# Plan y evidencia de release H12

2026-11-04, Godot4.7.2.stable.official.ed1daf0bf/Python3.13.15/Windows. Todos los ensayos usan `.godot` o memoria; no se abre el perfil normal. [Registro V-091 en adelante](../VALIDATION.md), [incidencias](../quality/BUG_REGISTER.md). Los manifiestos conservan comando, log, salida y checks de cada proceso. No se cuentan intentos fallidos como éxitos.

## Ejecución reproducible

```powershell
$godotExe = 'RUTA_AL_CONSOLE_GODOT_4.7.2'
& $godotExe --headless --editor --path . --quit --log-file .godot/h12-import.log
python tools/audit_h12.py
python tools/validate_h12.py --godot $godotExe --mode headless
python tools/validate_h12.py --godot $godotExe --mode rendered
```

Ejecutar modos secuencialmente: fixtures heredadas comparten directorios. `--only suite1 suite2` sirve para una repetición motivada e incorpora resultados al manifiesto; no implica repetir toda la regresión. El runner rechaza salida distinta de0, falta de resumen, fallos, ERROR/SCRIPT ERROR/WARNING; timeout300s por suite. Verificar manifiesto completo, no solo última línea.

## Matriz funcional

| Área / criterios del encargo | Suite/evidencia |
| --- | --- |
|52cartas, RNG/remezcla, ases, naturales, bust, S17 | run_tests: valores/comparación/mazo/shuffle/reparto/naturales/S17/simulación |
| Pagos únicos, natural3:2 exacto, saldos y cobertura, medias fichas | run_tests + run_economy_tests + run_h9_bankruptcy_tests; snapshots/estados inválidos |
| Animación no liquida/roba, botones rápidos y bloqueos | check_resolution/check_ui/check_organ_sequences; controller_lock/duplicate_actions |
| Ojo, peek siguiente carta, pérdida/cooldown/PUSH, no resurrección | run_organ_tests/run_inventory_tests/run_ability_set_tests/check_organs |
| Tienda/básicos/equipo y créditos separados | run_shop_tests/check_shop/check_shop_process/run_h11_shop_tests |
| Migraciones anteriores, checksum/corrupción/temporales, fallo escritura/reintento | run_save_tests/run_run_save_tests/run_h8_integrity_tests/run_h9_integrity_tests; recovery/process suites |
| Presión0–100, rachas, cola, un evento, fases/habilidades y ofertas | run_pressure*,run_phase*,run_encounter_queue_tests,run_offer_tests,run_pipeline_rules_tests,run_transition_rules_tests |
| Siete familias y terminales, PUSH especial/decisiva | run_h9_* y check_h9_families |
| Collar60/5/2, pausa/foco, abandono al reabrir, liquidación ya confirmada | run_h9_collar_tests/check_h9_collar --wall-clock/check_h9_process |
| Runs/cuatro rivales, continuar/extraer, saldo/órganos, bonus único | run_h10_tests/check_h10_casino/check_h10_process, run_h11_*/check_h11_world/check_h11_process |
| Cuatro casinos/siete familias/progreso comprado persistente | run_h11_world_tests/run_h11_content_tests + diez procesosH11 |
| Preferencias heredadas, corruptas, escritura fallida, reintento y progreso tutorial | run_h12_preferences_tests |
| Ajustes desde mapa, licencias offline, insets, cinco ventanas, pausa y back | check_h12_release headless y renderizado |
| Balance reproducible/órganos/causas/créditos/duración | run_h12_balance_tests; [informe](../balance/H12_BALANCE_REPORT.md) |
| Arte/CRT/mesa, anatomía, preview y mapa histórico | check_visual*,check_dealer_visual,check_world_map (fixtureH7),check_world_review |

No se sustituye un test de probabilidad por cartas forzadas de UI: las fixtures controlan transiciones; las simulaciones mezclan mazos reales con semillas declaradas. Las propiedades existentes se conservan y se amplían por integración, sin reescribir el motor para pasar pruebas.

## Paquete independiente y smoke

`Godot --headless --path . --export-pack 'Android Development' exports/h12-content.zip` genera únicamente contenido. Comprobar ZIP sin tests/tools/docs/secretos ni clases DEV, y los cuatro JSON de diálogo/audio. Ejecutar desde directorio vacío con `--main-pack <ruta absoluta ZIP> --script <ruta absoluta tests/check_h12_pack.gd>`: carga el mapa en memoria, valida los cuatro casinos y datos dinámicos. No guarda perfil ni cuenta como APK instalable.

Smoke de gameplay real: el runner recorre mapa→taller→tienda→casino→mano→resultado/guardado en H12; las suites H10/H11 completan runs/extracción/pérdida/progreso y reapertura en procesos nuevos. El mapa de producción arranca con0créditos y no controles DEV. No se publica el fixture de revisión.

## Matriz física pendiente

Registrar por caso: fecha, equipo/OS, hash de build, versión de engine, acción, esperado/observado, PASS/FAIL/BLOCKED, captura/log y bugID. Todos los casos siguientes están **NOT RUN en dispositivo**, sin evidencia sustituida por ventana de escritorio.

| ID | Procedimiento | Esperado |
| --- | --- | --- |
| H12-M01 | Instalar debug firmada, modo avión, abrir/seleccionar casino/jugar | Sin red ni permisos innecesarios; UI/sonido/reparto completos |
| H12-M02 | Notch/barra/gesto atrás,360 lógico/tablet si aprobada; taller/tienda/oferta/resumen | Controles accesibles, sin confirmación accidental ni recorte |
| H12-M03 | Bloquear pantalla/cambiar app durante apuesta, turno y resultado ordinarios | Pausa, reanudar explícito, saldo/mazo/resultado sin repetición |
| H12-M04 | Mismas interrupciones en Collar, cierre forzado tras empezar | Tiempo congelado al pausar; reapertura termina por abandonoD-071; pago confirmado conservado |
| H12-M05 | Comprar/equipar/perder/extraer/ganar bonus, cerrar/reabrir app | Un débito/pérdida/recompensa; créditos/progreso persistentes |
| H12-M06 | Memoria/almacenamiento bajo y escritura fallida en entorno QA | Recuperación explícita, original conservado, no regalos/recompensa duplicada |
| H12-M07 |30min cuatro casinos/25ciclos taller,30/60FPS; profiler | Frame/p95/memoria/carga/thermal anotados; sin crecimiento sostenido |
| H12-M08 | Auriculares/altavoz/interrupción, sonido0 y mezclas; brillo bajo/exterior | Legibilidad y mezcla adecuadas; sin audio oculto ni necesidad de oír para jugar |
| H12-M09 | Actualizar build sobre perfil anterior compatible | Mantiene user data/identidad/firma y migra sin pérdida |
| H12-M10 | Release/AAB/IPA, validación de firma/permisos/16KB y canal de pruebas | Paquete correcto e instalable; metadatos reales; no envío público automático |

QA móvil no puede ejecutarse en el entorno disponible. La siguiente unidad depende de equipos/herramientas e identidades señalados en [decisiones de producción](../release/H12_REVIEW_DECISIONS.md), no de repetir pruebas headless ya pasadas.
