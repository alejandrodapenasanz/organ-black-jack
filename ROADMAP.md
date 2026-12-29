# Roadmap de Organ Blackjack

Actualización: 2026-12-26. Catálogo canónico; detalle operativo en PROJECT_STATUS. INF-T01 DONE, subida pública verificada por V-100, D-091/APP-041. V2 IN_PROGRESS por encargo maestro del propietario, D-085. H0–H11 COMPLETED (H11 APP-034/D-082); H12 BLOCKED por plataformas, sin cierre. IDs históricos preservados.

## Estados y contadores

- Tareas: `TODO` (no iniciada), `IN_PROGRESS`, `BLOCKED` (impedimento identificado), `IMPLEMENTED` (sin verificar), `VERIFIED` (verificación técnica satisfactoria), `DONE` (criterios y aceptación cumplidos cuando corresponde).
- Hitos: `NOT_STARTED`, `IN_PROGRESS`, `BLOCKED`, `READY_FOR_REVIEW`, `COMPLETED`. `READY_FOR_REVIEW` permite tareas de revisión pendientes; no equivale a cierre aprobado.
- Totales: tareas vigentes. Completadas: `DONE`. Verificadas: `VERIFIED` + `DONE`. Pendientes: todas las no `DONE`, incluidas las bloqueadas y las que esperan aceptación. Bloqueadas: `BLOCKED`. Por tanto, verificadas y pendientes pueden solaparse.
- Todas las tareas de un hito son obligatorias para su alcance descrito. Un alcance futuro se concreta con el usuario antes de implementarlo; no se presupone una especificación cerrada. La infraestructura diferida se cuenta aparte y no bloquea hitos anteriores.
- IDs permanentes `Hn-Tnn`: asigna el siguiente número libre. Al sustituir una tarea, conserva su ficha, estado histórico y referencia a la nueva, indicando `Vigencia: sustituida` fuera del campo de estado; exclúyela del alcance vigente y registra la razón en el changelog. Nunca recicles IDs.

## Numeración vigente desde D-058

V2 usa IDs permanentes `V2-Tnn` en su sección independiente. El encargo del 2026-11-11 autoriza ese rediseño sin convertir H12 en completado ni renumerar H0–H12.

**Equivalencia histórica D-038, sustituida por D-058 en planificación futura:** antiguo H5 → H6, H6 → H7, H7 → H8 (primera transformación adelantada al nuevo H5), H8 → H9. IDs previos de tareas/preguntas permanentes; su sección determina el hito actual. H5-T11–18 son nuevas sin reutilizar H5-T01–10. Historial sin reinterpretación. [Equivalencias y conflictos](docs/ROADMAP_MIGRATION.md).

D-058: H7 World Hub; H8 Encounter Engine; H9 modos; H10 Casino 01; H11 progresión; H12 pulido/móvil. IDs permanentes conservados; mapa completo en docs/ROADMAP_MIGRATION.md. H6 COMPLETED por D-063; H7 autorizado D-064.

No existe H4.5. H4 COMPLETED por APP-013/D-043; el encargo posterior D-044 autorizó H5 visual, ahora COMPLETED por APP-016/D-053. D-038 por sí solo no inició ninguno.

<a id="v3"></a>
## V3 — Terror con vida y órganos

Estado: READY_FOR_REVIEW

**Alcance:** encargo del propietario 2026-12-26, D-092. Vida, cinco órganos apostables con poderes que cuestan vida, barra inferior de órganos con corazón de vida, estilo terror, tensión solo interna y mercado negro para vender botín y reponer/mejorar órganos. [Diseño y valores](docs/v3/HORROR_ORGANS.md).

**6 tareas, 0 completadas, 6 verificadas, 6 pendientes (aceptación), 0 bloqueadas.**

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| V3-T01 | Vida y apuesta de órganos por mano. | VERIFIED | HP 100, −25 por órgano perdido, muerte a 0 (coste por uso sustituido por D-095); pruebas V-101. | D-092. |
| V3-T02 | Cinco órganos y sus poderes. | VERIFIED | Cerebro, ojo, pulmón, corazón, mano con poderes por nivel de familia (D-095). | V3-T01. |
| V3-T03 | Mesa con barra inferior de órganos y corazón de vida. | VERIFIED | Barra estilo cartas, corazón con HP, revisión de capturas. | V3-T01/02. |
| V3-T04 | Estilo terror y tensión interna. | VERIFIED | Filtro, sala oscura, sin contador visible (también oculto en el HUD clásico). | V3-T03. |
| V3-T05 | Botín y mercado negro. | VERIFIED | Órganos ganados a la nevera, venta, reposición y mejora cibernética/abisal persistentes. | V3-T01. |
| V3-T06 | Partida arcade: el órgano apostado es el poder; experiencia y pantalla final. | VERIFIED | Poderes por nivel para ambos lados, órgano devuelto al ganar, botín al inventario (implantar/vender), VICTORIA/DERROTA animadas con botín y experiencia; V-101 2026-12-29. | D-095, V3-T01/02/05. |

<a id="infra"></a>
<a id="v2"></a>
## V2 — Horror Competitive Prototype

Estado: IN_PROGRESS

**Alcance:** prompt maestro v2 adjunto, D-085. Auditoría previa, dos participantes contra banca común, bots offline, trampas privadas, órganos persistentes, campaña tutorial, Workshop, mapa industrial y presentación PS2 vertical. Sin infraestructura online real. Reglas propuestas no se confunden con decisiones aceptadas. H12 conserva sus pendientes móviles.

**13 tareas, 1 completada, 1 verificada, 12 pendientes, 0 bloqueadas.** Conteo de los estados registrados; la publicación INF-T01 no certifica el resto de la entrega V2.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| V2-T01 | Auditoría y migración H0–H12. | IN_PROGRESS | Fuentes, dependencias, compatibilidad y clasificación de sistemas; límites móviles/Git contrastados. | D-085. |
| V2-T02 | Concretar reglas del duelo y conflictos. | DONE | Banca, fin de duelo, órganos, cartas y cambios de campaña con decisiones identificadas; ninguna propuesta implementada por silencio. | V2-T01. |
| V2-T03 | Núcleo de ronda contra banca común. | TODO | Dos manos independientes, una banca S17, orden explícito, sin duplicados, resultados/rechazos deterministas y pruebas; no decide economía ni UX pendientes. | V2-T01; reglas heredadas compatibles. |
| V2-T04 | Duelo completo y políticas de bots. | TODO | Créditos/rondas/terminales, observaciones limitadas, tres dificultades, acciones legales y repetición determinista. | V2-T02/03. |
| V2-T05 | Cartas especiales y defensas secretas. | IN_PROGRESS | Catálogo aprobado, ventanas/consumo/prioridad/cancelación/privacidad e integridad de mazo verificadas. | V2-T02/04. |
| V2-T06 | Economía, órganos y guardados v2. | TODO | Recursos separados, pérdida atómica, recuperación sin duplicar, migraciones v1–10 y pruebas entre procesos. | V2-T02/04/05. |
| V2-T07 | Workshop y preparación. | IN_PROGRESS | Compra/equipo/compatibilidad/stock temporal y recuperación básica integrados con presupuestos aprobados. | V2-T05/06. |
| V2-T08 | Cuatro casinos tutoriales. | IN_PROGRESS | Aprendizaje jugable, reglas y progreso migrados explícitamente; familias e identidades conservadas. | V2-T04–07; especificación de transición. |
| V2-T09 | Dirección artística y audio de horror PS2. | IN_PROGRESS | Escenarios/personajes/cámara/materiales/audio coherentes; legibilidad y coste comprobados, provisionalidad explícita. | Núcleo/economía estables; D-085. |
| V2-T10 | Mapa de instalaciones. | IN_PROGRESS | Taller/casinos/Duelo/progreso táctiles y persistencia de IDs; sin ciudad de neón ni pixel-art. | V2-T04/07/08. |
| V2-T11 | Interfaz competitiva móvil. | IN_PROGRESS | Rival/banca/manos/saldos/órganos/cartas/rondas y acciones visibles según permisos; 9:16 sin superposición. | V2-T04–07/09. |
| V2-T12 | QA v2 y regresión compatible. | TODO | Pruebas de subsistemas, integración/guardados/privacidad, render y móvil; límites reales, ningún P0 conocido. | V2-T03–11; equipos para evidencia física. |
| V2-T13 | Documentación, entrega y aceptación. | TODO | Catorce documentos v2, seguimiento coherente, informe del alcance implementado y aceptación expresa del hito. | V2-T01–12. |

