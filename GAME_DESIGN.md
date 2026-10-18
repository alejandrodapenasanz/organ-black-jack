# Diseño de Organ Blackjack

Actualización documental: 2026-10-18. Este documento contiene reglas y preguntas de diseño; el avance de implementación vive en [ROADMAP.md](ROADMAP.md) y la evidencia en [docs/VALIDATION.md](docs/VALIDATION.md).

## Significado de las etiquetas

`CONFIRMED`: decisión aprobada por el usuario. `PROPOSED`: opción del agente pendiente de aprobación. `IMPLEMENTED`: existe en el código. `VERIFIED`: comprobada en el alcance indicado. Las etiquetas se combinan: una regla confirmada no está necesariamente implementada; una solución técnica implementada no equivale a una elección explícita de producto del usuario.

## Visión y alcance

**CONFIRMED:** blackjack roguelike individual para Android/iOS, offline y sin multijugador. El jugador enfrenta crupieres, rivales y jefes. El objetivo visual es un entorno 3D con cámara fija, estilo oscuro, industrial, grimdark, retro, low-poly y pixelado; las referencias de tono son Buckshot Roulette, Balatro y Warhammer 40,000: Boltgun, sin suponer reutilización de sus assets.

**IMPLEMENTED + VERIFIED, Windows:** prototipo 2D provisional sobre un `CanvasLayer` en la escena `Node3D` existente. No hay todavía entorno 3D modelado, personajes, runs, órganos ni progresión. El prototipo se ejecuta localmente y no contiene servicios de red; esto no sustituye la prueba offline de una exportación móvil.

## Reglas de la mesa actual

| ID de regla | Regla | Etiquetas y alcance |
| --- | --- | --- |
| G-BJ-01 | Baraja estándar de 52 cartas, mezcla al iniciar partida y reparto alternado jugador/crupier sin reposición. Dos cartas por participante; segunda del crupier oculta hasta su turno o resolución. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T01/02/04. |
| G-BJ-02 | Números con valor nominal; J/Q/K valen 10; ases 1 u 11. Natural solo con dos cartas. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T01. |
| G-BJ-03 | Pedir o plantarse. Crupier pide hasta 16 y se planta con 17 o más, también blando. Exceso del jugador pierde inmediatamente; exceso del crupier gana el jugador; igualdad empata. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T02. |
| G-BJ-04 | Ambos naturales empatan; solo natural del crupier pierde el jugador; natural del jugador vence a 21 no natural. Victoria 1:1 y natural 3:2. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T02/03. |
| G-BJ-05 | Prototipo H1: inicio 100 fichas; apuesta mínima 10, máxima 40, siempre asequible y par. Se compromete hasta liquidación; empate devuelve apuesta; contabilidad entera y sin saldo negativo. | CONFIRMED, IMPLEMENTED, VERIFIED para H1. Los pares concretan el requisito de pago exacto 3:2. No fija límites de todos los casinos. H1-T03. |
| G-BJ-06 | Sin split, double down ni insurance en el alcance actual. | CONFIRMED, IMPLEMENTED, VERIFIED como exclusión del prototipo. |
| G-BJ-07 | Menos de 10 fichas tras resolver produce fin de partida. Nueva partida crea otro motor con 100 fichas y baraja nueva; no recupera la partida anterior. | Fin de partida: CONFIRMED, IMPLEMENTED, VERIFIED. Reinicio: IMPLEMENTED, VERIFIED; UX técnica del prototipo, no una regla de economía persistente. |
| G-BJ-08 | Se conserva la baraja entre manos; con menos de 24 cartas antes de empezar una mano se crea y mezcla una baraja completa. Nunca se mezcla a mitad de mano. | IMPLEMENTED, VERIFIED. Reserva técnica del prototipo, D-002; no atribuir el umbral al usuario. |
| G-BJ-09 | Un 21 obtenido al pedir cede automáticamente el turno al crupier; no convierte un 21 de tres cartas en natural. | IMPLEMENTED, VERIFIED. Comportamiento actual a conservar salvo decisión de cambio. |

No hay créditos permanentes, tienda ni recuperación de recursos en H1. Las apuestas de 10–40 son CONFIRMED para el prototipo; no son límites definitivos de todos los casinos. Los valores monetarios de runs, rivales, casinos y órganos requieren decisiones posteriores. Esta rectificación no modifica importes ni motor.

