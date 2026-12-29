# Registro de decisiones

## D-085 — Encargo Organ Blackjack v2.0

ACCEPTED, 2026-11-11, Europe/Madrid. Solicitud «Este proyecto es un juego de mobil, pero le quiero hacer cambios» con prompt maestro adjunto a672ab61-d811-4265-9d0f-4ef5ada1bdd5. Autoriza auditoría e implementación incremental Horror Competitive Prototype: móvil vertical, horror PS2 definido, dos participantes/banca común, bots offline, trampas privadas, órganos persistentes, campaña tutorial y rediseño Workshop/mapa. No infraestructura online, servicios, microtransacciones, borrado de guardados ni cierre/publicación/commit implícitos.

La dirección visual sustituye para v2 el predominio de ciudad/casino cyberpunk de documentos anteriores; D-039/077/084 conservan su vigencia histórica y aceptación v1. La campaña y sus reglas siguen implementadas hasta migración explícita. H12 BLOCKED se conserva. Secreto de trampas incluso después de uso está expresamente aprobado por §10; no volver a preguntarlo. Propuestas de cifras, terminales y efectos no equivalen a decisiones aceptadas; APP-036/037/038 concretan conflictos nuevos, no repiten aprobaciones antiguas. Estado de ejecución en PROJECT_STATUS y docs/v2.

**Numeración vigente:** desde D-038, las referencias anteriores a hitos futuros se interpretan según [la tabla de equivalencias](docs/ROADMAP_MIGRATION.md). D-001–D-037 conservan su texto, fecha y significado; IDs de tareas/preguntas intactos. La reorganización no sustituye reglas de gameplay.

Fecha de registro inicial: 2026-10-18, Europe/Madrid. Las decisiones anteriores se reconstruyen del código, README y requisitos explícitos disponibles; su fecha original no se conserva de forma fiable en Git. No se inventan versiones o commits. `ACCEPTED` significa decisión vigente con el origen indicado, no que el usuario haya escogido cada detalle técnico.

Estado de decisión: `ACCEPTED` (regla aprobada), `PROPOSED` (propuesta sin aprobar), `OPEN` (cuestión pendiente, en GAME_DESIGN), `SUPERSEDED` (histórica sustituida). `IMPLEMENTED` y `VERIFIED` describen ejecución y evidencia por separado; ninguna decisión futura D-018–D-023 implica funcionalidad existente. Los cierres y el formato de aprobación se consultan en [docs/APPROVALS.md](docs/APPROVALS.md).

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
- **Estado:** SUPERSEDED por D-025 en la resolución de órganos; la visión futura de inventario/tienda/progresión se conserva.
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
- **Estado:** SUPERSEDED por D-026: el encargo H2 elige explícitamente el ojo cibernético.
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
- **Consecuencias:** al registrarse quedaban abiertas derrota, manos, fichas, recompensas, penalizaciones, dificultad y cierre económico/visual del jefe. D-018–D-020 concretan después saldo cero, mínimo aplicable y extracción automática final; siguen abiertas las cantidades, presentación y reglas especiales. D-011 conserva la estructura de cuatro rivales y las elecciones tras 1–3; no se duplica ni se implementa la run.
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
- **Estado:** SUPERSEDED por D-025, que conserva máximo uno, apuesta opcional/separada y prohibición de sustitución; cambia empate y reutilización.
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
- **Consecuencias al registrarse:** quedaban abiertos primer órgano, efecto, usos, costes y no activación. Actualización 2026-10-19: D-026 elige ojo y autoriza H2; D-027/APP-003 aprueba una consulta sin coste extra y resolución también sin activar/naturales. D-009 queda SUPERSEDED. No fija límites para otras habilidades futuras.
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

## D-016 — Cierre de H0 aprobado; H2 sin iniciar

- **Fecha:** 2026-10-18, Europe/Madrid.
- **Origen:** aprobación expresa del usuario tras presentar H0 técnicamente verificado y READY_FOR_REVIEW.
- **Estado:** ACCEPTED.
- **Contexto:** las cuatro tareas de H0 estaban DONE; entorno, documentación y primer commit local comprobados, sin bloqueos técnicos pendientes.
- **Decisión:** «Apruebo el cierre de H0; H2 sigue sin iniciar».
- **Justificación:** se cumplen los criterios técnicos y la aceptación expresa exigida para cerrar el hito.
- **Consecuencias:** H0 pasa a COMPLETED; H1 permanece COMPLETED y H2–H8 NOT_STARTED. Se mantiene el único commit local existente y se registra la aceptación en la copia de trabajo. No autoriza otro commit, iniciar H2, crear remotos ni publicar. D-015 conserva su alcance y su condición de aprobación de cierre queda satisfecha.
- **Tareas afectadas:** cierre del hito H0, H0-T01–H0-T04 ya DONE; actualización del seguimiento H0-T03. H2-T01 e INF-T01 siguen TODO sin autorización de ejecución.

## D-017 — Antecedente de ×2 en créditos permanentes

- **Fecha:** registro reconstruido el 2026-10-19; fecha e ID originales desconocidos.
- **Origen:** descripción expresa del usuario en el encargo actual, sección de rectificación de bonificaciones. La búsqueda en documentos locales y en el único commit no encontró un registro anterior; no se inventa un ID previo ni una aprobación local antigua.
- **Estado:** SUPERSEDED por D-021.
- **Contexto:** el usuario identifica una interpretación previa de ×2 sobre créditos, cobrada inmediatamente y conservada incluso al fracasar la run.
- **Decisión histórica reconstruida:** bonificación ×2 en créditos permanentes de cobro inmediato y conservación tras derrota de run. Se conserva solo para trazar la sustitución, sin vigencia ni implementación atribuida.
- **Justificación de la sustitución:** el usuario rectifica expresamente que el beneficio debe transferir fichas desde el crupier y afectar a su resistencia económica.
- **Consecuencias:** no puede utilizarse como requisito de saldo, extracción, persistencia o recompensas. Única regla vigente del ×2: D-021.
- **Hitos/tareas afectados:** H5-T01/06/08/09/10; DOC-T01.
- **Relaciones:** sustituida por D-021; no sustituye la conservación general de créditos previamente obtenidos de D-020.

## D-018 — Enfrentamientos por saldo y continuidad entre cuatro rivales

- **Fecha:** 2026-10-19, Europe/Madrid.
- **Origen:** aprobación expresa del usuario en el encargo de combate, economía y riesgo.
- **Estado:** ACCEPTED.
- **Contexto:** D-011 ya fijó cuatro rivales y elecciones tras 1–3; faltaban resistencia, progresión económica y cierre final.
- **Regla aprobada:** rivales 1, 2 y 3 son crupieres; rival 4 es jefe final. Cada uno tiene saldo propio y empieza con más fichas que el anterior. El jugador conserva todas sus fichas al continuar. No existe HP independiente: un rival es derrotado solo cuando su saldo alcanza exactamente cero. Tras vencer a 1–3 se puede Continuar o Extraer; vencer al jefe 4 termina la run con extracción automática, sin continuar adicional.
- **Justificación:** las fichas representan apuesta, resistencia del rival y capital temporal del jugador.
- **Consecuencias:** saldo positivo bajo mínimo no derrota al rival; continuidad no reinicia fichas del jugador. Capitales exactos, manos, dificultad, reglas especiales y recompensas no se inventan. UI económica pendiente.
- **Hitos/tareas afectados:** H5-T01–H5-T08; parametrización futura H6-T02.
- **Relaciones:** amplía D-011 sin reemplazar sus reglas ya correctas; solvencia en D-019 y extracción en D-020. Sin implementación ni verificación de gameplay.

## D-019 — Apuestas solventes, transferencias y derrota del jugador

- **Fecha:** 2026-10-19, Europe/Madrid.
- **Origen:** aprobación expresa del usuario en el encargo de combate, economía y riesgo.
- **Estado:** ACCEPTED.
- **Contexto:** H1 solo tiene el saldo del jugador; el futuro enfrentamiento requiere financiar cada transferencia con capital real.
- **Regla aprobada:** apuesta efectiva limitada por fichas disponibles de ambos participantes; sin negativos ni compromisos imposibles. Victoria normal nominal 1:1, natural nominal 3:2, empate neto cero y derrota pierde la apuesta. Beneficio ganador efectivo limitado por lo pagable por el crupier; cada ficha recibida sale del otro participante. No se crean fichas por liquidar.
- **Excepción aprobada:** si `0 < saldo_crupier < mínimo`, la apuesta obligatoria es todo su saldo restante, sin selector alternativo. No es derrota del crupier. Si el jugador no cubre el mínimo aplicable, pierde la run y no dispone de última mano all-in. Evaluar derrota solo después de liquidar la mano completa y terminar sus animaciones, nunca durante reparto, turnos o animaciones pendientes.
- **Justificación:** resolver manos con riesgo económico real y conservar el total de fichas entre ambos.
- **Consecuencias:** mínimo/máximo por casino, precisión/redondeo, compromisos y saldos disponibles, solvencia especial, capital inicial menor al mínimo y prioridades de transición siguen OPEN. Las apuestas pares 10–40 de H1 no resuelven una apuesta residual impar futura ni se cambian ahora.
- **Hitos/tareas afectados:** H5-T01/02/07/08/10; contratos H4/H6. No cambia H1 ni amplía H2.
- **Relaciones:** mantiene reglas nominales G-BJ-04/05 en su alcance H1; añade solvencia futura junto a D-018/D-020/D-021. Sin implementación ni verificación de gameplay.

## D-020 — Fichas temporales, créditos permanentes y extracción neta

- **Fecha:** 2026-10-19, Europe/Madrid.
- **Origen:** aprobación expresa del usuario en el encargo de combate, economía y riesgo.
- **Estado:** ACCEPTED.
- **Contexto:** se necesitaba concretar la separación de recursos entre runs, tienda y progresión.
- **Regla aprobada:** cada run empieza con una cantidad fija de fichas determinada por casino, sin comprarlas con créditos permanentes salvo cambio posterior aprobado. Fichas temporales para apostar y progresar, conservadas entre rivales y perdidas al fracasar la run. Créditos permanentes para progresión/adquisición de órganos, no perdidos al fracasar.
- **Extracción aprobada:** convierte solo `GANANCIA_NETA = max(0, FICHAS_FINALES - FICHAS_INICIALES)` mediante una tasa todavía sin definir. No se presupone conversión 1:1 ni conversión de todo el capital final. La extracción automática del jefe aplica la misma base de ganancias netas.
- **Justificación:** separar capital de juego y progreso permanente sin regalar créditos por devolver el capital inicial.
- **Consecuencias:** cantidades por casino/rival, límites, tasa y redondeo quedan pendientes. Liquidación de extracción única y persistente; la oferta ×2 no es un crédito directo ni una bonificación diferida de extracción.
- **Hitos/tareas afectados:** H5-T01/04/05/06/07; H3-T05, H4-T01/03/05 y H6-T02.
- **Relaciones:** concreta D-007/D-011 sin cambiar órganos D-012/013/014; se combina con D-018/019/021. Sin implementación ni verificación de gameplay.

## D-021 — Riesgo ×2 sobre beneficio en fichas de la mano

