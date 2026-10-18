# Roadmap de Organ Blackjack

Actualización: 2026-10-18. Este es el catálogo de tareas; el detalle operativo del hito activo está en [PROJECT_STATUS.md](PROJECT_STATUS.md). La planificación H2–H8 es conocida pero aún no autorizada para implementación. No hay fechas de entrega ni valores de balance inventados.

## Estados y contadores

- Tareas: `TODO` (no iniciada), `IN_PROGRESS`, `BLOCKED` (impedimento identificado), `IMPLEMENTED` (sin verificar), `VERIFIED` (verificación técnica satisfactoria), `DONE` (criterios y aceptación cumplidos cuando corresponde).
- Hitos: `NOT_STARTED`, `IN_PROGRESS`, `BLOCKED`, `READY_FOR_REVIEW`, `COMPLETED`. `READY_FOR_REVIEW` permite tareas de revisión pendientes; no equivale a cierre aprobado.
- Totales: tareas vigentes. Completadas: `DONE`. Verificadas: `VERIFIED` + `DONE`. Pendientes: todas las no `DONE`, incluidas las bloqueadas y las que esperan aceptación. Bloqueadas: `BLOCKED`. Por tanto, verificadas y pendientes pueden solaparse.
- Todas las tareas de un hito son obligatorias para su alcance descrito. Un alcance futuro se concreta con el usuario antes de implementarlo; no se presupone una especificación cerrada. La infraestructura diferida se cuenta aparte y no bloquea hitos anteriores.
- IDs permanentes `Hn-Tnn`: asigna el siguiente número libre. Al sustituir una tarea, conserva su ficha, estado histórico y referencia a la nueva, indicando `Vigencia: sustituida` fuera del campo de estado; exclúyela del alcance vigente y registra la razón en el changelog. Nunca recicles IDs.

<a id="infra"></a>
## Infraestructura diferida

IDs permanentes `INF-Tnn` para trabajo transversal sin hito de gameplay. **1 tarea, 0 completadas, 0 verificadas, 1 pendiente, 0 bloqueadas.** Se suma aparte de las 52 tareas de H0–H8: 53 tareas en total. No añade criterios al cierre local de H0 ni inicia H8.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| INF-T01 | Configurar GitHub en una tarea futura separada. | TODO | Solo tras autorización: acordar cuenta, repositorio y visibilidad; verificar remote y publicar únicamente el contenido autorizado. No instalar herramientas ni automatizaciones sin encargo. La mera apertura del login no completa esta tarea. | H0-T04; autorización independiente para GitHub/remote/push; D-015. |

<a id="h0"></a>
## H0 — Configuración del proyecto y entorno

Estado: IN_PROGRESS

**Objetivo:** entorno reproducible, escena ejecutable, seguimiento persistente y base versionada.
**Dependencias:** instalación local de Godot; autorización para Git cuando proceda.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H0-T01 | Entorno Godot: identificar ejecutable y versión efectiva. | DONE | Versión consultada; importación y scripts de pruebas ejecutables en Windows; evidencia registrada. | Ninguna. |
| H0-T02 | Proyecto base: escena principal, estructura modular y referencia vertical. | DONE | F5 apunta a `casino_table.tscn`; escena carga; referencia 1080 × 1920; renderer/configuración conservados. | H0-T01. |
| H0-T03 | Contexto persistente: seis documentos, mapa de tareas y auditoría. | DONE | Documentos enlazados, IDs y conteos coherentes; evidencia real; preguntas y NEXT_ACTION; ningún cambio de gameplay. | Inspección del proyecto y encargo documental. |
| H0-T04 | Git local y primer commit del H1 estable con documentación rectificada. | IN_PROGRESS | Repositorio local e historial comprobables; código, UID y docs versionados; cachés/temporales/secretos excluidos; identidad real; primer commit verificado y referencia registrada; sin remote ni push. | Autorización expresa D-015; H0-T03; identidad del autor. |

