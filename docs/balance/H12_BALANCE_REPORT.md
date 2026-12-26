# Balance de release H12

Medido2026-11-04 con Godot4.7.2 Windows headless:384 runs (4 casinos ×3 políticas ×32 semillas),33663 comprobaciones/0fallos, más una pareja de replay idéntico fuera de los384 resultados. Ejecución117129ms; este tiempo es coste del simulador, no duración de juego. Datos íntegros `.godot/h12-balance.json`, código `tests/run_h12_balance_tests.gd`. Sin cambiar valores de producción.

## Método y límites

Mazo estándar52 realmente mezclado; semilla `casino*1000000 + seed*1000 + número_de_remezcla`, órganos base+701, riesgo base+702. Pedir por debajo17, plantarse después; rechazar×2, aceptar ofertas de encuentro y pagar libertad cuando procede. Política mínima/máxima conserva órganos salvo requisito crítico; `maximum_risk_eye` intenta apostar el ojo elegible. Si se perdió y el siguiente rival lo exige, extrae explícitamente. No se fuerzan cartas ni se ajustan resultados.

Collar avanza5000ms por mano liquidada: aproxima un ritmo decidido, no reproduce tiempo humano. La prueba de reloj real está en `check_h9_collar --wall-clock`. No se modela una estrategia óptima, consulta táctica del ojo, comportamiento humano, sesiones encadenadas ni aprendizaje. Cada run arranca con el fixture económico aprobado; créditos mostrados son saldo final de esa run, sin compra previa de accesos. H11 cubre compra/progreso en procesos reales por separado.

Cada25manos y al terminar se valida snapshot con SaveCodec. Límite3000iteraciones;0runs truncadas,0rechazos inexplicados de mano legal. Duración en manos, créditos enteros y fichas en medias unidades. Una muestra32 no certifica equilibrio ni estima con precisión probabilidades bajas.

## Resultados por run

V/E/D = completada/extraída/derrota. Créditos es media final sobre32, no premio garantizado. Pérdidas de órganos es total del grupo.

| Casino | Política | V/E/D | Victoria | Manos min/mediana/máx | Créditos medios | Órganos perdidos |
| --- | --- | --- | ---: | --- | ---: | ---: |
| casino_01 | minimum_critical_only | 3/0/29 | 9.38% | 28/57.5/272 | 10.31 | 5 |
| casino_01 | maximum_critical_only | 9/0/23 | 28.12% | 3/17.5/30 | 28.66 | 8 |
| casino_01 | maximum_risk_eye | 2/14/16 | 6.25% | 3/12.5/24 | 20.38 | 30 |
| casino_02 | minimum_critical_only | 2/0/30 | 6.25% | 17/83/517 | 11.94 | 0 |
| casino_02 | maximum_critical_only | 6/0/26 | 18.75% | 6/12/64 | 38.12 | 0 |
| casino_02 | maximum_risk_eye | 6/0/26 | 18.75% | 6/12/64 | 38.12 | 24 |
| casino_03 | minimum_critical_only | 0/0/32 | 0.00% | 8/11.5/2241 | 0.00 | 18 |
| casino_03 | maximum_critical_only | 2/0/30 | 6.25% | 3/9.5/109 | 23.44 | 13 |
| casino_03 | maximum_risk_eye | 1/13/18 | 3.12% | 3/6/67 | 12.56 | 24 |
| casino_04 | minimum_critical_only | 0/0/32 | 0.00% | 8/8/8 | 0.00 | 0 |
| casino_04 | maximum_critical_only | 1/0/31 | 3.12% | 3/6/36 | 15.31 | 10 |
| casino_04 | maximum_risk_eye | 0/7/25 | 0.00% | 2/4/27 | 8.44 | 32 |

## Familias y riesgos

Las siete familias tienen pruebas unitarias/terminales propias y aparecen en las configuraciones de los cuatro casinos. Ganar primero para llegar a un rival sesga la muestra; las tasas siguientes no son tasas de victoria aisladas de cada familia.

| Casino / política | Rivales1/2/3/4 ganados (de32runs) |
| --- | --- |
| casino_01 / minimum_critical_only | 19 / 8 / 8 / 3 |
| casino_01 / maximum_critical_only | 23 / 17 / 17 / 9 |
| casino_01 / maximum_risk_eye | 23 / 17 / 17 / 2 |
| casino_02 / minimum_critical_only | 9 / 9 / 2 / 2 |
| casino_02 / maximum_critical_only | 18 / 18 / 7 / 6 |
| casino_02 / maximum_risk_eye | 18 / 18 / 7 / 6 |
| casino_03 / minimum_critical_only | 30 / 12 / 4 / 0 |
| casino_03 / maximum_critical_only | 24 / 5 / 2 / 2 |
| casino_03 / maximum_risk_eye | 24 / 1 / 1 / 1 |
| casino_04 / minimum_critical_only | 0 / 0 / 0 / 0 |
| casino_04 / maximum_critical_only | 16 / 5 / 4 / 1 |
| casino_04 / maximum_risk_eye | 16 / 2 / 2 / 0 |

La mínima puede producir sesiones desproporcionadas: Casino03 llega a2241manos; Casino02 a517. En Casino04 las32mínimas pierden tras8manos: el objetivo de Hand Countdown no puede tratarse como Bankruptcy. Las máximas terminan más rápido pero no garantizan victoria; riesgo del ojo aumenta pérdidas y puede impedir continuar. No se ha encontrado bloqueo técnico en estas trayectorias; una estrategia que pierde mucho no es por sí sola un bug.

Los resultados/cause/family_at_end por semilla conservan causas de derrota, insolvencia, extracción por requisito y desenlace. Propuesta de producto OPEN: revisar duración deseada y objetivos antes de tocar reservas/metas/plazos. Valores anteriores=nuevos; no se cambia balance sin decisión identificada. Revisar una muestra humana de los cuatro casinos antes de aceptar balance final.

## Reproducir

`python tools/validate_h12.py --godot <console4.7.2> --mode headless --only run_h12_balance_tests`

Regresiones anteriores de H10/H11 se conservan y ejecutan con el runner; sus políticas, semillas y tamaños distintos no se suman como384runs nuevas de esta herramienta. [Balance H11](world-progression.md), [Casino01](casino-01-balance.md).
