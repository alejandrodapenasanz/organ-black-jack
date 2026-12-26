# H9 — Matriz de pruebas

Alcance D-069/070/071/072; H0–H8 aceptados, H10 fuera. Esta matriz describe cobertura; resultados reales y limitaciones en [VALIDATION](../VALIDATION.md). Headless no implica renderizado ni dispositivo físico.

| Familia / integración | Suites y comprobaciones |
| --- | --- |
| Bankruptcy | run_h9_bankruptcy_tests y run_economy_tests: cero exacto, insolvencia, PUSH, natural3:2, máximo/cap/residual, cobertura previa y liquidación única. |
| Forced Wager | run_h9_forced_tests: escalones WIN/LOSS, PUSH repite, meta AND secuencia, costes fijos/aumentables, requisito orgánico ausente/alternativa, modificación futura sin tocar compromiso y guardado. |
| Price of Freedom | run_h9_freedom_tests e integrity: precio exacto/exceso, seguir/perder capacidad, pago único/moneda, crédito con0 fichas, cambios anunciados, imposible al entrar, recibos/continuidad. |
| Countdown | run_h9_countdown_tests y cancellation: primera/última, victoria antes de agotamiento, PUSH, cancelación, modificadores y rechazo de contador corrupto. |
| Dismantlement | run_h9_dismantlement_tests e integrity: dependencia/desbloqueo, extracción, LOSS/PUSH/reintento, crítica, obligatorios/opcional, desactivar habilidad real, recompensa explícita única, rechazo de ciclos/IDs falsos. |
| Last Organ | run_h9_last_organ_tests e integrity: unidad real/selección, decisiva WIN/LOSS/PUSH, pérdida anticipada, APP-026 cooldown sin habilidad, cancelación antes/durante y retorno a otra familia sin duplicados. |
| Collar modelo | run_h9_collar_tests: primer compromiso60s,5s/auto-STAND,2s/autorreparto, HIT reinicia local, pausa, timeout/reembolso/comparación, muerte súbita y PUSH, resultado confirmado conservado, abandono/insolvencia y saldo rival igualado. |
| Collar integración | check_h9_collar: esperas reales5.2/2.1s, pausa con botón real, foco, timeout durante reparto/resultado/X-RAY, cancelación de corutina y eliminación visual. --wall-clock añade espera real60.2s durante reparto prolongado. |
| RNG y cruces | run_h9_integrity_tests: semillas ejercitan ambos PUSH50/50, uno por mano, también muerte súbita; oferta fija incompatible filtrada, configuración rechazada sin mutación, v7 falso rechazado, reembolso al cambiar rival. |
| Siete familias UI | check_h9_families instancia family_review.tscn: doble clic, objetivo, aceptación y apuesta explícita, WIN→resultado/recogida→decisión→reabrir→extraer, cinco ventanas y capturas reales si renderizado. |
| Proceso Collar | check_h9_process en --prepare/--reopen/--verify: cierre real durante turno pausado, refund único y derrota durable sin extracción/pérdida inventada. |
| Regresión H0–H8 | Modelos blackjack/economía/órganos/inventario/tienda/mundo/presión/fases/ofertas/colas/pipeline/codec; UI de reparto/resultado/taller/X-RAY/runs/mapa/encuentros; errores de escritura y procesos separados históricos. Lista ejecutable en tools/validate_h9.py. |

Desde raíz, `$godotExe` es la ruta local del ejecutable4.7.2 documentada en README:

```powershell
& $godotExe --headless --path . --editor --import --quit --log-file .godot/h9-final-import.log
python tools/validate_h9.py --godot $godotExe --mode headless
python tools/validate_h9.py --godot $godotExe --mode rendered
```

Ejecutar los dos modos secuencialmente: comparten fixtures de ensayo. Cada modo registra comando, salida, comprobaciones y logs en `.godot/h9-final-<modo>.json`; un ERROR/Script ERROR/WARNING falla aunque Godot termine con0. Timeout300s por proceso. No incluir esos archivos/capturas en Git. `--only <suite>` repite únicamente una suite justificada después de corregirla; fases de procesos se mantienen en orden.

Sin Python, cada suite funciona con `Godot --headless --path . --script res://tests/<suite>.gd --log-file .godot/<nombre>.log`; omitir --headless para render. Collar real completo añade `-- --wall-clock`. Los procesos de Collar usan `-- --prepare`, `-- --reopen`, `-- --verify`, cada uno en un proceso nuevo. Los modelos reconocen avisos explícitamente; los tests UI usan paneles/frames reales.

Ventanas:360×640,390×844,450×800,768×1024 y1280×720. Revisar imágenes además de asserts de límites. Sin Android/iOS físico, exportación release ni benchmark móvil. Los datos DEV y la simulación de cierre/foco no acreditan balance definitivo ni comportamiento del sistema operativo móvil. [Recorridos opcionales para el propietario](../H9_REVIEW.md); las verificaciones técnicas corresponden al agente.