## Infraestructura

IDs permanentes `INF-Tnn` para infraestructura sin hito de gameplay. **1 tarea, 1 completada, 1 verificada, 0 pendientes, 0 bloqueadas.** Se cuenta aparte de las tareas H0–H12, V2 y DOC. No añade criterios al cierre local de H0 ni inicia otro hito.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| INF-T01 | Subir el estado actual del proyecto a GitHub. | DONE | Cuenta/repositorio/visibilidad aprobados APP-041; contenido revisado, historial conservado, origin configurado y commit/724archivos comprobados en GitHub. V-100 y docs/GITHUB_UPLOAD.md. Sin nuevas herramientas ni automatizaciones. | H0-T04; encargo explícito «Sube este juego a mi perfil de github», 2026-12-26; D-091/APP-041. |

<a id="docs"></a>
## Mantenimiento documental

IDs permanentes `DOC-Tnn`; independientes de los hitos cerrados y de implementación futura. **3 tareas, 3 completadas, 3 verificadas, 0 pendientes, 0 bloqueadas.**

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| DOC-T01 | Consolidar combate, economía y riesgo ×2 según el encargo del 2026-10-19. | DONE | Decisiones trazables, sustitución histórica explícita, propuestas/preguntas separadas, contratos y criterios H5 coherentes, protocolo de aprobaciones, contadores verificados; sin cambios no documentales, commits ni inicio de H2. Evidencia V-009. | Encargo explícito; lectura de contexto; cierres D-010/D-016 preservados. |
| DOC-T02 | Registrar la decisión aprobada de sustituciones orgánicas básicas. | DONE | D-030 ACCEPTED y diseño/criterios H3/H4 coherentes: gratuito, mismo tipo corporal, sin habilidad ni restauración del especial; apuesta de básicos y acceso exacto al taller OPEN. Lógica H3 separada de taller completo H4; aprobación no equivale a implementación. Documentos e integridad de fuentes verificados en V-013. | Decisión expresa del usuario; no requiere nueva consulta de gratuidad/habilidades. |
| DOC-T03 | Reorganizar roadmap: nuevo H5 visual y desplazamiento de hitos futuros. | DONE | Registrar decisión aceptada, conservar alcance/IDs e historia, actualizar referencias futuras, matriz de equivalencias y contadores verificados V-019; sin código, escenas, assets, commits ni inicio de hitos. | Encargo aprobado del propietario, 2026-10-21; H3 cerrado APP-009. |

<a id="h0"></a>
## H0 — Fundamentos del proyecto

Estado: COMPLETED

**Objetivo:** entorno reproducible, escena ejecutable, seguimiento persistente y base versionada.
**Dependencias:** instalación local de Godot; autorización para Git cuando proceda.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H0-T01 | Entorno Godot: identificar ejecutable y versión efectiva. | DONE | Versión consultada; importación y scripts de pruebas ejecutables en Windows; evidencia registrada. | Ninguna. |
| H0-T02 | Proyecto base: escena principal, estructura modular y referencia vertical. | DONE | F5 apunta a `casino_table.tscn`; escena carga; referencia 1080 × 1920; renderer/configuración conservados. | H0-T01. |
| H0-T03 | Contexto persistente: seis documentos, mapa de tareas y auditoría. | DONE | Documentos enlazados, IDs y conteos coherentes; evidencia real; preguntas y NEXT_ACTION; ningún cambio de gameplay. | Inspección del proyecto y encargo documental. |
| H0-T04 | Git local y primer commit del H1 estable con documentación rectificada. | DONE | Repositorio local e historial comprobables; código, UID y docs versionados; cachés/temporales/secretos excluidos; identidad real; primer commit verificado y referencia registrada; sin remote ni push. | Autorización expresa D-015; H0-T03; identidad del autor. |

**Verificado y aceptado:** cuatro tareas DONE; primer commit local `ab6689274ce94fdee742afd769fba91e12f262f4`, 39 archivos, 11 UID, identidad del usuario y sin remotos. Integridad/historial/contenido comprobados, fuentes intactas; evidencia posterior en PROJECT_STATUS. El usuario aprobó el 2026-10-18: «Apruebo el cierre de H0; H2 sigue sin iniciar» (D-016). **Pendiente:** nada del alcance H0. INF-T01 queda fuera de sus criterios y H2 sigue NOT_STARTED. El cierre se registra después del commit, sin crear otro commit ni publicar.

<a id="h1"></a>
## H1 — Blackjack jugable y flujo de manos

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
**Límites:** H1 verifica Windows y tamaños de ventana, no dispositivos móviles físicos ni exportaciones. Eso pertenece a H9 y no se presenta como completado. Evidencia en [docs/VALIDATION.md](docs/VALIDATION.md).

<a id="h2"></a>
## H2 — Sistema de apuestas de órganos y ojo cibernético

Estado: COMPLETED

**Objetivo:** una primera mecánica de apuesta opcional de cero o un órgano, con habilidad manual y UI mínima verificable, sin anticipar inventario completo, tienda o reemplazos definitivos.
**Dependencias satisfechas:** H1 cerrado, encargo H2 autorizado y APP-003 aprobada; Q-H2-01/02 resueltas para el ojo. Identidad tipo/unidad/compromiso implementada; guardado H3 y sustitución Q-H2-03 siguen fuera de este alcance.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H2-T01 | Acordar primer órgano, habilidad y cuestiones restantes del ciclo. | DONE | Ojo aprobado D-026; usos, naturales/no activación y selección D-027/APP-003. Reglas contrastadas; Q-H2-01/02 resueltas. | D-025/026/027; APP-003 APPROVED. |
| H2-T02 | Representación mínima e identidad estable compatible con H3. | DONE | Definición, instancia con ID estable, estados e inventario mínimo de run con un ojo de prueba; pérdida retira unidad. Contexto de crupier sin progresión H5 ni guardado H3. Verificado V-010; aceptado APP-004/D-028. | H2-T01. |
| H2-T03 | Selección y compromiso opcional de máximo un órgano. | DONE | Cero o un órgano disponible, no sustituible; Repartir confirma la selección previa, siguiente apuesta requiere acción explícita. Fichas separadas, estados claros. Verificado V-010; aceptado APP-004. Compromiso posterior ampliado y verificado por H2-T07/D-029. | H2-T02; D-025/027, APP-003 APPROVED. |
| H2-T04 | Ojo con activación manual y bloqueo por estado. | DONE | Una consulta por mano sin coste extra, solo PLAYER_TURN libre; carta real sin consumir/reordenar y siguiente Pedir coherente. Verificado V-010; aceptado APP-004. | H2-T02/03; D-014/026/027. |
| H2-T05 | Resolver órgano y mantener la demo jugable tras perderlo. | DONE | Victoria conserva en cooldown hasta siguiente crupier; derrota elimina. PUSH independiente único, configurable 0.5; favorable disponible, desfavorable perdido. Sin duplicados; incluye no activación/naturales. Cambio de crupier de desarrollo libera solo cooldowns; continuar sin órgano tras pérdida. V-010; aceptado APP-004. | H2-T03/04; D-025/027. |
| H2-T06 | Verificar y revisar H2. | DONE | Matriz H2, regresión H1 y render verificados en V-010; aceptación y cierre expresos APP-004/D-028. Registro documental del cierre V-011; ningún bug bloqueante conocido. | H2-T02–H2-T05; APP-004 APPROVED. |
| H2-T07 | Permitir comprometer el órgano después del reparto, durante el turno propio. | DONE | Mantener selección previa; con mano abierta, sin órgano comprometido y PLAYER_TURN libre, Apostar ojo compromete inmediatamente y Consultar sigue siendo manual. También después de Pedir si continúa el turno. Rechazar retiro/sustitución, duplicados, cooldown/pérdida y fases bloqueadas; conservar dinero/mazo/resolución. Implementado, documentado y verificado en V-012: modelo, 14 escenarios UI, regresión H1 y render. | Corrección explícita del usuario posterior a APP-004; D-029. |

