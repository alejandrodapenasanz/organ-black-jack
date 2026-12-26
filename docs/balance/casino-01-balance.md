# Casino 01 — BALANCE PROVISIONAL

Datos editables en [casino_01.tres](../../resources/casino_01/casino_01.tres). Importes de esta tabla en fichas físicas; economía interna en medias fichas enteras, SCALE2. No cambian S17, natural3:2, cap por reserva ni reglas de órganos.

| Dato | Valor |
| --- | --- |
| Capital inicial jugador | 100 |
| Apuesta normal | 10–40, paso2; residual H6 conservado |
| Reservas Celador/Recaudador/Carnicero/Cirujano | 40 / 100 / 150 / 200 |
| Extracción | floor(max(0, saldo final−100)/2) créditos |
| Bonus primera victoria jefe | 75 créditos, una vez por perfil |
| Riesgo×2 |25% cuando sea elegible, voluntario |
| Recaudador |10/20/30, recargo futuro+2, meta160 |
| Decisivas Carnicero/jefe |10, sin depósito adicional |
| Presión |Fórmula H8, umbrales narrativos30/60/90 |

Última reserva del Celador: solo Emergencia y reserva10–20, apuesta10, beneficio ordinario×2 anunciado/cap; no altera natural. Recaudador no cambia apuestas comprometidas. Carnicero no concede órganos; jefe usa instancia real. Todas las ofertas y rutas respetan solvencia H9; apuestas/pagos sin capacidad terminan según la familia, no fabrican fondos.

## Medición ejecutada el2026-10-30

`run_h10_balance_tests.gd`:64 runs desde perfil inicial aislado, semillas1–64, mazo estándar barajado sin elegir resultados. Se reconstruye mazo ordenado antes de aplicar seed; los siguientes barajados ocurren al mismo umbral<24 de producción. Se pide por debajo de17 y se planta desde17, apuesta mínima requerida, acepta ofertas, rechaza×2, continúa siempre, no usa órgano salvo decisiva ni consulta. Es una política sencilla reproducible, no estrategia óptima ni población de jugadores.

| Rival | Runs que llegaron | Victorias | Manos mín./mediana superior/máx. entre quienes llegaron |
| --- | ---: | ---: | --- |
| Celador |64 |37 |4 / 35 / 221 |
| Recaudador |37 |26 |3 / 54 / 161 |
| Carnicero |26 |26 |5 / 8 / 17 |
| Cirujano |26 |12 |6 / 6 / 7 |

12/64 completaron el casino con esta política. Todas terminaron antes del límite de seguridad2000 iteraciones; no hubo bloqueo ni snapshot inválido.12549 comprobaciones/0 fallos. Resultados por seed en `.godot/h10-balance.json`. «Mediana superior» es elemento ordenado `n/2` con división entera, también para muestra par; no se presenta como media estadística.

La apuesta mínima genera colas largas en Bankruptcy/Forced Wager. No se cumple una promesa de4–8 o8–12 manos: esas cifras eran hipótesis del roadmap, no criterios para trucar resultados. El Carnicero y jefe ofrecen objetivos más cortos, mientras la secuencia económica puede prolongarse. Balance jugable y financiable verificado; ritmo sujeto a aceptación y ajuste posterior explícito. No se ha cambiado economía para aproximar una duración deseada.

Los casos deterministas de victoria/pérdida/PUSH verifican transacciones, no probabilidades ni duración. No extrapolar esta muestra a dificultad final, móvil o retención. [Matriz y comandos](../testing/H10_TEST_PLAN.md).
