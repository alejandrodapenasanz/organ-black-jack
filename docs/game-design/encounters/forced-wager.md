# Forced Wager

H9-T03; D-069 sustituye el antiguo concepto de implantes del rival. Objetivo: completar los escalones obligatorios del jugador **y** alcanzar `target_units`. No basta una de las condiciones.

Configuración: `id=forced_wager`, `target_units>0`, `steps` finitos con IDs únicos. Cada `ForcedWagerStep` declara `id`, `wager_units`, `allow_raise`, `organ_id` opcional de unidad real y `fallback_units` (0 significa sin alternativa). La alternativa solo se usa si el órgano exigido no está disponible/equipado. Sin fondos/órgano ni alternativa declarada, derrota explícita; nunca conversión inventada de órganos a fichas.

WIN y LOSS consumen un escalón; PUSH repite el mismo. Los órganos mantienen su resolución normal, incluso el sorteo PUSH. Un órgano conservado en cooldown puede hacer inaccesible un requisito futuro: se aplica la alternativa declarada o la derrota. Cancelación interna no consume escalón y devuelve compromisos. El token `active` congela mano/escalón/apuesta; efectos `OBJECTIVE_MODIFIER/future_wagers` afectan solo requisitos no comprometidos, con aviso y serial único.

Después de completar la secuencia, si falta meta se puede seguir con apuestas normales mientras haya fondos. El HUD muestra completados, meta, saldo, apuesta siguiente y cola de importes; botones respetan el escalón fijo/aumentable. Ejemplo DEV: inicio100, rival100, escalones10→20→40, meta120; tres naturales producen115→145→200, completan3/3 y victoria. Son cifras de ensayo, no balance H10.

Pruebas: `run_h9_forced_tests`, `check_h9_families` escenario1: progresión, resultados, insuficiencia, órgano ausente/alternativa, modificación futura, snapshots y tokens. [Resultados](../../VALIDATION.md), [revisión](../../H9_REVIEW.md).
