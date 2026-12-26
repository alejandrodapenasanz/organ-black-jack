# Historial de equivalencias del roadmap

**Estado vigente, 2026-11-01:** H0–H11 COMPLETED. H11 aceptado y cerrado APP-034/D-082; ocho tareas DONE. H12 NOT_STARTED. Los apartados de entregas anteriores conservan su contexto histórico; estado operativo en PROJECT_STATUS.


## D-058 — Planificación vigente, 2026-10-24

El master reorganizó el futuro. D-062 suspendió el prototipo H7 mientras se preparaba el cierre H6. Después el propietario aceptó H6 expresamente (APP-020/D-063) y autorizó retomar/completar H7 (D-064). F5 ahora abre WorldHub; H7 está cerrado por APP-021/D-065, sin iniciar H8. Se conserva esta secuencia, sin atribuir cierre ni permiso a frases anteriores ambiguas.



| Sección anterior real | Sección vigente | IDs permanentes |
| --- | --- | --- |
| H0–H6 | Sin renumerar ni cerrar por inferencia | Todos conservados |
| H7 progresión/casinos/recompensas | H11 | H6-T01–05; compra básica de ubicaciones adelantada a H7-T09 |
| H8 ampliación artística | H12 | H7-T01–05 |
| H9 móvil/pruebas/publicación | H12 | H8-T01–06 |
| Nuevo H7 World Hub | H7 | H7-T06–10 |
| Nuevo Encounter Engine | H8 | H8-T07–12 |
| Nuevos modos | H9 | H9-T01–08 |
| Casino 01 definitivo | H10 | H10-T01–05 |
| Variedad/balance/implantes futuros | H11 | H11-T01 |

La inspección no encuentra un H6.5 implementado ni un antiguo H7 Encounter Engine en el roadmap real: H7 era progresión. No se inventa ese antecedente; la mención del master queda trazada aquí. D-038 se conserva como planificación histórica SUPERSEDED en numeración futura, sin invalidar el H5 artístico aceptado. H8/H9 se preparan documentalmente; sus reglas aprobadas no equivalen a autorización de ejecución ahora.

105 tareas: 101 de hitos, 1 INF, 3 DOC. Estado inicial de esta reorganización: 55 DONE, 63 verificadas, 50 pendientes, 0 bloqueadas. H7-T06 IN_PROGRESS, resto de tareas nuevas TODO. Contar por sección, no por prefijo histórico. Evidencia y decisiones anteriores conservan numeración de su fecha.

## Historial D-038 / DOC-T03 (SUPERSEDED en planificación futura)

Registro histórico D-038/DOC-T03 del 2026-10-21, SUPERSEDED en numeración futura por D-058. El texto siguiente conserva su contexto; no renombra aprobaciones ni pruebas históricas. No existe un hito H4.5.

## Hitos e identificadores permanentes

| Hito anterior | Hito vigente | Alcance | IDs de tareas conservados | Preguntas conservadas |
| --- | --- | --- | --- | --- |
| H0–H3 | H0–H3 | Fundamentos, blackjack, órganos e inventario; cerrados. | Sin cambios. | Sin cambios. |
| H4 | H4 | Taller, tienda y catálogo; NOT_STARTED. | H4-T01–H4-T05 | Q-H4-01 |
| Nuevo | H5 | Transformación visual y vertical slice artístico; NOT_STARTED. | Nuevos H5-T11–H5-T18 | Q-H7-01, ahora compartida por H5/H8. |
| H5 | H6 | Runs, cuatro crupieres, economía de fichas y extracción. | H5-T01–H5-T10 | Q-H5-01–Q-H5-09 |
| H6 | H7 | Casinos, jefes, recompensas y desbloqueos. | H6-T01–H6-T05 | Q-H6-01 |
| H7 | H8 | Ampliación artística, animaciones, audio y pulido. | H7-T01–H7-T05, adaptadas explícitamente a ampliar H5. | Q-H7-01 |
| H8 | H9 | Optimización móvil, pruebas finales y lanzamiento. | H8-T01–H8-T06 | Q-H8-01 |