**Historial:** cierre original de seis tareas aprobado en APP-004/D-028, conservado. **Corrección posterior:** H2-T07 autorizada expresamente por el usuario y terminada en V-012; el seguimiento temporal IN_PROGRESS de esta corrección no constituye un nuevo hito ni exige repetir APP-004. No se atribuye al usuario revisión manual de la corrección. **Contadores:** 7 tareas DONE/verificadas, 0 pendientes, 0 bloqueadas. D-029 amplía el momento de compromiso; las demás reglas se conservan. H3–H8 sin iniciar; no autoriza commit.

<a id="h3"></a>
## H3 — Inventario, equipamiento y sustituciones

Estado: COMPLETED

**Objetivo:** propiedad y equipamiento de órganos, pérdida y lógica de reemplazos orgánicos básicos gratuitos sin habilidades (D-030), con persistencia local. Preparar e implementar esa lógica en H3 sin adelantar el taller completo ni la tienda H4.
**Dependencias:** H2 y su contrato de identidad, Q-H3-01/02; inventario y guardado expondrán contratos de compra/recompensa para H4/H7. Las pruebas de plataforma completarán H9.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H3-T01 | Auditoría, arquitectura y decisiones de anatomía/propiedad. | DONE | H2 contrastado y plan presentado antes de código. APP-005 rechazada; equipo múltiple D-035 y anatomía/selección/cambios APP-008 aprobados. Básicos APP-006 y persistencia APP-007 aprobados. Una fuente de verdad y reglas H2 preservadas; arquitectura/matriz en docs/H3_PLAN. | Encargo H3; D-031/033/034/035/036; H2; D-030. |
| H3-T02 | Inventario y operaciones de propiedad. | DONE | Añadir, consultar y retirar unidades con IDs estables según reglas aprobadas; eventos y reconstrucción sin duplicación; descubrir tipo no concede por sí solo una unidad. Reglas aprobadas APP-008; integración verificada V-014/016. | H3-T01 para reglas de producto; modelo H2 y D-031 permiten la base independiente. |
| H3-T03 | Equipamiento y su interfaz. | DONE | Equipar/desequipar respetando compatibilidad y momento permitido; elección de cualquier órgano equipado elegible, uno por mano. Cinco espacios y reglas APP-008; básicos no apostables APP-006. | H3-T01/02; D-035/036. |
| H3-T04 | Lógica de sustituciones orgánicas básicas gratuitas. | DONE | Especial perdido eliminado; básico gratuito del tipo sin habilidad/restauración. APP-006: solicitud manual entre manos/GAME_OVER, espacio vacío, equipa o reutiliza único básico poseído del tipo; no apostable, sin reservas extra. Taller completo H4 fuera. | H3-T01/02/03; D-030/033; APP-006 APPROVED. |
| H3-T05 | Guardado local de propiedad y equipamiento. | DONE | Formato/versionado y momentos acordados; IDs tipo/unidad estables al restaurar; contratos para catálogo, compras y recompensas; manejo definido de archivo ausente/corrupto. | H3-T02–H3-T04; APP-007/008. |
| H3-T06 | UX/UI de inventario y equipamiento e integración con la mesa. | DONE | Pantalla vertical reutilizable: inventario real, selección/descripción/habilidad/estado, espacios ocupados, equipar/desequipar según reglas, básicos/especiales diferenciados y feedback. Fuente de datos única; controles táctiles grandes, sin interferir en reparto/resultado. | H3-T02–H3-T05; reglas aprobadas. |
| H3-T07 | Pruebas, validación manual y cierre H3. | DONE | Matriz H3-01–24 consolidada; pérdida, básicos, persistencia, cooldown/PUSH, ojo con 15 y carta exacta verificados V-014–017. Regresión H1/H2, render y escena F6 de ocho casos comprobados. Aceptación y cierre expresos APP-009/D-037; registro documental V-018. | H3-T02–H3-T06; D-030; docs/APPROVALS. |

**Cierre:** APP-009/D-037, 2026-10-21. H3: siete tareas DONE/verificadas, cero pendientes y cero bloqueadas; aceptación satisfecha, sin bugs bloqueantes conocidos. V-018 verifica el cierre documental. V-014–017 y matriz docs/H3_PLAN. **Confirmado D-030:** reemplazo gratuito del mismo tipo corporal, sin habilidad ni restauración del especial; lógica en H3 y taller completo en H4. **Resuelto H3:** básicos no apostables, entrega provisional, cinco espacios/equipo y persistencia/reanudación; APP-006/007/008 no se reabren. **OPEN futuro:** acceso definitivo al taller H4/H6. **Trazabilidad del encargo 2026-10-19:** T01 amplía su auditoría y conserva las decisiones anteriores; T06 conserva la integración y pasa a UX/UI como pide el nuevo plan. Sus criterios previos de pruebas/recuperación/cierre se trasladan explícitamente al nuevo T07, sin borrar la exigencia de D-030 ni reutilizar otro ID. H4–H8 no se inician.

<a id="h4"></a>
## H4 — Taller, tienda y catálogo de órganos

Estado: COMPLETED

**Inicio autorizado:** encargo completo H4 del 2026-10-21, D-039. Plan y reglas aprobadas en [docs/H4_PLAN.md](docs/H4_PLAN.md). H5 fue autorizado posteriormente por D-044 y cerrado; H6 autorizado por D-054, H7–H9 siguen NOT_STARTED.

