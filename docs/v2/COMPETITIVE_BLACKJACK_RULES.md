# Blackjack competitivo v2

2026-11-11. V2-T02/03/04. Dirección ACCEPTED por D-085; propuesta de producto APP-036 APPROVED, D-086. Todavía no integrado en F5.

## Base confirmada y unidad independiente

Dos participantes identificados sin asumir HUMAN/BOT por posición; una banca común. Comparar manos separadamente: WIN/WIN, LOSS/LOSS, WIN/LOSS y PUSH son posibles. Reutilizar PlayingCard, Deck, Hand y BlackjackEngine.compare_hands; S17, ases flexibles y prioridad de naturales heredadas. Animaciones consumen resultados lógicos. El núcleo de ronda no concede dinero ni elige ganador del duelo.

Orden explícito suministrado por la futura sesión: dos vueltas A/B/banca, después turnos A/B. Un natural propio no liquida anticipadamente al otro participante; natural de banca termina ambas manos. Bust/21/stand terminan el turno propio. Banca actúa una sola vez. Identidades físicas únicas; agotamiento cancela la ronda, sin mezclar en mitad de mano. El coordinador deberá garantizar capacidad antes de empezar.

Observación conservadora para pruebas: mano propia y primera carta de banca; rival oculto hasta liquidación. Devuelve datos sin referencias mutables, nunca Deck/Hand. No fija todavía la UX final. Auditoría interna separada de observaciones.

## APP-036 — Reglas propuestas para el primer duelo

**Conflicto:** RunEconomy paga desde reserva finita y limita naturales. Usarlo dos veces contra banca común causaría dos bancas o pagos dependientes del asiento. D-055/070 no definen cobertura conjunta.

**Recomendación A:** banca sin límite de reserva en Duelo, con contabilidad de su neto; paga 1:1/3:2 íntegro a ambos. No cobra del rival ni convierte beneficios a créditos permanentes. Campaña conserva su reserva/tope.

| Campo | Propuesta configurable |
| --- | --- |
| Saldo | 100 temporales por participante. |
| Apuestas | Pares10–40 asequibles; sin split/double/seguro. |
| Preparación | 30 aparte por participante, solo para cartas; sobrante no aumenta saldo de juego. |
| Duración | 10 rondas liquidadas; anuladas no cuentan. |
| Ganador | Más créditos; empate abre muerte súbita hasta desigualdad. |
| Insolvencia | Antes de otra ronda, quien no pueda apostar pierde; si ambos no pueden, empate. |
| Límite | Tras20rondas adicionales aún empatadas, empate final; no modificar RNG. |
| Orden | Alternar primer turno por ronda; primer asiento con RNG separado del mazo. Apuestas confirmadas sin ver las rivales. |
| Visibilidad | Mano rival oculta hasta liquidación; banca primera carta visible; trampas siempre privadas. |
| Cierre | Reanudar offline sin derrota automática. Abandono explícito termina duelo y cancela mano no resuelta, conserva pérdidas confirmadas. |

**Alternativa B:** reserva finita compartida. Requiere capital inicial, cobertura conjunta antes de repartir y terminal cuando no alcance. No decidir por orden quién cobra.

**Revisar:** (1)apuestas20 WIN/WIN→120/120 y banca−40; (2)WIN/LOSS→120/80 y banca0; (3)natural20→ganancia30; (4)tras10rondas120/110 gana primero; (5)100/100 abre muerte súbita; (6)8/8 empata por insolvencia; (7)cerrar/reabrir no inventa resultado. Casos de diseño, no pruebas realizadas del modo.

**Responder:** «Apruebo APP-036: propuesta A» o «Rechazo APP-036: [ajustes]». V2-T02/04/06/11; no cambia campaña ni cierra V2. Consulta exigida por AGENTS para economía/balance/UX y por las propuestas abiertas en §6.5/7 del prompt.


Aprobaci?n expl?cita recibida2026-11-11; las alternativas anteriores se conservan como historial. No implica entrega ni pruebas ejecutadas.