- **Fecha:** 2026-10-19, Europe/Madrid.
- **Origen:** aprobación expresa y rectificación del usuario en el encargo actual.
- **Estado:** ACCEPTED; sustituye D-017.
- **Contexto:** el usuario descarta la interpretación de bonificación permanente reconstruida en D-017.
- **Regla aprobada:** «El multiplicador de riesgo ×2 afecta exclusivamente al beneficio en fichas de la mano, se paga desde el saldo del crupier y se liquida inmediatamente al ganar. No concede créditos permanentes directamente.»
- **Liquidación aprobada:** victoria normal: nominal = apuesta; con oferta ×2 aceptada y condiciones cumplidas: nominal = apuesta × 2. Efectivo = `min(beneficio_nominal, saldo_disponible_crupier)`. El jugador gana y el crupier pierde exactamente esa cantidad, una sola vez en la liquidación de la mano. No multiplica la devolución de apuesta ni todas las ganancias de run.
- **Justificación:** el premio reduce inmediatamente la resistencia del rival y conserva las fichas totales.
- **Consecuencias:** no genera fichas, créditos directos ni bonus diferido de extracción. Aparición, aceptación/cumplimiento, empate, natural e interacción con órganos siguen pendientes; no se aprueba penalización económica ×2 al perder. La oferta aleatoria y la derrota específica se mantienen como propuestas D-022.
- **Hitos/tareas afectados:** H5-T08/09/10/07; motor y liquidación H1 como dependencias, sin modificar ahora su código ni llevar la oferta a H2.
- **Relaciones:** reemplaza D-017 en ambos sentidos; aplica solvencia D-019 y separación de recursos D-020. No autoriza manipular la baraja. Sin implementación ni verificación de gameplay.

## D-022 — Aparición y condiciones propuestas de la oferta ×2

- **Fecha:** 2026-10-19, Europe/Madrid.
- **Origen:** propuestas del usuario expresamente señaladas como no confirmadas.
- **Estado:** SUPERSEDED por D-057/APP-019 (2026-10-23).
- **Contexto:** D-021 confirma el pago, pero no cuándo se ofrece o cómo se cumple el desafío.
- **Propuesta:** oferta aleatoria que incentive pedir una carta arriesgada; puntuación alta, posible umbral 15–19 o alrededor del 45% de carta favorable, pedir obligatoriamente al aceptar, máximo una oferta por mano y rechazo sin penalización. Ninguno de esos parámetros o condiciones está aprobado.
- **Derrota propuesta:** perder la apuesta normal, sin multiplicador, y el órgano apostado si existe según reglas generales. No implica aprobación de la política completa del desafío ni penalización económica doble. Empate específico, criterio no pasarse/ganar y combinación con natural/órganos permanecen OPEN.
- **Consecuencias:** no implementar oferta ni fijar probabilidades/límites; no manipular la baraja. El neto general de empate sigue siendo cero; el pago confirmado del ×2 solo corresponde a una mano ganadora.
- **Hitos/tareas afectados:** H5-T09/10/07, Q-H5-07/08/09; no H2.
- **Relaciones:** desarrolla preguntas de D-021; no lo contradice ni convierte propuestas en ACCEPTED.

Nota de vigencia: el texto anterior conserva propuestas históricas. D-057 aprueba una evaluación 15–19, RNG independiente, robo obligatorio y reglas de resultado; el 45% de carta favorable no se adopta. No usar este antecedente para bloquear la implementación aprobada.

## D-023 — Cerebro cibernético como asesor probabilístico

- **Fecha:** 2026-10-19, Europe/Madrid.
- **Origen:** propuesta del usuario, no elección del primer órgano.
- **Estado:** PROPOSED.
- **Contexto:** se propone comparar acciones usando probabilidades estimadas y preferentemente valor esperado.
- **Propuesta:** mostrar probabilidades estimadas de victoria, derrota y empate; comparar acciones y recomendar pedir o plantarse, preferentemente por valor esperado.
- **Consecuencias:** algoritmo, información usada, usos, actualización, presentación y costes siguen OPEN. No es el primer órgano: D-026 elige después el ojo y sustituye D-009. Cerebro no añade implementación a H2. Si se elige en el futuro, conserva apuesta opcional y activación manual propia; no se deduce consulta continua automática.
- **Hitos/tareas afectados:** Q-H2-01/04, decisión futura H2-T01 si el usuario lo elige; contratos con H5 por acordar. No implementado ni verificado.
- **Relaciones:** propuesta futura; elección actual D-026. Subordinada a D-025/014; interacciones con ×2 en Q-H5-09.

## D-024 — Aprobaciones identificadas y alcance documental

- **Fecha:** 2026-10-19, Europe/Madrid.
- **Origen:** aprobación expresa del protocolo en el encargo actual, sección 13.
- **Estado:** ACCEPTED.
- **Contexto:** D-008 exige aceptación explícita y los cierres H0/H1 ya constan en D-016/D-010; faltaba formato persistente para futuras solicitudes.
- **Regla aprobada:** consultar decisiones previas; toda nueva solicitud necesaria lleva APPROVAL ID, hito/tarea, objeto, documento, pasos exactos de verificación, resultado esperado y cómo aprobar/rechazar. Detener solo la parte afectada por contradicción no resoluble explícitamente, mediante pregunta identificada.
- **Consecuencias:** registrar protocolo en AGENTS y docs/APPROVALS sin reabrir H0/H1 ni pedir decisiones que no bloquean esta tarea. DOC-T01 solo documenta; no autoriza H2, cambios de gameplay ni commits.
- **Hitos/tareas afectados:** DOC-T01 y futuras solicitudes de todos los hitos.
- **Relaciones:** amplía D-008 y preserva D-010/D-016. El registro de aprobación no equivale a implementación ni verificación de nuevas mecánicas.

## D-025 — Apuesta de órgano, cooldown por crupier y PUSH 50/50

- **Fecha/origen:** 2026-10-19, encargo explícito de implementación H2, apartados 2/3.
- **Estado:** ACCEPTED; sustituye las reglas de resolución de D-007/D-013. Implementación/evidencia H2 en V-010, aceptación manual separada.
- **Decisión:** apostar cero o un órgano disponible por mano, sin sustituirlo en curso; puede reservarse tantas manos como se desee. Victoria conserva la misma unidad en cooldown para el enfrentamiento actual; siguiente crupier la libera. Derrota elimina la unidad del inventario de la run y cambiar de crupier no la recupera.
- **PUSH:** fichas devueltas normalmente; con órgano comprometido, un único sorteo independiente del mazo, configurable inicialmente a 0.5. Favorable conserva la misma unidad disponible inmediatamente, sin cooldown; desfavorable la elimina. Sin órgano no hay sorteo. No altera pagos, cartas ni probabilidades del blackjack.
- **Consecuencias:** contexto/ID de enfrentamiento, no temporizador ni contador de manos. Instancia/selección/compromiso separados; liquidación idempotente y RNG independiente inyectable para pruebas. No hay ×2 ni tienda en H2. D-014 permanece vigente.
- **Tareas:** H2-T01–H2-T06. Usos y casos sin activación aprobados en APP-003/D-027.

## D-026 — H2 autorizado y ojo cibernético como primera habilidad

- **Fecha/origen:** 2026-10-19, nuevo encargo de implementación completa de H2.
- **Estado:** ACCEPTED; sustituye la propuesta D-009. H0/H1 permanecen cerrados y H3–H8 no se inician.
- **Decisión:** ojo manual en turno propio que muestra la siguiente carta real sin consumirla ni cambiar el orden. Un ojo de prueba al comenzar una nueva partida, inventario mínimo de run, estados visibles y continuidad sin órgano tras perderlo; sin inventario/equipamiento completo ni economía persistente.
- **Solución técnica autorizada:** clases pequeñas para definición/instancia, inventario mínimo, apuesta y habilidad; ID de encuentro. Botón de desarrollo identificado para simular siguiente crupier únicamente entre manos, sin progresión/rivales H5 ni restauración de unidades perdidas.
- **Consecuencias:** D-023 cerebro permanece propuesta futura y no forma parte de H2. Tests H2-01–20, regresión H1, renderizado cuando sea posible y aprobación manual antes del cierre. No autoriza commits/publicación ni cierre automático.
- **Tareas:** H2-T01–H2-T06. Rareza del ojo de prueba sin balance comercial asignado; identidad de tipo/unidad preparada para H3.

## D-027 — Usos y riesgo comprometido sin activación

- **Fecha/origen:** 2026-10-19, propuesta del agente para resolver Q-H2-01/02 y el apartado 4.3 del encargo.
- **Estado:** SUPERSEDED parcialmente por D-029 en el momento de compromiso: ya no se limita al reparto. El resto de las reglas de APP-003 se conserva y se confirma en D-029. Aprobación original: «Apruebo APP-003», 2026-10-19.
- **Regla aprobada:** una consulta por mano, sin coste extra de fichas; Repartir confirma el órgano seleccionado. La resolución D-025 aplica también sin usar la habilidad y cuando la mano acaba antes de poder usarla, incluidos naturales: BLACKJACK jugador conserva en cooldown; natural crupier pierde; ambos naturales sortean PUSH una vez.
- **Selección entre manos aprobada:** se limpia el órgano seleccionado; volver a arriesgarlo requiere selección explícita. Se conserva la apuesta válida de fichas H1.
- **Justificación:** comprometer y activar son decisiones distintas; no hay exenciones ocultas ni nueva apuesta involuntaria de órgano.
- **Alternativas:** el usuario puede ajustar usos o definir excepciones; no se eligen por silencio. D-014 ya resuelve el momento y no se reabre.
- **Consecuencias/tareas:** aprobación recibida; implementar estas conductas y verificarlas. Afecta H2-T01/03/04/05/06; no cierra el hito.

## D-028 — Aceptación y cierre de H2; H3 sin iniciar

- **Fecha/origen:** 2026-10-19, respuesta expresa del usuario a APP-004.
- **Estado:** ACCEPTED.
- **Contexto:** H2 implementado y verificado en V-010, presentado como READY_FOR_REVIEW con escena de revisión, nueve casos reproducibles, resultados de pruebas y límites explícitos. APP-003 había aprobado las reglas, no el cierre.
- **Decisión:** «Apruebo APP-004: acepto y cierro H2; H3 sin iniciar».
- **Consecuencias:** APP-004 APPROVED; H2-T02–06 pasan a DONE, H2-T01 permanece DONE y H2 pasa a COMPLETED. H0/H1 siguen cerrados; H3–H8 NOT_STARTED. No hay cambios de gameplay ni nuevas ejecuciones Godot por esta aprobación documental; integridad de fuentes y seguimiento comprobados en V-011.
- **Límites:** no autoriza H3, otro commit, remote/push/publicación ni modifica los pendientes de móvil físico H8. Se conserva el único commit local y los cambios existentes de la copia de trabajo.
- **Relaciones:** satisface el cierre exigido por D-008/024; complementa autorización H2 D-026 y reglas D-025/027. No sustituye esas reglas ni los cierres D-010/016.

## D-029 — Apostar un órgano también después del reparto

- **Fecha/origen:** 2026-10-19, corrección explícita del usuario tras jugar: quiere poder apostar un órgano al decidir si pedir otra carta, además de antes de repartir.
- **Estado:** ACCEPTED; sustituye la exclusividad del momento previo de D-027/APP-003. Tarea H2-T07; no autoriza H3 ni cambia la aceptación histórica APP-004.
- **Flujo aprobado:** en BETTING se puede seleccionar/retirar y Repartir compromete. Tras el reparto, si sigue PLAYER_TURN con controles libres, mano abierta y ningún órgano comprometido, Apostar ojo compromete inmediatamente el órgano disponible en esa misma mano. Se permite también tras Pedir si el turno continúa y terminó la animación. Consultar sigue siendo una acción manual separada.
- **Invariantes conservadas:** máximo un órgano por mano; no retirar ni sustituir una unidad ya comprometida. Una consulta sin coste adicional; mismas reglas D-025 de victoria/cooldown, pérdida y PUSH independiente 50/50, aunque no se active. Sin cambios de fichas, cartas, turno o pagos al comprometerlo; sin segunda liquidación.
- **Bloqueos:** no apostar durante DEALING, busy/animaciones, DEALER_TURN, RESOLUTION o GAME_OVER; tampoco órganos perdidos/en cooldown. Un natural inmediato que no abra PLAYER_TURN no ofrece compromiso posterior; si se apostó antes, mantiene su riesgo, y si no, el órgano sigue intacto sin sorteo.
- **Justificación:** permitir observar las cartas y decidir arriesgar el órgano antes de otra acción, sin confundir el primer compromiso con sustituir uno ya apostado. La UI debe explicar el riesgo y mostrar Apostar ojo durante el turno cuando sea válido.
- **Verificación:** IMPLEMENTED + VERIFIED en V-012: regresión específica del nuevo flujo y bloqueos, H1/H2 y render D3D12. H2-T07 terminada; se conserva el cierre histórico APP-004 sin atribuir al usuario una revisión manual posterior de esta corrección.

