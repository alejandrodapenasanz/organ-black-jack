# Registro de decisiones

Fecha de registro inicial: 2026-10-18, Europe/Madrid. Las decisiones anteriores se reconstruyen del código, README y requisitos explícitos disponibles; su fecha original no se conserva de forma fiable en Git. No se inventan versiones o commits. `ACCEPTED` significa decisión vigente con el origen indicado, no que el usuario haya escogido cada detalle técnico.

## D-001 — Núcleo independiente y coordinación separada

- **Fecha:** registro 2026-10-18; fecha original no registrada.
- **Estado:** ACCEPTED.
- **Contexto/origen:** petición del usuario de arquitectura modular; implementación comprobada.
- **Decisión:** `PlayingCard`, `Deck`, `Hand`, `BlackjackEngine` como `RefCounted`; `GameController` coordina; `TableUI`, `HandView` y `CardView` presentan sobre la escena existente. Sin plugins ni autoloads.
- **Justificación:** probar reglas sin UI y evitar complejidad anticipada.
- **Alternativas:** concentrar reglas en la mesa o crear gestores globales; no se adoptaron.
- **Consecuencias:** futuras decisiones posteriores a la mano pertenecen al controlador, no al tween. No existen sistemas vacíos de órganos/tienda.

## D-002 — Reserva de una baraja entre manos

- **Fecha:** registro 2026-10-18; fecha original no registrada.
- **Estado:** ACCEPTED.
- **Contexto/origen:** solución técnica del prototipo para reparto sin reposición; el usuario no fijó el umbral.
- **Decisión:** baraja única conservada entre manos; con menos de 24 cartas al iniciar una mano, reconstruir y mezclar. Nunca a mitad de mano.
- **Justificación:** reserva conservadora para completar ambas manos sin agotamiento.
- **Alternativas:** barajar cada mano, varios mazos o interrumpir una mano; no adoptadas.
- **Consecuencias:** influye en cuántas manos dura una baraja; forma parte del comportamiento presentado a revisión de H1, no de un balance definitivo para rivales.

## D-003 — Saldo disponible mostrado directamente

- **Fecha:** registro 2026-10-18; fecha original no registrada.
- **Estado:** SUPERSEDED por D-004.
- **Contexto/origen:** presentación técnica del primer prototipo.
- **Decisión histórica:** mostrar el saldo libre tras comprometer la apuesta y actualizarlo inmediatamente al resolver.
- **Justificación:** reflejar directamente `engine.balance`.
- **Alternativas:** total con fichas comprometidas, adoptado después.
- **Consecuencias:** no permitía representar visualmente una pérdida como movimiento negativo al final; sustituida durante el pulido, sin cambiar contabilidad.

## D-004 — Cambio neto y saldo total animado

- **Fecha:** registro 2026-10-18; fecha original no registrada.
- **Estado:** ACCEPTED; sustituye D-003.
- **Contexto/origen:** el usuario pidió beneficio neto, animar saldo y mostrar 0 en empates. El saldo total es la solución visual escogida técnicamente, no una regla nueva de economía aprobada por separado.
- **Decisión:** UI muestra disponible + comprometido durante la mano y anima desde total anterior a total final. El indicador usa `last_return - last_bet`. El motor liquida una sola vez.
- **Justificación:** victoria y derrota producen cambios visuales coherentes sin confundir devolución de apuesta con beneficio.
- **Alternativas:** mostrar solo saldo libre o animar pago bruto; no satisfacen el objetivo visual del mismo modo.
- **Consecuencias:** la UI interpreta datos para presentarlos, no modifica saldo, manos ni mazo; aceptación visual final obtenida en D-010.

## D-005 — Botón Siguiente mano tras la recogida

- **Fecha:** registro 2026-10-18; fecha original no registrada.
- **Estado:** SUPERSEDED por D-006.
- **Contexto/origen:** solicitud explícita de la iteración de pulido anterior.
- **Decisión histórica:** permanecer en RESOLUTION hasta pulsar Siguiente mano y después permitir Repartir.
- **Justificación:** dar control al jugador después de ver el resultado.
- **Alternativas:** volver automáticamente a apuestas, adoptado después.
- **Consecuencias:** introducía un clic adicional; se eliminaron acción, señal y espera asociadas. Se conserva esta decisión para explicar el cambio.

## D-006 — Retorno automático a apuestas; reparto manual

- **Fecha:** registro 2026-10-18; fecha original no registrada.
- **Estado:** ACCEPTED; sustituye D-005.
- **Contexto/origen:** petición expresa del usuario de eliminar el clic intermedio y reservar Continuar / Extraer para fin de rival.
- **Decisión:** al terminar la animación, el controlador llama a `engine.next_hand()`: BETTING con apuesta conservada/ajustada, o GAME_OVER si no alcanza el mínimo. Solo Repartir inicia la nueva mano.
- **Justificación:** simplificar sin quitar la decisión sobre la apuesta.
- **Alternativas:** conservar Siguiente mano o repartir automáticamente; ambas descartadas por el requisito.
- **Consecuencias:** animación y decisión de flujo permanecen separadas. H5 podrá sustituir el destino tras derrotar a un rival sin trasladar reglas a la UI.

