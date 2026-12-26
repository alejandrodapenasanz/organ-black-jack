# Hand Countdown

H9-T05, D-069. Alcanzar `target_units` de fichas del jugador dentro de `initial_hands`. Ambos campos positivos obligatorios; no derivar una meta de una etiqueta o fijar una duración global de todos los encuentros.

Cada mano confirmada WIN, LOSS, natural o PUSH consume exactamente una. Primero se evalúa la meta y después el agotamiento: alcanzar la meta en la última mano gana. Quedarse sin manos o sin una apuesta/alternativa válida pierde. `OBJECTIVE_MODIFIER/hands` suma o resta manos futuras con aviso/serial, nunca por debajo de0. No cambia el resultado económico confirmado.

Cancelar antes de resultado no consume mano; la devolución es única y conserva cartas ya consumidas. Guardar/reabrir conserva contador, último token, ajuste y meta, sin contar otra vez el resultado. Órganos mantienen victoria/cooldown, pérdida y PUSH50/50.

El HUD muestra manos restantes, meta y saldo. Ejemplo DEV:100 iniciales,3 manos y meta130; natural con apuesta10→115/quedan2; otro→130/quedan1 y victoria inmediata. Tres PUSH sin modificador agotan el contador y pierden con el mismo saldo.

Pruebas: `run_h9_countdown_tests`, `run_h9_cancellation_tests`, `check_h9_families` escenario3. Primera/última, victoria prioritaria, agotamiento, PUSH, cancelación, modificadores, corrupción y ausencia de doble consumo. [Resultados](../../VALIDATION.md), [revisión](../../H9_REVIEW.md).