**Objetivo:** catálogo COMMON/RARE/UNIQUE y comercio entre runs: recompra con descuento de COMMON/RARE descubiertos según reglas; UNIQUE sin recompra normal.
**Dependencias:** H3 y contrato operativo con H6; Q-H4-01. D-020 ya confirma créditos permanentes para adquirir especiales, separados de fichas temporales; el reemplazo básico es gratuito D-030. APP-010–012/D-040–042 concretan precio/descuento, stock, acceso provisional, créditos y migración. Acceso definitivo entre runs y fuentes de créditos siguen H6.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H4-T01 | Aprobar funciones del taller y reglas comerciales restantes. | DONE | Créditos permanentes D-020 separados de fichas de run; reemplazo básico gratuito sin habilidades D-030 ya resuelto. Acordar acceso exacto al taller, funciones restantes, contrato de saldo/transacciones con H6, precios/descuentos de especiales, disponibilidad y restricciones. Respetar D-012 sin inventar crafting ni excepción UNIQUE. | Q-H4-01; D-030; acuerdo compartido con H5-T01, no implementación H6 completa. |
| H4-T02 | Catálogo de tipos y elegibilidad comercial. | DONE | COMMON/RARE/UNIQUE diferenciados; descubrir, desbloquear compra, poseer, equipar y perder unidad son estados distintos. IDs compatibles con H3 y descubrimientos/recompensas H7. | H4-T01; H3; D-012. |
| H4-T03 | Compra y recompra con descuento por categoría. | DONE | COMMON/RARE descubiertos recomprables con descuento según reglas aprobadas; UNIQUE no tiene recompra normal. Operación única, saldo e inventario coherentes, sin concesión implícita al descubrir. | H4-T01/02; contrato económico H4/H6 aprobado. |
| H4-T04 | UI de taller/tienda con acceso según decisión aprobada. | DONE | Distingue categoría, descubrimiento, elegibilidad y unidades; muestra costes aprobados, básico gratuito sin habilidades y ausencia de recompra normal UNIQUE. Integra lógica H3-T04; momento exacto de acceso previamente acordado Q-H4-01, sin transacciones durante una mano. | H4-T01–H4-T03; H3-T04; D-030. |
| H4-T05 | Pruebas, persistencia y cierre H4. | DONE | COMMON/RARE, bloqueo recompra normal UNIQUE, descubrimiento distinto de propiedad, duplicados, fondos insuficientes y reinicio cubiertos; separación créditos/fichas y créditos no perdidos al fracasar run. Obtención gratuita del básico mediante lógica H3 sin restaurar especial/habilidad, acceso según regla aprobada; revisión y cierre aprobados. | H4-T02–H4-T04; contratos D-020/030. |

**H4-T01 DONE:** auditoría y APP-010/011/012 aprobadas el 2026-10-21, D-040–042; contrato revisable en docs/H4_PLAN.md. **H4-T02–05 DONE, aceptación APP-013/D-043:** modelos V-020, integración/tamaños V-021, continuidad comercial en cuatro procesos V-022 y demo F6 de nueve casos/regresión/matriz final V-023. Todo trabajo técnico terminado, sin bugs bloqueantes conocidos. **Cierre aprobado el 2026-10-22, APP-013/D-043; ningún pendiente H4.** Auditoría V-024; guía [H4_REVIEW.md](docs/H4_REVIEW.md). Cinco tareas: 5 DONE/verificadas, 0 pendientes y 0 bloqueadas. No repetir suites vigentes sin cambios o huecos de cobertura. Acceso definitivo entre runs y economía de obtención permanecen H6. Acordar el contrato de datos evita un ciclo de implementación entre H4 y H6; no exige construir H6 antes del taller. H5 visual también completado por APP-016/D-053; H6 requiere autorización independiente.

<a id="h5"></a>
## H5 — Transformación visual y vertical slice artístico

Estado: COMPLETED

**Objetivo:** una primera versión visual jugable y reconocible como Organ Blackjack: blackjack grimdark con apuestas de órganos, atmósfera/tensión, claridad y personalidad propias. Referencias: Buckshot Roulette, Warhammer 40K: Boltgun y Balatro, sin copiar sus recursos. Una captura o vídeo corto debe transmitir esa identidad, no una aplicación de formularios genéricos.
**Dependencias:** H4 completado, H1–H3 conservados, autorización para iniciar H5 y concreciones artísticas Q-H7-01. Documentar D-038 no inicia este hito.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H5-T11 | Dirección artística propia y alcance del vertical slice. | DONE | Guía revisable, referencias sin copiar assets, jerarquía/legibilidad y lista mínima con procedencia/licencias. No repetir la decisión de numeración. | D-038; autorización H5; H4 completado; Q-H7-01. |
| H5-T12 | Mesa principal 3D con cámara sentada y movimientos controlados. | DONE | Mesa jugable sobre la escena Godot existente, orientación 1080×1920, encuadre vertical y controles accesibles en tamaños representativos; presentación separada de reglas. | H5-T11; H1–H3. |
| H5-T13 | Iluminación, materiales y ambientación. | DONE | Atmósfera grimdark, industrial y retro coherente, cartas/acciones legibles; renderer conservado o cambio justificado y acordado. | H5-T11/12. |
| H5-T14 | Crupier cibernético con presencia y calidad artística. | DONE | Personaje con silueta, rostro, prótesis, uniforme y materiales trabajados; comparación y aceptación artística expresa D-047, sin implementar cuatro rivales ni todos los personajes finales. | H5-T11–H5-T13. |
| H5-T15 | UI propia para mesa, inventario y taller. | DONE | Sustituir paneles/botones genéricos; estilo consistente en H3/H4, jerarquía y estados claros, controles/transacciones/guardado intactos. | H5-T11/12; H3/H4 completados. |
| H5-T16 | Representación de cartas, fichas y órgano apostado. | DONE | Mejorar lectura/presencia de cartas y fichas; mostrar órgano comprometido y estado, sin permitir otro por mano ni revelar información indebida. Mazo y pagos intactos. | H5-T12/15; reglas H1/H2. |
| H5-T17 | Animaciones y primera capa de feedback audiovisual. | DONE | Reparto, victoria, derrota, retirada y pérdida de órganos fluidos; audio provisional cuando aporte valor. Bloqueos, resultado único, vuelta a apuestas y continuidad del guardado conservados. | H5-T13–H5-T16. |
| H5-T18 | Regresión, revisión visual y cierre H5. | DONE | Captura/vídeo transmite identidad reconocible; aceptación/cierre expresos. Regresión pertinente H1–H4: blackjack, compromiso tardío, una habilidad, inventario/básicos/tienda/guardado, pagos únicos; tamaños de ventana y límites móviles registrados. | H5-T11–H5-T17; docs/APPROVALS. |
| H5-T19 | Claridad retro y monitores ambientales activos. | DONE | Reducir aliasing/grano perceptible conservando materiales/modelos; ajustes centralizados, ECG/terminal animados y legibles, coste acotado. H5-REF-01. | D-050; base H5. |
| H5-T20 | Displays físicos de totales. | DONE | Carcasa/pantalla 3D por mano, total público correcto y ases, sin filtración oculta ni duplicación permanente del HUD; transición sutil. H5-REF-02. | T19; H1. |
| H5-T21 | Maniquí anatómico e interacción de equipo. | DONE | Estación con cinco espacios, piezas reales, arrastrar/equipar/retirar, selección+ranura, ratón/tacto, inválidos/bloqueos y básico gratis usando H3/H4; persistencia. H5-REF-03, V-029. Desplazamiento táctil de bandejas largas comprobado en V-030. | D-050; H3/H4. |
| H5-T22 | Secuencias visuales reutilizables y bloqueo seguro. | DONE | Coordinar cámara/objetos/efectos/audio; eventos idempotentes, finalización/skip/cancelación y recuperación; modelo autoritativo, sin pagos en animaciones. | D-050; presentación/controlador actual. |
| H5-T23 | Apuesta, X-RAY y resolución del ojo. | DONE | Instrumento entrega ojo y sangre discreta, X-RAY temporal revela carta real sin consumir, retorno/conservación/pérdida/PUSH/cooldown coherentes; apuestas y habilidad separadas. H5-REF-04–06. | T22; H2. |
| H5-T24 | Validación y entrega del refinamiento H5. | DONE | H5-REF-01–07, regresión afectada, capturas reales, manual paso a paso, límites/rendimiento y documentación coherente; aceptación final expresa. | T19–23; H5-T18. |
| H5-T25 | Diagnosticar y corregir obstrucción del rostro. | DONE | Identificar malla/transformación causante, conservar máscara/prótesis y validar cámara normal con evidencia real. H5-FIX-01, V-031: 48 específicas y 332 de regresión renderizadas, sin fallos; aceptación artística recibida APP-016/D-053. | D-051; H5-T14. |
| H5-T26 | Simplificar y hacer legibles los CRT médicos. | DONE | ECG y pulso grandes; terminal con estado/67%/esquema, orientación y filtrado local; animación acotada. H5-FIX-02. | D-051; H5-T19. |
| H5-T27 | Sustituir maniquí 3D por ilustración anatómica 2D interactiva. | DONE | Asset original sin placeholder geométrico; cinco zonas reales/iconos, drag ratón/tacto, seleccionar ranura y confirmar, feedback/básico/persistencia H3/H4 intactos, sin dependencia 3D oculta. H5-FIX-03/04. | D-051; H5-T21. |
| H5-T28 | Regresión, evidencia y revisión de correcciones H5. | DONE | H5-FIX-01–05, capturas Godot, pruebas pertinentes y manual reproducible; documentación coherente, aceptación expresa antes del cierre. | H5-T25–27; H5-T29; H5-T24. |
| H5-T29 | Rostro esculpido y continuidad anatómica de brazos/manos. | DONE | Rasgos 3D propios sin fotografía facial estirada; brazos, muñecas, palmas y dedos conectados también al repartir; ojo/prótesis/identidad conservados, capturas reales y regresión. | D-052; H5-T25. |

