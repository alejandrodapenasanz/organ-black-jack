# Progresión y balance H11

Valores provisionales autorizados D-079/080. Mazo52, S17, natural3:2 y pagos limitados por reserva sin alteraciones. La dificultad se deriva de contratos, reservas, metas y tiempo visibles. No garantiza victoria ni una dificultad monotónica para toda estrategia.

| Casino | Capital | Min–max | Reservas1–4 | Acceso | Primer bonus |
| --- | ---: | --- | --- | ---: | ---: |
| THE DEBT FACTORY | 120 | 10–40 | 80 / 120 / 180 / 240 | 75 | 100 |
| THE RED MARKET | 150 | 10–50 | 120 / 180 / 240 / 300 | 150 | 150 |
| THE BLACK CHAPEL | 180 | 10–60 | 120 / 180 / 260 / 350 | 250 | 200 |

Collar iguala su reserva al saldo real del jugador;350 es nominal. Objetivos: Casino02 Forced meta180, cuotas10/20/30 y recargo2 futuro; libertad80 fichas (70 tras3 manos); Countdown meta300 en10 manos. Casino03 extracciones20, ojo20 tras2 manos, Forced meta300 y cuotas20/30/40+recargo2. Casino04 meta240 en8 manos, ojo20 tras3 manos, tres extracciones20 y Collar60/5/2 con decisiva20. Una oferta requiere confirmación; el riesgo orgánico no es un peaje oculto.

## Mediciones reproducibles

Dos políticas con64 semillas/casino (384 runs en total), jugador se planta17, acepta ofertas, paga libertad al poder y solo arriesga el ojo crítico. Política mínima y política máxima legal fuera de escalones/ofertas fijas. Reloj Collar simulado a5s por mano liquidada, no una medida de tiempos humanos. Informes `.godot/h11-balance.json` y `.godot/h11-balance-aggressive.json`. Script `run_h11_balance_tests.gd`, segunda política con argumento `-- --aggressive`.

### Apuesta mínima

| Rival | Alcanzado | Victorias | Manos min/mediana/max |
| --- | ---: | ---: | --- |
| timekeeper | 64 | 34 | 3/33/319 |
| notary | 34 | 34 | 0/0/0 |
| foreman | 34 | 2 | 14/89/474 |
| auditor | 2 | 0 | 10/10/10 |
| cold_keeper | 64 | 63 | 4/6/15 |
| appraiser | 63 | 23 | 4/4/5 |
| broker | 23 | 8 | 3/70/369 |
| curator | 8 | 0 | 349/433/1091 |
| sexton | 64 | 3 | 8/8/8 |
| confessor | 3 | 2 | 5/5/5 |
| reliquary | 2 | 2 | 6/8/8 |
| pontiff | 2 | 1 | 12/12/12 |

### Apuesta máxima legal

| Rival | Alcanzado | Victorias | Manos min/mediana/max |
| --- | ---: | ---: | --- |
| timekeeper | 64 | 39 | 3/7/18 |
| notary | 39 | 39 | 0/0/0 |
| foreman | 39 | 12 | 3/11/51 |
| auditor | 12 | 9 | 1/7/10 |
| cold_keeper | 64 | 50 | 3/6/15 |
| appraiser | 50 | 16 | 1/4/5 |
| broker | 16 | 5 | 1/11/19 |
| curator | 5 | 2 | 31/36/81 |
| sexton | 64 | 40 | 1/3/8 |
| confessor | 40 | 12 | 3/5/6 |
| reliquary | 12 | 11 | 2/9/11 |
| pontiff | 11 | 4 | 1/8/12 |

La política mínima puede alargar Bankruptcy: hasta1091 manos en la muestra de la Conservadora, sin victorias finales Casino02/03 en esas64 semillas. La política máxima sí completa los tres casinos:9/64,2/64,4/64. No se ocultan las muestras desfavorables ni se confunde esta política simple con juego óptimo. La Notaria permite pagar sin jugar si el contrato anterior deja fondos; es una elección deliberada de Price of Freedom. Queda ajuste de ritmo como balance provisional, sin modificar reglas aprobadas silenciosamente. Los recorridos deterministas demuestran la viabilidad legal de cada rival y la extracción/derrota correspondiente.