## D-030 — Sustituciones orgánicas básicas gratuitas y sin habilidades

- **Fecha/origen:** 2026-10-19, decisión expresa del diseñador «DECISIÓN APROBADA — SUSTITUCIONES ORGÁNICAS BÁSICAS (H3)».
- **Estado:** ACCEPTED. Gratuidad y ausencia de habilidades especiales están resueltas; no volver a solicitar su aprobación.
- **Reglas aprobadas:** perder un órgano especial elimina esa unidad del inventario. El jugador podrá obtener gratuitamente en el taller un reemplazo orgánico básico del mismo tipo corporal (ojo por ojo). El básico no tiene ninguna habilidad especial y no restaura el órgano especial perdido. Recuperar la habilidad exige conseguir o comprar otro ejemplar especial, según las reglas de adquisición aplicables; no se concede una excepción a la recompra de UNIQUE de D-012.
- **Propósito:** evitar que perder partes corporales bloquee al jugador, conservando la pérdida del órgano especial y el valor de conseguir otro. No se deduce equipamiento automático ni reposición inmediata al perderlo.
- **Ejemplo aprobado:** perder el ojo cibernético lo elimina del inventario; obtener gratuitamente un ojo orgánico normal en el taller no permite consultar la siguiente carta. Para volver a consultar se necesita otro ojo cibernético.
- **Reparto de alcance:** H3 debe preparar e implementar la lógica de sustitución básica y su integración con inventario/equipamiento; el taller completo y la tienda corresponden a H4. La lógica H3 debe poder verificarse sin adelantar pantallas, compras ni la tienda completa.
- **Cuestiones abiertas al aprobar D-030:** apuesta del básico y acceso al taller. Posteriormente APP-006/D-033 confirma básico no apostable y entrega provisional; acceso definitivo H4 sigue OPEN. También se conservan las preguntas previas de anatomía, capacidad, compatibilidad, equipamiento y guardado que esta decisión no responde. Q-H3-01 y Q-H4-01 distinguen lo resuelto de lo pendiente; no se elige una respuesta por defecto.
- **Relaciones/tareas:** concreta los reemplazos ya previstos en D-007; conserva pérdida/identidad de D-025 y adquisición por categorías D-012. H3-T01/02/03/04/05/06 y H4-T01/04/05 deben respetar este contrato. Registro documental DOC-T02; no es aprobación de cierre ni implementación de H3.
- **Evidencia de ejecución:** eliminación del especial H2/V-012; reemplazo/equipo H3 implementados y verificados V-014/016. Taller completo no implementado. La verificación documental de esta decisión se registra por separado en V-013.

## D-031 — Inicio autorizado de H3 y alcance incremental

- **Fecha/origen:** 2026-10-19, encargo adjunto «H3: inventario, equipamiento y sustitución de órganos».
- **Estado:** ACCEPTED; autoriza H3, sin iniciar H4–H8 ni reabrir los cierres H0/H1/H2.
- **Alcance:** inventario persistente de instancias independientes, equipamiento compatible, apuesta conectada, pérdidas/cooldowns/PUSH de H2, lógica de básicos D-030, guardado versionado, UI vertical y matriz H3-01–24 con revisión manual. Sin tienda, precios, economía permanente, progresión de rivales ni catálogo/habilidades nuevas.
- **Proceso requerido:** auditar H2 real y presentar arquitectura/plan antes de código. Consultar solo decisiones pendientes de equipamiento, entrega de básicos y persistencia; no implementar las dependientes antes de respuesta. Actualizar evidencia por unidad y solicitar aceptación manual final; autorizar H3 no lo cierra.
- **Precisión H2:** conservar D-014/027/029: selección antes de repartir o compromiso durante PLAYER_TURN; consulta manual solo durante PLAYER_TURN libre. El adjunto menciona uso previo condicionado al estado, pero el estado BETTING actual no lo permite. No se interpreta esa frase como revocación de reglas confirmadas ni se pregunta de nuevo lo aprobado.
- **Trazabilidad:** H3-T01 amplía auditoría; el T06 previo conserva integración y se centra en UX/UI como pide el encargo; sus criterios de pruebas/recuperación/cierre pasan explícitamente al nuevo H3-T07. Plan en docs/H3_PLAN.md. Reemplazos básicos no producen créditos/recursos infinitos; no se inventa una venta.
- **Ejecución:** auditoría/decisiones DONE; H3-T01–07 DONE tras aceptación APP-009/D-037. Otro commit y publicación requieren autorización independiente.

## D-032 — Propuesta de espacios y reglas de equipamiento H3

- **Fecha/origen:** 2026-10-19, propuesta del agente tras auditoría. **Estado:** SUPERSEDED por D-035 y la revisión D-036; APP-005 REJECTED. El usuario requiere varios órganos equipados simultáneamente.
- **Propuesta/alternativas:** ficha APP-005 en docs/APPROVALS.md; un espacio de ojo para H3, inventario con múltiples unidades, apuesta solo del especial equipado/disponible, cambios entre manos y conservación del cooldown al guardar la pieza. El perfil nuevo recibe una sola dotación inicial; otra mesa no repone pérdidas.
- **Resultado:** el usuario rechazó limitarlo a un solo espacio de ojo; no implementar esa propuesta. Cuestiones restantes Q-H3-01, H3-T01/02/03/05/06 continúan por APP-008, sin atribuirles aprobación implícita.

## D-033 — Propuesta de entrega de básicos durante H3

- **Fecha/origen:** 2026-10-19, propuesta del agente sobre cuestiones no resueltas por D-030. **Estado:** ACCEPTED; respuesta literal «Apruebo APP-006 (recomendado)».
- **Propuesta/alternativas:** ficha APP-006: solicitud manual desde una acción provisional de sustitución, entre manos o en GAME_OVER, para espacio vacío; máximo un básico del tipo poseído, sin reservas adicionales, no apostable. Reutilizar uno poseído sin crear otro. Gratuidad y ausencia de habilidad ya ACCEPTED en D-030, no se vuelven a someter a votación.
- **Reglas aprobadas:** solicitud manual para espacio vacío entre manos/BETTING o GAME_OVER sin animación; equipa el básico. Un básico por tipo poseído (incluido almacenado), sin reservas extra; reutilizar el existente en vez de crear otro. Básico no apostable, sin coste/penalización adicional. Acceso provisional H3, no taller completo ni su navegación definitiva.
- **Ejecución:** H3-T04/06 implementadas y verificadas V-014/016; aceptación posterior APP-009/D-037 recibida. El acceso definitivo H4/H5 sigue OPEN. No volver a consultar estas reglas.

## D-034 — Propuesta de perfil y reanudación local de la mesa

- **Fecha/origen:** 2026-10-19, propuesta del agente para separar persistencia de órganos y sesión. **Estado:** ACCEPTED; respuesta literal «Apruebo APP-007 (recomendado)».
- **Propuesta/alternativas:** ficha APP-007: un perfil local, guardado automático por operación aceptada y reanudación de la mesa actual con compromisos/cooldowns/mazo/resultado conservados. No implica progresión de run H5. Nuevo juego tras GAME_OVER conserva inventario, inicia otro encuentro y no da otro ojo especial; tratamiento explícito de archivo ausente/inválido.
- **Motivo:** evitar que cerrar la aplicación permita borrar un compromiso o reiniciar cooldowns; perder, guardar y cargar debe conservar la pérdida sin una segunda liquidación. Alternativa de abandonar al cerrar requiere acordar sus consecuencias antes de implementarla.
- **Reglas aprobadas:** perfil único, autoguardado por mutación y reanudar mesa conservando cartas/mazo/fichas, compromiso/cooldown/uso y resultado ya liquidado. Cerrar no penaliza. GAME_OVER → nueva mesa conserva propiedad y pérdidas, otro encuentro libera cooldown, sin nuevo regalo. Archivo inválido preservado, recuperación explícita sin recrear especiales; ver APP-007 completo. Dotación del primer perfil confirmada por APP-008.
- **Ejecución:** guardado/reinicio H3-T05 integrados y verificados V-015/016; aceptación posterior APP-009/D-037 recibida. Q-H3-02 resuelta para mesa H3; run completa H5 y futuras migraciones no se implementan ahora.

## D-035 — Varios órganos equipados, uno elegido por mano

- **Fecha/origen:** 2026-10-19, respuesta a APP-005: «No, tienes equipados varios roganos, cada organo con su evntaja. Puedes utilizarlos un organo por mano, Si tienes mas dudas dime».
- **Estado:** ACCEPTED; sustituye la propuesta de espacio único D-032. APP-005 REJECTED; no se reinterpretan como aprobadas sus otras reglas.
- **Decisión:** varios órganos equipados simultáneamente, cada especial con su ventaja; elegir y usar solo uno por mano. Se conserva el máximo de un compromiso de H2 y la prohibición de sustituirlo durante esa mano.
- **Alcance:** H3 debe soportar equipamiento múltiple y selección del órgano elegible. El ojo sigue siendo la única habilidad especial funcional del encargo; no se inventan ventajas de otros órganos. Espacios exactos, lateralidad, capacidad y cambios se concretan en APP-008.
- **Ejecución:** regla aprobada; equipamiento/selector implementados y verificados V-014/016. H3-T01/02/03/06/07.

## D-036 — Propuesta revisada de anatomía y cambios H3

- **Fecha/origen:** 2026-10-19, revisión del agente tras D-035. **Estado:** ACCEPTED, APP-008 aprobada con aclaración: «Los organso son correctos. de momento solo el ojo esta implementaod. pero quieor que puedas escoger cyualquier organo en una mano. solo un organo por mano, por eso».
- **Propuesta:** cinco espacios por tipo (ojo, cerebro, corazón, brazo y pierna) sin lateralidad por ahora, múltiples unidades almacenables, elección de un especial equipado/disponible; cambios solo entre manos o GAME_OVER sin selección/compromiso. Sustituir almacena, cooldown permanece al desequipar, perfil nuevo recibe un único ojo equipado. Detalles y alternativa con lateralidad en APP-008.
- **Aclaración de selección:** cinco espacios aprobados; elegir cualquier órgano equipado elegible para la mano, no limitar el sistema al `eye` del controlador. Compromiso máximo uno; la habilidad funcional actual sigue siendo solo la del ojo. No se interpreta «cualquier» como revocación de básicos no apostables ya aprobados en APP-006.
- **Relaciones:** aplica equipo múltiple D-035 y conserva básicos D-030/033 y persistencia D-034. Cambios entre manos/GAME_OVER, sustituir almacena, cooldown conservado al desequipar y dotación inicial según APP-008. Implementación y verificación técnica V-014/016 completas; no autoriza cierre H3.

## D-037 — Aceptación y cierre de H3

- **Fecha/origen:** registro 2026-10-21; respuesta a APP-009 recibida el 2026-10-20 y ratificada el 2026-10-21: «Apruebo APP-009: acepto y cierro H3; H4 sin iniciar».
- **Estado:** ACCEPTED.
- **Decisión:** acepta inventario, equipamiento múltiple con un órgano por mano, sustituciones básicas y persistencia/reanudación implementados en H3, junto a su presentación revisable; aprueba cerrar H3.
- **Ejecución:** H3 COMPLETED, H3-T01–07 DONE. Matriz H3-01–24 y pruebas V-014–017 conservadas; V-018 verifica documentación del cierre e integridad de fuentes. No se atribuyen a la respuesta nuevas ejecuciones de pruebas específicas.
- **Límites:** H4–H8 NOT_STARTED. No autoriza commit, GitHub, publicación ni desarrollo del taller completo. No reabre reglas APP-006/007/008 ni cierres anteriores.