## Presentación y transición entre manos

| Regla | Etiquetas |
| --- | --- |
| Referencia vertical 1080 × 1920, controles grandes, crupier arriba y jugador abajo; Windows con ratón y adaptación a tamaños móviles. | CONFIRMED, IMPLEMENTED, VERIFIED en ventanas. Tacto y áreas seguras físicas pendientes en H8. |
| Mostrar WIN, LOSE, PUSH o BLACKJACK; beneficio neto animado, incluido 0 para empate; contador interpolado; colores distintos. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T06. |
| Saldo visual total incluye lo comprometido durante la mano. Beneficio neto = devolución/premio liquidado menos apuesta. El motor conserva su saldo disponible para validar apuestas. | IMPLEMENTED, VERIFIED. D-004; interpretación visual técnica, sin cambio económico. |
| Tras resultado, mantener cartas aproximadamente 1 s; recogerlas al centro, agrupar y desvanecer; mesa sin cartas al terminar; controles bloqueados durante la secuencia. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T06. |
| Tras recogida, volver automáticamente a BETTING o GAME_OVER. Conservar apuesta válida o ajustarla a una permitida. Solo Repartir inicia otra mano; no hay botón intermedio Siguiente mano. | CONFIRMED, IMPLEMENTED, VERIFIED. H1-T07, D-006. |
| Al vencer a los rivales 1, 2 y 3 habrá una pantalla Continuar / Extraer, distinta de terminar una mano. El rival 4 es el jefe final y cierra la run. | CONFIRMED, no implementado. D-011; H5-T04/05. No define la pantalla ni liquidación posterior al jefe. |

Con apuesta 20 y total anterior 100: victoria → neto +20, total 120; derrota → −20, total 80; empate → 0, total 100; natural → +30, total 130. La animación nunca liquida dinero por sí misma.

## Mecánicas futuras confirmadas, aún no implementadas

| Mecánica | Alcance confirmado | Hitos |
| --- | --- | --- |
| Órganos y habilidades | Apuesta opcional de como máximo UN órgano válido, sin sustituirlo durante la mano. Activación manual durante el turno del jugador. Perder la mano pierde permanentemente ese órgano; ganar o empatar lo conserva. D-013/014. | H2 |
| Inventario y equipamiento | Órganos poseídos/equipados, inventario persistente y reemplazos orgánicos básicos gratuitos cuando se pierde una parte. | H3 |
| Taller, tienda y catálogo | Acceso entre runs; COMMON y RARE descubiertos pueden recomprarse con descuento conforme a reglas comerciales por definir. UNIQUE no tiene recompra normal en tienda. D-012. Funciones concretas del taller pendientes. | H4 |
| Runs y extracción | Exactamente cuatro enfrentamientos: rivales 1, 2, 3 y rival 4 como jefe final. Tras vencer a 1, 2 o 3 se elige Continuar / Extraer; el jefe cierra la run. D-011. | H5 |
| Progresión y recompensas | Progresión permanente entre casinos; COMMON por progresión, RARE por recompensas y UNIQUE asociado a jefes, sin garantizar un UNIQUE por jefe. D-012. | H6 |
| Presentación final y distribución | Escena 3D de cámara fija, estética descrita y juego móvil offline. | H7/H8 |

Los métodos `peek_next_card()`, `reveal_dealer_card()` y `replace_player_card()` son accesos técnicos existentes, no órganos jugables. La sustitución aún no define origen/descarte de carta ni políticas de nuevas habilidades; no se debe asumir que preserva por sí sola todas las reglas de una habilidad futura.

## Contratos confirmados para órganos y runs

Todas las reglas de esta sección son **CONFIRMED, no implementadas**. D-011–D-014 proceden de aprobación expresa del usuario el 2026-10-18.