## D-007 — Órganos, riesgo y progresión: visión confirmada

- **Fecha:** 2026-10-18, confirmación en el encargo documental actual.
- **Estado:** ACCEPTED.
- **Contexto/origen:** visión declarada por el usuario; todavía no hay implementación.
- **Decisión:** apostar órganos es opcional y habilita habilidades; perder la mano pierde permanentemente el órgano apostado; ganar o empatar lo conserva. Inventario/equipamiento, reemplazos orgánicos gratuitos, tienda/catálogo, recompra, runs/extracción y progresión son alcance futuro.
- **Justificación:** dirección de producto del creador, registrada sin inventar detalles de balance.
- **Alternativas:** ninguna alternativa elegida por el agente; las preguntas de GAME_DESIGN siguen abiertas.
- **Consecuencias:** H2–H6 no pueden darse por implementados ni desarrollarse sin autorización y definición de sus reglas pendientes.

## D-008 — Evidencia, tareas estables y cierre autorizado

- **Fecha:** 2026-10-18, encargo documental actual.
- **Estado:** ACCEPTED.
- **Contexto/origen:** requisitos de seguimiento del usuario para sesiones sin memoria conversacional.
- **Decisión:** seis documentos raíz, IDs permanentes, estados separados de implementación/verificación/aceptación, evidencia reproducible, interrupciones y NEXT_ACTION. Cierre de cada hito y avance al siguiente requieren autorización; no hay commits automáticos.
- **Justificación:** continuidad sin pérdida de pendientes ni atribuciones falsas de aprobación.
- **Alternativas:** usar solo historial del chat o considerar cada prompt un hito; incompatibles con los requisitos.
- **Consecuencias:** H1 se dejó READY_FOR_REVIEW hasta la aprobación posterior D-010; Git ausente se registra como trabajo pendiente, no como historial inventado. Cerrar H1 no autoriza H2.

## D-010 — Cierre de H1 aprobado; H2 sin iniciar

- **Fecha:** 2026-10-18, respuesta expresa del usuario durante esta auditoría.
- **Estado:** ACCEPTED.
- **Contexto/origen:** se presentó H1 auditado, con blackjack, pulido, flujo directo y pruebas satisfactorias; se preguntó por aceptación del pulido y cierre formal manteniendo H2 sin iniciar.
- **Decisión:** respuesta del usuario: «Aprobar el cierre de H1; H2 sigue sin iniciar».
- **Justificación:** los criterios de H1 están técnicamente verificados y el propietario acepta el alcance presentado.
- **Alternativas:** mantener H1 abierto e indicar ajustes; no seleccionada.
- **Consecuencias:** H1-T06/07/08 pasan a DONE y H1 a COMPLETED; Q-H1-01 resuelta. H2 conserva NOT_STARTED y requiere autorización independiente. No autoriza Git ni commits. D-008 sigue vigente, cumplida por esta aprobación.

## D-009 — Primer órgano como consulta de la siguiente carta

- **Fecha:** 2026-10-18, propuesta durante documentación.
- **Estado:** PROPOSED.
- **Contexto/origen:** recomendación del agente para Q-H2-01; no hay respuesta ni autorización H2.
- **Decisión propuesta:** elegir una primera habilidad de lectura para validar el ciclo del órgano antes de modificar cartas.
- **Justificación:** acceso de lectura ya existente; permite probar riesgo y ciclo de uso con menos reglas nuevas.
- **Alternativas:** revelar carta oculta o sustituir carta, sujetas a elección del usuario.
- **Consecuencias:** ninguna sobre el código actual. No fija nombre, número de usos, coste ni momento de activación.

## D-011 — Run de cuatro rivales con jefe final

- **Fecha:** 2026-10-18, Europe/Madrid.
- **Origen:** aprobación expresa del usuario, decisión A del encargo de rectificación.
- **Estado:** ACCEPTED.
- **Contexto:** D-007 confirmaba runs y rivales sin fijar su estructura.
- **Decisión:** exactamente cuatro enfrentamientos en la estructura de la run: rivales 1, 2, 3 y rival 4 como jefe final. Tras derrotar a 1, 2 o 3 se puede CONTINUAR o EXTRAER. El cuarto cierra la run; extraer antes termina el recorrido anticipadamente.
- **Justificación:** registrar la estructura elegida por el usuario sin inventar balance.
- **Consecuencias:** siguen abiertos condiciones de derrota, manos, fichas, recompensas, penalizaciones, dificultad, reglas especiales y cierre económico/visual del jefe. No se implementa la run.
- **Tareas afectadas:** H5-T01–H5-T07; Q-H5-01 parcialmente resuelta.

