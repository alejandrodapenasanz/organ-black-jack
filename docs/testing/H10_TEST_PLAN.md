# H10 — Matriz y revisión de Casino 01

H10-T05. Pruebas a cargo del agente, perfiles aislados bajo `.godot/`, nunca `user://organ_profile.json`. [Evidencias](../VALIDATION.md): V-077 auditoría/H9 aceptado, V-078 modelo inicial, V-079 continuidad/recuperación; resultados finales y límites en PROJECT_STATUS.

## Ejecución reproducible

Desde raíz, PowerShell (Python estándar solo orquesta; no dependencia del juego):

```powershell
$godotExe = 'C:\Users\aleja\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
python tools/validate_h10.py --godot $godotExe --mode headless
python tools/validate_h10.py --godot $godotExe --mode rendered
```

Ejecutar modos secuencialmente: comparten fixtures. `--only nombre_suite` permite repetir solo casos afectados. Manifiestos `.godot/h10-final-{headless,rendered}.json`, logs separados por suite; el runner falla ante errores/avisos aunque Godot salga0. Importar con `--headless --path . --editor --import --quit` después de añadir scripts/assets.

| ID | Caso y resultado esperado | Cobertura |
| --- | --- | --- |
| H10-R01 | Mapa→confirmación→Celador; doble pulsación solo crea una run | check_h10_casino |
| H10-R02 | Cuatro familias reales en orden; victoria legal, presión reiniciada, saldo conservado | run_h10_tests, check_h10_casino |
| H10-R03 | Extraer tras1/2/3 exactamente una vez; sin bonus ni marca | run_h10_tests |
| H10-R04 | Perder ante1/2/3/4: sin premio ni avance; pérdida orgánica real | run_h10_tests |
| H10-R05 | Forced Wager: PUSH repite escalón; meta/recargo anunciados | run_h10_tests, run_h10_balance_tests, H9 forced |
| H10-R06 | Carnicero: dependencia, desactivación auxiliar, dos piezas ocultas al extraer | run_h10_tests, check_h10_casino, H9 dismantlement |
| H10-R07 | Jefe usa ojo equipado real/recomprado; sin especial permite extraer | run_h10_tests |
| H10-R08 | Decisiva Last Organ WIN/LOSS/PUSH; PUSH sin RNG y reapertura/reintento; cooldown sin habilidad | run_h10_tests, H9 last_organ |
| H10-R09 | Primera victoria suma75 más neto; reabrir/repetir no duplica, mapa superado | run_h10_tests, check_h10_casino |
| H10-R10 | Guardado JSON en cada resolución y resultado; corrupción rechazada sin mutación | run_h10_tests, run_h10_balance_tests, H8/H9 integrity |
| H10-R11 | Cuatro procesos: mitad de reparto crítico→resolver→recoger→verificar sin premio repetido | check_h10_process |
| H10-R12 | Fallo al escribir primer bonus: bloqueo, original intacto, reintento misma recompensa | check_h10_casino |
| H10-R13 | Cinco ventanas, ofertas, diálogo, componentes, resultados/mapa y movimiento reducido | check_h10_casino render |
| H10-R14 | Clips reales cargables, silencio detiene voz; audio/presentación no mutan perfil | check_h10_casino |
| H10-R15 |64 runs con barajado seeded, política fija, sin outcomes elegidos; snapshots/solvencia | run_h10_balance_tests |
| H10-R16 | H0–H9: modelos, UI, compras, recuperación, procesos, Collar60.2s | validate_h10 incluye runner H9 completo |

## Recorrido visual revisable

Abrir `tests/casino_review.tscn`, Resume Saved desmarcado, F6. Se usa hub real y configuración de producción con perfil aislado `.godot/h10-review/profile.json`. Elegir Casino01→INICIAR RUN. DEV únicamente prepara próxima WIN natural/LOSE/PUSH; no concede créditos, órganos ni salta rivales. Cerrar DEV y pulsar REPARTIR; si hay oferta, leerla y decidir. Para jefe, aceptar decisiva y APOSTAR OJO antes de repartir. Continuar tras1–3 y VOLVER AL MAPA al terminar. Resume Saved permite reabrir sin reiniciar ese perfil. F5 usa perfil normal y cartas normales.

Capturas generadas por la suite: `.godot/h10-entry.png`, `h10-dealer-0..3.png`, `h10-boss-<ancho>x<alto>.png`, `h10-butcher-component.png`, `h10-offer-<id>.png`, `h10-result-0..3.png`, `h10-completed-map.png`. Revisar siluetas, brazo/ojo del jefe, componentes ausentes, textos/términos y botones dentro de ventana. Los nombres con rangos son patrones, no archivos literales.

La revisión técnica de capturas la realiza el agente. Producto/arte y cierre aprobados APP-031/D-078 el2026-10-30, respuesta «CIERRA H10», sin exigir al propietario repetir las suites. No atribuir aprobación por ejecutar tests. Sin dispositivo físico, escucha crítica, benchmark móvil ni exportación release. Valores provisionales y medición en [balance](../balance/casino-01-balance.md).