## D-038 — Nuevo H5 visual y reorganización oficial del roadmap

- **Fecha/origen:** 2026-10-21, encargo explícito del propietario «CAMBIO APROBADO DEL ROADMAP»; decisión de diseño y planificación ya aprobada.
- **Estado:** SUPERSEDED en numeración futura por D-058; la autorización/entrega histórica H5 permanece válida. No volver a preguntar esta numeración.
- **Decisión:** no crear H4.5. H0–H3 permanecen completados; H4 mantiene NOT_STARTED. Nuevo H5: transformación visual y vertical slice artístico. Antiguo H5 → H6 (runs/cuatro crupieres/economía/extracción); H6 → H7 (casinos/jefes/recompensas); H7 → H8 (ampliación artística/animaciones/audio/pulido); H8 → H9 (móvil/pruebas/lanzamiento).
- **Dirección aprobada:** identidad propia grimdark, industrial y retro; referencias Buckshot Roulette/Boltgun/Balatro sin copiar assets. Mesa 3D/cámara fija, vertical 1080×1920, crupier provisional, luz/materiales/ambiente, UI propia incluida H3/H4, cartas/fichas/órgano apostado, animaciones y feedback audiovisual provisional útil. Una captura/vídeo debe ser reconocible; no exige todos los assets finales.
- **Conservación:** H5 no altera blackjack, órganos, inventario/tienda, mazo, pagos ni guardado; no implementa runs/economía H6 ni progresión H7. La estructura sigue siendo una run de cuatro enfrentamientos D-011, no cuatro runs. H8 amplía la primera entrega visual H5; no se elimina el alcance anterior.
- **IDs e historia:** tareas/preguntas previas mantienen IDs permanentes bajo su nuevo hito. H5-T11–18 son nuevas sin reciclar H5-T01–10. Decisiones D-001–037, aprobaciones APP-001–009 y evidencias V-001–018 conservan significado/numeración históricos. [Tabla explícita](docs/ROADMAP_MIGRATION.md).
- **Ejecución autorizada:** solo documentación DOC-T03, comprobada en V-019; sin GDScript, escenas, assets, plugins, commit ni inicio/cierre automático de H4/H5. H3 cerrado APP-009/D-037. El siguiente objetivo, una vez completado H4, será H5 visual.


## D-039 — Inicio autorizado de H4 y dirección futura concretada

- **Fecha/origen:** 2026-10-21, encargo «IMPLEMENTACIÓN COMPLETA DE H4». **Estado:** ACCEPTED.
- **Decisión:** implementar taller/tienda/catálogo, descubrimiento/desbloqueo, créditos separados de fichas, compras/recompras, persistencia/migración H3 y pruebas. Reutilizar inventario/equipo/básicos y blackjack. Solo ojo con habilidad real; ningún órgano nuevo sin aprobación. Cierre H4 requiere revisión/aceptación expresa.
- **H5 futuro, §10.3:** 3D low-poly pixelado PS1, cyberpunk decadente, crupieres humanos deformados y cibernéticos; identidad por casino, Casino 01 ciberquirófano ilegal reconvertido en casino. Complementa D-038, sin iniciar H5.
- **Ejecución:** H4 COMPLETED, todo el trabajo técnico verificado V-020–023; aceptación/cierre APP-013 APPROVED, D-043, auditoría V-024. H0–H3 cerrados; H5–H9 NOT_STARTED. Sin autorización de commits/publicación.

## D-040 — Precio, rareza y descuento H4

- **Fecha/origen:** 2026-10-21, APP-010. **Estado:** ACCEPTED.
- **Respuesta:** «Apruebo APP-010: base 100, descuento 25%».
- **Regla:** ojo COMMON, base 100 créditos; descuento configurable 25% para COMMON/RARE descubiertos, desbloqueados y comerciales. Redondeo hacia arriba, mínimo 1. Ojo elegible cuesta 75, también en primera compra; no exige pérdida ni compra previa. UNIQUE/exclusivos fuera de venta ordinaria. Básicos gratuitos.
- **Ejecución:** H4-T02/03 DONE por APP-013/D-043, modelos V-020 e integración V-021; no establece obtención/conversión de créditos H6.

## D-041 — Acceso comercial y compra H4

- **Fecha/origen:** 2026-10-21, APP-011. **Estado:** ACCEPTED. Respuesta «Apruebo APP-011».
- **Regla:** taller/tienda en BETTING o GAME_OVER, sin animación, selección ni compromiso. Inventario de solo lectura durante turno. Stock ilimitado; compra almacena sin autoequipar. Elegir → confirmar precio → recibo, nueva selección para comprar otra unidad. Sin venta ni crafting. Equipo/básicos H3 conservados.
- **Ejecución:** H4-T03/04 DONE, verificación V-021 y aceptación APP-013/D-043. Acceso definitivo entre runs permanece H6.

## D-042 — Registro comercial y migración H3→H4

- **Fecha/origen:** 2026-10-21, APP-012. **Estado:** ACCEPTED. Respuesta «Apruebo APP-012».
- **Regla:** perfil nuevo 0 créditos y ojo inicial H3 conocido/desbloqueado; básicos conocidos al solicitarlos. Descubrir no concede propiedad ni desbloqueo; desbloquear exige descubrimiento y operación explícita.
- **Migración:** preservar toda la sesión/perfil H3; 0 créditos/compras; registrar solo tipos poseídos o del último órgano de sesión, desbloquear ojo si conocido, contar solo última pérdida observable. Perfil vacío sin historial sigue sin desbloqueos. Conservar copia v1 antes de sustituir; no inventar datos ausentes.
- **Desarrollo:** demo aislada con concesión explícita de 300 créditos y descubrimiento/desbloqueo del ojo; no altera perfil normal ni exportación final. Sin fuentes de créditos de gameplay, recompensas ni extracción.
- **Ejecución:** Migración/guardado y controles DEV verificados V-020/021, incluido controlador/copia/reintento. Continuidad comercial entre cuatro procesos V-022 y demo F6 de nueve casos V-023 terminadas. H4-T05 DONE; H4 COMPLETED por aceptación/cierre manual APP-013, D-043. La aprobación de reglas APP-012 se mantiene separada del cierre posterior.

## D-043 — Aceptación y cierre de H4

- **Fecha/origen:** 2026-10-22, respuesta expresa a APP-013 tras presentar implementación, pruebas, matriz de 30 criterios y guía manual de nueve casos/20 pasos. **Estado:** ACCEPTED.
- **Respuesta literal:** «Apruebo APP-013: acepto y cierro H4; H5 sin iniciar».
- **Decisión:** aceptar taller/tienda/catálogo, créditos separados, compras/recompras, básicos, guardado/migración e integración aprobados. H4 pasa de READY_FOR_REVIEW a COMPLETED y H4-T02–05 de VERIFIED a DONE; H4-T01 ya estaba DONE.
- **Evidencia:** V-020–023 técnicas conservadas; V-024 verifica cierre documental e integridad de 107 fuentes/43 UID. Sin bugs bloqueantes conocidos ni pendientes del alcance H4.
- **Límites:** H5–H9 NOT_STARTED. No autoriza nuevos órganos/habilidades, arte, runs, casinos, commit, remotos ni publicación. No atribuye pruebas físicas móviles ni ejecuciones manuales específicas adicionales a la respuesta de aceptación.

## D-044 — Inicio de H5 y fases A–G

- **Fecha/origen:** 2026-10-22, encargo H5 del diseñador. **Estado:** ACCEPTED.
- **Decisión:** Encargo completo H5 del 2026-10-22 autoriza transformación visual Casino 01, audio y rediseño de todas las pantallas. Fases internas A–G sobre IDs H5-T11–18; H4 cerrado, H6/H7 fuera. Conservar reglas, economía, datos y liquidación. Referencia del diseñador recibida en chat. Cierre y fidelidad requieren comparación real y aceptación expresa.
- **Ejecución:** fases A–G implementadas y verificadas técnicamente V-025–027. Tras las correcciones posteriores, H5 COMPLETED por APP-016/D-053; APP-014 conserva CHANGES_REQUESTED y H6/H7 siguen sin iniciar. La autorización de desarrollo y la aceptación posterior permanecen separadas.

## D-045 — Arquitectura visual híbrida aprobada

- **Fecha/origen:** 2026-10-22, encargo H5 del diseñador. **Estado:** ACCEPTED.
- **Decisión:** Mundo 3D real para crupier, mesa, cartas, fichas, órganos/bandejas, luces y decoración. HUD/controles/textos 2D nítidos integrados. Prohibido reemplazar la escena por una imagen estática.
- **Ejecución:** IMPLEMENTED/VERIFIED V-025–027: casino_01/dealer, TablePresentation, objetos y HUD; 49 fuentes de modelos/sistemas/configuración H4 preservadas. No se usa la referencia como fondo.

## D-046 — Cámara sentada y movimientos controlados

- **Fecha/origen:** 2026-10-22, encargo H5 del diseñador. **Estado:** ACCEPTED.
- **Decisión:** Primera persona sin exploración libre; movimientos cortos de reparto/apuesta/órgano/revelación/resultado, cancelables, sin competencia de tweens y retorno a encuadre seguro. Reducción de movimiento cuando viable. Concreta y sustituye la limitación anterior de cámara completamente fija de D-038, sin cambiar gameplay.
- **Ejecución:** IMPLEMENTED/VERIFIED V-027: SurgicalCamera, cancelación/retorno, reducción y preferencias separadas. Estación de inspección con cámara propia. Presentación final aceptada con APP-016/D-053; no se atribuyen pruebas subjetivas individuales no relatadas.

## D-047 — Fidelidad alta y calidad de entrega

- **Fecha/origen:** 2026-10-22, encargo H5 del diseñador. **Estado:** ACCEPTED.
- **Decisión:** Acercarse a la referencia aprobada: siluetas, materiales/texturas, iluminación, profundidad, crupier con identidad, animaciones e interfaz propia. No declarar fidelidad sin comparación ni entregar placeholders centrales como terminados. Assets insuficientes se identifican explícitamente.
- **Ejecución:** comparación real de capturas con referencia documentada en H5_REVIEW y ART_DIRECTION. Personaje más estilizado y menor detalle fino: diferencias conservadas en la entrega aceptada expresamente por APP-016/D-053 tras las correcciones. No se afirma equivalencia exacta con la ilustración; la aceptación artística proviene del diseñador, no de la verificación funcional.

## D-048 — Órganos físicos vinculados al inventario

- **Fecha/origen:** 2026-10-22, encargo H5 del diseñador. **Estado:** ACCEPTED.
- **Decisión:** Representación 3D correspondiente al órgano real sobre bandeja, seleccionada/comprometida/conservada/perdida/cooldown. Solo lectura del estado autoritativo; no duplicar propiedad ni modificar PUSH/pérdida/habilidad.
- **Ejecución:** IMPLEMENTED/VERIFIED V-027: vínculo por ID de instancia, consulta/pulso, pérdida/cooldown/PUSH, retirada y reanudación; no hay propiedad ni liquidación en la presentación.

## D-049 — Alcance visual de todas las interfaces

- **Fecha/origen:** 2026-10-22, encargo H5 del diseñador. **Estado:** ACCEPTED.
- **Decisión:** Rediseñar mesa, taller, tienda, inventario/equipamiento, catálogo y navegación en lenguaje industrial común; conservar todas las funciones y controles táctiles. La referencia no aprueba sus importes ni añade órganos/habilidades a H4.
- **Ejecución:** IMPLEMENTED/VERIFIED V-026/027: HUD, InventoryPanel, ShopPanel, WorkbenchPreview, emblemas, controles y navegación. Compras/equipo/guardado/reglas intactos; lectura y estética de la entrega final aceptadas por APP-016/D-053.