## D-012 — COMMON, RARE y UNIQUE; recompra diferenciada

- **Fecha:** 2026-10-18, Europe/Madrid.
- **Origen:** aprobación expresa del usuario, decisión B del encargo de rectificación.
- **Estado:** ACCEPTED.
- **Contexto:** la descripción anterior de recompra de tipos conocidos no distinguía categorías.
- **Decisión:** COMMON se descubre mediante progresión; RARE se obtiene mediante recompensas. Una vez descubiertos, ambos pueden recomprarse con descuento según reglas comerciales pendientes. UNIQUE está asociado a jefes y no puede recomprarse normalmente en tienda; obtención o recuperación especial aún por definir.
- **Justificación:** concretar elegibilidad y fuentes sin extender la recompra normal a los únicos.
- **Consecuencias:** distinguir descubrir tipo, desbloquear compra, poseer unidad, equipar unidad y perder unidad. No fijar precios, porcentajes, probabilidades, crafting, excepciones de recompra UNIQUE ni premio UNIQUE garantizado en cada jefe. D-007 conserva la visión general y esta decisión la precisa.
- **Tareas afectadas:** H3-T01/02/05, H4-T01–H4-T05, H6-T01–H6-T05; Q-H4-01 y Q-H6-01 parcialmente resueltas.

## D-013 — Cero o un órgano comprometido por mano

- **Fecha:** 2026-10-18, Europe/Madrid.
- **Origen:** aprobación expresa del usuario, decisión C del encargo de rectificación.
- **Estado:** ACCEPTED.
- **Contexto:** H2 debía concretar cantidad y relación entre órgano y apuesta monetaria.
- **Decisión:** apostar como máximo UN órgano es opcional; debe ser válido según las futuras reglas de equipamiento y no puede sustituirse durante la mano. El órgano y las fichas son apuestas distintas. Derrota pierde permanentemente el órgano apostado; victoria o empate lo conserva. Su pérdida no sustituye la liquidación económica.
- **Justificación:** fijar el compromiso de la mano conservando las reglas de riesgo confirmadas.
- **Consecuencias:** Q-H2-02 solo queda parcialmente resuelta: faltan selección/confirmación exactas, reutilización y otras reglas pendientes. No se añaden costes o restricciones no aprobadas.
- **Tareas afectadas:** H2-T01–H2-T06; integración futura H3-T03/06.

## D-014 — Activación manual en el turno del jugador

- **Fecha:** 2026-10-18, Europe/Madrid.
- **Origen:** aprobación expresa del usuario, decisión D del encargo de rectificación.
- **Estado:** ACCEPTED.
- **Contexto:** apostar un órgano habilita su habilidad, pero no define una activación automática.
- **Decisión:** acción explícita del jugador durante su propio turno, con órgano apostado y condiciones satisfechas. Prohibida durante apuestas previas al reparto, turno del crupier, resolución económica y animaciones posteriores; debe respetar la máquina de estados.
- **Justificación:** preservar la elección de uso del jugador y el control del flujo del blackjack.
- **Consecuencias:** siguen abiertos primer órgano, efecto concreto, usos por mano, límites iguales o distintos, costes adicionales y comportamiento si nunca se activa. D-009 continúa PROPOSED; esta decisión no elige una habilidad ni inicia H2.
- **Tareas afectadas:** H2-T01/03/04/05/06; Q-H2-01/02.

## D-015 — Primer commit local autorizado; GitHub separado

- **Fecha:** 2026-10-18, Europe/Madrid.
- **Origen:** aprobación expresa del usuario, decisión E del encargo de rectificación; identidad de autor proporcionada después en esta sesión.
- **Estado:** ACCEPTED.
- **Contexto:** H1 está cerrado y verificado; al comenzar esta tarea no había repositorio ni identidad Git configurada.
- **Decisión:** inicializar Git local, ajustar exclusiones, versionar proyecto y documentación, y crear un primer commit estable tras verificaciones satisfactorias. Usar solo la identidad facilitada por el usuario, configurada localmente.
- **Justificación:** conservar un punto estable recuperable antes de autorizar H2.
- **Consecuencias:** no autoriza repositorio remoto, remote, push, publicación, automatizaciones ni instalaciones. GitHub queda en INF-T01 con autorización independiente. Abrir el login del navegador a petición posterior del usuario no publica ni conecta el proyecto. H0-T04 solo será DONE tras verificar el commit; H0 quedará READY_FOR_REVIEW hasta aprobación de cierre. Registrar hash real después del commit sin commits adicionales para autorreferenciarlo. D-008/D-010 permanecen vigentes: esta autorización posterior cubre Git, no H2.
- **Tareas afectadas:** H0-T04 e INF-T01; mantenimiento de H0-T03. H1 sigue COMPLETED y H2–H8 NOT_STARTED.
