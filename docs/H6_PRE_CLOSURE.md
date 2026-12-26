# H6 — Preparación de cierre y dudas

**Estado vigente, 2026-11-01:** H0–H11 COMPLETED. H11 aceptado y cerrado APP-034/D-082; ocho tareas DONE. H12 NOT_STARTED. Los apartados de entregas anteriores conservan su contexto histórico; estado operativo en PROJECT_STATUS.


## Registro histórico anterior a APP-020/D-063

Los apartados siguientes describen la preparación del cierre en su fecha; no son instrucciones vigentes para F5 o H7. Aceptación posterior: H6 cerrado sin pendientes. H7 tiene autorización independiente D-064.

2026-10-24. **H6 era el único hito activo; READY_FOR_REVIEW, APP-020 PENDING.** El propietario aclaró que el master debía preparar el cierre actual y concretar dudas, sin avanzar de hito. D-062 sustituye la interpretación de autorización inmediata H7; no aprueba cerrar H6.

## Estado real y corrección de alcance

H6 ya implementa y verifica cuatro rivales, reservas, solvencia exacta, continuidad de fichas/órganos, extracción neta, derrota, ×2 y guardado. V-037–041 conserva la evidencia original: 11.071 comprobaciones headless, 314 renderizadas, 27 capturas y cinco tamaños.

El agente había implementado un mapa e integración H7 siguiendo la cláusula del adjunto «implementa H7». Esa interpretación se corrigió con la aclaración posterior. Se conserva el trabajo como prototipo separado, sin borrarlo ni atribuir aceptación. **F5 vuelve a casino_table y al flujo de H6**; `world_hub.tscn` directo usa `.godot/h7-prototype/profile.json`. La demo `tests/world_review.tscn` también está aislada. Ninguna de ellas es ahora una condición de cierre de H6.

Los campos optativos de mundo, codec v4 y adaptadores de presentación permanecen por compatibilidad con el prototipo ya escrito. `world_enabled` y `return_to_world` están desactivados en H6. Un perfil H6 normal sigue en v3; un v4 existente se conserva sin perder desbloqueos ni activar el mapa. No se cambia contabilidad, mazo, inventario, precio del ojo, comportamiento ×2 ni renderer. No se ha abierto el perfil real del jugador durante estas pruebas.

H7 conserva IN_PROGRESS como registro de trabajo parcial detenido, no como hito activo autorizado: T06–09 tienen evidencia; T10 quedó parcial, sin guía final/auditoría/aceptación. H8–H12 no se han iniciado. No se oculta código existente bajo un falso estado de «nunca implementado».

## Qué está resuelto y qué falta

| Tema | Situación | ¿Bloquea el cierre H6? |
| --- | --- | --- |
| Precisión 3:2, medias fichas, límite por reserva, residual y redondeo de créditos | APP-017/D-055 aprobado e implementado. | No; no volver a preguntar. |
| Migración y continuidad, copia de partidas, abandono confirmado de fichas heredadas | APP-018/D-056 y APP-007 aprobados; verificados. | No. |
| ×2, aparición/robo/PUSH/natural/órganos | APP-019/D-057 aprobado e implementado; frecuencia configurable provisional. | No. |
| Capital, reservas, apuestas y conversión definitivos | Q-H5-01/02/03 OPEN en balance final. D-054 autoriza 100; 40/60/100/150; 10–40 paso2; tasa2:1; frecuencia25% como PROVISIONAL. | No, el alcance permite esos parámetros provisionales; no se inventa aprobación definitiva. |
| HUD, variantes de crupier y presentación de la run | Técnicamente verificados. Q-H5-06 depende de aceptación APP-020. | **Sí: falta la revisión/aceptación del propietario.** |
| Mapa, retorno y pago único de ubicaciones | Diseño D-059 ACCEPTED; prototipo aislado y detenido D-062. | No; pertenece a H7, no ampliar cierre H6. |
| Nuevos rivales, habilidades, modos, presión y recompensas | Diseño futuro separado abajo. | No; no implementar ahora. |
| Dispositivo Android/iOS físico y balance definitivo | No verificados; pertenecen a fases posteriores. | No bajo el alcance actual; no atribuir validación móvil real. |

No se ha encontrado una regla nueva sin decidir que impida ejecutar el alcance aprobado H6. Queda su aceptación de entrega, no una nueva aprobación de APP-017/018/019. La respuesta vigente a APP-020 es «Revisaré antes de aprobar»; no se interpreta como cierre ni se repite la solicitud mientras revisa.

## Dudas futuras concretadas, sin implementar respuestas