## D-050 — Refinamiento visual, maniquí y secuencias de órganos en H5

- **Origen:** respuesta posterior a APP-014 y encargo completo del diseñador. **Estado:** ACCEPTED; ampliación autorizada, no cierre.
- **Decisión:** conservar identidad actual PS1/ciberquirófano; reducir granulado y hacer monitores ambientales animados, integrar totales públicos en displays físicos, sustituir equipo por maniquí anatómico con drag-and-drop/selección+ranura y crear secuencias de apuesta/habilidad/conservación/pérdida. Ojo: entrega con instrumento, sangre estilizada discreta, X-RAY temporal con próxima carta real. Sin nuevas reglas, órganos, habilidades, inventario paralelo o cambios de persistencia. H6 sigue sin iniciar.
- **Interacciones autorizadas:** ratón/tacto, retirada arrastrando o contextual, zonas compatibles/incompatibles/bloqueadas y reposición básica gratuita existente. Secuencias breves, aceleración/omisión, bloqueo temporal seguro y cancelación sin liquidaciones duplicadas. Decisiones técnicas equivalentes se resuelven en implementación; no se atribuye aprobación al resultado visual antes de revisión.
- **Ejecución:** IMPLEMENTED/VERIFIED H5-T19–24, V-028–030 y matriz H5-REF-01–07 en docs/H5_REFINEMENT.md. V-027 conserva la base previa; APP-014 recibió cambios solicitados. APP-015 pidió aceptación; después recibió CHANGES_REQUESTED por D-051. No cambia las reglas aprobadas.

## D-051 — Corrección de rostro/CRT y maniquí anatómico 2D

- **Origen/fecha:** encargo adjunto del diseñador, 2026-10-23. **Estado:** ACCEPTED; autorización de corrección, no aceptación de entrega/cierre.
- **Decisión:** conservar mundo PS1 3D, crupier y luz; identificar y corregir geometría accidental facial; simplificar CRT con ECG/pulso y estado/porcentaje grandes. Sustituir el maniquí 3D por ilustración 2D original de cuerpo frontal completo y regiones interactivas, sin modelo 3D oculto ni placeholder geométrico.
- **Interacción:** conservar cinco espacios reales, piezas/equipamiento H3/H4, drag ratón/tacto y retirada; alternativa seleccionar órgano → ranura compatible → confirmar instalación. Feedback, básicos gratuitos y restricciones vigentes. Sin cambios de economía, habilidad, catálogo, persistencia ni inventario paralelo.
- **Trazabilidad:** sustituye exclusivamente la elección técnica de maniquí 3D usada al ejecutar D-050; sus otras reglas/efectos permanecen. APP-015 CHANGES_REQUESTED. H5-T25–28; H6 sin iniciar.
- **Ejecución:** H5-T25 VERIFIED, V-031 (48 + 332 comprobaciones renderizadas, sin fallos). H5-T26–28 VERIFIED en V-033–035; ilustración 2D integrada y CRT simplificados. V-030 conserva evidencia anterior. Aceptación y cierre recibidos APP-016/D-053; tareas DONE.

## D-052 — Rasgos modelados, manos conectadas e integración real del maniquí 2D

- **Estado:** ACCEPTED. **Origen:** corrección expresa del diseñador, 2026-10-23.
- **Decisión:** mejorar cara y manos del crupier: rasgos construidos en 3D, como el ojo, en lugar de fotografía facial estirada; unir brazos, muñecas, palmas y dedos, incluida animación. Conservar dirección PS1 e implantes. Completar el maniquí 2D aprobado D-051, que todavía no estaba integrado.
- **Trazabilidad:** H5-T29 nueva; H5-T27 priorizada frente a T26. V-031 solo acredita la corrección de mascarilla, no aceptación de calidad del modelo. Sustituye la elección técnica de rostro fotoproyectado; no cambia reglas ni arquitectura de gameplay. H5 posteriormente cerrado por APP-016/D-053; H6 sin iniciar.
- **Ejecución:** IMPLEMENTED/VERIFIED, T29 V-032 y T27 V-033; entrega conjunta V-035. Rasgos modelados y manos conectadas comprobados en Godot; 2D sin modelo oculto, arrastre/confirmación y persistencia verificados. APP-016 APPROVED/D-053: aceptación artística expresa y H5 COMPLETED.

## D-053 — Aceptación artística y cierre de H5

- **Estado:** ACCEPTED. **Origen/fecha:** respuesta expresa del usuario a APP-016, 2026-10-23.
- **Decisión literal:** «Apruebo APP-016: acepto las correcciones y cierro H5; H6 sin iniciar».
- **Alcance:** aceptación de la entrega final H5, incluidas correcciones D-051/D-052 y presentación/secuencias anteriores conservadas. APP-016 APPROVED; H5-T11–29 DONE y H5 COMPLETED. Sin cambios de reglas/economía ni nuevos órganos.
- **Evidencia:** V-025–035 conserva implementación/pruebas; V-036 verifica el cierre documental y la integridad. No se repiten suites Godot ni se atribuyen pasos manuales particulares que el usuario no describió.
- **Límites:** H6–H9 NOT_STARTED. No autoriza otro commit, GitHub/remoto/push/publicación. La ausencia de prueba móvil física se conserva para H9; no es trabajo pendiente de este cierre.
- **Trazabilidad:** satisface aceptación exigida por D-047 y AGENTS; complementa D-044–052, sin sustituir sus reglas ni borrar CHANGES_REQUESTED de APP-014/015.

## D-054 — Inicio y alcance completo de H6

- **Estado:** ACCEPTED. **Origen:** encargo completo adjunto del diseñador, 2026-10-23; H5 previamente cerrado APP-016/D-053.
- **Decisión:** implementar runs de cuatro rivales, reservas/transferencias solventes, extracción neta, derrota, continuidad de órganos, persistencia, ofertas ×2 aprobadas, UI industrial y herramientas aisladas de prueba. No H7, habilidades inventadas ni reconstrucción del arte H5.
- **Balance:** se autoriza usar cifras y tasa configurables PROVISIONAL si no hay definitivas; no convierte esas cifras en ACCEPTED. D-018–021 y reglas específicas anteriores conservadas. Precisión/migración/condiciones ×2 concretadas por APP-017/018/019 y D-055–057; reanudación APP-007 ya aprobada.
- **Ejecución:** implementación y verificación V-037–040, arquitectura en docs/H6_PLAN.md y revisión en docs/H6_REVIEW.md; tareas heredadas H5-T01–10 bajo H6. H6 no se cierra sin confirmación expresa.

## D-055 — Precisión y contabilidad exacta H6

- **Estado:** ACCEPTED, 2026-10-23. Respuesta «Apruebo APP-017».
- Medias fichas mediante enteros internos; apuestas normales enteras, residual obligatorio exacto. Natural 3:2 limitado por reserva sin redondear fichas; reserva residual y mínimo aplicable tienen prioridad. Compromiso jugador separado del saldo disponible; crupier se debita al resolver beneficio real.
- Créditos enteros: conversión racional configurable, truncado hacia abajo una vez; no fracción acumulada entre runs. Balance/tasa de prueba permanecen PROVISIONAL. Detalles/ejemplos APP-017 y H6_PLAN; IMPLEMENTED/VERIFIED V-038–040.

## D-056 — Migración H5 y entrada explícita a runs

- **Estado:** ACCEPTED, 2026-10-23. Respuesta «Apruebo APP-018».
- Mesa v1/v2 conservada como heredada sin inventar run/créditos. Inicio nuevo entre manos/GAME OVER exige confirmar abandono de fichas heredadas sin conversión; preservar copia y perfil permanente. Nueva run con capital configurado, sin regalos de órganos. Reanudación APP-007 se mantiene para sesión completa.
- Pantalla exterior y resumen con inicio/taller; acceso H4 entre manos conservado. Sin pérdida de créditos ni restauración de órganos perdidos. Detalles APP-018; IMPLEMENTED/VERIFIED V-039/040, copias y migración comprobadas con perfiles aislados.

## D-057 — Oferta ×2 con robo obligatorio

- **Estado:** ACCEPTED, 2026-10-23. Respuesta «Apruebo APP-019».
- Primera llegada al turno libre con total 15–19 duro/blando, una evaluación/oferta por mano; probabilidad configurable provisional 25%, RNG independiente. Aceptar obliga a robar una carta inmediatamente; rechazar gratis, sin nueva oferta. Victoria final ordinaria paga beneficio ×2 con cap; derrota apuesta normal, PUSH 0. Natural sin oferta conserva 3:2; 21 de tres o más cartas puede ganar ×2.
- Órganos mantienen riesgo/cooldown/PUSH. Ojo permitido fuera del tramo aceptar→robo; ninguna manipulación de cartas ni créditos directos. Sorteo/decisión/robo guardados sin repetir al reabrir. Detalles APP-019; IMPLEMENTED/VERIFIED V-038–040, incluyendo cuatro procesos separados.
- Sustituye la propuesta de frecuencia/umbral y condiciones de D-022 para H6; no adopta el 45% de carta favorable ni cálculo de probabilidad basado en cartas ocultas. D-021 conserva pago desde reserva.

## D-058 — Reorganización H7–H12 e inicio independiente del World Hub

- **Estado:** ACCEPTED, 2026-10-24, master adjunto y petición «Antes de cerrar h6, vamos ahcer una ligera reorganizacion», reiterados con contenido idéntico.
- H0–H6 conservan historia/estados. H7 World Hub; H8 Encounter Engine; H9 modos; H10 cuatro crupieres definitivos Casino 01; H11 progresión/expansión; H12 pulido/móvil. Sustituye planificación futura D-038 sin borrar IDs ni decisiones.
- Interpretación registrada inicialmente por el agente: auditoría/reorganización e implementación H7-A–E. **Autorización de ejecución inmediata SUPERSEDED por aclaración D-062**; la reorganización y el diseño futuro se conservan. No continuar H7 antes del cierre H6 y autorización correspondiente. H8/H9 solo planificación ahora; no implementar todos los hitos. H6 conserva READY_FOR_REVIEW y APP-020 PENDING; este encargo no aprueba cerrarlo.
- No existe H7 Encounter Engine ni H6.5 en fuentes previas; roadmap real y equivalencias en docs/ROADMAP_MIGRATION.md. Ejecución H7 aún en auditoría, no VERIFIED por aprobación de alcance.

## D-059 — Navegación, propiedad y desbloqueos definitivos H7

- **Estado:** ACCEPTED, 2026-10-24; bloque «DECISIONES DEFINITIVAS DE PERSISTENCIA Y NAVEGACIÓN» y principio aprobado del master.
- Fuera de run activa, app → mapa 3D low-poly. Taller y Casino 01 gratis desde inicio. Taller reutiliza compra/inventario/maniquí; no inicia run. Casino 01 inicia exactamente una run H6 con equipo preparado e introducción. Al acabar por derrota/extracción/jefe: resultado → mapa, sin nueva run automática.
- Órganos comprados persistentes, solo desaparecen por pérdida efectiva aprobada; fin/run/mapa no consumen ni duplican piezas, no restauran pérdidas. Conserva créditos/inventario H3–H6. APP-007/018 siguen reanudando una run activa; El Collar tendrá excepción futura D-061, no aplicable a H7.
- Ubicaciones: pago único en créditos permanentes, desbloqueo persistente y descuento atómicos/idempotentes; jamás fichas temporales ni segundo cobro. Costes configurables pero precios/contenidos definitivos OPEN. No vender/desbloquear destinos sin contenido; producción informa y fixtures aislados prueban la transacción con valores PROVISIONAL.
- **Aplicación futura según D-062:** estas reglas no activan H7 ni sustituyen ahora la navegación H6 en F5. El prototipo se conserva aislado.
- Estos acuerdos explícitos sustituyen las frases antiguas del mismo adjunto que aún llaman propuestas a permanencia, retorno y pago único. No volver a preguntarlos. Cuando se autorice integrar H7, sustituirá solo UX de inicio/resumen de D-056 en la aplicación principal; conserva migración y economía, y demos H6 históricas.