- **D-011, estructura de run:** exactamente cuatro enfrentamientos en su estructura: rival 1 → rival 2 → rival 3 → rival 4 (jefe final). Extraer tras vencer a 1, 2 o 3 termina antes el recorrido; continuar prepara el siguiente. No se han decidido umbrales de derrota, manos, fichas, recompensas, penalizaciones, dificultad, reglas especiales ni liquidación/presentación final del jefe. No obliga a jugar los cuatro si se extrae antes.
- **D-013, compromiso del órgano:** cero o un órgano por mano; debe ser válido según las futuras reglas de equipamiento. No se sustituye el comprometido durante la mano. Apuesta monetaria y órgano son conceptos separados: perder el órgano no sustituye la liquidación económica. Derrota pierde permanentemente la unidad apostada; victoria o empate la conserva. No se añaden restricciones ni costes de activación.
- **D-014, acción de habilidad:** el jugador la activa explícitamente durante su propio turno, solo con órgano apostado y condiciones satisfechas. Nunca es automática. No está disponible en BETTING, turno del crupier, resolución económica ni animaciones posteriores. Debe respetar la máquina de estados y bloquear acciones duplicadas conforme al límite que se acuerde. Siguen pendientes primer órgano, efecto, usos por mano, límites comunes o distintos, posibles costes y comportamiento si se apuesta sin activar; no se deduce una excepción a la regla de pérdida/conservación.

**D-012, categorías y recompra:**

| Categoría | Descubrimiento / obtención | Recompra |
| --- | --- | --- |
| COMMON | Tipos comunes descubiertos mediante progresión. | Una vez descubiertos, pueden recomprarse con descuento conforme a las reglas comerciales que se definan. |
| RARE | Órganos raros obtenidos mediante recompensas. | Una vez descubiertos, pueden recomprarse con descuento conforme a las reglas comerciales que se definan. |
| UNIQUE | Órganos únicos asociados a jefes; obtención o recuperación por reglas especiales pendientes. | No pueden recomprarse normalmente en la tienda. No se define una excepción concreta. |

No hay precios, descuentos porcentuales, probabilidades, crafting ni garantía de que cada jefe entregue un UNIQUE. Las siguientes situaciones son distintas; el diseño no presupone transiciones automáticas entre ellas:

| Concepto | Significado que debe conservarse en los contratos H2–H6 |
| --- | --- |
| Descubrir un tipo | Registrar que se conoce ese tipo en la progresión/catálogo. |
| Desbloquear su compra | Autorizar su adquisición según categoría y reglas comerciales; descubrir no equivale por sí solo a poseer o equipar. |
| Poseer una unidad | Tener una instancia identificable en el inventario; conocer el tipo no concede automáticamente una unidad. |
| Equipar una unidad | Asignar una unidad poseída a un espacio válido según reglas pendientes. |
| Perder una unidad | Retirar esa instancia; no se presupone borrar el descubrimiento ni se define aquí una política adicional de desbloqueos. |

## Planificación y contratos por acordar

- **H2/H3:** H2 debe permitir continuar jugando sin órganos especiales después de perder el primero, o disponer de recuperación provisional mínima aprobada. No debe bloquear su demo ni introducir economía, inventario completo o reemplazo definitivo: el reemplazo orgánico gratuito pertenece a H3. H2-T01 acordará la solución concreta.
- **Identidad persistente:** acordar en H2-T02 la distinción entre ID estable de tipo, ID de unidad y compromiso de mano; H3 debe poder incorporar esa unidad al inventario/guardado sin reescribir el ciclo de apuesta. Es un contrato a definir, no un sistema ya implementado ni una elección anticipada de formato de guardado.
- **Economía H4/H5:** H4-T01 y H5-T01 deben compartir el contrato de moneda, saldo y transacciones; el acuerdo de diseño precede a las compras, sin exigir implementar toda la run para H4 ni toda la tienda para H5. Los importes H1 no resuelven este contrato.
- **Recompensas H3/H4/H6:** acordar cómo una recompensa identifica tipo/unidad, actualiza descubrimiento o elegibilidad de compra y entrega al inventario una sola vez, con persistencia y política de capacidad aprobadas. No intercambiar esos estados por implicación.
- **UI progresiva:** cada hito puede incluir el feedback mínimo para validar su mecánica. H2 necesitará mostrar órgano apostado, disponibilidad, activación, resultado y pérdida/conservación. H7 conserva la dirección artística y presentación 3D definitivas, y sigue NOT_STARTED. Nada de esta UI se implementa en la rectificación documental.

## Versionado autorizado, fuera del gameplay

**CONFIRMED, D-015:** Git local, revisión de `.gitignore`, versionado y primer commit estable de H1/documentación autorizados. GitHub, remote, push, publicación y automatizaciones externas quedan para INF-T01 con autorización independiente; no se instalan herramientas. La apertura posterior del login en navegador, solicitada por el usuario, no amplía ese alcance. El estado real de ejecución está en PROJECT_STATUS.

