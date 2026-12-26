# El Collar

H9-T02, D-061/069/071, APP-025. Gana quien tenga más fichas de encuentro al agotarse el reloj. Créditos permanentes permanecen separados. Al entrar se iguala la reserva del rival al saldo real que el jugador trae en la run; no se reemplaza ese saldo ni el inventario.

Configuración obligatoria: `id=collar`, `duration_ms=60000`, `decision_limit_ms=5000`, `between_hands_ms=2000`, `automatic_bet_policy=previous_or_minimum`, `initial_balance_policy=match_player_run_balance`, `sudden_wager_units` explícito legal/financiable y mayor que el mínimo normal al entrar. Valores de muerte súbita DEV no fijan balance H10.

El primer compromiso inicia60s monotónicos, incluidos reparto, crupier, resultados, recogida, avisos y X-RAY. Cada oportunidad HIT/STAND recibe5s; expirar se planta exactamente una vez. HIT reinicia solo el reloj local. Tras resultado confirmado corre espera2s; autorreparto espera además mesa recogida/controlador libre. Conserva apuesta anterior válida o mínimo; nunca selecciona automáticamente un órgano.

Timeout: una mano sin resultado se cancela y devuelve fichas/órgano una vez, sin sorteo ni rebobinar cartas. Una ya liquidada conserva sus pagos/pérdidas. Después compara saldos. Mayor→victoria; menor→derrota; empate→SUDDEN_DEATH con apuesta fija, sin reloj60s pero con decisiones5s. WIN/natural vence; LOSS pierde; PUSH repite, sin cambiar las probabilidades del mazo. Insolvencia termina con la comparación/derrota correspondiente, nunca con una apuesta imposible.

Órganos: WIN/cooldown, LOSS/pérdida, PUSH50/50 independiente una vez, también en muerte súbita. X-RAY muestra la siguiente carta real sin consumirla; el reloj continúa durante su secuencia. Cancelación devuelve estado previo.

Pausa manual o pérdida de foco/segundo plano congela relojes y animaciones; volver al mismo proceso exige REANUDAR. Cerrar después del primer reparto, incluso pausado, produce derrota al reabrir: indeterminada devuelta, resultado confirmado conservado, sin extracción. Un terminal ya confirmado no se convierte en otro resultado. Antes del primer reparto no hay abandono. Es excepción explícita a la reanudación normal APP-007.

UI: saldos, reloj principal/local/espera, PAUSAR/REANUDAR y MUERTE SÚBITA. Ejemplo: primer reparto sin resolver→timeout→devuelve100/100→muerte súbita de20; PUSH repite; siguiente WIN termina. [Revisión escenario6](../../H9_REVIEW.md).

Pruebas: `run_h9_collar_tests`, `run_h9_integrity_tests`, `check_h9_collar` (incluye opción `-- --wall-clock` de60s reales) y tres procesos `check_h9_process`. [Resultados y límites](../../VALIDATION.md): no dispositivo móvil físico.
