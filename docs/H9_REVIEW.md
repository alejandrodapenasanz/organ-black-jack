# H9 — Revisión de Encounter Families

Abrir `tests/family_review.tscn` en Godot4.7.2, seleccionar **FamilyReview → Scenario**, dejar **Resume Saved** desmarcado y pulsar **F6**. F8 detiene; marcar Resume Saved reabre el mismo perfil `.godot/h9-review/case-N.json`. Nunca toca el perfil F5. H9 aporta familias reutilizables, no nuevos crupieres definitivos H10; se reutiliza el entorno existente.

DEV abre controles de ensayo. **PREPARAR WIN** coloca un natural real en el mazo de prueba; después cerrar DEV y pulsar REPARTIR. **PREPARAR PUSH** requiere REPARTIR→PLANTARSE. **PREPARAR LOSE** prepara natural del rival. Preparar solo no reparte ni liquida. Si hay oferta, primero aceptar/rechazar; para Last Organ seleccionar el ojo explícitamente. Los créditos de extracción siguen beneficio neto H6, no el saldo bruto.

| Recorrido | Scenario / pasos | Resultado esperado |
| --- | --- | --- |
| H9-R01 Bankruptcy |0: WIN→REPARTIR hasta agotar reserva | Saldo100→115→130→140, reserva40→25→10→0; último natural limitado10. Decisión continuar/extraer; cap visible antes de apostar. |
| H9-R02 Forced |1: tres WIN→REPARTIR | Apuestas10→20→40; saldo115→145→200, secuencia3/3 y meta120 cumplidas. PUSH intermedio repite escalón. Reserva DEV100 permite la secuencia completa. |
| H9-R03 Freedom |2: dos WIN→REPARTIR; PAGAR Y SALIR |100→115→130, precio120; el saldo suficiente no vence automáticamente. Pago único deja10 y decisión. Extraer concede0 créditos porque no hay beneficio neto sobre100. |
| H9-R04 Countdown |3: dos WIN→REPARTIR | Meta130, manos3→2→1; victoria al alcanzar130. En perfil nuevo tres PUSH agotan y pierden. |
| H9-R05 Dismantlement |4: aceptar decisiva→WIN→REPARTIR; aceptar segunda→WIN→REPARTIR | Módulo1 extraído desbloquea2; ambos obligatorios extraídos ganan aunque reste reserva10. No objetos nuevos. LOSE/PUSH permiten reintentar. |
| H9-R06 Last Organ |5: apostar ojo→WIN→REPARTIR; aceptar decisiva→arriesgar ojo→PUSH→REPARTIR→PLANTARSE; aceptar de nuevo→arriesgar→WIN→REPARTIR | Primera victoria deja cooldown; decisiva permite arriesgar misma unidad sin habilidad. PUSH conserva cooldown sin sorteo; siguiente WIN gana. LOSE elimina crítico una sola vez y pierde encuentro. |
| H9-R07 Collar |6: REPARTIR y esperar5s; después de resultado esperar2s | Auto-STAND, recogida y nueva mano sin autoórgano. Reloj principal incluye animaciones. PAUSAR congela, REANUDAR continúa. Tras60s compara fondos. |
| H9-R08 Timeout/SD |6 nuevo: repartir mano sin natural y DEV→AVANZAR RELOJ60s | Indeterminada reembolsada; igualdad100/100→muerte súbita fija20. PUSH repite; WIN/natural vence y LOSS pierde. El control DEV inyecta tiempo, no inventa pagos. |
| H9-R09 Cierre/persistencia |6: repartir→PAUSAR→F8→Resume Saved→F6 | Derrota por abandono; mano indeterminada devuelta, sin extracción ni pérdida extra de órgano. Reabrir otra vez no repite devolución. Otros escenarios reanudan normalmente. |
| H9-R10 Regresión/equipo |Cualquier escenario no Collar: terminar mano, abrir inventario entre manos; después decisión→extraer | Equipo/tienda/créditos mantienen reglas H3/H4/H7. No accesos al taller durante run que contradigan la navegación existente. La demo de mesa conserva acceso técnico entre manos; F5 conserva World Hub. |

Capturas reales del test renderizado en `.godot/h9-family-{0..6}-{initial,terminal}.png`, Price/Collar en cinco tamaños `h9-family-{2,6}-ANCHOxALTO.png`; Collar adicional `h9-collar-{paused,clock,sudden,terminal}.png`. Se generan solo ejecutando Godot con render, nunca con imágenes conceptuales. Están excluidas de Git. Resultado vigente de las ejecuciones e inspección en [VALIDATION](VALIDATION.md), comandos/matriz en [H9_TEST_PLAN](testing/H9_TEST_PLAN.md).

Los ensayos técnicos son responsabilidad del agente. Esta guía permite revisar la entrega y comunicar un ajuste con ID H9-Rxx, pasos, observado y esperado; no exige que el propietario repita todas las pruebas. H9 fue aceptado y cerrado APP-027/D-073 el2026-10-29. H10 autorizado por separado D-074, ahora integrado en F5; esta guía conserva fixtures DEV H9. Sin móvil físico ni balance de producción atribuido a las demos. [Casino01 actual](milestones/H10_CASINO_01.md).
