# Organ Blackjack: instrucciones para agentes

Lee este archivo al comenzar cada sesión. El usuario decide producto, gameplay y alcance; el agente implementa, verifica y mantiene el seguimiento. Una petición no equivale a un hito completo.

## Fuente de verdad y documentos

- El código del proyecto determina lo implementado. Contrasta la documentación con él; no dependas de conversaciones anteriores ni presentes planes como funcionalidades existentes.
- [PROJECT_STATUS.md](PROJECT_STATUS.md): estado operativo, evidencia, tarea activa, `NEXT_ACTION` e `INTERRUPTED_WORK`.
- [ROADMAP.md](ROADMAP.md): catálogo canónico de tareas, IDs, estados, dependencias y aceptación. El resumen de estado debe coincidir con él.
- [GAME_DESIGN.md](GAME_DESIGN.md): reglas confirmadas, propuestas y preguntas abiertas; [DECISIONS.md](DECISIONS.md): decisiones y sustituciones.
- [CHANGELOG.md](CHANGELOG.md): cambios significativos. [README.md](README.md): ejecución y mapa técnico. [docs/VALIDATION.md](docs/VALIDATION.md): evidencias reproducibles de verificación.

## Inicio de sesión

1. Lee este archivo, `PROJECT_STATUS.md` y el hito pertinente en `ROADMAP.md`; consulta diseño y decisiones si se ven afectados.
2. Comprueba Git (`git status`, raíz e historial si existen). Si no existe repositorio, regístralo; no supongas que hay un commit estable ni inicialices o hagas commits sin autorización.
3. Inspecciona los archivos relevantes y cambios existentes. No sobrescribas trabajo del usuario. Si hay discrepancias, registra y corrige el estado documental según la evidencia.
4. Identifica el ID de tarea, su alcance autorizado, dependencias y decisiones pendientes. Reanuda `INTERRUPTED_WORK` si corresponde; no repitas trabajo verificado sin un motivo concreto.
5. Antes de editar, pasa la tarea a `IN_PROGRESS` en el roadmap y actualiza el estado operativo. No comiences otro hito por iniciativa propia.

## Stack y arquitectura

Godot 4.x, GDScript; versión auditada en el registro de validación. Destinos Android/iOS, juego individual offline. Mantén la escena `casino_table.tscn` y la configuración válida existente.

- `scripts/core/`: `PlayingCard`, `Deck`, `Hand`, `BlackjackEngine`; reglas y contabilidad independientes de nodos y UI.
- `scripts/systems/game_controller.gd`: flujo, bloqueo de acciones y decisión posterior a la animación.
- `scripts/ui/` y `scenes/table_ui.tscn`: presentación. Las animaciones consumen un resultado ya liquidado; no modifican pagos ni mazo.
- `tests/`: pruebas autónomas en Godot, sin plugins. No crees sistemas vacíos para mecánicas futuras.

Usa GDScript tipado cuando sea razonable, `snake_case` para archivos/funciones, `PascalCase` para clases, nombres claros y comentarios que expliquen motivos. Reutiliza componentes; evita dependencias, plugins y autoloads innecesarios. Conserva los `.gd.uid`. No cambies renderer, versión o arquitectura importante sin justificar y acordar el cambio cuando afecte al proyecto.

## Desarrollo, pruebas y decisiones

- Trabaja en incrementos pequeños. Al completar una unidad verificable actualiza tarea, evidencia, pendientes y siguiente acción; no esperes al cierre del hito.
- Ejecuta pruebas relevantes según [README.md](README.md). Registra comando, versión, entorno, resultado, limitaciones y archivos cubiertos. `IMPLEMENTED` no implica `VERIFIED`; sin ejecución no afirmes que las pruebas pasan. Distingue headless, renderizado, revisión visual y dispositivo físico.
- Una tarea pasa a `DONE` solo con todos sus criterios satisfechos, verificación adecuada y aceptación del usuario cuando corresponda. Si quedan fallos, reabre o crea una tarea con ID estable.
- Pregunta antes de resolver ambigüedades relevantes sobre órganos, economía, balance, progresión, recompensas, enemigos, UX con decisiones del jugador, arquitectura importante o cambios de alcance. Explica opciones, recomienda con motivo y espera respuesta para implementar esa decisión. El silencio no aprueba nada.
- Resuelve autónomamente elecciones técnicas equivalentes sin impacto de diseño. No solicites confirmación por cada archivo. Completa el trabajo autorizado que no dependa de la respuesta.
- Si una tarea iniciada no puede avanzar sin una decisión y el usuario no puede responder, márcala `BLOCKED` y registra pregunta y forma de desbloqueo. Los hitos futuros sin autorización siguen `NOT_STARTED`; no conviertas todas sus tareas en bloqueos actuales.
- Cada nueva idea recibe un ID del hito correspondiente. Conserva IDs anteriores, motivo y trazabilidad de sustituciones; no renumeres ni borres tareas silenciosamente. Una decisión sustituida queda `SUPERSEDED` y enlaza su reemplazo.
- Para infraestructura diferida sin hito de gameplay, usa IDs permanentes `INF-Tnn` en el apartado transversal de ROADMAP; cuenta sus tareas por separado. INF-T01 reserva GitHub para autorización futura y no amplía los criterios de cierre de H0.
- D-015 autoriza el primer commit local de H0-T04, no remote/push/publicación ni automatizaciones. No vuelvas a pedir esa autorización local; comprueba estado e identidad. Tras crearlo, su hash se registra en PROJECT_STATUS como anotación posterior sin un segundo commit solo para incluir ese hash. Respeta el diff documental esperado hasta el siguiente cambio autorizado.

## Interrupciones y pérdida de contexto

Antes de una pausa, cambio de alcance o límite de contexto, guarda en `INTERRUPTED_WORK`: ID, último paso terminado, archivos tocados, estado del código, trabajo faltante, verificaciones pendientes, riesgos e instrucciones exactas para reanudar. Actualiza también `NEXT_ACTION`. Si no hay trabajo parcial, dilo expresamente. No marques trabajo incompleto como terminado para cerrar la sesión.

## Cierre de tareas y de hitos

1. Ejecuta las verificaciones necesarias; registra resultados reales y limitaciones.
2. Actualiza roadmap, detalle operativo, contadores y `NEXT_ACTION`. Actualiza diseño/decisiones si cambiaron, y changelog para cambios significativos.
3. Comprueba consistencia de IDs, estados, enlaces, criterios y contadores. No inventes fechas de implementación, versiones ni aceptación.
4. Informa de archivos, resultados, pendientes y próxima acción. Recomienda un commit en puntos estables; no lo hagas sin autorización. No incluyas cachés, capturas temporales ni registros de `.godot/` en Git.
5. Un hito solo pasa a `COMPLETED` cuando todas sus tareas obligatorias están `DONE`, cumple aceptación, pasan las pruebas, no hay bugs bloqueantes **y el usuario aprueba expresamente cerrarlo**. Hasta entonces puede quedar `READY_FOR_REVIEW`. El cierre no autoriza automáticamente el hito siguiente.