## Preguntas de producto y resolución

No hay respuestas implícitas. Q-H1-01 está **RESUELTA** mediante D-010. Q-H2-02, Q-H4-01, Q-H5-01 y Q-H6-01 están **PARCIALMENTE RESUELTAS**; las otras siete siguen **PENDIENTES**. Once preguntas conservan cuestiones abiertas. Las decisiones futuras se solicitan cuando bloqueen su tarea, no durante esta rectificación.

| ID | Pregunta y alternativas relevantes | Tareas afectadas |
| --- | --- | --- |
| Q-H1-01 | RESUELTA el 2026-10-18: usuario acepta pulido/flujo y aprueba cierre H1; H2 sigue sin iniciar. Véase D-010. | H1-T06/07/08. |
| Q-H2-01 | PENDIENTE: primer órgano, habilidad concreta, límite de usos, si todas comparten límite, posibles costes y restricciones especiales. Opciones existentes: consulta, revelado o sustitución; ninguna elegida. Activación manual en turno propio ya confirmada por D-014. | H2-T01/02/04. |
| Q-H2-02 | PARCIALMENTE RESUELTA: máximo un órgano opcional, no sustituible en la mano; activación manual durante turno del jugador (D-013/014). PENDIENTE: momento exacto de selección/confirmación, restricciones de reutilización entre manos, comportamiento al no activar, otras reglas no aprobadas y solución mínima para seguir probando H2 tras perder el órgano. | H2-T01/03/05. |
| Q-H2-03 | PENDIENTE, condicional: si la habilidad elegida cambia cartas, ¿de dónde viene la nueva, adónde va la sustituida y cómo interactúa con el natural? Aprobar esa política antes de implementar sustitución; no bloquea una habilidad de lectura. | H2-T04. |
| Q-H3-01 | ¿Qué partes/espacios existen, qué compatibilidades y límites de inventario tienen, y cuándo se equipa o recibe el reemplazo gratuito? | H3-T01–H3-T04. |
| Q-H3-02 | ¿Qué se guarda entre sesiones y runs? ¿Se reanuda una run interrumpida? ¿Qué comportamiento se desea ante datos corruptos? | H3-T05; H5-T01/06. |
| Q-H4-01 | PARCIALMENTE RESUELTA: COMMON/RARE descubiertos recomprables con descuento; UNIQUE sin recompra normal (D-012). PENDIENTE: funciones del taller, moneda compatible con runs, precios, porcentaje, stock, restricciones y relación exacta descubrimiento/desbloqueo comercial. No se presupone crafting. | H4-T01–H4-T04; H5-T01. |
| Q-H5-01 | PARCIALMENTE RESUELTA: cuatro rivales, cuarto jefe final; Continuar/Extraer tras 1–3 (D-011). PENDIENTE: derrotar rival/jefe, número de manos, fichas, inicio/derrota de run, dificultad, variaciones, penalizaciones y cierre/presentación del jefe. | H5-T01–H5-T04. |
| Q-H5-02 | ¿Qué ganancias se pueden extraer y qué se pierde al continuar y fracasar? ¿Cómo se relacionan fichas de mesa y recursos persistentes? | H5-T01/05/06; H4-T01. |
| Q-H6-01 | PARCIALMENTE RESUELTA: COMMON por progresión, RARE por recompensas, UNIQUE asociado a jefes con obtención/recuperación especial pendiente (D-012). PENDIENTE: acceso a casinos, descubrimiento/desbloqueos concretos, fuentes y cantidades, probabilidades y política de recompensas; no todos los jefes tienen por qué entregar UNIQUE. | H6-T01–H6-T04. |
| Q-H7-01 | ¿Cuál es el alcance mínimo de arte/escenarios/crupieres y la dirección visual a aprobar? ¿Se incluye audio en ese alcance? | H7-T01–H7-T04. |
| Q-H8-01 | ¿Qué dispositivos/versiones mínimas, objetivos de rendimiento y canales de distribución se deben soportar? ¿Qué hardware/cuentas están disponibles? | H8-T01–H8-T06. |

**PROPOSED, D-009:** empezar H2 con consultar la siguiente carta, porque ya existe un acceso de lectura y permite verificar primero apuesta, activación y conservación/pérdida sin definir aún sustituciones. Es una recomendación del agente; no define órgano, límites o balance, no es una decisión aprobada y no autoriza iniciar H2.