Los IDs de tareas/preguntas son permanentes según AGENTS; el número del hito vigente lo determina la sección de ROADMAP, no el prefijo de un ID heredado. Por ejemplo, **H5-T08 sigue siendo liquidación solvente, ahora dentro de H6**; nunca pasa a significar arte. H5-T01–10 ya existían, por eso las tareas nuevas de H5 empiezan en T11. No se elimina, duplica ni recicla ningún ID. Los resúmenes cuentan tareas por su sección vigente.

## Reparto del alcance artístico

El antiguo H7 concentraba el primer entorno 3D y todo el arte posterior. La decisión adelanta explícitamente esa primera transformación al nuevo H5 y conserva la ampliación en H8:

| Alcance anterior | Primera entrega H5 | Continuidad H8 |
| --- | --- | --- |
| Dirección visual y assets (H7-T01) | H5-T11: dirección propia, referencias y lista mínima revisable. | H7-T01: concretar ampliación, assets finales y audio sobre esa base. |
| Mesa y cámara fija (H7-T02) | H5-T12: mesa 3D jugable, encuadre vertical. | H7-T02: ampliar escenarios/mesas manteniendo composición y legibilidad. |
| Iluminación/materiales retro (H7-T03) | H5-T13: identidad grimdark, industrial, retro/low-poly, luz y materiales. | H7-T03: ampliar/pulir presentación y medir costes con H9. |
| Cartas/crupier/feedback (H7-T04) | H5-T14–17: crupier provisional, UI propia, cartas/fichas/órgano apostado, animaciones y audio provisional útil. | H7-T04: personajes y assets finales, animaciones/audio/pulido, sin cambiar gameplay. |
| Revisión visual (H7-T05) | H5-T18: captura/vídeo reconocible y regresión/aceptación del vertical slice. | H7-T05: aceptación de la ampliación y regresión del juego completo. |

No se exige todo el catálogo de personajes, escenarios ni efectos finales en H5. H5 reutiliza lógica, inventario H3 y taller H4; su rediseño visual no permite cambiar reglas ni precios. H8 reutiliza H5: no vuelve a construir desde cero la primera mesa.

## Discrepancias y límites resueltos

- **«Cuatro runs completas» en la exclusión del encargo:** la estructura aprobada D-011 sigue siendo **una run de cuatro enfrentamientos**, tres crupieres y un jefe. La nueva frase se interpreta como exclusión de ese sistema en H5, sin multiplicar las runs ni cambiar la regla. Implementación en H6.
- **Dependencia económica de H4:** sus contratos de créditos/transacciones se acuerdan con el alcance ahora denominado H6. No exige implementar H6 antes del taller ni introduce un ciclo con H5; antes de construir la tienda siguen pendientes sus decisiones Q-H4-01.
- **Jefe:** comportamiento del cuarto rival y extracción pertenecen a H6; progresión, recompensas/desbloqueos de jefes a H7; personajes finales a H8. El crupier de H5 es provisional, sin anticipar esos sistemas.
- **Móviles:** orientación 1080×1920 y legibilidad son requisitos de H5; dispositivos físicos, áreas seguras, rendimiento final, exportaciones y distribución continúan en H9. Las pruebas históricas que los sitúan en H8 mantienen su numeración original.
- **Audio:** H5 permite feedback audiovisual provisional cuando aporte valor; ampliación y alcance de audio final en H8, por concretar al comenzar ese trabajo. No se generan assets ni se eligen herramientas/plugins en esta actualización.

## Historial y uso de referencias

DECISIONS D-001–D-037, aprobaciones APP-001–APP-009, validaciones V-001–V-018 y entradas anteriores del CHANGELOG conservan texto y significado. Sus referencias numéricas antiguas se leen con la primera tabla. Las reglas económicas y de órganos siguen vigentes; esta decisión modifica la planificación, no las mecánicas.

ROADMAP, estado operativo, diseño vigente y README usan los nuevos números para referencias futuras. El plan H3 conserva su alcance histórico con nota de equivalencia. AGENTS y prompt_continuar no necesitaban cambiar: sus IDs permanentes y protocolo ya son compatibles.

H3 está COMPLETED por APP-009/D-037. H4 mantiene NOT_STARTED; H5–H9 también NOT_STARTED. Próximo hito previsto: H4. **Una vez completado H4, el siguiente objetivo será H5: transformación visual de Organ Blackjack.** Documentar esta secuencia no autoriza iniciarla.
