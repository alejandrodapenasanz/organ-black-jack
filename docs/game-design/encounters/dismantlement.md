# Dismantlement

H9-T06, D-069. Extraer todos los componentes marcados obligatorios del rival mediante manos decisivas consentidas. Los componentes son progreso del encuentro, no objetos del inventario del jugador.

Configuración: `id=dismantlement`, `components` finitos/IDs únicos; cada componente declara nombre/tipo, `mandatory`, dependencias acíclicas, condición de desbloqueo, `offer_id`, `retry_loss` (true por defecto), consecuencias H8 y `reward_type` opcional. La oferta vinculada debe ser decisiva, repetible, con apuesta explícita y PUSH sin resolver objetivo. Referencias/recompensas desconocidas se rechazan.

Estados: INTACT→AVAILABLE al cumplir dependencias/condición; WIN/natural de la oferta vinculada→EXTRACTED una sola vez. LOSS deja reintento salvo `retry_loss=false`, que produce derrota crítica. PUSH conserva oportunidad. Cancelación devuelve depósitos y compromisos sin extraer ni recompensar. Insolvencia sin alternativa pierde. Los opcionales nunca añaden un requisito oculto al cierre.

Una extracción confirmada aplica consecuencias declaradas por el sistema H8 (avisos, desactivar habilidad, flags/transiciones, etc.). Solo `reward_type` explícito concede una unidad especial existente en catálogo, sin equipar automáticamente. Token de extracción, victoria, efectos aplicados y unidad entregada persisten; reabrir no entrega otra.

UI: nombre/estado de componentes y términos de cada decisiva. Ejemplo DEV: módulo1 disponible, módulo2 bloqueado por1; WIN1 extrae/desbloquea2; WIN2 vence aunque quede reserva. La prueba adicional demuestra desactivación real de habilidad y componente opcional sin bloquear victoria.

Pruebas: `run_h9_dismantlement_tests`, `run_h9_integrity_tests`, `check_h9_families` escenario4. Incluyen recompensa explícita única, ninguna implícita, ciclos, pérdida crítica, PUSH/reintento y guardado. [Resultados](../../VALIDATION.md).