## D-060 — Principios aceptados del futuro Encounter Engine

- **Estado:** ACCEPTED como diseño futuro, 2026-10-24; no implementado en H7.
- Blackjack tradicional autoritativo, sin manipulación oculta ni nuevas reglas split/double/insurance. Cada encuentro declara objetivo; bancarrota deja de ser universal solo al introducir modos aprobados en H8/H9. Saldo, objetivo, presión y fase separados; presión universal no equivale a HP y no exige llenarla para ganar.
- Fases/habilidades/ofertas configurables, efectos anunciados; manos decisivas opcionales con consecuencias claras para victoria/derrota/PUSH/rechazo/reaparición. Economía y órgano se resuelven una vez antes de animación, sin créditos por mano ni segundo motor/inventario. Presión no crea créditos.
- Fórmula/umbrales/consumos de presión, habilidades, costes y consecuencias específicas OPEN. Bancarrota migrada conserva H6 primero. Nuevos modos se aíslan como prototipos; no asignarlos automáticamente al Casino 01. Plan docs/ENCOUNTERS_PLAN.md; H8 requiere aceptación previa H7.

## D-061 — El Collar: reglas futuras aprobadas

- **Estado:** ACCEPTED, 2026-10-24, apartado 18 del master; implementación H9 no iniciada.
- Primer modo alternativo completo tras bancarrota. Jugador conserva fichas de run, crupier recibe igual capital. 60 s desde primer reparto; tiempo activo incluye animaciones/reparto/decisiones/X-RAY/apuestas/transiciones, pausa explícita lo detiene. Mayor saldo gana al cero; igualdad muerte súbita, quiebra anticipada termina.
- Cada decisión legal de pedir/plantarse dispone de 5 s y auto-plantarse, nunca auto-pedir/habilidad. Apuestas rápidas configurables; 2 s tras mano completa autorreparte última apuesta válida o mínimo, sin órgano automático. Excepción futura al flujo manual H1/H6, no aplicada fuera del modo.
- Resultado lógico confirmado antes del límite cuenta aunque falte animar. Mano indeterminada se cancela: devolver compromiso de fichas/órgano, sin cooldown/ganancia/pérdida/PUSH. Atomicidad impide cancelar un resultado confirmado o resolver después del fin.
- Empate final: sin reloj global, conserva 5 s, apuesta fija especial configurable, mayor que mínimo si financiable y ajustada a fondos; PUSH repite. Órganos voluntarios con reglas habituales y PUSH 50/50; X-RAY real no detiene reloj.
- Abandonar, incluido cerrar la app durante el duelo, implica derrota al regresar; sin créditos nuevos, conserva previos/pérdidas confirmadas. Pausa explícita no es abandono. Excepción específica futura a APP-007/D-056, no cambia reanudación H6/H7; interrupciones móviles y compromiso no liquidado al abandonar requieren detalle técnico antes de implementarlo.
- Victoria integra siguiente rival/extracción H6; derrota termina run. No asignarlo todavía a crupier definitivo. Collar/temporizador físico, saldos/ventaja, alarmas/luz/cámara sin gore ni pausas injustas. Balance de apuesta especial y efectos de presión siguen OPEN. Matriz y límites en docs/ENCOUNTERS_PLAN.md.

## D-062 — Corrección de alcance: preparar el cierre de H6 sin avanzar de hito

- **Estado:** SUPERSEDED en la restricción temporal por D-063/064; historial conservado. Original ACCEPTED, 2026-10-24, instrucción directa del propietario: «El objetivo dle prompt anterior no era que pases de hito is no trbajar en todo lo necesario antes de cerrar el hito actual y concretar dudas».
- H6 es el único hito activo, todavía sin aceptación APP-020. Completar su preparación, comprobaciones necesarias y aclaraciones; no interpretar el master como permiso vigente para continuar H7/H8.
- Sustituye la interpretación de autorización inmediata H7 registrada en D-058. Se conserva la reorganización H7–H12 y los diseños futuros D-059–061; aceptar sus reglas no acredita implementación ni cierre.
- Trabajo anticipado H7 existente se conserva como prototipo separado, no se presenta como parte aceptada de H6 ni se borra. Elección técnica reversible para cumplir alcance: F5 vuelve a casino_table; world_hub.tscn directo usa perfil de prueba, sin migrar el perfil normal. Extensiones optativas conservan compatibilidad con H6 y guardados ya producidos.
- Reabrir H5-T07 (ID heredado de H6) solo para verificar el arranque/restauración y consistencia documental. Reutilizar evidencia válida; no repetir todas las suites ni preguntar APP-017/018/019, gratuidad/permanencia de órganos o reglas futuras ya aprobadas.
- Identificar dudas realmente pendientes de H6 frente a balance final/contenido futuro. No inventar presión, ofertas, costes, modos o crupieres finales. APP-020 sigue pendiente: esta aclaración no aprueba cerrar H6 ni autoriza un nuevo commit.

## D-063 — Aceptación y cierre de H6

- **Estado:** ACCEPTED, 2026-10-24. Respuesta literal: «Acepto todo lo de h6, peudes cerrarlo. empezamos/retomamos h7».
- Acepta la entrega APP-020 y autoriza cerrar H6: diez tareas H5-T01–10 DONE (IDs heredados), H6 COMPLETED. Evidencia V-037–041 y V-045/046 permanece vigente; fuentes idénticas al manifiesto final al registrar el cierre, sin repetir suites por rutina.
- El balance provisional, variantes de H5 y límites de dispositivo físico siguen declarados, no se convierten en balance/arte/dispositivo definitivos. El mismo mensaje autoriza H7 por separado, concretado en D-064.
- No autoriza commits, remotos ni publicación; H0–H5 mantienen sus cierres.

## D-064 — Reanudación explícita y alcance completo de H7 World Hub

- **Estado:** ACCEPTED, 2026-10-24, encargo H7 y mensaje de D-063. Sustituye la suspensión temporal D-062; H7 único hito activo, H8/H9 no autorizados.
- Reutilizar prototipo y sistemas H0–H6. Mapa 3D industrial PS1 con edificios/iconos seleccionables por ratón/tacto, panel compacto con nombre/descripcion/estado/créditos/acción. Seleccionar Casino 01 muestra información; pulsar INICIAR RUN confirma una sola run con equipo preparado e introducción. Sustituye el acceso directo por icono del prototipo, no las reglas H6.
- Taller/Casino 01 disponibles desde inicio; taller prepara cuerpo sin iniciar run. Resultado de cualquier fin → VOLVER AL MAPA, sin nueva run automática. Inventario/créditos/desbloqueos persistentes, pérdidas reales conservadas. D-059/APP-007/018 siguen vigentes, incluida reanudación de run activa.
- Cámara elevada y enfoque suave, transiciones breves y estados de navegación derivados del controlador/modelos existentes. No otro motor, inventario ni servicios vacíos. Ajustes visuales concretos son PROPOSED para revisión artística de entrega.
- Compra única de ubicaciones en créditos. Precios/nombres/edificios/cantidad final futuros PROPOSED; valores DEV configurables y explícitos. Se conserva D-059: no cobrar por contenido inexistente; pruebas de pago usan destino taller ya implementado y perfil aislado. No nuevos casinos/mecánicas.
- Completar fases A–F, veinte comprobaciones funcionales y diez recorridos H7-01–10; actualizar evidencia por unidad. No declarar H7 COMPLETED ni iniciar H8 sin aceptación expresa posterior.

**Evidencia de ejecución D-064, 2026-10-25:** implementación/verificación V-048, guía H7_REVIEW y auditoría V-049. F5 WorldHub; no basta la regla ACCEPTED para cerrar la entrega. APP-021 quedó pendiente al entregar y recibió posteriormente aceptación expresa D-065. H8 sin iniciar.

## D-065 — Aceptación y cierre de H7 World Hub

- **Estado:** ACCEPTED, 2026-10-25. Respuesta literal: «Apruebo APP-021: acepto y cierro H7; H8 sin iniciar».
- APP-021 APPROVED: aceptación de la entrega funcional y visual descrita en H7_REVIEW. H7 COMPLETED, cinco tareas H7-T06–10 DONE. H0–H6 conservan sus cierres; H8–H12 permanecen NOT_STARTED.
- Evidencia V-048/049 conservada: 393 comprobaciones renderizadas finales, 419 headless incrementales diferenciadas, cinco ventanas, siete procesos y 28 capturas. No se atribuyen ejecuciones manuales específicas adicionales a esta respuesta ni se repiten suites por modificar únicamente documentación.
- No cambia el alcance: sectores sin contenido no se venden, pago único probado con acceso DEV al taller existente; precios/nombres/contenidos definitivos y móvil físico siguen futuros. La aceptación de esta entrega no aprueba esos valores futuros ni altera reglas H6.
- V-050 registra el cierre documental y la integridad de la entrega. No queda trabajo parcial ni pendiente de aceptación H7. No autoriza H8, otro commit, remote/push ni publicación.

## D-066 — Autorización de H8 Encounter Engine

- **Estado:** ACCEPTED, 2026-10-25, encargo «H8: ENCOUNTER ENGINE» recibido tras APP-021. Autoriza fases A–F, no cierre ni H9.
- Núcleo blackjack único y economía separada del objetivo; BANKRUPTCY migra H6 exactamente. RunSession recibe resultado normalizado; presentación observa hechos confirmados. H7 mapa/taller/casino/finales y reanudación APP-007 se conservan.
- Presión universal separada de HP/fichas/objetivo; límites, fuentes, umbrales/consumos configurables. Fases/habilidades/ofertas modulares y anunciadas; manos decisivas opcionales, sin órgano automático ni manipulación oculta del mazo.
- Autoriza perfiles DEV aislados: presión manual y umbral, dos fases, habilidad sin efecto económico/cartas, oferta de recursos de prueba sin consecuencias permanentes. Valores/fórmulas/costes/consecuencias definitivos siguen PROPOSED/OPEN (Q-H8-02/03). No volver a preguntar por ese permiso de prueba ni inventar reglas finales.
- Preparar transacción de mano activa/confirmada/aplicada/cancelada antes de confirmación, idempotencia y persistencia, sin temporizador El Collar ni abandono gratuito. H8 no implementa los modos H9.
- Validación automática46 criterios, diez recorridos H8-01–10 y documentación; detenerse para aprobación de entrega. Arquitectura adaptada en docs/H8_PLAN.md, distinta de evidencia de implementación.

**Evidencia posterior D-066, 2026-10-25:** H8-T07–12 VERIFIED, V-051–056;11216 headless y364 renderizadas en integración final. H8 READY_FOR_REVIEW, APP-022 PENDING. Esta ejecución no aprueba fórmula/umbrales/efectos/habilidades/ofertas definitivas ni modos H9; esas decisiones siguen PROPOSED/OPEN. Guía H8_REVIEW y configuración H8_PLAN. No cierre implícito ni avance a H9.

## D-067 — Especificación definitiva y ampliación de H8