**En curso:** H0-T04 autorizado por D-015; Git local inicializado e identidad del usuario configurada, sin remote. Preparar/verificar contenido y primer commit. H0 solo pasará a READY_FOR_REVIEW tras completar/verificar esta tarea; su cierre requiere aprobación separada. INF-T01 no forma parte de los criterios de H0.

<a id="h1"></a>
## H1 — Blackjack funcional y pulido

Estado: COMPLETED

**Objetivo:** manos completas contra un crupier, economía exacta y transición visual satisfactoria hasta la siguiente apuesta manual.
**Dependencias:** H0-T01 y H0-T02. El versionado local no altera los criterios de blackjack ya satisfechos.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H1-T01 | Cartas, baraja y manos: 52 identidades, mezcla, extracción y ases flexibles. | DONE | Sin duplicados; J/Q/K valen 10; ases flexibles; natural solo con dos cartas; pruebas de agotamiento y mezcla. | H0-T02. |
| H1-T02 | Motor y turnos: reglas, naturales y resolución automática del crupier. | DONE | Reglas de GAME_DESIGN; S17; seis estados válidos; rechazo de acciones fuera de turno. | H1-T01. |
| H1-T03 | Apuestas y fichas: compromiso, devolución y ganancias. | DONE | Inicio 100; pares 10–40 asequibles; pagos 1:1/3:2; empate; sin negativos ni liquidaciones duplicadas. | H1-T02. |
| H1-T04 | Mesa provisional: carta oculta, controles, saldo, fin de partida y reinicio. | DONE | Escena jugable con ratón; layout vertical adaptable; bloqueo durante entrada de cartas; game over bajo 10. | H1-T03. |
| H1-T05 | Regresión automatizada: núcleo, integración y UI. | DONE | Suites existentes pasan; resultados, entorno y límites documentados; 500 manos deterministas incluidas. | H1-T01–H1-T04. |
| H1-T06 | Pulido del resultado: neto, contador, pausa y recogida central. | DONE | WIN/LOSE/PUSH/BLACKJACK; neto correcto incluido 0; cartas legibles ~1 s; recogida y mesa vacía; sin tocar pagos ni mazo; aceptación visual. | H1-T04, H1-T05. |
| H1-T07 | Retorno automático: retirar el clic intermedio entre manos. | DONE | Tras recoger: BETTING o GAME_OVER; apuesta conservada/ajustada; selector editable; solo Repartir inicia mano; sin cartas antiguas ni doble liquidación. | H1-T06. |
| H1-T08 | Revisión y cierre de H1. | DONE | Usuario acepta el pulido y el flujo actual y aprueba cerrar H1; evidencias vigentes; todas las tareas obligatorias DONE; ningún bug bloqueante. | H1-T01–H1-T07; aprobación D-010. |

**Pendiente:** nada del alcance aprobado de H1. El 2026-10-18 el usuario respondió «Aprobar el cierre de H1; H2 sigue sin iniciar» a la revisión del pulido y cierre; registrado en D-010. Ocho tareas DONE, criterios satisfechos y pruebas satisfactorias. H2 no queda autorizado.
**Límites:** H1 verifica Windows y tamaños de ventana, no dispositivos móviles físicos ni exportaciones. Eso pertenece a H8 y no se presenta como completado. Evidencia en [docs/VALIDATION.md](docs/VALIDATION.md).

<a id="h2"></a>
## H2 — Sistema de órganos y apuestas

Estado: NOT_STARTED