| ID permanente | Decisión que falta | Hito |
| --- | --- | --- |
| Q-H7-02 | Nombre/contenido y precio de cada nueva ubicación. Pago único y persistencia ya resueltos; no vender un destino ausente. | H7/H11 |
| Q-H8-02 | Qué aumenta/reduce/consume presión, límites, umbrales y efectos por crupier. La presión universal y distinta de HP ya está aprobada. | H8 |
| Q-H8-03 | Costes, ganancias/pérdidas, PUSH, rechazo y repetición de cada mano decisiva; habilidades y fases específicas. Voluntariedad ya aprobada. | H8 |
| Q-H9-01 | Reglas completas de Apuesta forzada, Precio de la libertad, Cuenta atrás por manos, Desmantelamiento y Último órgano. Conceptos aún PROPOSED. | H9 |
| Q-H9-02 | Apuesta especial final de muerte súbita, presión e interrupciones móviles/compromiso pendiente al abandonar El Collar. No reabrir sus 60s/5s/2s ni reglas principales aceptadas. | H9 |
| Q-H10-01 | Objetivos/habilidades/fases/recompensas y curva concreta de los cuatro rivales definitivos. No asignar El Collar por inferencia. | H10 |
| Q-H6-01, Q-H7-01, Q-H8-01 | Recompensas/progresión, arte adicional y dispositivos/distribución, respectivamente; IDs históricos preservados. | H11/H12 |

Estas preguntas quedan OPEN para su alcance futuro; no son requisitos nuevos ni solicitudes repetidas para cerrar H6. [Contratos completos y matriz de El Collar](ENCOUNTERS_PLAN.md), [preguntas canónicas](../GAME_DESIGN.md#preguntas-de-producto-y-resolución).

## Comprobación nueva de la entrega actual

V-045: regresión de nueve suites existentes **3.658 headless**, más **21 headless y 24 D3D12** de `tests/check_h6_entry.gd`, sin fallos finales. La prueba instancia la escena configurada en F5 y sustituye únicamente su ruta por un perfil de prueba. Verifica inicio sin run, taller sin inicio implícito, introducción, bloqueo de doble entrada, reparto manual, extracción única, v3 normal y v4 compatible, y aislamiento del prototipo. No repite las suites de economía/mazo intactas; su evidencia anterior permanece aplicable.

Capturas reales nuevas a450×800: `.godot/h6-entry-start.png`, `h6-entry-table.png`, `h6-entry-receipt.png`, inspeccionadas. Usan balance pequeño del fixture (10 iniciales, rival2), **no sustituyen** las cifras normales 100/40. Los recorridos del propietario siguen usando el balance normal de [H6_REVIEW.md](H6_REVIEW.md).

## Archivos y comprobación de integridad

Rectificación actual: `project.godot`, `world_hub.tscn`, `tests/check_world_hub.gd` (expectativa del arranque) y nueva prueba `tests/check_h6_entry.gd/.uid`. Se actualizaron PROJECT_STATUS, ROADMAP, DECISIONS (D-062), GAME_DESIGN, README, CHANGELOG, ART_DIRECTION, esta ficha, VALIDATION, APPROVALS, H6_PLAN/H6_REVIEW, H7_PLAN, ROADMAP_MIGRATION y ENCOUNTERS_PLAN.

Del trabajo anticipado se conservan `scripts/world/`, `resources/world/world_map.tres`, `world_hub.tscn`, pruebas/demos world y adaptadores optativos en PlayerProfile, SaveCodec, GameController, RunPanel y TableUI. Están identificados como prototipo, no funcionalidades nuevas aceptadas de H6. V-046 comprueba 327 fuentes previas intactas y cinco adaptadores modificados; no cambia economía/mazo/órganos ni assets, todos los UID anteriores se conservan. No hay commit nuevo ni publicación.

## Revisión solicitada entonces y posteriormente aceptada

Abrir `tests/run_review.tscn`, seleccionar **RunReview → Scenario0, Starting Dealer1, Resume Saved desmarcado**, pulsar **F6**. Seguir los ocho casos y siete recorridos de [H6_REVIEW.md](H6_REVIEW.md). Victoria preparada contra cada rival permite comprobar 100→140→200→300→450, extracción única175 y compra de ojo75 dejando100. Casos1–7 cubren residual/natural limitado, derrota/básico, ×2, ambos PUSH y migración. F8→Resume Saved→F6 verifica continuidad sin tocar el perfil normal.

La solicitud [APP-020](APPROVALS.md#app-020--revisión-de-runs-economía-y-cierre-de-h6) fue aceptada posteriormente por D-063. No queda revisión H6 pendiente; D-064 autorizó H7 explícitamente. Consultar PROJECT_STATUS para la siguiente acción actual.
