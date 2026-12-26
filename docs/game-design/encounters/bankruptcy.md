# Bankruptcy

H9-T01; D-055/069/070, APP-024. Estrategia `BankruptcyObjective`, sobre la contabilidad existente. Objetivo: dejar la reserva del rival exactamente en cero. La victoria se evalúa antes de insolvencia del jugador y antes de efectos pendientes; ninguna habilidad resucita una reserva ya derrotada.

Configuración: `id=bankruptcy`, nombre, límites y fondos de `RunCasinoConfig`. Importes internos en medias fichas. Antes del compromiso `covers_hand` comprueba el máximo beneficio legal entre natural3:2, victoria normal y ×2, limitado por la reserva. El cap aprobado sigue vigente; no se promete un pago sin fondos. All-in residual igual a reserva cuando corresponde, sin inventar all-in del jugador.

WIN transfiere beneficio; LOSS mueve la apuesta al rival; PUSH devuelve exactamente la apuesta y tiene neto0. Natural conserva3:2 exacto/cap. Apuesta de órgano no reduce reserva: se liquida por H2. Cancelación interna devuelve compromisos una vez, no produce WIN/PUSH ni rebobina cartas. No hay botón público de cancelación libre.

La UI conserva reserva física, selección de apuesta y aviso de ganancia limitada. Victoria permite continuar/extraer mediante H6; insolvencia sin alternativa válida pierde. Ejemplo: reserva10/apuesta10/natural → beneficio10, reserva0 y victoria, sin deuda15 ni pago duplicado.

Pruebas: `run_h9_bankruptcy_tests`, `run_economy_tests`, `check_h9_families` escenario0. Casos: cero exacto, pérdida, PUSH, natural, máximo, residual y repetición de liquidación. [Resultados](../../VALIDATION.md), [revisión](../../H9_REVIEW.md).