**Objetivo:** una primera mecánica de apuesta opcional de cero o un órgano, con habilidad manual y UI mínima verificable, sin anticipar inventario completo, tienda o reemplazos definitivos.
**Dependencias:** H1 cerrado y autorización separada para H2; Q-H2-01/02, y Q-H2-03 solo si la habilidad sustituye cartas. Acordar identidad y compatibilidad futura con H3, sin exigir implementarlo.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H2-T01 | Acordar primer órgano, habilidad y cuestiones restantes del ciclo. | TODO | Registrar efecto, usos/límites, posibles costes, selección/confirmación, reutilización, comportamiento sin activar y continuidad mínima tras pérdida; conservar D-013/014 sin nuevas restricciones implícitas. | Autorización H2; Q-H2-01/02. |
| H2-T02 | Representación mínima e identidad estable compatible con H3. | TODO | Contrato acordado de tipo, unidad identificable de forma persistente y compromiso por mano; permite integración posterior con inventario/guardado sin rehacer apuesta. No implementa el inventario H3 ni fija formato de guardado. | H2-T01; contrato de integración H3. |
| H2-T03 | Selección y compromiso opcional de máximo un órgano. | TODO | Cero o un órgano válido según equipamiento acordado; no sustituible durante la mano; apuesta monetaria separada. UI mínima muestra órgano comprometido y disponibilidad de habilidad; selección/confirmación según Q-H2-02. | H2-T01/02; D-013/014. |
| H2-T04 | Primera habilidad con activación manual y bloqueo por estado. | TODO | Acción explícita solo en turno del jugador, con órgano apostado y condiciones satisfechas; nunca automática, en BETTING, crupier, resolución o animaciones. Usos/efectos aprobados, feedback de activación e integridad de cartas comprobados. | H2-T01/02/03; D-014; Q-H2-03 solo si sustituye cartas. |
| H2-T05 | Resolver órgano y mantener la demo jugable tras perderlo. | TODO | Derrota pierde permanentemente la unidad apostada; victoria/empate conserva; liquidación monetaria independiente y única. UI muestra resultado/pérdida/conservación. Continuar sin órganos especiales o recuperación provisional mínima acordada, sin economía nueva ni reemplazo definitivo H3. Caso sin activar según decisión pendiente. | H2-T03/04; Q-H2-02. |
| H2-T06 | Verificar y revisar H2. | TODO | Matriz de cero/un órgano, rechazo de sustitución, activación manual y fuera de turno, usos, no activación, pérdida/conservación, naturales, duplicados y continuidad sin bloqueo; regresión H1; demo aceptada y cierre autorizado. | H2-T02–H2-T05. |

**Pendiente:** todo H2. **Confirmado:** máximo un órgano opcional, sin sustitución, habilidad manual durante turno propio, economía independiente (D-013/014). **Por definir:** primer órgano, usos, posibles costes, selección/confirmación, reutilización, caso sin activar, continuidad provisional y sustitución de cartas si procede. UI mínima pertenece a esta mecánica; arte definitivo a H7. Los accesos del motor no son habilidades implementadas.

<a id="h3"></a>
## H3 — Inventario, equipamiento y reemplazos

Estado: NOT_STARTED

**Objetivo:** propiedad y equipamiento de órganos, pérdida y reemplazos orgánicos básicos, con persistencia local.
**Dependencias:** H2 y su contrato de identidad, Q-H3-01/02; inventario y guardado expondrán contratos de compra/recompensa para H4/H6. Las pruebas de plataforma completarán H8.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H3-T01 | Definir anatomía, espacios, compatibilidad y propiedad. | TODO | Usuario aprueba espacios, capacidad, duplicados y persistencia entre runs; contrato distingue tipo descubierto, compra habilitada, unidad poseída, equipada y perdida, conservando identidad H2. | Q-H3-01; H2-T02; D-012. |
| H3-T02 | Inventario y operaciones de propiedad. | TODO | Añadir, consultar y retirar unidades con IDs estables según reglas aprobadas; compras/recompensas integrables sin duplicación; descubrir tipo no concede por sí solo una unidad. | H3-T01; H2. |
| H3-T03 | Equipamiento y su interfaz. | TODO | Equipar/desequipar respetando compatibilidad y momento permitido; el órgano usado por H2 corresponde al equipado. | H3-T01/02. |
| H3-T04 | Reemplazos orgánicos gratuitos al perder una parte. | TODO | Reemplazo básico según momento y limitaciones aprobados; diferencia clara respecto al órgano cibernético perdido. | H3-T01/03; Q-H3-01. |
| H3-T05 | Guardado local de propiedad y equipamiento. | TODO | Formato/versionado y momentos acordados; IDs tipo/unidad estables al restaurar; contratos para catálogo, compras y recompensas; manejo definido de archivo ausente/corrupto. | H3-T02–H3-T04; Q-H3-02. |
| H3-T06 | Integración, recuperación y cierre H3. | TODO | Pruebas de pérdida, reemplazo, persistencia y compatibilidad con H2; revisión y cierre aprobados. | H3-T02–H3-T05. |

