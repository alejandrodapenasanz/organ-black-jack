# H8 — Matriz de verificación definitiva

Alcance D-067. Los resultados ejecutados y sus logs se registran en [VALIDATION](../VALIDATION.md); esta matriz describe cobertura, no sustituye los resultados. No acredita dispositivo físico ni aceptación del propietario.

| Requisitos | Casos reproducibles / suites |
| --- | --- |
| P1/P2 escala y resultado único | run_pressure_rules_tests: inicial0, clamp0/100, victoria10, natural20, racha2+5/3+10, derrota−10, PUSH0/racha conservada, idempotencia, ausencia de fuentes económicas/orgánicas adicionales. |
| P3/P4 separación y reset | run_pressure_tests, run_encounter_tests y run_economy_tests: recursos/mazo intactos por presión, consumo declarado, nuevo rival independiente y100 sin final universal. |
| P5 cola/orden | run_encounter_queue_tests y run_pipeline_rules_tests: cruce múltiple, prioridad/desempate, unicidad, rearme, reversible, revalidación, cancelación sin consumo, feedback finito, terminal antes de efectos. |
| P6 visibilidad | check_pressure_presentation: valor/delta reales, cartas recogidas antes de avisos, bloqueo, descubrimiento tras presentación, persistencia de marcas, reduced_motion y cinco tamaños. Capturas reales. |
| F1/F2 fases/condiciones | run_transition_rules_tests: fase inicial, una sola fase, veinte fases sin máximo de ocho, AND/OR/evento en cola, eventos descartados y estado persistente. |
| F3/F4 arbitraje/retornos | run_transition_rules_tests, run_phase_tests y pipeline: prioridad/fallback, retorno explícito con umbral distinto, token único, efectos de destino y una transición tras decisión. |
| H1–H4 habilidades | run_ability_set_tests, run_phase_tests, pipeline y demo2: múltiples IDs, prioridad/conflictos, coste único, fracaso atómico, condiciones/validez, duración/cooldown, permanencia y limpieza. |
| M1/M2 ofertas | run_offer_tests, run_pipeline_rules_tests, run_h8_integrity_tests: prioridad de dos ofertas, decisión/rechazo/cancelación, validez/expiración, repetición declarada, depósitos en perfil y doble clic. |
| M3–M5 decisivas | WIN/natural/LOSE/PUSH mediante blackjack real; PUSH devuelve y deja objetivo sin resolver, apuesta fijada cuando se declara, consecuencias únicas, no reparto automático. Procesos separados y UI real. |
| E1/E2 economía | run_economy_tests, pipeline y run_run_save_tests: conservación, mínimos/all-in residual/medias fichas/3:2/×2, modificador futuro explícito, victoria antes de bancarrota sin regalar reserva, alternativa legítima sin mano y política sin acción. |
| E3 órganos | run_organ_tests y check_organs: apuesta tardía/consulta real, sorteo PUSH único, pérdidas/cooldown, nuevo rival no restaura pérdidas, inventario y guardado. |
| G1/G2 modularidad | Un objetivo BANKRUPTCY real; encuentros con una fase y sin ofertas/habilidades, módulos múltiples en demo2, objetivos sintéticos solo pruebas. Sin duración forzada ni modos H9. |
| Orden completo | run_pipeline_rules_tests: efecto después de liquidación/recogida, oferta antes de fase, hechos retenidos durante decisión, terminal cancela, presentación bloquea reparto. |
| Persistencia/corrupción | run_h8_integrity_tests, run_run_save_tests, check_encounter_recovery y check_run_recovery: esquema v7 requerido, migración1–6, racha/cola/cursor/depósito/token, sin repetir pagos/robos, archivos inválidos conservados; fallo real al guardar un aviso, bloqueo y retry del mismo recibo/cursor. |
| Regresión | run_tests, run_inventory_tests, run_shop_tests, run_save_tests, run_world_tests; check_runs/run_review/world_hub/world_review/world_navigation/world_recovery/shop/resolution y entrada H6. |

## Ejecución

Desde la raíz, usar el ejecutable Godot4.7.2 documentado en README:

```powershell
& $godot --headless --path . --script res://tests/run_pipeline_rules_tests.gd --log-file .godot/h8x-final-run_pipeline_rules_tests.log
& $godot --headless --path . --script res://tests/run_h8_integrity_tests.gd --log-file .godot/h8x-final-run_h8_integrity_tests.log
& $godot --path . --script res://tests/check_pressure_presentation.gd --log-file .godot/h8x-final-pressure-rendered.log
```

La variable `$godot` debe contener la ruta del ejecutable; no se presupone instalación global. `check_encounter_process` ejecuta cinco procesos separados con argumentos `-- --prepare`, `-- --accept`, `-- --deal`, `-- --resolve`, `-- --verify`, en ese orden. Sus archivos están en `.godot/h8-process/`, excluidos de Git.

Los modelos reconocen avisos mediante `RunFixtures.acknowledge_encounter` y lo declaran explícitamente: eso no es renderizado. `check_pressure_presentation` usa el panel real, espera frames y captura el viewport; comprueba360×640,390×844,450×800,768×1024 y1280×720. La revisión manual del propietario usa [H8_REVIEW](../H8_REVIEW.md).