**Límites:** no implementar runs completas/economía definitiva H6, progresión H7, todos los personajes/escenarios/efectos finales H8, ni alterar mecánicas por estética. Conservar blackjack, órganos, inventario, tienda, mazo, liquidación y guardado. Feedback audiovisual provisional solo cuando aporte valor.
**Cierre aprobado — 2026-10-23:** APP-016 APPROVED, D-053 ACCEPTED. Diecinueve tareas DONE y verificadas, 0 pendientes, 0 bloqueadas. Base T11–18 V-025–027; refinamiento T19–24 V-028–030; correcciones T25–29 V-031–035. Aceptación explícita de la entrega final; APP-014/015 conservan CHANGES_REQUESTED como historial. Cierre documental e integridad V-036, guía docs/H5_CORRECTIONS.md. Sin trabajo parcial ni bugs bloqueantes conocidos. En ese cierre H6 permanecía NOT_STARTED; D-054 autorizó su inicio después.

<a id="h6"></a>
## H6 — Runs, cuatro crupieres, economía de fichas y extracción

Estado: COMPLETED

**IDs conservados:** tareas/preguntas del anterior H5, ahora dentro de H6; ver equivalencia D-038.

**Objetivo:** cuatro enfrentamientos con resistencia económica por fichas, transferencias solventes y extracción en créditos solo sobre ganancias netas; elecciones tras 1–3 y extracción automática al derrotar jefe 4. Riesgo ×2 aprobado D-057 pagado en fichas desde el rival, sin anticiparlo a H2. D-011/018/019/020/021.
**Dependencias:** H5 visual completado para comenzar esta implementación; núcleo y liquidación H1, órganos/equipamiento H2–H3, contrato operativo compartido con H4, Q-H5-01–Q-H5-09. El sistema de fichas/encuentros pertenece a H6. Los contratos de identidad, resultado de mano y activación manual permiten integrar órganos sin reescribir su ciclo ni implementar H6 en H2.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H5-T01 | Concretar balance y contratos técnicos pendientes. | DONE | Concretar capital fijo, reservas progresivas, mínimo/máximo y tasa configurables PROVISIONAL autorizados D-054; precisión, compromiso/solvencia y migración aprobados APP-017/018. Sin compra de fichas con créditos. Conservar reglas D-018–D-021; no extender automáticamente 100/10–40 de H1. | Autorización H6; Q-H5-01–Q-H5-06; contrato operativo H4-T01 sin ciclo de implementación. |
| H5-T02 | Modelar enfrentamiento, resistencia y condiciones de derrota. | DONE | Saldo propio del rival sin HP separado; derrota solo a cero, saldo positivo bajo mínimo no lo derrota. Jugador pierde si no cubre mínimo aplicable, sin última mano all-in; decisión tras liquidación completa y animaciones terminadas, no durante reparto/turnos. | H5-T01; D-018/019; Q-H5-05/06. |
| H5-T03 | Configurar crupieres, jefe y capital progresivo. | DONE | Crupieres 1–3 y jefe 4 con capital inicial estrictamente mayor por posición, cifras aprobadas o PROVISIONAL según autorización D-054; variaciones/reglas especiales solo si autorizadas, sin condiciones extra de victoria ni recompensas inventadas. | H5-T01/02; Q-H5-01/03. |
| H5-T04 | Flujo de cuatro rivales y conservación de fichas. | DONE | Mantener todas las fichas del jugador entre rivales; recorrido máximo hasta jefe 4 sin quinto; derrota o extracción terminan según D-018–D-020; sin encuentros duplicados, transición solo después de animaciones. | H5-T02/03/08; H3; D-011/018/019/020. |
| H5-T05 | Elección tras 1–3 y extracción automática tras jefe 4. | DONE | CONTINUAR/EXTRAER solo al derrotar rival 1, 2 o 3, no por ganar una mano. Jefe derrotado termina y extrae sin otra opción continuar. UI presenta saldos/resultados según acuerdo Q-H5-06. | H5-T04; D-018/020. |
| H5-T06 | Extracción neta, pérdida temporal y persistencia. | DONE | Convertir una sola vez max(0, fichas_finales - fichas_iniciales) con tasa configurable PROVISIONAL autorizada D-054 y redondeo aprobado; misma base en extracción del jefe. No convertir capital completo ni asumir 1:1. Fracaso pierde fichas temporales, conserva créditos previos; ×2 no da créditos directos ni bonus diferido. | H5-T01/05; H3-T05; contrato H4; Q-H5-02/04; D-020/021. |
| H5-T07 | Integración, pruebas y cierre H6. | DONE | Cubrir conservación de fichas por mano, sin negativos, residual obligatorio, natural limitado, falta de mínimo, no all-in jugador, orden animaciones/derrota, cuatro rivales, extracción neta automática/manual, créditos preservados, ×2 limitado/duplicados y casos especiales aprobados; regresión H1/órganos, aceptación y cierre identificados. | H5-T02–H5-T06, H5-T08–H5-T10; docs/APPROVALS. |
| H5-T08 | Liquidación solvente entre jugador y crupier. | DONE | Apuesta financiable por ambos; victoria 1:1/natural nominal 3:2 con beneficio limitado al capital pagable, empate neto 0, derrota pierde apuesta. Cada ganancia se resta al rival una vez. Si 0 < rival < mínimo: apuesta obligatoria igual a su saldo, selector bloqueado. Ejemplos de GAME_DESIGN y precisión/compromisos acordados cubiertos. | H1-T02/03; H5-T01/02; Q-H5-04/05; D-019. |
| H5-T09 | Resolver condiciones y excepciones de oferta ×2. | DONE | Aprobación identificada de aparición/frecuencia/umbral/probabilidad, aceptación, carta obligatoria o no, cumplimiento, rechazo, límite de ofertas, empate, derrota propuesta, natural y órganos. No adoptar 15–19/45% ni penalización doble por defecto; no manipular mazo. | H5-T01; Q-H5-07/08/09; D-021/022; docs/APPROVALS. |
| H5-T10 | Oferta ×2, UI de decisión y pago inmediato en fichas. | DONE | Con condiciones aprobadas, aceptar oferta y ganar normal paga min(apuesta × 2, saldo_disponible_crupier); mismo débito al rival y crédito en fichas al jugador en la única liquidación de mano. Sin créditos directos, bonus de extracción ni duplicación; UI y efectos especiales validados, estado/orden del mazo íntegros. | H1-T02/03/04; H5-T04/08/09; economía D-020; contrato de órganos D-025/014/027. |

**Cierre aceptado D-063/APP-020, 2026-10-24:** diez tareas DONE, diez verificadas, cero pendientes/bloqueadas. V-037–041/V-045–046 conservados; no hay trabajo H6 parcial. Balance provisional y límites de móvil físico declarados. H7 autorizado después de forma expresa D-064; no se inicia H8.