**Pendiente:** todo H3. **Riesgos/por definir:** no asumir número de partes, capacidad o persistencia de una run a medias; evitar que un guardado duplique órganos.

<a id="h4"></a>
## H4 — Taller, tienda y catálogo

Estado: NOT_STARTED

**Objetivo:** catálogo COMMON/RARE/UNIQUE y comercio entre runs: recompra con descuento de COMMON/RARE descubiertos según reglas; UNIQUE sin recompra normal.
**Dependencias:** H3, contrato económico que deberá acordarse con H5; Q-H4-01. El alcance específico del taller sigue por definir.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H4-T01 | Aprobar funciones del taller y reglas comerciales restantes. | TODO | Moneda/saldo/transacciones compatibles con contrato de runs H5; precios/descuentos, disponibilidad y restricciones aprobados. Respetar D-012 sin inventar crafting ni excepción UNIQUE. | Q-H4-01; acuerdo de contrato compartido con H5-T01, no implementación H5 completa. |
| H4-T02 | Catálogo de tipos y elegibilidad comercial. | TODO | COMMON/RARE/UNIQUE diferenciados; descubrir, desbloquear compra, poseer, equipar y perder unidad son estados distintos. IDs compatibles con H3 y descubrimientos/recompensas H6. | H4-T01; H3; D-012. |
| H4-T03 | Compra y recompra con descuento por categoría. | TODO | COMMON/RARE descubiertos recomprables con descuento según reglas aprobadas; UNIQUE no tiene recompra normal. Operación única, saldo e inventario coherentes, sin concesión implícita al descubrir. | H4-T01/02; contrato económico H4/H5 aprobado. |
| H4-T04 | UI de taller/tienda entre runs. | TODO | Distingue categoría, descubrimiento, elegibilidad y unidades; muestra costes aprobados y ausencia de recompra normal UNIQUE; acceso en momento definido, sin transacciones durante una mano. | H4-T01–H4-T03. |
| H4-T05 | Pruebas, persistencia y cierre H4. | TODO | COMMON/RARE, bloqueo recompra normal UNIQUE, descubrimiento distinto de propiedad, duplicados, fondos insuficientes y reinicio cubiertos; revisión y cierre aprobados. | H4-T02–H4-T04. |

**Pendiente:** todo H4. **Riesgos/por definir:** economía compartida con H5, alcance del taller y descuento exacto. Acordar el contrato de datos evita un ciclo de implementación entre H4 y H5.

<a id="h5"></a>
## H5 — Runs, rivales, extracción y economía

Estado: NOT_STARTED

