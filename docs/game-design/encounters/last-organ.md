# Last Organ

H9-T07, D-069/072 y APP-026. El órgano crítico pertenece al jugador. Objetivo: conservarlo y ganar la mano decisiva declarada. No es el último órgano del rival ni una reserva artificial paralela.

Configuración: `id=last_organ`, `critical_id` de unidad real y `decisive_offer`. Al entrar debe existir, ser especial, estar equipado y disponible. Al continuar hacia el siguiente rival, la validación anticipa la liberación de cooldown existente H3; no bloquea dos Last Organ consecutivos por el cooldown del rival anterior ni lo libera antes de continuar. Oferta repetible con apuesta fija explícita y condición de desbloqueo H8. El jugador acepta y selecciona explícitamente el crítico: no se apuesta por él.

Antes de la decisiva rigen las reglas normales: WIN con órgano genera cooldown; perder el crítico derrota inmediatamente. APP-026 permite arriesgar esa misma unidad en cooldown **solo en la decisiva**, sin utilizar su habilidad. La política queda congelada por mano y validada al restaurar.

Decisiva WIN/natural conserva propiedad, aplica cooldown y vence. LOSS elimina una sola vez y pierde. PUSH conserva sin sorteo50/50, no termina y permite reintentar; si había cooldown, se conserva. Cancelación interna devuelve la unidad a su estado previo sin sorteo/pérdida/cooldown nuevo, ni consumo de una carta adicional. Cancelar la oferta antes de repartir devuelve su depósito.

UI: nombre real del crítico, estado, consecuencias, selección ARRIESGAR y habilidad bloqueada cuando corresponde. Ejemplo DEV: apostar ojo en primera mano→natural/cooldown→aceptar decisiva→arriesgar mismo ojo→PUSH mantiene cooldown→aceptar/repetir→WIN gana.

Pruebas: `run_h9_last_organ_tests`, `run_h9_integrity_tests`, `check_h9_families` escenario5: tres resultados, pérdida anticipada, unidad ausente/no elegible, selección explícita, cancelación durante mano en cooldown y continuidad sin duplicados. [Resultados](../../VALIDATION.md), [decisión](../../APPROVALS.md#app-026--last-organ-crítico-en-cooldown-antes-de-la-decisiva).