<a id="h7"></a>
## H7 — World Hub, taller y acceso a casinos

Estado: COMPLETED

**Objetivo:** Mapa 3D low-poly como entrada fuera de run activa, taller real y Casino 01; ubicaciones futuras informativas y compra única preparada sin vender contenido inexistente.
**Dependencias:** H6 COMPLETED, reanudación expresa D-064. Prototipo V-042–044 ampliado; selección/panel/cámara/transiciones y F5 con guardado normal implementados/verificados V-048. La suspensión D-062 es histórica.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H7-T06 | H7-A: auditoría, reorganización y contratos de navegación. | DONE | Fuentes reales contrastadas; H6 COMPLETED/APP-020 APPROVED; IDs e historia preservados; D-058–061 y propuestas separadas; arquitectura y alcance H7 documentados. | Encargo master 2026-10-24; H0–H6 existentes. |
| H7-T07 | H7-B: mapa 3D e interacción vertical. | DONE | Escena inicial ligera con edificios diferenciables, iconos accesibles, cámara estable, créditos, estados disponible/bloqueado/contenido pendiente; ratón/tacto y cinco ventanas. Sin lista plana ni mundo abierto. | H7-T06; arte H5. |
| H7-T08 | H7-C: taller e inventario real desde mapa. | DONE | Comprar/equipar/básicos con el perfil único; regreso visible; entrar/salir no inicia run ni duplica unidades; equipo persiste y prepara la siguiente run. | H7-T07; H3/H4; D-059. |
| H7-T09 | H7-D: casino, resultado, retorno y desbloqueos. | DONE | Casino 01 inicia una sola run con introducción H6; terminal muestra resultado y vuelve al mapa sin autorreinicio; run activa se reanuda. Desbloqueo atómico/idempotente en créditos y persistencia; destinos sin contenido no cobran ni se habilitan. Migración preserva perfil y mesa. | H7-T07/08; H6; D-059; precios finales OPEN. |
| H7-T10 | H7-E: regresión, revisión y cierre. | DONE | Diez casos obligatorios del master, guardado/reinicio/errores, H6 y taller, geometría/render/tacto, evidencia real y guía F6 aislada. Aceptación expresa antes de cerrar o iniciar H8. | H7-T06–09; docs/APPROVALS. |

**IDs:** H7-T01–05 siguen siendo ampliación artística, ahora en H12. Los nuevos IDs T06–10 no los sustituyen ni reutilizan. H7 reanudado D-064. T06 contrasta el nuevo alcance; evidencia del prototipo reutilizada. Equivalencia de fases nuevas: A→T06, B→T07, C→T09 (datos/desbloqueo), D→T08, E→T09 (casino), F→T10. No se renumeran IDs. H8/H9 no están autorizados para ejecución ahora.

**Cierre aceptado, 2026-10-25:** APP-021 APPROVED, D-065 ACCEPTED; cinco tareas DONE/verificadas, cero pendientes/bloqueadas. V-048:393 comprobaciones renderizadas finales,419 headless incrementales diferenciadas,28 PNG/cinco ventanas. V-049: importación y auditoría documental/integridad. V-050: cierre e integridad sin cambios de código. Guía de diez recorridos [H7_REVIEW](docs/H7_REVIEW.md). No quedan unidades de implementación parciales ni bugs bloqueantes conocidos. Entrega artística aceptada con límites de tacto simulado y destinos futuros sin contenido declarados; H8 no se inicia.

<a id="h8"></a>
## H8 — Encounter Engine

Estado: COMPLETED

**Objetivo:** Objetivos, presión, fases, habilidades y ofertas sobre el blackjack/economía existente; compatibilidad de bancarrota H6 sin crear otro motor.
**Dependencias:** H7 COMPLETED/APP-021; encargo H8 autorizado D-066, D-060. H8-T01–06 conservados en H12.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H8-T07 | H8-A: auditoría y migración de encuentros. | DONE | Adaptar RunSession y EncounterContext reales, definir fronteras/eventos sin duplicar economía; propuesta técnica revisable. | H7 aceptado; autorización H8. |
| H8-T08 | H8-B: objetivos y bancarrota compatible. | DONE | Objetivo serializable separado de saldo económico; bancarrota conserva exactamente H6; estados terminales únicos e incapacidad económica explícita para otros objetivos. | H8-T07; H6. |
| H8-T09 | H8-C: presión universal configurable. | DONE | Valor/límites/fuentes/umbrales/consumo/reacciones; distinta de objetivo/fichas/HP. Alcance inicial DEV ampliado por D-067/T14–18 con fórmula universal, sin alterar mazo. | H8-T08; Q-H8-02. |
| H8-T10 | H8-D: fases y habilidades declaradas. | DONE | Estados/efectos anunciados, duración/restricciones y serialización; sin fases infinitas ni habilidades definitivas inventadas. | H8-T08/09; reglas por crupier. |
| H8-T11 | H8-E: ofertas y manos decisivas opcionales. | DONE | Aceptar/rechazar, validar/reservar recursos, resolver/cancelar una vez; informar WIN/LOSE/PUSH/rechazo/reaparición; no activar forzosamente por umbral. | H8-T08–10; Q-H8-03. |
| H8-T12 | H8-F: validación del motor y cierre. | DONE | Aprobación APP-023/D-068 registrada; cierre e integridad auditados en V-065. Regresión H6, persistencia/transiciones, telemetría DEV y evidencia técnica vigentes. | H8-T07–11/13–18; APP-023. |

**Ampliación definitiva D-067:** T07–11 conservan evidencia de la entrega anterior, sin acreditar los requisitos ampliados. T12 verificada tras T13–18 y cerrada por APP-023/D-068. Nuevas unidades:

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H8-T13 | Auditoría y contratos definitivos P/F/H/M/E/G. | DONE | Diferencias reales, orden determinista, migración compatible y especificación aceptada documentados. | D-067; V-056. |
| H8-T14 | Presión aprobada y rachas por resolución. | DONE | 0–100, natural20/normal10/racha5–10/derrota−10/PUSH0, una actualización lógica y reset por encuentro. | H8-T13. |
| H8-T15 | Condiciones y cola de umbrales. | DONE | AND/OR, puntual/persistente, orden/identidad/rearme/consumo al ejecutar y descubrimiento al presentar, cancelación/revalidación/sin bucles. | H8-T14. |
| H8-T16 | Fases reversibles y habilidades múltiples. | DONE | Conjuntos finitos sin máximo mecánico, prioridades/retornos, una transición por resolución, activación/caducidad/conflictos atómicos. | H8-T15. |
| H8-T17 | Ofertas múltiples y resolución segura entre manos. | DONE | Desbloqueo/validez/expiración/repetición, WIN/LOSS/PUSH explícitos, recursos/objetivo/insolvencia, sin bloqueo ni liquidación doble. | H8-T16. |
| H8-T18 | Integración, presión visible, persistencia y regresión ampliada. | DONE | Barra junto a rival/número/delta/marcas descubiertas, movimiento reducido/avisos secuenciales, pruebas/documentación y revisión. | H8-T14–17. |

**Cierre aprobado,2026-10-26:** APP-023 APPROVED/D-068; doce tareas DONE/verificadas,0 pendientes/bloqueadas. V-063:11419 headless y405 renderizadas,0 fallos finales;11 capturas/cinco ventanas/cinco procesos. V-064: auditoría de entrega; V-065: cierre documental e integridad sin cambios de código. [Revisión H8X-01–12](docs/H8_REVIEW.md). No código parcial ni bugs técnicos bloqueantes conocidos; sin móvil físico. H9/H10 sin iniciar.