- **Estado:** ACCEPTED,2026-10-25. Encargo «H8: COMPLETAR ENCOUNTER ENGINE», adjunto a41b9156-146b-465b-9296-fe62884dcb0a. Autoriza completar infraestructura H8, no cierre ni H9/H10.
- Sustituye la provisionalidad de D-066 sobre presión: universal0–100/inicial0, victoria10/natural ganador20, segunda victoria+5/tercera y posteriores+10; derrota−10 reinicia racha; PUSH0 conserva racha. Órganos/apuesta/créditos sin presión adicional. Actualización única tras liquidación lógica.
- Umbrales específicos ocultos hasta presentación real, efectos únicos/repetibles/reversibles, rearme bajo umbral, cola ascendente por valor y prioridad configurada, revalidación entre manos; cancelar no consume, final cancela pendientes, sin recursión infinita.
- Fases/habilidades/ofertas son listas finitas sin máximo mecánico. Condiciones AND/OR con hechos puntuales de la resolución y estado persistente. Transiciones explícitas de retorno, prioridad numérica mayor y orden de configuración, máximo una por resolución. No restaurar recursos ni alterar resultados previos.
- Ofertas opcionales por defecto, validez/repetición/caducidad/prioridad y consecuencias anunciadas. PUSH decisivo devuelve apuesta y deja su objetivo sin resolver por defecto. Insolvencia depende de objetivo y acciones legítimas, manteniendo solvencia real.
- Orden: liquidar→órganos/rachas/presión→final→eventos presión→ofertas/decisiones→final→arbitraje de una transición→presentación→apuestas seguras. Barra0–100 junto al rival, delta, reacción/marcas descubiertas y movimiento reducido. No H9/H10.
- El Collar futuro:60segundos reales incluyen animaciones, aclaración que sustituye cualquier exclusión anterior de animaciones en D-061/planes; no implementar temporizador ni inventar interrupciones en H8.
- D-066 se conserva como autorización/evidencia histórica; sus limitaciones de prototipo quedan sustituidas por este alcance. APP-022 CHANGES_REQUESTED. No implica fórmulas específicas de crupieres, costes/recompensas definitivas o aceptación de entrega.

**Ejecución posterior de D-067,2026-10-26:** contratos generales implementados/verificados en T13–18, V-057–063; auditoría V-064. H8 READY_FOR_REVIEW, APP-023 pendiente. Esto acredita ejecución, no aceptación de entrega ni cierre, y no autoriza H9/H10. Q-H8-02 resuelta; contenido específico Q-H8-03 permanece abierto.

## D-068 — Aceptación y cierre de H8, H9 sin iniciar

- **Estado:** ACCEPTED, 2026-10-26. Respuesta a APP-023.
- **Respuesta literal:** «oka, confirmo. auqnue recuerda que los tests los puedes ejecutar tu mismo. Cierra h8 y dej ah9 sin iniciar».
- **Decisión:** acepta la entrega ampliada D-067 y autoriza cerrar H8. H8-T07–18 pasan a DONE; H8 COMPLETED. H9–H12 permanecen NOT_STARTED, sin autorización de implementación.
- **Verificación y responsabilidad:** pruebas técnicas ejecutadas por el agente, V-063 (11419 headless/405 renderizadas, cero fallos finales) y auditoría V-064. El recordatorio no requiere otra aprobación ni atribuye pruebas manuales/dispositivo físico al usuario. Se comprueba integridad del código aceptado; cierre documental V-065.
- **Límites:** no fija balance/contenidos particulares pendientes ni autoriza H9/H10, commit, remoto o publicación. APP-022 CHANGES_REQUESTED sigue histórico; APP-023 APPROVED. No quedan tareas ni confirmaciones del alcance H8 pendientes.

## D-069 — Autorización y reglas de H9 Encounter Families

- **Estado:** ACCEPTED,2026-10-26. Encargo «H9: ENCOUNTER FAMILIES», adjunto74d9e215-a803-429c-880c-90588a44353a. Autoriza siete familias completas, pruebas/docs; no H10–H12 ni cierre automático.
- Conserva H8 aceptado, blackjack, monedas separadas, liquidación única y pipeline. Configuración explícita y validada, sin personajes/balance definitivo ni recursos inventados. Ejemplos de pruebas son fixtures, no balance de producción.
- Forced Wager: escalones obligatorios del jugador y objetivo económico; WIN/LOSS completan, PUSH repite; órgano/fallback solo explícitos. Sustituye la propuesta de forzar un implante del rival.
- Price of Freedom: precio y saldo declarado, PAGAR Y SALIR voluntario/atómico, seguir jugando permitido; sin convertir órganos implícitamente. Hand Countdown: meta económica, WIN/LOSS/PUSH consumen, cancelación no; última mano puede ganar, modificadores explícitos.
- Dismantlement: componentes únicos/dependencias/estados; ganar decisiva extrae, LOSS reintenta por defecto/PUSH conserva oportunidad; solo recompensas declaradas. Last Organ: órgano crítico del jugador; WIN decisivo conserva/gana, LOSS elimina/pierde, PUSH no produce terminal y deja objetivo disponible. Sustituye órganos vitales del rival; no aplicar lotería del Collar a su PUSH decisivo.
- Collar:60s reales desde primer compromiso,5s/auto-STAND,2s/autorreparto legal, timeout distingue resuelto/cancelado con devolución, empate muerte súbita configurable, pausa real y abandono derrota; órgano50/50 único en PUSH y sin sorteo al cancelar. Saldo de encuentro separado de créditos persistentes; D-061 conserva saldo real de run y rival igualado. Pendiente detalle móvil/abandono APP-025.
- Cobertura de pago Bankruptcy debe reconciliarse con límite por reserva ya aprobado D-055; APP-024 concreta si se conserva el máximo legal limitado o se sustituye por cobertura íntegra. No cambiar silenciosamente economía mientras se resuelve.
- Q-H9-01 pasa a parcialmente resuelta: reglas generales aceptadas; parametrización/contenido final H10 no elegidos. Q-H9-02 conserva solo detalles APP-025/valores configurables, sin reabrir60/5/2 ni órgano50/50.

## D-070 — Cobertura máxima limitada por reserva en H9

- **Estado:** ACCEPTED,2026-10-26, APP-024. Respuesta: «Conservar el tope por reserva».
- Mantener D-055: máximo pago legal limitado a reserva, natural3:2/×2 hasta ese límite; residual igual a reserva válido. Mostrar/verificar cobertura antes de compromiso. No cambiar economía ni inventar final residual nuevo. No implementar split/double inexistentes.

## D-071 — Pausa y abandono de El Collar

- **Estado:** ACCEPTED,2026-10-26, APP-025. Respuesta: «Apruebo APP-025».
- Pausa manual o segundo plano/perder foco congela ambos relojes; regreso al mismo proceso exige REANUDAR. Animaciones/ajustes normales no son pausa.
- Cerrar proceso después del primer reparto, incluso pausado, supone derrota al reabrir. Antes de ese reparto no se inició el duelo.
- Mano indeterminada al abandonar: liberar fichas/órgano sin sorteo, derrota de run sin extracción. Resultado confirmado conserva exactamente su pago/pérdida; no pérdida adicional de órgano. Operación durable/idempotente. No modifica reanudación de familias ordinarias.

## D-072 — Last Organ: decisiva con órgano crítico en cooldown

ACCEPTED,2026-10-27, APP-026. El usuario aprueba «Permitir decisiva en cooldown, sin habilidad (recomendado)». La misma unidad crítica puede comprometerse en la decisiva de Last Organ aunque una victoria previa la haya dejado en cooldown. No habilita su habilidad ni reinicia el cooldown. WIN conserva; LOSS elimina una vez; PUSH conserva sin sorteo y mantiene cooldown si lo tenía. Cancelar antes de resultado también conserva el estado anterior. Las manos normales mantienen elegibilidad y cooldown existentes. No implica implementación/verificación ni cierre H9; no H10.

## D-073 — Aceptación y cierre de H9

- **Estado:** ACCEPTED, 2026-10-29. Respuesta literal: «Aprueba todo H9 y haz el hito 10 el prompt es:».
- APP-027 APPROVED: acepta las siete familias y su integración; nueve tareas DONE/H9 COMPLETED. Evidencia V-074/075/076 conservada. No implica nuevos resultados de pruebas ni validación física móvil.
- Autoriza H10 por separado mediante el prompt adjunto, D-074. No autoriza commit, remote ni publicación.

## D-074 — Autorización de H10 Casino 01

- **Estado:** ACCEPTED, 2026-10-29. Prompt maestro adjunto «ORGAN BLACKJACK — H10: CASINO 01», etapas A–H.
- Cuatro encuentros de contenido configurable: Celador/Bankruptcy, Recaudador/Forced Wager, Carnicero/Dismantlement y Cirujano/Last Organ. Sus diseños y balance faltante son propuestas iniciales explícitas; cifras provisionales autorizadas, sin convertirlas en balance definitivo.
- Integrar run, economía, órganos, presión/fases/habilidades/ofertas, hub/taller, persistencia/progreso/recompensas, presentación/narrativa/audio, móvil en ventanas, pruebas y documentación. Conservar reglas superiores H0–H9, mazo real, única contabilidad y UID.
- Fichas de run y créditos permanentes siguen separados pese al uso coloquial de «créditos» en el prompt. PUSH decisivo Last Organ conserva excepción APP-026; los demás siguen50/50. No nuevo órgano, familia, casino futuro, H11/H12 ni publicación.
- APP-028/029/030 concretan selección crítica, recompensas y conflicto PS1/PS2; no suspender trabajo independiente. Aprobación H10 requiere entrega posterior revisable, no se infiere de este encargo.

## D-075 — Selección crítica del Cirujano H10

- **Estado:** ACCEPTED,2026-10-29, APP-028. «Ojo especial equipado (recomendado)».
- Al continuar al jefe se enlaza el ojo especial equipado por ID real; cooldown anterior se libera mediante ciclo existente. Sin ojo apto no se inicia el jefe; extracción disponible, requisito visible. No básico apostable, regalo ni reposición. Al reanudar jefe no se vuelve a elegir otra unidad.

## D-076 — Primera victoria de Casino 01

- **Estado:** ACCEPTED,2026-10-29, APP-029. «Bonus inicial de 75 créditos (recomendado)».
- Bonus75 créditos permanentes exclusivamente primera victoria del jefe, configuración BALANCE PROVISIONAL. Extracción neta H6 intacta; rivales1–3 y victorias posteriores sin extras. Marca de completado permanente, recibo único/guardado sin repetición. No órganos gratuitos ni casinos futuros.

## D-077 — Evolución visual H10 hacia PS2

- **Estado:** ACCEPTED,2026-10-29, APP-030. «Evolución hacia PS2 (recomendado)».
- Sustituye solo el objetivo PS1 estricto de D-039 para Casino01 H10: evolución PS2 low-poly conservando escenario/cirujano aceptados como base, cuatro siluetas, legibilidad y materiales compactos. Renderer Mobile/D3D12 intacto. D-039 conserva sus demás reglas e historial; esto aprueba dirección, no entrega artística aún inexistente.

**Ejecución posterior de D-074–077,2026-10-30:** IMPLEMENTED/VERIFIED, V-080/081/082; H10 READY_FOR_REVIEW. La entrega ya existe en código y recursos, con límites en docs/milestones/H10_CASINO_01.md. Esta anotación técnica no atribuyó aceptación. La respuesta posterior «CIERRA H10» aprueba APP-031 y se registra por separado en D-078.

## D-078 — Aceptación y cierre de H10 Casino 01

- **Estado:** ACCEPTED,2026-10-30. Respuesta literal del usuario: «CIERRA H10».
- APP-031 APPROVED: acepta la entrega de cuatro encuentros, jefe/órgano real, extracción/bonus único, persistencia y presentación; H10 COMPLETED y H10-T01–05 DONE.
- Conserva los límites declarados: balance y mezcla provisionales aceptados dentro del alcance, anatomía H5 compartida, sin prueba móvil física ni escucha crítica/exportación atribuida. No convierte esos límites en pruebas ejecutadas.
- Evidencia V-080/081/082 vigente; cierre documental e integridad V-083 sin nuevo código ni repetición de suites. No autoriza H11/H12, commit, remoto, publicación ni automatización.

## D-079 — Autorización de H11 World Expansion