**Objetivo:** run estructurada en exactamente cuatro enfrentamientos, rival 4 jefe final; elegir Continuar / Extraer tras vencer a rivales 1, 2 y 3. D-011.
**Dependencias:** núcleo H1, órganos/equipamiento H2–H3; contrato económico compatible con H4. Q-H5-01/02.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H5-T01 | Definir reglas pendientes de run y contrato económico. | TODO | Conservar cuatro rivales y cuarto jefe; acordar inicio/derrota/cierre, fichas de mesa, ganancias y recursos persistentes con H4. Importes H1 (10–40) no se extienden automáticamente a runs/rivales/casinos. | Q-H5-01/02; D-011; acuerdo compartido H4-T01 sin dependencia circular de implementación. |
| H5-T02 | Condiciones de victoria/derrota frente a un rival. | TODO | Criterio aprobado para derrotar rivales y terminar encuentros; no confundir victoria de mano con victoria de rival. | H5-T01. |
| H5-T03 | Reglas y comportamiento de rivales/jefes. | TODO | Rivales definidos con variaciones aprobadas y comportamiento verificable; blackjack base sigue disponible. | H5-T01/02; aprobación de cada variación. |
| H5-T04 | Flujo de cuatro rivales: 1, 2, 3 y 4 jefe final. | TODO | Recorrido completo de exactamente cuatro enfrentamientos; el cuarto cierra la run, sin quinto rival. Extracción anticipada termina antes; estado conservado según diseño, sin encuentros duplicados. | H5-T02/03; H3; D-011. |
| H5-T05 | Pantalla Continuar / Extraer tras vencer a rivales 1–3. | TODO | Solo al derrotar rival 1, 2 o 3, no al ganar una mano; elección explícita, continuar prepara el siguiente y extraer termina según reglas. Cierre del jefe según acuerdo posterior, sin inventar otra continuidad. | H5-T01/02/04; D-011. |
| H5-T06 | Transferencia económica y guardado de resultados. | TODO | Extracción/derrota liquidan una vez; persistencia y tienda usan el mismo contrato aprobado; sin créditos inventados. | H5-T01/05; H3-T05; interfaz H4. |
| H5-T07 | Integración, pruebas y cierre H5. | TODO | Cuatro enfrentamientos y cierre en jefe 4; ambas elecciones tras 1/2/3, ausencia de quinto, varias manos, derrota, extracción, liquidación única y reinicios cubiertos; aceptación y cierre aprobados. | H5-T02–H5-T06. |

**Pendiente:** todo H5. **Confirmado:** estructura de cuatro rivales con jefe final y elecciones tras 1–3. **Por definir:** condiciones de derrota, manos, fichas, recompensas, penalizaciones, dificultad, reglas del jefe, pérdidas y extracción parcial/total, cierre económico/visual final. El controlador conserva el punto de decisión tras la animación; no existe sistema de rivales.

<a id="h6"></a>
## H6 — Progresión entre casinos y recompensas

Estado: NOT_STARTED

**Objetivo:** desbloqueos permanentes de casinos y órganos, conectados a recompensas y catálogo.
**Dependencias:** H3, H4, H5 y Q-H6-01.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H6-T01 | Definir progresión y reglas pendientes de recompensas. | TODO | Conservar COMMON por progresión, RARE por recompensas, UNIQUE asociado a jefes sin recompra normal; acordar obtención/recuperación especial, desbloqueos y cantidades/probabilidades sin garantía UNIQUE por jefe. | Q-H6-01; D-012. |
| H6-T02 | Casinos y desbloqueos persistentes. | TODO | Selección/desbloqueo según condiciones aprobadas; progreso conservado y contenido bloqueado protegido. | H6-T01; H5; H3-T05. |
| H6-T03 | Descubrimiento COMMON mediante progresión. | TODO | Descubre tipos aprobados y actualiza catálogo/elegibilidad de recompra con descuento según reglas H4; descubrir no equivale a poseer, equipar o conceder una unidad. | H6-T01/02; H4-T02; contrato H3/H4/H6. |
| H6-T04 | Recompensas RARE y obtención/recuperación UNIQUE aprobada. | TODO | RARE mediante recompensas y recompra con descuento tras descubrimiento según H4; UNIQUE asociado a jefes según reglas especiales, sin recompra normal ni premio garantizado en todos. Entrega identificable al inventario una sola vez y persistencia/capacidad acordadas. | H6-T01; H3-T02/05; H4-T02/03; H5. |
| H6-T05 | Pruebas de progresión y cierre H6. | TODO | COMMON/RARE/UNIQUE, descubrimiento/compra/propiedad/equipamiento/pérdida separados, recompensas repetidas, recompra elegible y bloqueo normal UNIQUE, integración de inventario y reinicio; aceptación y cierre aprobados. | H6-T02–H6-T04. |