<a id="h9"></a>
## H9 — Encounter Families

Estado: COMPLETED

**Objetivo:** siete familias completas y reutilizables según D-069, sobre H8 aceptado. El nuevo encargo sustituye el alcance anterior de prototipos; no crea crupieres H10.
**Dependencias:** H8 COMPLETED/APP-023/D-068. Reutilizar liquidación, presión, fases, habilidades, ofertas, inventario y perfil reales. APP-024/025 APPROVED, D-070/071; cobertura/ciclo de vida concretados.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H9-T01 | Bankruptcy y solvencia. | DONE | Cobertura previa/tope D-070 implementados;46 comprobaciones propias+1006 economía pasan. Aviso comprobado renderizado en T08, V-075. | H9-T09; APP-024. |
| H9-T02 | El Collar completo. | DONE | 60s reales, decisiones5s/autoplantarse, espera2s/autorreparto, timeout y reembolso atómico, muerte súbita legal, órgano50/50, pausa/abandono/guardado/UI. | H9-T09; D-061/067/069; APP-024/025. |
| H9-T03 | Forced Wager: secuencia obligatoria del jugador. | DONE | Escalones explícitos; WIN/LOSS consumen, PUSH repite; órgano/alternativa/requisito futuro anunciado; objetivo económico y solvencia. Sustituye prototipo de implante rival. | H9-T09; D-069. |
| H9-T04 | Price of Freedom: pagar voluntariamente. | DONE | Precio/moneda explícitos, pago único y victoria posterior, seguir jugando, insolvencia con alternativa válida y cambios anunciados. | H9-T09; D-069. |
| H9-T05 | Hand Countdown: meta económica por manos. | DONE | WIN/LOSS/PUSH consumen una, cancelación previa no; objetivo prevalece en última mano, contador no negativo y modificadores explícitos. | H9-T09; D-069. |
| H9-T06 | Dismantlement: componentes y decisivas. | DONE | IDs/estados/dependencias finitos, desbloqueo, extracción única y consecuencias H8, reintento por defecto/PUSH disponible; recompensa solo declarada. | H9-T09; D-069. |
| H9-T07 | Last Organ: órgano crítico del jugador. | DONE | Unidad disponible validada, decisiva voluntaria, WIN conserva/victoria, LOSS pérdida única/derrota, PUSH sin terminal y reintento; pérdida anticipada/cancelación. Sustituye prototipo de órganos del rival. | H9-T09; D-069. |
| H9-T08 | Integración final, regresión y cierre. | DONE | Siete familias configurables con UI/guardado, H0–H8 sin regresión, pruebas y matriz/documentación/evidencia; aceptación antes de H10. | H9-T01–07/09; propietario. |
| H9-T09 | Auditoría y contratos comunes de familias. | DONE | Comparar fuentes H8, contratos/configuración/persistencia/monedas, registrar sustituciones y dudas, infraestructura común probada sin otra economía. | D-069; H8 aceptado. |

IDs T01–08 conservados. D-069 reemplaza los conceptos anteriores de T03/T07 y completa T04–06; no se presenta aquella planificación como código. [Especificación](docs/milestones/H9_ENCOUNTER_FAMILIES.md).

**Entrega aceptada el 2026-10-29:** APP-027 APPROVED/D-073; nueve tareas DONE, H9 COMPLETED. Evidencia V-074/075/076 conservada; cierre documental V-077. El mismo mensaje autoriza H10 por separado, D-074.

<a id="h10"></a>
## H10 — Casino 01: The Operating Room

Estado: COMPLETED

**Objetivo:** Cuatro crupieres definitivos con identidad mecánica, personalidad y curva propia; conservar el arte y núcleo existentes.
**Dependencias:** H7/H8/H9 aceptados; prompt maestro D-074 autoriza el contenido H10. Implementación, auditoría y decisiones aceptadas en [H10](docs/milestones/H10_CASINO_01.md). H11/H12 fuera de alcance.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H10-T01 | Definir cuatro encuentros e identidad. | DONE | Condición, habilidades, presión y fases elegidas y aprobadas por rival; sin adoptar automáticamente prototipos. | H9 aceptado; Q-H10-01. |
| H10-T02 | Integrar rivales 1–3. | DONE | Recorrido, economía y presentación según sus diseños aprobados, objetivos claros y sin bloqueos. | H10-T01. |
| H10-T03 | Integrar jefe final y recompensa. | DONE | Clímax, fases y recompensa explícitos; extracción H6 conservada salvo decisión aprobada. | H10-T01/02; contrato de recompensas. |
| H10-T04 | Presentación y curva de dificultad. | DONE | Personalidad audiovisual distinguible, ritmo medido y balance configurable; 4–8/8–12 manos solo hipótesis, no resultado forzado. | H10-T02/03; arte H5. |
| H10-T05 | Validar run completa y aceptar casino. | DONE | Cuatro encuentros, órganos, economía, guardado, navegación/arte y aprobación expresa del casino. | H10-T01–04. |

**Cierre aprobado,2026-10-30:** APP-031 APPROVED/D-078, respuesta «CIERRA H10». Cinco tareas DONE/verificadas,0 pendientes/bloqueadas. Evidencia V-080/081:27461 headless y848 renderizadas,0 fallos finales; V-082 auditoría de entrega. V-083 confirma cierre documental e integridad sin nuevas ejecuciones Godot. Arte propio y balance/audio provisionales aceptados dentro del alcance entregado; sin móvil físico. H11/H12 no autorizados. [Revisión H10-R01–16](docs/testing/H10_TEST_PLAN.md).

<a id="h11"></a>
## H11 — World Progression y expansión

Estado: COMPLETED

**Alcance vigente D-079/081:** nuevos casinos, recompensas de créditos/progreso, desbloqueos, variedad y balance; catálogo orgánico actual, sin nuevos implantes ni órganos de premio. Conserva tareas del antiguo H7 con sus IDs H6-T01–05; el mecanismo básico de compra de ubicaciones se adelanta a H7, el catálogo/contenido y progresión permanecen aquí.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H6-T01 | Definir progresión y reglas de recompensas. | DONE | APP-032/033: cadena75/150/250, bonus100/150/200; conservar D-012 sin nuevos órganos, alcance orgánico concretado D-081. | H10; D-079/080/081. |
| H6-T02 | Casinos y desbloqueos persistentes. | DONE | Contenido/progreso de nuevos casinos sobre el desbloqueo básico H7; configuración de capital inicial del jugador y mínimos/máximos por casino compatible con H6/H7, sin compra del capital con créditos ni extrapolación de valores H1. | H6-T01; H6; H3-T05; Q-H5-03/05; D-020. |
| H6-T03 | Integración del catálogo COMMON existente con la expansión. | DONE | D-081 sustituye obtención de nuevos COMMON por preservación/verificación: descubrir no concede/equipa; compra/descuento/pérdida/recompra mantienen identidad y progreso entre casinos. Sin regalos. | H6-T01/02; H4; APP-033. |
| H6-T04 | Recompensas por casino y preservación de reglas RARE/UNIQUE. | DONE | D-081 sustituye contenido orgánico nuevo no especificado: bonus/progreso únicos por casino, reglas RARE/UNIQUE conservadas/verificadas con fixtures; sin unidades regaladas ni recompra normal UNIQUE. | H6-T01/02; H3/H4; APP-032/033. |
| H6-T05 | Pruebas de progresión y cierre H11. | DONE | Cuatro casinos jugables, compra/recompensa repetida y recuperación, catálogo/órganos conservados, siete familias, procesos/UI/migración y regresión H0–H10; aceptación/cierre expresos. Alcance D-081 sin nuevos RARE/UNIQUE. | H6-T02–04; H11-T01–03. |
| H11-T01 | Tres casinos, doce rivales y balance configurable. | DONE | Casino02/03/04 con cuatro encuentros cada uno, siete familias reutilizadas, objetivos/fases/habilidades/ofertas explícitos, balance medido y provisional; catálogo orgánico actual D-081. | H10; H6-T01; H11-T02. |