- **Estado:** ACCEPTED,2026-10-30. Prompt maestro adjunto42a58e90-acd5-49ac-8e41-cf8455bf040f, «ORGAN BLACKJACK — H11: WORLD EXPANSION», etapas A–I.
- Expandir mapa modular y persistente con Casino02 The Debt Factory, Casino03 The Red Market y Casino04 The Black Chapel, cuatro encuentros cada uno, reutilizando siete familias/run/economía/Workshop. Parámetros iniciales razonables identificados como provisionales; no probabilidades manipuladas ni motores paralelos.
- Tipos/escenas/requisitos AND/OR, compras permanentes, progreso/recompensas únicas, compatibilidad, narrativa/arte/UI/audio y regresión H0–H10. No órganos especiales nuevos sin especificación; aclaración de alcance orgánico heredado APP-033 y propuesta de rutas/premios APP-032.
- H0–H10 aceptados, sin repetir sus aprobaciones. No H12, commit, publicación ni cambios de renderer. No acredita implementación/verificación ni cierre H11.

## D-080 — Rutas y primeras recompensas H11

ACCEPTED,2026-10-30, APP-032. Respuesta «Cadena propuesta (recomendado)». Casino02 requiere completar01 y pagar75 créditos;03 completar02 y pagar150;04 completar03 y pagar250. Compras únicas/permanentes, libre regreso a casinos desbloqueados. Primeros jefes02/03/04 conceden100/150/200 créditos además de extracción H6; posteriores victorias solo extracción. Casino01 conserva75. Balance provisional configurable, sin duplicados ni desbloqueo automático gratuito.

## D-081 — H11 con catálogo orgánico actual

ACCEPTED,2026-10-30, APP-033. Respuesta «Catálogo actual (recomendado)». Expansión con premios de créditos/progreso, sin regalar órganos ni crear RARE/UNIQUE. Se mantienen y verifican descubrimiento/compra/propiedad/equipo/pérdida, descuento COMMON/RARE y bloqueo normal UNIQUE. H6-T03/04/05 heredadas de H11 se ajustan con trazabilidad a integración/pruebas; nuevos tipos/fuentes/adquisición especial siguen OPEN para diseño posterior. No se cambia catálogo, precios, cooldown ni reglas superiores D-012/H4.

**Ejecución de D-079/080/081,2026-10-30:** H11 IMPLEMENTED/VERIFIED, V-084–087; guardado10 y ampliación de recursos/adaptadores existentes, sin nuevos motores ni renderer. APP-034 quedó PENDING para aceptar entrega/cerrar. Esta evidencia técnica no constituyó aceptación; la respuesta posterior del 2026-11-01 se registra en D-082.

## D-082 — Aceptación y cierre de H11 World Expansion

- **Estado:** ACCEPTED, 2026-11-01, Europe/Madrid. APP-034 APPROVED. Respuesta literal: «Si, cerreamos h11».
- **Decisión:** aceptar la entrega revisable H11 y cerrar el hito. H11 pasa de READY_FOR_REVIEW a COMPLETED; H6-T02–05 y H11-T01–03 pasan a DONE. H6-T01 ya estaba DONE: ocho tareas completadas.
- **Alcance aceptado:** cinco destinos, tres casinos y doce rivales adicionales, siete familias reutilizadas, progresión/recompensas/guardado y catálogo orgánico según D-080/081; presentación y balance/audio provisionales documentados. Conserva anatomía compartida y límites de escucha crítica, móvil físico y exportación; no declara balance ni assets definitivos ni pruebas manuales adicionales del usuario.
- **Evidencia:** V-084–089 vigente; 71763 comprobaciones headless y 1447 D3D12, cero fallos finales. Cierre documental e integridad V-090 sin nuevos cambios de código ni repetición de suites. H12 NOT_STARTED; no autoriza commit, remoto, publicación ni automatización.

## D-083 — Autorización de H12 Polish, Optimization & Release

- **Estado:** ACCEPTED, 2026-11-01, Europe/Madrid. Encargo «Revisa el proyecto… haz el hito 12» y prompt maestro adjunto 68c66466-9d51-474c-a006-30837c345adb.
- Auditoría H0–H11, corrección, pulido UX/audiovisual/accesibilidad, onboarding, persistencia, simulación, optimización medida, preparación Android/iOS y tiendas, QA e informe de gates A/B/C. Objetivo v1.0 RC; no acredita conseguirlo.
- Conservar reglas, mazo, catálogo, familias, casinos, economía y renderer. «Créditos» del prompt mantiene la distinción D-055 entre fichas temporales y créditos permanentes; conservar excepciones de PUSH y Collar aprobadas. No redondeos ocultos.
- Publicación, firma con credenciales, objetivos/dispositivos finales, cambios relevantes de balance y aceptación artística siguen requiriendo datos/decisiones concretos. No inventar recursos, métricas, builds, pruebas móviles ni cierre. No commit, remoto ni telemetría autorizados.

## D-084 — Excepción audiovisual de v1.0 e icono H12

- **Estado:** ACCEPTED, registrada el2026-11-06, Europe/Madrid. APP-035 APPROVED. Respuesta literal: «Apruebo APP-035: recursos actuales e icono para v1.0».
- **Decisión:** conservar las cuatro salas, dieciséis apariencias, cartas/órganos/atlas/ilustración, animaciones y audio sintetizado actuales como excepción audiovisual explícita de v1.0; aceptar el nuevo icono y sus variantes propuestas. Concreta H7-T01–05 heredadas en H12: preservar/pulir el contenido existente en lugar de exigir escenarios o personajes adicionales, de acuerdo con D-083.
- **Límites:** no reclasifica automáticamente cada recurso como FINAL, no acredita escucha crítica, pruebas de launcher/dispositivo o rendimiento móvil; siguen registrados por plataforma. No aprueba balance final, mínimos comerciales, candidato RC, cierre H12, publicación, firma con credenciales, commit o remoto.
- **Evidencia de implementación separada:** V-094/095, inventario y revisión de fuentes/capturas. La aceptación permite consolidar la unidad artística ya implementada sin repetir regresión no afectada. La matriz móvil Q-H8-01 permanece pendiente de equipos.


## D-086 ? Reglas del Duelo APP-036

ACCEPTED,2026-11-11. Respuesta literal: ?Apruebo APP-036: propuesta A?. Acepta propuesta A completa en docs/v2/COMPETITIVE_BLACKJACK_RULES.md: banca sin tope con neto contable,100temporales,10rondas,apuestas pares10?40,preparaci?n30 aparte,muerte s?bita m?ximo20adicionales,insolvencia,orden alterno/visibilidad y reanudaci?n. Campa?a conserva reglas. No ejecuci?n ni cierre impl?citos.

## D-087 ? ?rganos del Duelo APP-037

ACCEPTED,2026-11-11. ?Apruebo APP-037: PUSH conserva en Duelo?. Contrato completo docs/v2/ECONOMY_AND_ORGANS.md: ?rgano opcional real equipado, WIN cooldown hasta fin, LOSS permanente, PUSH/cancelaci?n conserva, b?sicos gratuitos sin habilidad/apuesta, consulta separada. Reglas de campa?a intactas. No ejecuci?n impl?cita.

## D-088 ? Ocho cartas APP-038

ACCEPTED,2026-11-11. ?Apruebo APP-038: cat?logo propuesto?. Cat?logo/costes/ventanas/consumo/prioridad/defensas en docs/v2/SPECIAL_CARDS_DESIGN.md, tres cartas/dos copias, preparaci?n30, secreto persistente y SECOND CHANCE sobre intenci?n sin ejecutar. No sustituir silenciosamente estos efectos. No ejecuci?n impl?cita.


## D-089 ? APP-039, contrato v2 aprobado

ACCEPTED,2026-11-11. ?Apruebo APP-039: tutoriales separados y cl?sicos conservados?. Aprueba la propuesta completa y casos de docs/v2/CAMPAIGN_REWORK.md. Conserva campa?a, guardados e historial; no cierre ni ejecuci?n impl?citos.


## D-090 ? APP-040, contrato v2 aprobado

ACCEPTED,2026-11-11. ?Apruebo APP-040: paridad de ojo?. Aprueba la propuesta completa y casos de docs/v2/BOT_ARCHITECTURE.md. Conserva campa?a, guardados e historial; no cierre ni ejecuci?n impl?citos.

## D-091 — Subida del proyecto a GitHub

- **Estado:** ACCEPTED, 2026-12-26, Europe/Madrid. Encargo literal: «Sube este juego a mi perfil de github».
- **Alcance:** INF-T01; conservar el historial, crear el commit necesario con el estado actual y configurar/subir a un repositorio de la cuenta del usuario. La autorización amplía para esta tarea las restricciones históricas de D-015; no requiere repetir la aprobación del commit o del push.
- **Destino:** `alejandrodapenasanz/organ-black-jack`, público. APP-041 APPROVED el 2026-12-26, respuesta literal «Público — aprobar APP-041». [Plan y verificación](docs/GITHUB_UPLOAD.md).
- **Límites:** no cierre de hitos, cambios de gameplay, publicación en tiendas, firma de builds, licencia nueva ni automatizaciones. V2 se preserva como trabajo en curso; H12 mantiene los requisitos móviles pendientes.

**Ejecución D-091, 2026-12-26:** IMPLEMENTED/VERIFIED, INF-T01 DONE. Repositorio público creado, origin/master configurados, instantánea48c4b2c subida y724archivos/204UID cotejados con el árbol remoto; historial inicial preservado. Godot4.7.2 importa la copia sin caché y24130comprobaciones headless pasan, V-100. No acredita cierre de V2/H12 ni entrega móvil.

## D-092 — V3: terror con vida y órganos

ACCEPTED 2026-12-26 por encargo del propietario: vida con pérdida por uso y por órgano apostado perdido (valores elegidos por el agente por indicación expresa), órganos cerebro/ojo/pulmón/corazón/mano, barra inferior estilo cartas con corazón de vida, estilo terror, contador de tensión eliminado de la interfaz (solo interno), botín del rival vendible en la tienda para reponer o mejorar (cibernético, abisal). Poderes de cada órgano, rivales y precios propuestos por el agente, PROVISIONALES, pendientes de revisión. Implementado como modo nuevo sobre el núcleo existente; el modo clásico se conserva sin borrarse.

## D-093 — V3: duelo 1v1 de 21 en lugar de banca

ACCEPTED 2026-12-26: el propietario elige la opción A («a») entre A) duelo de 21 con carta secreta, B) mantener banca y C) dos jugadores contra banca común. Sustituye la banca S17 de D-092. Vida del rival (100), IA y parámetros por rival propuestos por el agente, PROVISIONALES. También a petición del propietario: escenario 3D a pantalla completa.

## D-094 — V3: arenas compradas con dinero y tienda por arena

ACCEPTED 2026-12-28 por encargo del propietario: menú principal como edificios estilo arenas de Clash Royale, cambiar de arena cuesta dinero (obtenido vendiendo órganos), tienda con distintos tipos de órganos desbloqueados por arena, fuente Home Video de ALABARDA_CYBERPUNK_H1. Precios de arena, catálogo, pasivas y composición de rivales propuestos por el agente, PROVISIONALES. Sustituye el desbloqueo por victoria de D-092 y las tres calidades por cuatro familias.

## D-095 — V3: partida arcade, el órgano apostado es el poder

ACCEPTED 2026-12-29 por encargo del propietario («demasiado confuso, quiero hacerlo más arcade»): elegir órgano → reparto → ganar o perder la mano; si ganas, tu órgano vuelve a tu cuerpo y el del rival va a tu inventario (vender o implantar); si pierdes no recuperas nada. El propietario acepta la tabla de poderes propuesta («si»): el órgano apostado da su poder esa mano (ojo ve cartas, cerebro ve la carta secreta, mano cambia cartas, pulmón salva de pasarse, corazón todo o nada) y la familia sube su nivel. Mantiene la vida («así se ve más claro»): −25 por órgano perdido. Al terminar, VICTORIA o DERROTA con todo lo ganado y la experiencia en animaciones muy vistosas. Sustituye el coste de vida por uso de D-092. Valores de experiencia, niveles y créditos por nivel, conservar el botín también en la derrota y la rendición propuestos por el agente, PROVISIONALES.
