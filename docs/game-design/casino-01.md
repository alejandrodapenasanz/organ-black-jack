# Casino 01 — The Operating Room

Contenido H10 autorizado D-074, decisiones APP-028/029/030 aceptadas. Implementado en [casino_01.tres](../../resources/casino_01/casino_01.tres). Los importes son **BALANCE PROVISIONAL**, no reglas universales.

Una run conserva fichas y órganos entre cuatro encuentros. Cada rival recibe su reserva propia y presión inicial0; no se concede la reserva que quede al derrotar un objetivo distinto de Bankruptcy. Se mantienen mazo52, S17, natural3:2, pagos limitados por reserva y selección manual del ojo. El riesgo×2 H6 sigue siendo opcional al25% de sus situaciones elegibles.

| Posición | Personaje | Victoria | Reserva inicial, fichas |
| --- | --- | --- | ---: |
| 1 | [El Celador](dealers/casino-01-orderly.md) | Agotar reserva | 40 |
| 2 | [El Recaudador](dealers/casino-01-collector.md) | Resolver escalones y alcanzar160 | 100 |
| 3 | [El Carnicero](dealers/casino-01-butcher.md) | Extraer dos componentes | 150 |
| 4 | [El Cirujano](dealers/casino-01-surgeon.md) | Conservar ojo crítico y ganar decisiva | 200 |

Tras1–3: CONTINUAR conserva el saldo y reinicia el contexto de encuentro/cooldown; EXTRAER convierte el beneficio neto según H6 y termina. Antes del jefe se exige el ojo especial equipado existente, identificado por su instancia real. Sin él, continuar explica el requisito y extraer sigue disponible. El Workshop existente permite comprar/equipar en sus ventanas legales; no se introduce una compra forzada ni regalo.

Tras el jefe: desenlace directo, beneficio neto más75 créditos solo en la primera victoria y marca permanente «Casino superado». Reabrir o repetir victoria no repite el bonus. No se entregan componentes/órganos ni desbloquean casinos futuros. Una derrota conserva créditos anteriores y órganos no perdidos, sin extracción. El jugador confirma VOLVER AL MAPA desde el resumen, como H7; no se oculta el resultado.

El ojo ordinario conserva WIN→cooldown, LOSS→pérdida, PUSH50/50. La decisiva Last Organ aplica APP-026: PUSH conserva sin sorteo; crítico en cooldown puede arriesgarse pero no usar habilidad. Apostar y consultar siguen siendo decisiones independientes.

[Flujo y persistencia](../architecture/casino-01-run-flow.md) · [Balance medido](../balance/casino-01-balance.md) · [Matriz de verificación](../testing/H10_TEST_PLAN.md).