**Pendiente:** todo H6. **Riesgos/por definir:** número de casinos, contenido, curvas y probabilidades. No hay cifras aprobadas.

<a id="h7"></a>
## H7 — Entorno 3D, arte, iluminación y presentación

Estado: NOT_STARTED

**Objetivo:** trasladar la mesa provisional a la presentación 3D de cámara fija con dirección artística definitiva y legibilidad móvil. Cada hito anterior puede tener UI/feedback mínimo para comprobar sus mecánicas; eso no inicia ni adelanta todo H7.
**Dependencias:** contratos de UI/juego existentes; alcance artístico Q-H7-01. Puede planificarse en paralelo solo con autorización.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H7-T01 | Acordar dirección visual y alcance de assets. | TODO | Referencias, objetivos de legibilidad y lista mínima aprobados; materiales/licencias identificados. | Q-H7-01. |
| H7-T02 | Mesa/entorno low-poly y cámara fija. | TODO | Encuadre vertical jugable y entorno mínimo aprobado; lógica del juego permanece desacoplada. | H7-T01. |
| H7-T03 | Iluminación, materiales y aspecto retro/pixelado. | TODO | Presentación aprobada y legible; costes medidos en la plataforma objetivo cuando esté disponible. | H7-T02; coordinación H8. |
| H7-T04 | Integrar cartas, crupier y feedback visual. | TODO | Assets aprobados reemplazan los provisionales sin alterar reglas; animaciones y UI mantienen claridad. | H7-T01–H7-T03; alcance del personaje por definir. |
| H7-T05 | Revisión visual, regresión y cierre H7. | TODO | Comparación contra dirección aprobada, pruebas de juego/UI y aprobación de cierre. | H7-T02–H7-T04. |

**Pendiente:** todo H7. **Riesgos/por definir:** personajes, cantidad de escenarios, assets finales y alcance sonoro. Audio no se convierte en un sistema obligatorio sin acordar su alcance. El `Node3D` actual no equivale a un entorno 3D terminado.

<a id="h8"></a>
## H8 — Optimización, pruebas móviles y distribución

Estado: NOT_STARTED

**Objetivo:** verificar y distribuir una versión móvil con resultados reproducibles en Android/iOS.
**Dependencias:** versión candidata aprobada de los hitos anteriores, dispositivos/cuentas/herramientas y Q-H8-01. Las pruebas móviles tempranas pueden adelantarse mediante autorización explícita sin afirmar que todo H8 ha comenzado.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H8-T01 | Definir matriz de dispositivos y objetivos. | TODO | Versiones mínimas, equipos, orientación, objetivos de rendimiento y canal de distribución aprobados. | Q-H8-01. |
| H8-T02 | Tacto, áreas seguras y ciclo de vida. | TODO | Juego real en Android/iOS; botones, recortes, pausa/reanudación y cierres comprobados; incidencias registradas. | H8-T01; dispositivos. |
| H8-T03 | Medición y optimización. | TODO | FPS/tiempos/memoria medidos en objetivos acordados; ajustes justificados y regresión sin degradar gameplay. | H8-T01/02; versión candidata. |
| H8-T04 | Exportación y firma Android/iOS. | TODO | Presets y cadena de construcción reproducibles; paquetes firmados instalables en dispositivos, sin secretos en Git. | H8-T01; herramientas y credenciales autorizadas. |
| H8-T05 | QA offline, guardado y entrega completa. | TODO | Matriz funcional/ciclo de vida aprobada ejecutada; recuperación de guardado y partida sin red verificadas. | H8-T02–H8-T04; H3–H6. |
| H8-T06 | Distribución y cierre de versión. | TODO | Materiales/requisitos del canal revisados, candidato aceptado y publicación autorizada expresamente; cierre del hito aprobado. | H8-T05; Q-H8-01; aprobación del usuario. |

**Pendiente:** todo H8. **Riesgos/por definir:** hardware disponible, requisitos mínimos, cuentas, firmas y canales. No hay APK/IPA ni pruebas físicas verificadas.