**Alcance autorizado D-079:** World Expansion con Casino02/03/04, cuatro rivales cada uno, mapa/destinos configurables, requisitos AND/OR, compras/progreso/recompensas persistentes, presentación y regresión H0–H10. [Plan y decisiones](docs/milestones/H11_WORLD_EXPANSION.md). APP-032/033 aprobadas D-080/081; rutas/premios provisionales y catálogo orgánico actual confirmados.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H11-T02 | Arquitectura de contenido y validación del mundo. | DONE | Catálogo/destinos/configuración reutilizados, requisitos AND/OR y ciclos, guardados anteriores y progreso por casino; sin motor/economía paralelos. | H10; D-079. |
| H11-T03 | Presentación de expansión y navegación móvil. | DONE | Tres ambientes propios, doce identidades, diálogos/audio/UI reutilizados, cinco ventanas y límites de assets explícitos. | H11-T01/02; H6-T02. |

**Cierre aprobado, 2026-11-01:** APP-034 APPROVED/D-082 ACCEPTED, respuesta «Si, cerreamos h11». Ocho tareas DONE/verificadas, cero pendientes/bloqueadas. Evidencia V-084–087: 71763 comprobaciones headless y 1447 D3D12, cero fallos finales; auditorías V-088/089. Cierre documental e integridad V-090 sin repetir Godot. Presentación entregada y carácter provisional del balance/audio aceptados; límites de móvil físico, escucha crítica y exportación conservados. H12 NOT_STARTED. [Entrega](docs/milestones/H11_WORLD_EXPANSION.md).

<a id="h12"></a>

## H12 — Pulido y publicación móvil

Estado: BLOCKED

**Alcance:** pulido audiovisual aceptado APP-035/D-084, accesibilidad, optimización, dispositivos, balance y preparación de publicación. Tareas heredadas H7-T01–05 y H8-T01–06; conserva sus criterios, no implica ejecución ni publicación autorizada. Dependencias actuales: H7–H11 según contenido y aprobación de candidato.

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H7-T01 | Concretar ampliación artística y alcance de assets/audio. | DONE | APP-035/D-084: lista de recursos actuales y nuevo icono aceptados como excepción audiovisual v1.0; procedencia/licencias y legibilidad auditadas. No rehacer la aprobación inicial H5-T11. | H5/H10; Q-H7-01. |
| H7-T02 | Ampliar mesas y escenarios 3D de cámara fija. | DONE | D-084 conserva las cuatro salas actuales sin contenido adicional; encuadre vertical/lógica desacoplada y mesa/cámara H5 verificados en regresión. | H7-T01; H5. |
| H7-T03 | Ampliar/pulir iluminación, materiales y aspecto retro. | DONE | Presentación existente coherente/legible aceptadaD-084; costes y optimización medidos en Windows disponible. La verificación de costes en móviles queda obligatoria en H8-T03, sin atribuirla aquí. | H7-T02; H5. |
| H7-T04 | Integrar personajes finales, animaciones, audio y pulido. | DONE | D-084 acepta conservar assets/animaciones/audio e icono con excepción v1.0; mezcla/UI integradas y verificadas sin cambiar reglas, inventario o tienda. No se declara escucha física. | H7-T01–H7-T03; H6/H7; alcance contenido/audio acordado. |
| H7-T05 | Revisión de ampliación artística, regresión y cierre artístico H12. | DONE | Dirección/presentación conservadas, regresión y revisión visual realizadas; APP-035/D-084 acepta la unidad artística. No constituye cierre de H12 ni QA físico. | H7-T02–H7-T04. |
| H8-T01 | Definir matriz de dispositivos y objetivos. | BLOCKED | Versiones mínimas, equipos, orientación, objetivos de rendimiento y canal de distribución aprobados. | Q-H8-01. |
| H8-T02 | Tacto, áreas seguras y ciclo de vida. | BLOCKED | Juego real en Android/iOS; botones, recortes, pausa/reanudación y cierres comprobados; incidencias registradas. | H8-T01; dispositivos. |
| H8-T03 | Medición y optimización. | BLOCKED | FPS/tiempos/memoria medidos en objetivos acordados; ajustes justificados y regresión sin degradar gameplay. | H8-T01/02; versión candidata. |
| H8-T04 | Exportación y firma Android/iOS. | BLOCKED | Presets y cadena de construcción reproducibles; paquetes firmados instalables en dispositivos, sin secretos en Git. | H8-T01; herramientas y credenciales autorizadas. |
| H8-T05 | QA offline, guardado y entrega completa. | BLOCKED | Matriz funcional/ciclo de vida aprobada ejecutada; recuperación de guardado y partida sin red verificadas. | H8-T02–H8-T04; H3–H7. |
| H8-T06 | Distribución y cierre de versión. | TODO | Materiales/requisitos del canal revisados, candidato aceptado y publicación autorizada expresamente; cierre del hito aprobado. | H8-T05; Q-H8-01; aprobación del usuario. |

**Pendiente:** H8-T01–05 BLOCKED por equipos/matriz/toolchain/firma y pruebas físicas; H8-T06 TODO hasta candidato y autorización. Ninguna cuenta o publicación se presupone autorizada. El prompt permite documentar ausencia de entorno, pero no acredita los criterios móviles.


**Encargo H12 D-083, 2026-11-01:** estabilización y preparación v1.0, sin expansión ni publicación automática. Las once tareas heredadas conservan sus IDs y criterios; estas unidades concretan auditoría, correcciones, UX, balance y gates del prompt. [Plan](docs/milestones/H12_POLISH_AND_RELEASE.md).

| ID | Tarea y descripción | Estado | Criterios de aceptación | Dependencias |
| --- | --- | --- | --- | --- |
| H12-T01 | Auditoría integral H0–H11 y herramientas. | DONE | Matriz contrastada con fuentes/pruebas, inventario, entorno, incidencias P0–P3 y límites reales. | D-083; H11 COMPLETED. |
| H12-T02 | Correcciones e integridad de release. | DONE | P0/P1 de código detectados reproducidos/corregidos; propiedades, migraciones, transacciones y regresión ejecutadas sin ocultar errores. El bloqueo de entorno B006 sigue abierto en H8-T04 y no permite GateB. | H12-T01. |
| H12-T03 | UX, onboarding contextual, ajustes y accesibilidad. | DONE | Ayuda progresiva consultable y persistente, controles/áreas seguras/pausa y preferencias verificadas; localización auditada y límites explícitos. | H12-T01; reglas existentes. |
| H12-T04 | Balance reproducible de release. | DONE | Simulaciones sembradas, políticas/métricas/límites, riesgos y valores documentados sin cambios de reglas ni balance no aprobado. | H12-T02; H11. |
| H12-T05 | Paquete de publicación y evaluación de gates. | DONE | Documentos obligatorios, metadatos borrador, privacidad auditada, fuentes oficiales, checklist y gates respaldados; pendientes identificados sin publicación. | H12-T01–04; estado/bloqueos de H8-T01–06 auditados, sin exigir aquí publicación. |

**Consolidación2026-11-06:** diez tareas DONE, seis pendientes (cincoBLOCKED/unaTODO). V-094:99651checks headless; V-095:1500D3D12, pack12checks, exportAPK falla por entorno y benchmark documentado. APP-035/D-084 concreta la aceptación audiovisual; no se eliminan IDs ni obligaciones de plataforma. H12 BLOCKED, no COMPLETED ni RC. [Siguiente acción](PROJECT_STATUS.md#next_action).
