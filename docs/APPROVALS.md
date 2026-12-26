# Aprobaciones de Organ Blackjack

## Estado actual de aprobaciones

**INF-T01, 2026-12-26:** subida autorizada por D-091; APP-041 APPROVED, respuesta literal «Público — aprobar APP-041». Destino `alejandrodapenasanz/organ-black-jack`, público; [alcance, pasos y respuesta](GITHUB_UPLOAD.md#app-041--nombre-y-visibilidad-del-repositorio). Las aprobaciones V2 APP-036–040 ya fueron respondidas según D-086–090; no volver a solicitarlas.

**V2, 2026-11-11:** encargo D-085 ACCEPTED. APP-036–040 APPROVED según D-086–090; aprobación de reglas y ejecución se distinguen. V2 sigue en desarrollo y H12 conserva su bloqueo móvil.

## Decisiones V2 aprobadas

| ID | Hito/tareas y objeto concreto | Documento, revisión y respuesta |
| --- | --- | --- |
| APP-036 | V2-T02/04/06/11: banca, créditos, rondas, insolvencia, orden/visibilidad y reanudación. APPROVED, D-086. | [Propuesta A y alternativa finita, con siete casos verificables](v2/COMPETITIVE_BLACKJACK_RULES.md#app-036--reglas-propuestas-para-el-primer-duelo). Responder «Apruebo APP-036: propuesta A» o indicar ajustes. |
| APP-037 | V2-T02/06: PUSH/cooldown y compromiso orgánico solo en Duelo. APPROVED, D-087. | [Propuesta y casos WIN/LOSS/PUSH/cancelación/reinicio](v2/ECONOMY_AND_ORGANS.md#app-037--propuesta-orgánica-del-duelo). Responder «Apruebo APP-037: PUSH conserva en Duelo» o «APP-037: mantener PUSH50/50» o ajustes. |
| APP-038 | V2-T02/05/07/11: ocho cartas, límites, costes, ventanas y defensas. APPROVED, D-088. | [Catálogo exacto y casos de revisión](v2/SPECIAL_CARDS_DESIGN.md#app-038--catálogo-y-ventanas-propuestos). Respuesta ya recibida; no volver a solicitar. |

Resultado esperado: contratos inequívocos para implementar y probar, sin modificar reglas de campaña. Los documentos enlazados contienen pasos concretos y alternativas; no afirman funcionalidades disponibles. Origen: [AGENTS](../AGENTS.md), «Pregunta antes de resolver ambigüedades relevantes sobre órganos, economía, balance […] UX con decisiones del jugador»; prompt v2 mantiene propuestas y prohíbe sustituir reglas antiguas silenciosamente. Respuestas recibidas el2026-11-11: ?Apruebo APP-036: propuesta A?, ?Apruebo APP-037: PUSH conserva en Duelo?, ?Apruebo APP-038: cat?logo propuesto?. No volver a solicitar estas decisiones. Aprobaci?n de dise?o no acredita implementaci?n ni cierre.

## Historial de estado anterior

## APP-039 y APP-040 — Transición de campaña y paridad orgánica

APPROVED,2026-11-11, D-089/090. Respuestas literales: ?Apruebo APP-039: tutoriales separados y cl?sicos conservados? y ?Apruebo APP-040: paridad de ojo?. APP-039/V2-T08: [recorridos tutoriales, preservación de clásicos y casos de migración](v2/CAMPAIGN_REWORK.md#app-039--conservar-encuentros-y-añadir-recorridos-de-aprendizaje). Responder «Apruebo APP-039: tutoriales separados y clásicos conservados» o ajustes. APP-040/V2-T04/06/07: [paridad de ojo, preparación y pruebas esperadas](v2/BOT_ARCHITECTURE.md#app-040--paridad-de-órgano-y-acceso). Responder «Apruebo APP-040: paridad de ojo» o ajustes. Resultado esperado: transición explícita sin alterar guardados/reglas aceptadas, y preparación justa con catálogo actual. Pasos y alternativas en esos documentos. AGENTS exige consultar progresión y órganos; prompt no define estos contratos. El trabajo de motor/cartas continúa de forma independiente.

**H12: APP-035 APPROVED/D-084, registrada2026-11-06.** Excepción audiovisual de v1.0 y nuevo icono, propuesta concreta en [H12_REVIEW_DECISIONS](release/H12_REVIEW_DECISIONS.md). No es aceptación ni cierre H12. Q-H8-01 necesita equipos reales para la matriz móvil.

**H11 COMPLETED, APP-034 APPROVED, 2026-11-01:** respuesta literal «Si, cerreamos h11», D-082 ACCEPTED. Ocho tareas DONE; entrega, aceptación y cierre registrados. APP-032/033 conservan rutas/recompensas y alcance orgánico aprobados. H0–H11 cerrados; H12 IN_PROGRESS por D-083.

**APP-031 APPROVED,2026-10-30:** respuesta literal «CIERRA H10». H10 COMPLETED/D-078, cinco tareas DONE. APP-028/029/030 implementadas; ninguna aprobación H10 pendiente. H11 autorizado posteriormente D-079; H12 sin iniciar.

**APP-027 APPROVED,2026-10-29:** el usuario acepta todo H9 y autoriza H10. H9 COMPLETED/D-073; H10 autorizado D-074, actualmente COMPLETED/APP-031/D-078. [Entrega aceptada H9](H9_REVIEW.md).


**H9 autorizado D-069,2026-10-26:** APP-024/025/026 APPROVED concretan cobertura de pagos, ciclo de vida Collar y crítico en cooldown. H8 cerrado; no se vuelve a solicitar APP-023.

**APP-023 APPROVED, 2026-10-26:** entrega ampliada D-067 aceptada y H8 COMPLETED por D-068. [Doce recorridos actuales H8X-01–12](H8_REVIEW.md);11419 headless y405 renderizadas,0 fallos finales,11 capturas. Aceptación/cierre recibidos; doce tareas DONE y H9 sin iniciar. Las pruebas técnicas corresponden al agente; no se exige otra confirmación para H8.

**APP-022 CHANGES_REQUESTED, 2026-10-25:** El propietario exige ampliar H8 mediante D-067 antes de cerrar; entrega previa conservada como historial. H9 NOT_STARTED. [Historial y guía actual](H8_REVIEW.md). No se solicita aprobar cifras/contenido definitivo ni publicar.

**APP-021 APPROVED, 2026-10-25:** «Apruebo APP-021: acepto y cierro H7; H8 sin iniciar». H7 COMPLETED por D-065; cinco tareas DONE. [Entrega aceptada](H7_REVIEW.md). H8 autorizado posteriormente D-066 y cerrado por APP-023/D-068; no volver a solicitar APP-021.

**APP-020 APPROVED, 2026-10-24:** «Acepto todo lo de h6, peudes cerrarlo. empezamos/retomamos h7». H6 COMPLETED por D-063; H7 autorizado explícitamente mediante el encargo nuevo D-064. No repetir reglas APP-017/018/019 ni suspensión ya sustituida D-062. La aceptación posterior de H7 ya está registrada en APP-021/D-065; H8 autorizado posteriormente D-066; H9 sin iniciar.

El historial de revisión «Revisaré antes de aprobar» y la rectificación D-062 se conservan en las fichas. No hay aceptación implícita del prototipo H7 ni autorización de publicación. Consultar DECISIONS y GAME_DESIGN antes de preguntar.

## Protocolo para nuevas solicitudes

APP-026 APPROVED,2026-10-27, H9-T07: interacción de cooldown con el órgano crítico de Last Organ. Caso y alternativas al final de este documento; no afecta al resto de H9.

Asignar el siguiente ID permanente `APP-NNN` antes de presentar una solicitud necesaria. Nunca reciclarlo ni repetir una decisión ya respondida. Registrar estado PENDING, APPROVED, REJECTED o CHANGES_REQUESTED, respuesta literal y fecha al recibirla. Una pregunta de diseño OPEN no supone aprobación ni requiere presentarse hasta bloquear su tarea.

La solicitud debe incluir:

1. **APPROVAL ID:** identificador único.
2. **Hito y tarea:** IDs y alcance autorizado.
3. **Qué aprobar:** resultado concreto y límites; no una aprobación genérica.
4. **Documento que consultar:** enlace y sección que contienen el resultado revisable.
5. **Pasos exactos para verificar:** acciones reproducibles adecuadas al cambio.
6. **Resultado esperado:** criterios observables, evidencia y limitaciones.
7. **Cómo responder:** «Apruebo APP-NNN: [alcance]» o «Rechazo APP-NNN: [ajustes]»; registrar también respuestas inequívocas equivalentes.

Si existe contradicción no resuelta por instrucciones explícitas, enlazar la pregunta Q correspondiente, identificar la solicitud y detener solo la decisión afectada. Seguir con el trabajo independiente. No crear trámites adicionales para cambios ya autorizados ni pedir ahora decisiones futuras que no bloqueen la documentación.

## Aprobaciones históricas preservadas

Los IDs siguientes se asignan **al registrar el historial el 2026-10-19**; no se afirma que aparecieran en las solicitudes originales. Las fechas y respuestas se conservan según D-010/D-016. No son solicitudes nuevas ni deben volver a preguntarse.

| APPROVAL ID | Hito/tarea y objeto aprobado | Estado | Fecha de aprobación | Respuesta del usuario y fuente |
| --- | --- | --- | --- | --- |
| APP-001 | H1-T08: aceptación del pulido, flujo entre manos y cierre H1. | APPROVED | 2026-10-18 | «Aprobar el cierre de H1; H2 sigue sin iniciar». D-010. |
| APP-002 | H0: cierre con H0-T01–H0-T04 DONE, entorno/documentación/Git verificados. | APPROVED | 2026-10-18 | «Apruebo el cierre de H0; H2 sigue sin iniciar». D-016. |

**Referencias para contrastar APP-001:** H1 en ROADMAP, fichas de PROJECT_STATUS y V-001–V-005 en [VALIDATION.md](VALIDATION.md). Verificar tareas DONE y resultados Windows, incluidos sus límites móviles. Resultado registrado: H1 COMPLETED; no autoriza H2.

**Referencias para contrastar APP-002:** H0 en ROADMAP, commit y V-008 en PROJECT_STATUS, D-016. Consultar `git rev-parse HEAD`, historial y exclusiones; contrastar el commit estable documentado sin exigir que las anotaciones posteriores estén dentro del propio commit inicial. Resultado registrado: H0 COMPLETED; no autoriza otro commit, GitHub ni H2.

Las reglas de combate/economía se registraron como ACCEPTED por su encargo y las propuestas como PROPOSED. El encargo posterior de H2 ya elige el ojo cibernético (D-026); no aprueba cerebro ni oferta aleatoria ×2.

## APP-003 — Usos del ojo y manos sin activación

- **Estado:** APPROVED, 2026-10-19. Respuesta literal del usuario: «Apruebo APP-003».
- **Hito/tareas:** H2-T01, H2-T03/04/05/06; Q-H2-01/02; propuesta D-027.
- **Origen de la consulta:** apartado 4.3 del encargo H2: «presenta una propuesta coherente y solicita aprobación antes de implementar el comportamiento correspondiente». D-014 ya resuelve el momento: manual, después de repartir, solo PLAYER_TURN. No se vuelve a preguntar.
- **Qué aprobar:** una activación del ojo por mano, sin coste adicional de fichas. Seleccionarlo en BETTING y pulsar Repartir compromete el órgano. Ese compromiso aplica victoria/cooldown, derrota/pérdida y PUSH/sorteo aunque no se active o no haya oportunidad de activarlo, incluidos naturales. La selección del órgano se limpia al finalizar cada mano para que arriesgarlo de nuevo sea explícito; la apuesta de fichas sigue conservándose como en H1.
- **Motivo:** riesgo asociado a la apuesta confirmada, sin excepciones ocultas por no pulsar la habilidad; consulta limitada y apuesta opcional consciente en cada mano.
- **Documento revisable:** esta ficha y D-027 en [DECISIONS.md](../DECISIONS.md). Reglas aprobadas; ejecución y evidencia se siguen por separado.
- **Pasos para revisar la propuesta:** (1) seleccionar ojo y Repartir; (2) considerar una mano normal y pulsar Consultar: se ve la carta real y el botón queda usado; (3) considerar Plantarse sin consultar: se aplica la misma tabla del órgano; (4) natural jugador: cooldown, natural crupier: pérdida, ambos naturales: sorteo PUSH una vez; (5) siguiente BETTING: sin órgano seleccionado, conservando el importe de fichas válido. Estos son casos de aceptación para la implementación posterior; no se afirma que estén disponibles en Godot aún.
- **Resultado esperado al solicitarla:** esos casos cubiertos por pruebas deterministas y demo Godot. Actualización: implementados y comprobados en V-010; revisión manual en APP-004. H3/H5, tienda, cerebro y ×2 siguen fuera.
- **Respuesta registrada:** «Apruebo APP-003». No volver a solicitar esta decisión. La aprobación no cierra H2.

**Rectificación posterior D-029:** el usuario solicita expresamente poder apostar también después de recibir cartas. H2-T07 conserva esta aprobación de usos/riesgos y amplía el primer compromiso al turno propio libre, incluido después de Pedir si continúa. No confundir la selección previa opcional con una obligación de apostar antes de repartir. Flujo vigente en [GAME_DESIGN.md](../GAME_DESIGN.md), comprobado en V-012; no requiere volver a preguntar APP-003.

## APP-004 — Revisión manual y cierre de H2

- **Estado:** APPROVED, 2026-10-19. Respuesta literal: «Apruebo APP-004: acepto y cierro H2; H3 sin iniciar». Registrada en D-028.
- **Alcance aceptado:** el ojo jugable y su apuesta opcional, riesgo/cooldown/PUSH, integración con animaciones y vuelta a apuestas, estados y controles; aceptación de H2-T02–06 y cierre de H2. H3–H8 permanecen NOT_STARTED. No autoriza commits ni publicación.
- **Documentos/archivos revisables:** [GAME_DESIGN.md](../GAME_DESIGN.md), [PROJECT_STATUS.md](../PROJECT_STATUS.md), evidencia V-010 en [VALIDATION.md](VALIDATION.md), `scripts/organs/`, controlador/UI, `scenes/organ_panel.tscn`, `resources/organs/cybernetic_eye.tres`; demo `tests/organ_review.tscn`.
- **Por qué requiere aceptación:** AGENTS, «Un hito solo pasa a COMPLETED […] y el usuario aprueba expresamente cerrarlo», y apartado de revisión manual del encargo H2. APP-003 solo aprobó reglas.

**Preparación exacta en Godot 4.7.2:**

1. Abrir `project.godot`. En FileSystem, abrir `tests/organ_review.tscn` y seleccionar el nodo raíz **OrganReview**.
2. En Inspector elegir **Scenario**. Pulsar **F6** para ese caso; la ventana indica revisión determinista y el número de caso. Son mazos/semillas de desarrollo, no cambios a la partida normal F5.
3. Para cada caso, primero **Apostar ojo** y luego **Repartir**. Se apuesta 20. Detener con **F8** para cambiar Scenario y volver a ejecutar.

| Scenario | Acciones después de Repartir | Resultado esperado |
| --- | --- | --- |
| Consulta y victoria | Consultar → Pedir → Plantarse. Intentar Consultar de nuevo. | Consulta 4 ♣ sin extraer; Pedir recibe 4 ♣; segunda consulta deshabilitada. WIN, +20, saldo 120; ojo conservado en cooldown. |
| Victoria sin activar | Plantarse sin Consultar. | WIN, saldo 120; ojo en cooldown igualmente. |
| Derrota | Plantarse. | LOSE, −20, saldo 80; ojo perdido y retirado del inventario de esta partida. |
| PUSH favorable | Plantarse. | PUSH, 0, saldo 100; texto favorable y ojo disponible. Al volver a apuestas, Apostar ojo y Repartir permiten usar la misma unidad contra el mismo crupier. |
| PUSH desfavorable | Plantarse. | PUSH, 0, saldo 100; texto desfavorable y ojo perdido. |
| Natural jugador | Esperar el reparto, sin habilidad activable. | BLACKJACK, +30, saldo 130; ojo en cooldown. |
| Natural crupier | Esperar el reparto. | LOSE, −20, saldo 80; ojo perdido aunque no hubo oportunidad de consultar. |
| Ambos naturales | Esperar el reparto. | PUSH, 0, saldo 100; sorteo favorable de esta semilla, ojo disponible. La otra rama PUSH está cubierta por el caso desfavorable. |
| Sin fichas | Plantarse. | Saldo 0 y ojo perdido; tras resultado/recogida aparece FIN DE PARTIDA. Nueva partida crea otra partida con saldo 100 y otro ojo de prueba. |

**Comprobaciones comunes:**

- Durante resultado se leen las cartas aproximadamente 1 s; después se recogen y desaparecen. No repartir/consultar/cambiar crupier durante animaciones, tampoco con doble clic. Saldo y resultado de PUSH no cambian al insistir.
- Tras recoger y con saldo suficiente, vuelve Repartir; importe 20 conservado, órgano deseleccionado y ninguna carta repartida automáticamente. Puede modificarse la apuesta antes de repartir.
- Con ojo en cooldown, jugar más manos no lo libera. **DEV · Siguiente crupier** entre manos lo vuelve disponible y cambia el número del crupier. En los casos de pérdida, ese botón mantiene el ojo perdido; no altera fichas ni mazo.
- Reiniciar el caso de revisión con F8/F6 crea una fixture nueva; no es recuperación dentro de la partida. En el juego normal, otra mano o crupier jamás reponen un ojo perdido.
- Comprobar también una mano sin Apostar ojo (F5 para partida aleatoria o caso de revisión): blackjack ordinario, sin habilidad ni riesgo de órgano. Revisar lectura y controles a distintos tamaños de ventana.

**Límites explícitos:** sin inventario/equipamiento completo, guardado, tienda, cerebro, ×2, capital del rival ni progresión H5. Pruebas Windows con ratón y D3D12; Android/iOS, tacto y áreas seguras físicos pendientes en H8. Rareza comercial del ojo de prueba sin asignar.

**Resultado de la solicitud:** aprobación expresa recibida; H2 COMPLETED y sus seis tareas DONE. Los pasos anteriores se conservan como guía reproducible de revisión. No volver a solicitar APP-003 ni APP-004; cualquier ajuste posterior se registra como trabajo nuevo autorizado. H3 sigue sin iniciar.

**Corrección posterior, sin nueva solicitud de cierre:** H2-T07/D-029 permite el primer compromiso durante el turno. Las seis tareas de esta aprobación conservan su cierre; la séptima es una corrección técnica solicitada después y verificada en V-012, sin atribuirle revisión manual del usuario. Para reproducirla en el mismo caso **Consulta y victoria**: F6 → Repartir sin seleccionar ojo → esperar las cartas → Apostar ojo → Consultar → Pedir → Plantarse. Debe verse 4 ♣, terminar con saldo 120 y ojo en cooldown. Para probar tras Pedir: reiniciar F8/F6 → Repartir → Pedir → esperar animación → Apostar ojo → Plantarse. Los naturales inmediatos sin órgano seleccionado no arriesgan el ojo. H3 sigue sin iniciar.

## APP-005 — H3: espacios, equipamiento y apuesta

- **Estado:** REJECTED, 2026-10-19; propuesta histórica D-032, sustituida por D-035 y la propuesta revisada D-036/APP-008. **Tareas:** H3-T01/02/03/05/06, Q-H3-01.
- **Respuesta literal:** «No, tienes equipados varios roganos, cada organo con su evntaja. Puedes utilizarlos un organo por mano, Si tienes mas dudas dime». Queda confirmado equipo simultáneo de varios órganos y elección de uno por mano; no se asume aprobada la propuesta de un solo espacio ni las otras reglas pendientes.
- **Qué aprobar:** reglas de producto necesarias para conectar el inventario y equipo con H2. Arquitectura y auditoría en [H3_PLAN.md](H3_PLAN.md); aún sin implementar.
- **Propuesta recomendada para H3:** un espacio `eye` sin izquierda/derecha. Varias unidades del mismo tipo en el inventario, sin límite de capacidad de gameplay en este hito; una sola equipada. Arquitectura parametrizable para futuros espacios, sin aprobarlos ahora. Para los especiales, solo puede apostarse el equipado y AVAILABLE; estar en el inventario no basta. La elegibilidad del básico se decide en APP-006. Máximo un compromiso por mano y flujo D-029 intactos.
- **Cambios de equipo:** permitidos en BETTING o GAME_OVER, sin animaciones ni selección/compromiso pendiente; nunca durante una mano. Equipar otra pieza guarda la anterior en inventario, no la destruye. Se puede guardar una pieza en cooldown; conserva su cooldown, por lo que reequiparla no lo evita. Victoria mantiene la pieza equipada; pérdida la elimina y vacía el espacio.
- **Inicio del perfil:** un ojo cibernético inicial equipado, concedido solo al crear un perfil nuevo. Partidas/reinicios posteriores no conceden otro ni restauran pérdidas. Unidades extra para comprobar duplicados serán fixtures de prueba, no premios gratuitos del juego.
- **Alternativas:** dos espacios de ojo con elección del órgano apostado (añade decisión UI y permite dos equipados); permitir apostar cualquier especial poseído (reduce el papel del equipo); bloquear completamente cambios durante el encuentro (menor flexibilidad). Elegir o ajustar cualquiera exige indicar las reglas resultantes; no se adoptan por defecto.
- **Motivo de la recomendación:** permite implementar y comprobar compatibilidad, pérdida y persistencia con el único especial funcional, dejando la anatomía final extensible y evitando eludir cooldowns.
- **Cómo revisar antes de aprobar:** leer esta ficha y H3_PLAN. Considerar dos ojos A/B: equipar B guarda A; una misma instancia no ocupa dos espacios; ganar con B lo deja en cooldown aunque se desequipe; perder B lo elimina y deja espacio vacío; reiniciar no lo repone. No hay botones H3 ejecutables todavía.
- **Respuesta:** «Apruebo APP-005» o «Ajustar APP-005: …». Aprueba estas reglas, no la aceptación visual ni cierre H3. El apartado 4 del encargo exige aprobar espacios/elegibilidad/cambios antes de implementarlos.

## APP-006 — H3: entrega y elegibilidad del reemplazo básico

- **Estado:** APPROVED, 2026-10-19; D-033 ACCEPTED. **Tareas:** H3-T01/04/06, Q-H3-01/Q-H4-01.
- **Respuesta literal:** «Apruebo APP-006 (recomendado)». Entrega, límite de un básico del tipo, no apostable y acceso provisional aprobados; no volver a consultarlos.
- **Ya aprobado y fuera de la pregunta:** D-030, básico gratuito del mismo tipo corporal, ninguna habilidad ni restauración del especial; otro especial necesario para recuperar efecto. Sin créditos ni venta en H3.
- **Propuesta recomendada:** una acción provisional «Solicitar reemplazo» en la vista de inventario, solo en BETTING o GAME_OVER sin animaciones y con el espacio compatible vacío. Puede usarse entre manos del mismo crupier en H3. Solicitud manual; no entrega automática al perder. Al aceptarla, equipa el básico en ese espacio.
- **Límites propuestos:** básicos no apostables. Como máximo un básico de ese tipo poseído, contando equipado y almacenado; sin reservas adicionales. Si ya existe uno, se equipa esa misma unidad sin crear otra. Doble solicitud con espacio ocupado no concede nada. Sustituirlo después por un especial guarda el básico como cualquier pieza; no es penalización ni coste. Sin limitación adicional de tiempo o fichas.
- **Alcance de acceso:** este mecanismo prueba la lógica de sustitución H3; no construye el taller comercial. La navegación y acceso definitivo al taller de H4/H5 siguen abiertos. La aprobación decidiría específicamente el acceso provisional durante la mesa H3.
- **Alternativas:** entrega automática inmediata cuando queda vacío el espacio (elimina la elección manual), o solicitud solo al terminar partida (deja jugar sin esa parte hasta entonces). Permitir apostar básicos o acumular reservas requiere definir expresamente sus consecuencias; no se infiere de que sean gratuitos.
- **Motivo de la recomendación:** prueba el ciclo completo sin una tienda, sin generar existencias ilimitadas ni órganos especiales; da acceso al reemplazo sin esperar a perder todas las fichas.
- **Cómo revisar:** leer esta ficha y D-030. Ejemplo: perder ojo → recoger cartas → abrir inventario → solicitar → ojo normal equipado, sin consulta; solicitar dos veces no añade otro. Equipar después un especial conserva el básico almacenado para reutilizarlo. Es un recorrido propuesto, todavía sin botones implementados.
- **Respuesta:** «Apruebo APP-006» o «Ajustar APP-006: …». El apartado 5 del encargo exige resolver entrega, reservas, destino y apuesta antes de implementarlos; no se pide aprobar de nuevo gratuidad/habilidades ni cerrar H3.

## APP-007 — H3: guardado, cierre de aplicación y reinicio

- **Estado:** APPROVED, 2026-10-19; D-034 ACCEPTED. **Tareas:** H3-T01/05/07, Q-H3-02.
- **Respuesta literal:** «Apruebo APP-007 (recomendado)». Perfil único, autoguardados, reanudación y recuperación aprobados; la dotación inicial remitida a APP-005 quedó concretada en APP-008, sin reabrir estas reglas de persistencia.
- **Propuesta recomendada:** un perfil local; guardado automático al aceptar cambios de inventario/equipo/reemplazo y cada acción que cambie la mesa, incluido compromiso, consulta, avance del crupier y resolución. Guardar antes de devolver el control; no depender solo de recibir aviso de cierre de la aplicación. Un fallo de escritura se comunica y no permite presentar la operación como guardada.
- **Cerrar/reabrir:** reanudar la mesa H1/H2 desde el último estado confirmado, incluso si había mano en curso. Conservar saldo/apuesta, cartas y orden restante, estado de turno/encuentro, órgano comprometido, cooldowns, uso del ojo y resultado/sorteo ya liquidado. Una animación puede reanudarse visualmente; nunca volver a pagar o sortear. Cerrar no implica pérdidas adicionales ni libera cooldowns. No implementa las cuatro etapas, extracción ni economía H5.
- **Nueva partida después de GAME_OVER:** conserva inventario/equipo y pérdidas, inicia otra mesa con las fichas H1 y otro encuentro, por lo que libera cooldowns según la regla existente; no concede otro especial. No añadir botón para abandonar una mano: el abandono de runs H5 sigue fuera del alcance.
- **Archivo ausente:** crea el primer perfil con la dotación aprobada APP-008. **Archivo corrupto o versión no soportada:** preservar el archivo y mostrar recuperación sin crash, sin inventario ni regalos inventados. Ofrecer Reintentar; crear perfil vacío solo con confirmación explícita del jugador, conservando el archivo anterior para recuperación manual. No restaurar silenciosamente copias antiguas que puedan resucitar órganos perdidos. Migraciones futuras explícitas y versionadas.
- **Alternativa:** no reanudar mesa y tratar el cierre con mano pendiente como abandono, perdiendo la apuesta de fichas y el órgano comprometidos; al volver empezaría otro encuentro. Es más simple técnicamente, pero introduce una consecuencia por cierre y no debe adoptarse sin aprobación. Guardar solo al terminar la mano permitiría revertir pérdidas por cierre; no se recomienda.
- **Motivo de la recomendación:** mantiene la decisión de riesgo y evita recuperar el ojo cerrando la aplicación, sin penalizar una interrupción del móvil.
- **Cómo revisar:** leer esta ficha y H3_PLAN. Considerar cierre tras Apostar ojo, tras Consultar, tras perderlo y tras sorteo PUSH: al abrir conserva exactamente compromiso/uso/pérdida/resultado, sin nueva unidad ni sorteo. En otro crupier solo se libera cooldown. Guardado inválido muestra recuperación y no crea otro ojo. Estos casos son criterios de aceptación, no pruebas ya ejecutadas.
- **Respuesta:** «Apruebo APP-007» o «Ajustar APP-007: …». El apartado 6 del encargo exige decidir reanudación, cooldown/compromiso, autoguardados y perfiles antes de implementar su comportamiento. No es cierre de H3.

## APP-008 — H3: varios órganos equipados y elección de uno por mano

- **Estado:** APPROVED con aclaración, 2026-10-19; D-036 ACCEPTED. **Tareas:** H3-T01/03/06, Q-H3-01. Sustituye la propuesta rechazada APP-005; respeta D-035 y no reabre APP-006/007.
- **Respuesta literal:** «Los organso son correctos. de momento solo el ojo esta implementaod. pero quieor que puedas escoger cyualquier organo en una mano. solo un organo por mano, por eso». Cinco espacios confirmados; el selector debe admitir cualquier órgano equipado elegible, no estar codificado solo para el ojo. Se conserva el máximo de uno por mano y básicos no apostables APP-006; nuevas habilidades siguen fuera del alcance.
- **Ya confirmado:** varios órganos equipados simultáneamente, cada especial con su ventaja; elegir un único órgano para apostar y usar en una mano. En H3 solo el ojo implementa una habilidad; equipar varios no amplía el máximo de uno comprometido ni permite intercambiarlo durante la mano.
- **Propuesta revisada de anatomía:** cinco espacios por tipo para H3: ojo, cerebro, corazón, brazo y pierna. Sin separar izquierda/derecha todavía; una unidad por espacio. Estructura configurable para añadir lateralidad después, sin habilidades nuevas ni inventar piezas de esas categorías. Espacios sin órgano implementado quedan vacíos; las pruebas usan definiciones temporales para comprobar equipamiento simultáneo compatible, no un catálogo de producción.
- **Inventario y elegibilidad propuestos:** varias unidades del mismo tipo almacenables, sin límite de capacidad de gameplay H3. Solo los especiales equipados y disponibles son elegibles; el jugador elige cuál arriesgar antes del reparto o en PLAYER_TURN según D-029. Los básicos no son apostables (APP-006 ya aprobada).
- **Cambios de equipo propuestos:** en BETTING o GAME_OVER, sin animaciones ni selección/compromiso pendiente. Sustituir guarda la pieza anterior; nunca la destruye. Desequipar una pieza en cooldown conserva ese cooldown. Victoria la mantiene equipada; pérdida vacía su espacio. No cambiar equipo a mitad de mano.
- **Inicio propuesto:** perfil nuevo con un ojo cibernético equipado y otros espacios vacíos; otros ejemplares solo mediante futuras adquisiciones o fixtures de test. No regalar otro al reiniciar. APP-007 ya conserva pérdidas/propiedad entre mesas; la dotación inicial concreta se decide aquí.
- **Alternativa de anatomía:** dos ojos y brazos/piernas izquierdo-derecho, cerebro y corazón (o indicar otra lista). Permite varios del mismo tipo equipados y exige concretar cómo encaja con el límite de un básico por tipo ya aprobado APP-006. También puedes ajustar solo las reglas de cambio/elegibilidad/dotación, sin aprobar toda la propuesta.
- **Recomendación:** cinco espacios por tipo para comprobar varios equipados y selección de uno por mano sin convertir ahora los ejemplos anatómicos en un catálogo de habilidades. La decisión se documentará como alcance H3, no anatomía definitiva irrevocable.
- **Revisión:** leer esta ficha y H3_PLAN. Considerar ojo y otra pieza compatibles equipados a la vez: la mesa permite elegir solo uno; comprometerlo bloquea cambio de órgano en esa mano. Dos instancias de ojo pueden estar poseídas pero no ambas equipadas en un solo espacio; perder una no retira la otra.
- **Respuesta:** «Apruebo APP-008» o indicar los espacios y ajustes. Los apartados 4/12 del encargo exigen resolver anatomía/elegibilidad/cambios; APP-005 fue rechazada y no se infiere aprobación de sus puntos restantes. No implica cierre H3.

**Estado de ejecución al 2026-10-21:** APP-006/007/008 implementadas y verificadas técnicamente en V-014–017; aceptación/cierre posterior APP-009/D-037, H3-T01–07 DONE. Las primeras aprobaciones siguen siendo decisiones de reglas; el cierre procede de APP-009. Los pasos históricos APP-004 conservan el comportamiento H2 de entonces: desde H3 Nueva partida ya no regala un ojo.

## APP-009 — Revisión manual y cierre de H3

- **Estado:** APPROVED, respuesta inicial 2026-10-20 y ratificación/cierre documental 2026-10-21. Respuesta literal: «Apruebo APP-009: acepto y cierro H3; H4 sin iniciar». Registrada en D-037.
- **Hito/tareas:** H3-T01–07 DONE; H3 COMPLETED. H4–H8 NOT_STARTED.
- **Qué aprobar:** inventario real, cinco espacios, elección de cualquier especial equipado disponible y máximo uno por mano, básicos gratuitos sin habilidad ni apuesta, pérdida definitiva del especial y persistencia/reanudación aprobada. Aceptación de la UI y cierre de H3; H4–H8 siguen sin iniciar. No autoriza commit, publicación ni nuevas habilidades.
- **Documentos:** [matriz H3-01–24](H3_PLAN.md#matriz-h3-t07-consolidada), [V-014–017](VALIDATION.md), [estado y archivos](../PROJECT_STATUS.md#hito-activo-h3). Sin fallos técnicos conocidos. Windows/headless/D3D12 comprobados; Android/iOS físicos quedan para H8.
- **Por qué se solicita:** [AGENTS.md](../AGENTS.md), «Un hito solo pasa a `COMPLETED` […] **y el usuario aprueba expresamente cerrarlo**», y apartado 12 del encargo H3: revisión manual antes de aceptación final. APP-006/007/008 aprueban reglas; no sustituyen esta aceptación.

### Preparación y guardado de revisión

1. Importar `C:\dev\organ-black-jack\project.godot` en Godot 4.7.2.
2. Abrir `tests/inventory_review.tscn`; seleccionar el nodo raíz **InventoryReview**. Elegir **Scenario** en el Inspector y dejar **Resume Saved** desmarcado para empezar un caso nuevo. Ejecutar con **F6**. La ventana indica H3 y el número de caso.
3. Detener con **F8** antes de cambiar de caso. El inventario tiene desplazamiento vertical: bajar hasta **TUS ÓRGANOS** para seleccionar una unidad y ver detalle/habilidad/estado; **VOLVER A LA MESA** cierra el inventario.
4. Para probar continuidad real: detener con **F8**, mantener el mismo Scenario, marcar **Resume Saved** y volver a pulsar **F6**. Conserva la mesa exacta de ese caso. Desmarcarlo reinicia deliberadamente **solo el caso de prueba**.
5. Los casos 1–7 guardan exclusivamente en `.godot/h3-review/case-N.json`; nunca usan el perfil normal `user://organ_profile.json`. El caso 0 no guarda: sus otros especiales son piezas de prueba sin habilidad, no catálogo del juego. F5 ejecuta el juego normal.

### Casos y resultados esperados

| Scenario | Pasos exactos | Resultado esperado |
| --- | --- | --- |
| **0 · Inventario y cinco espacios** | Inventario → bajar a TUS ÓRGANOS → seleccionar segundo ojo → Equipar en ojo. Revisar IDs; volver a mesa. Elegir corazón en selector → Repartir → Apostar corazón → Plantarse. | Seis unidades: dos ojos y cuatro especiales de prueba; cinco equipadas y una almacenada, sin duplicación al sustituir. Cualquier tipo equipado puede elegirse, solo uno por mano. Corazón sin habilidad; derrota elimina solo ese corazón, ojo y otros órganos permanecen. |
| **1 · Consulta con 15 y victoria** | Repartir → Apostar ojo → Consultar. Reanudar con F8/Resume Saved/F6 en este punto. Pedir → Plantarse. | Total 15 antes de consulta; revela 4 ♣. Al reanudar conserva cartas, compromiso y consulta usada; Pedir entrega ese 4 ♣, total 19. Victoria: saldo 120, beneficio +20, ojo en cooldown. Recogida deja mesa vacía y permite modificar apuesta antes de Repartir. |
| **1 · Persistencia del cooldown** | Después de ganar: Inventario → Desequipar ojo. Reanudar el mismo caso; Inventario → seleccionar el ojo almacenado → Equipar en ojo → volver a mesa. DEV · Siguiente crupier. | Guardar/reequipar conserva cooldown: no permite apostarlo hasta cambiar de crupier. El botón DEV lo libera sin cambiar saldo ni recuperar pérdidas; solo simula encuentro para pruebas. |
| **2 · Derrota y reemplazo** | Repartir → Apostar ojo → Plantarse. Inventario → Solicitar reemplazo · Gratis en ojo. Desequipar ojo → solicitarlo otra vez. Reanudar. | Saldo 80 (−20); especial eliminado del inventario y espacio vacío. Un básico gratuito sin habilidad/no apostable; se reutiliza el mismo ID, sin reservas extra. Al reanudar no vuelve el especial. Puede seguir jugando con fichas. |
| **3 · PUSH favorable** | Repartir → Apostar ojo → Plantarse. Reanudar y volver a Apostar ojo. | Saldo 100, neto 0; misma unidad disponible sin cooldown. Reabrir conserva resultado/saldo y no sortea de nuevo. |
| **4 · PUSH desfavorable** | Repartir → Apostar ojo → Plantarse. Reanudar; abrir Inventario y solicitar básico de ojo. | Saldo 100, neto 0, pero ojo especial eliminado; al reabrir no reaparece. Reemplazo gratuito sin recuperar habilidad. |
| **5 · GAME OVER** | Repartir → Apostar ojo → Plantarse. Inventario → solicitar básico de ojo → volver a mesa → Nueva partida. Reanudar. | Saldo 0 y GAME OVER, sin Repartir. Inventario accesible; Nueva partida inicia mesa con 100 y otro encuentro, conserva básico/pérdida y no concede otro ojo especial. |
| **6 · Archivo inválido** | Reintentar; comprobar que sigue recuperación. Crear perfil vacío…; cancelar para comprobar que no lo crea. Volver a Crear perfil vacío… → confirmar. Reanudar. | Conserva el archivo inválido hasta decisión explícita. Confirmar conserva copia `case-6.json.recovery-*` y crea perfil vacío, sin ojo regalado; permite jugar con fichas. Reanudar mantiene ese perfil, sin repetir recuperación. |
| **7 · Sin órganos** | Repartir → Plantarse. Reanudar. | Victoria normal 19 contra 17, saldo 120; inventario vacío, sin consulta ni sorteo de órgano, vuelta directa a apuestas. |

En los casos de empate se fija una semilla para reproducir cada rama con probabilidad configurada 0.5; no se cambia la regla del juego. Para revisar tamaños, ejecutar fuera de la ventana incrustada del editor y redimensionar: 360×640, 390×844, 450×800, 768×1024 y 1280×720. La evidencia automatizada de estos tamaños está en V-016; no exige modificar `project.godot`.

**Resultado de la solicitud:** respuesta expresa «Apruebo APP-009: acepto y cierro H3; H4 sin iniciar», recibida el 2026-10-20 y ratificada el 2026-10-21. H3 COMPLETED y sus siete tareas DONE. Los pasos anteriores conservan la guía revisable presentada; no volver a pedir esta aceptación. V-018 registra el cierre documental y la integridad de las fuentes, sin nueva ejecución Godot ni atribuir pruebas manuales específicas no relatadas por el usuario. H4 sigue sin iniciar; el cierre no autoriza commit ni publicación.


## APP-010 — Precio del ojo y descuento comercial H4

- **Estado:** APPROVED, 2026-10-21. Respuesta literal: «Apruebo APP-010: base 100, descuento 25%».
- **Hito/tareas:** H4-T01/02/03/05; Q-H4-01.
- **Qué aprobar:** ojo COMMON, base 100 créditos; descuento configurable 25% para COMMON/RARE descubiertos, desbloqueados y comerciales, redondeo hacia arriba y mínimo 1. Ojo elegible = 75, incluso primera compra de un tipo ya descubierto. Sin requisito de compra/pérdida previa. UNIQUE/exclusivos no comerciales y básicos gratuitos quedan intactos.
- **Documento:** [H4_PLAN.md, APP-010](H4_PLAN.md#app-010--precio-y-descuento).
- **Revisión de propuesta:** comparar base 100 → descuento 25% → débito 75; tipo bloqueado/desconocido no se compra; compra otra unidad por el mismo precio; descubrimiento sin propiedad sigue elegible si desbloqueado. Alternativas 10%/90 o 50%/50.
- **Resultado esperado:** regla explícita de balance; posteriormente pruebas de precio/UI/débito coincidentes. No se afirma implementación todavía.
- **Por qué se pregunta:** apartados 8 y 15 del encargo exigen decisión sobre porcentaje; AGENTS exige aprobar economía/balance y el repositorio no fija precio/rareza del ojo.
- **Respuesta:** «Apruebo APP-010» o «Rechazo APP-010: [valores/reglas]».

## APP-011 — Acceso provisional al taller y compra consciente

- **Estado:** APPROVED, 2026-10-21. Respuesta literal: «Apruebo APP-011».
- **Hito/tareas:** H4-T01/03/04; Q-H4-01.
- **Qué aprobar:** taller/tienda en BETTING o GAME_OVER, sin animaciones ni selección/compromiso; inventario de solo lectura durante turno conservado. Stock ilimitado, comprar almacena sin autoequipar. Elegir → confirmar precio → recibo; otra unidad requiere nueva selección. Sin venta/crafting. H6 decidirá acceso definitivo entre runs.
- **Documento:** [H4_PLAN.md, APP-011](H4_PLAN.md#app-011--acceso-y-compras).
- **Revisión de propuesta:** comparar acceso entre manos con acceso solo GAME_OVER; imaginar compra y volver a mesa conservando apuesta/unidades; con órgano seleccionado, deseleccionar antes de acceder. Durante turno no hay transacciones.
- **Resultado esperado:** recorrido manual H4 viable, acciones y costes deliberados, sin duplicaciones por doble clic.
- **Por qué se pregunta:** Q-H4-01 deja momento de acceso/stock abiertos; AGENTS exige aprobar UX con decisiones del jugador. Reposición/equipamiento H3 no se vuelven a preguntar.
- **Respuesta:** «Apruebo APP-011» o «Rechazo APP-011: [ajustes]».

## APP-012 — Registro comercial inicial y migración H3

- **Estado:** APPROVED, 2026-10-21. Respuesta literal: «Apruebo APP-012».
- **Hito/tareas:** H4-T01/02/05; Q-H4-01.
- **Qué aprobar:** 0 créditos iniciales, sin nuevas unidades. Perfil nuevo conserva ojo H3, descubierto/desbloqueado. Descubrir no concede unidad ni desbloqueo; desbloqueo explícito requiere descubrimiento. Básicos conocidos al solicitarlos. Migración registra solo tipos poseídos o del último órgano de sesión, desbloquea ojo si conocido y registra solo pérdida observable; 0 créditos/compras, perfil vacío sin historial sigue vacío. Copia v1 preservada, mesa íntegra. Demo aislada permite conceder explícitamente 300 créditos y descubrir/desbloquear ojo.
- **Documento:** [H4_PLAN.md, APP-012](H4_PLAN.md#app-012--descubrimiento-créditos-y-migración).
- **Revisión de propuesta:** perfil H3 con ojo → misma unidad/fichas/mazo, tipo conocido y desbloqueado, 0 créditos; ojo perdido en último resultado → sigue perdido/conocido, sin regalo; perfil vacío sin historial → sin desbloqueo. Alternativa: registro comercial vacío incluso con unidades antiguas.
- **Resultado esperado:** progreso conservado y reglas de migración explícitas; prueba H3→H4 y reinicio sin duplicaciones. No hay recompensa/extracción ni nuevas habilidades.
- **Por qué se pregunta:** apartado 11.1 prohíbe conceder descubrimientos/créditos silenciosamente sin regla aprobada; AGENTS exige aprobar progresión/economía.
- **Respuesta:** «Apruebo APP-012» o «Rechazo APP-012: [ajustes]».


**Seguimiento de APP-010–012 (V-020–023, consolidado 2026-10-22):** reglas aceptadas implementadas y verificadas, incluida demo F6 y continuidad comercial entre procesos. Todo trabajo técnico H4 terminado; aceptación/cierre posterior APP-013 APPROVED, D-043. Estas aprobaciones de reglas no cierran H4; no volver a solicitarlas.

## APP-013 — Revisión manual y cierre de H4

- **Estado:** APPROVED, 2026-10-22. Respuesta literal: «Apruebo APP-013: acepto y cierro H4; H5 sin iniciar». Registrada en D-043. Preparada el 2026-10-21 y presentada tras auditoría final el 2026-10-22.
- **Hito/tareas:** H4-T01–05 DONE; H4 COMPLETED. Aceptación de taller/tienda/catálogo, comercio/discovery/persistencia e integración. H5 sin iniciar.
- **Qué aprobar:** implementación completa y presentación funcional de H4 según reglas ya aceptadas APP-010/011/012. Ojo COMMON a 75 créditos efectivos, básicos gratuitos, acceso provisional, compra única, pérdida/recompra, guardado y migración. No se pregunta otra vez balance/gratuidad ni se autoriza otro hito.
- **Resultado presentado antes de aprobación:** H4 READY_FOR_REVIEW, todo trabajo técnico terminado, sin bugs bloqueantes conocidos. V-020/021/022/023; matriz H4-C01–30 en [H4_PLAN.md](H4_PLAN.md).
- **Documentos concretos:** [guía H4_REVIEW.md](H4_REVIEW.md), [evidencia VALIDATION.md](VALIDATION.md), [estado](../PROJECT_STATUS.md). Escena [tests/shop_review.tscn](../tests/shop_review.tscn).
- **Por qué requiere aceptación:** apartado 16 del encargo H4: «No declares H4 completado ni aprobado hasta que yo realice las pruebas manuales y confirme expresamente su cierre»; [AGENTS.md, Cierre de tareas y de hitos](../AGENTS.md#cierre-de-tareas-y-de-hitos): «el usuario aprueba expresamente cerrarlo». Las aprobaciones anteriores solo resolvían reglas.
- **Pasos exactos:** abrir project.godot; abrir tests/shop_review.tscn; seleccionar ShopReview → Scenario 0, Resume Saved desmarcado; F6. Seguir los 20 pasos de H4_REVIEW: taller → tienda → DEV +300 → comprar 75 → equipar #000002 → repartir/apostar/consultar/plantarse → perder → básico gratis → recomprar/equipar #000004 → consultar → F8/Resume Saved/F6. Revisar después los casos 1–8 de su tabla. No editar código ni tocar el perfil normal.
- **Resultado esperado principal:** créditos 300 → 225 → 150; primera derrota deja 80 fichas, #000002 perdido, básico #000003 sin habilidad; #000004 recupera consulta (6 ♣ en segunda mano); reanudar conserva unidades/equipo/mazo/créditos/consulta usada. Otros casos verifican descubrir sin propiedad/desbloqueo, victoria/cooldown, ambos PUSH a 0.5, GAME_OVER, natural, migración H3 y mano sin órgano. SALDO TOTAL incluye la apuesta comprometida, según H1; la guía distingue el disponible.
- **Cómo responder:** «Apruebo APP-013: acepto y cierro H4; H5 sin iniciar» o «Rechazo APP-013: [Scenario, Resume Saved, pasos, esperado/observado, resolución]». La falta de respuesta no cierra H4.
- **Límites:** comprobado en Windows headless y D3D12; no se afirma prueba física Android/iOS ni revisión personal del usuario. H5/H6/H7 no implementados. Sin commit/push/publicación nuevos.


**Resultado de la solicitud:** aprobación expresa recibida el 2026-10-22: «Apruebo APP-013: acepto y cierro H4; H5 sin iniciar». H4 COMPLETED y cinco tareas DONE, D-043; auditoría del cierre V-024. La guía anterior queda como evidencia reproducible, sin atribuir al usuario ejecuciones específicas adicionales no relatadas. No volver a solicitar esta aceptación ni iniciar H5 por este cierre. Sin autorización de commit/publicación.

## APP-014 — Revisión artística y cierre de H5

- **Estado:** CHANGES_REQUESTED. Respuesta literal: «hay un detalle mas de h5, no cierres». Encargo de refinamiento posterior registrado en D-050/H5-T19–24; no hay aceptación ni cierre. La ficha siguiente conserva la entrega anterior para trazabilidad; no volver a solicitar su cierre antes de la nueva iteración.
- **Hito/tareas:** H5-T11–18 VERIFIED técnicamente; H5 READY_FOR_REVIEW. H6–H9 NOT_STARTED.
- **Qué aprobar:** entrega Casino 01 con mundo 3D/crupier, cámara controlada, cartas/fichas/órganos físicos, HUD, taller/tienda/catálogo e integración sonora. Aceptar su calidad artística, legibilidad, ritmo y sonido tras revisar las diferencias explícitas frente a la referencia; cerrar H5 manteniendo H6 sin iniciar. No se pregunta otra vez reglas/economía D-045–049 o APP-010–012.
- **Documentos/archivos revisables:** [H5_REVIEW](H5_REVIEW.md), [ART_DIRECTION](../ART_DIRECTION.md), [VALIDATION V-027](VALIDATION.md), [estado](../PROJECT_STATUS.md), [escena visual_review.tscn](../tests/visual_review.tscn). Capturas locales .godot/h5-case-0-turn.png, h5-eleven-cards.png, h5-betting-360x640.png y h4-workshop-after-loss.png, regenerables con las suites.
- **Por qué requiere aceptación:** apartado 23 del encargo H5: «No declares H5 completado hasta recibir mi aprobación explícita»; [AGENTS.md](../AGENTS.md#cierre-de-tareas-y-de-hitos) exige que «el usuario aprueba expresamente cerrarlo». La autorización de desarrollo no acepta automáticamente la calidad del resultado.
- **Pasos exactos:** abrir project.godot y tests/visual_review.tscn, seleccionar VisualReview → Scenario 0, Resume Saved desmarcado y F6. Seguir H5-VIS-01–10 de H5_REVIEW: mesa/cámara/reparto, resultados en casos 0/2/3/7, ojo en 0/2/3/4, taller/básico/tienda, audio/tamaños y reanudación/GAME_OVER en 6/5. Para reanudar: F8, activar Resume Saved y F6. Son perfiles aislados, sin editar código ni usar el guardado normal.
- **Resultado esperado:** quirófano 3D retro reconocible y legible, desplazamientos cortos sin mareo, objetos físicos coherentes con datos reales. WIN +20, LOSE −20, PUSH 0, BLACKJACK +30 con apuesta 20; retirada vacía y reparto manual. Un órgano real por mano; compra explícita 300 → 225 → 150, básicos sin habilidad y reanudación sin duplicar dinero/unidades. Valorar la mezcla sonora con audio activo y el silencio configurable.
- **Diferencias presentadas:** crupier más estilizado y menor densidad/detalle fino que la ilustración; luz menos contrastada; HUD adaptado a controles H4. No se afirma equivalencia exacta ni fidelidad alta ya aprobada. Si el aspecto no alcanza el estándar del diseñador, H5 sigue abierto para ajustes.
- **Evidencia y límites:** V-025–027, regresión H0–H4 y ejecución renderizada en Windows; 267/299 comprobaciones específicas H5, cinco tamaños y capturas inspeccionadas por el agente. Sin escucha humana acreditada, prueba física Android/iOS, exportación ni aceptación personal inferida. No autoriza commit/publicación ni H6.
- **Cómo responder:** «Apruebo APP-014: acepto y cierro H5; H6 sin iniciar» o «Rechazo APP-014: [ID VIS, Scenario, pasos, resultado observado y ajuste deseado]». El silencio no cierra el hito.

## APP-015 — Refinamiento visual y cierre de H5

- **Estado:** CHANGES_REQUESTED, 2026-10-23. Primero el usuario pidió tiempo para revisar («deja q revise. quieor ver que todo este ok»); después solicitó corrección de rostro/monitores y maniquí 2D en D-051. No hubo aprobación de cierre. Solicitud original preparada el 2026-10-23. APP-014 conserva CHANGES_REQUESTED; esta ficha corresponde a la nueva entrega D-050, no repite una aprobación concedida.
- **Hito/tareas al presentar esta entrega:** H5-T11–24 VERIFIED técnicamente; H5 estaba READY_FOR_REVIEW. D-051 lo devuelve a IN_PROGRESS con T25–28. H0–H4 cerrados, H6–H9 NOT_STARTED.
- **Qué aprobar:** calidad visual/interacción/ritmo del refinamiento (claridad/monitores, displays, maniquí, instrumento/X-RAY/resolución) y cierre de H5. No modifica reglas, órganos, economía ni alcance futuro.
- **Resultado revisable:** [H5_REFINEMENT](H5_REFINEMENT.md), [V-030](VALIDATION.md), [PROJECT_STATUS](../PROJECT_STATUS.md), [ART_DIRECTION](../ART_DIRECTION.md), [visual_review.tscn](../tests/visual_review.tscn). Capturas reales y AVI en .godot, rutas y regeneración en la guía. Arquitectura, archivos y límites también documentados.
- **Pasos exactos:** abrir project.godot y tests/visual_review.tscn; seleccionar VisualReview → Scenario 0, Resume Saved desmarcado y F6. Revisar los siete recorridos H5-REF-01–07: Inventario/arrastrar a bandeja/básico gratis/reinstalar; volver/Repartir/Apostar/Consultar/Plantarse; repetir 2 para victoria, 3/4 para PUSH, 5 GAME OVER, 6 migración y 7 natural. Esperar las secuencias o pulsar OMITIR. F8/Resume Saved/F6 comprueba reanudación sin resembra. No usar el perfil normal para estos casos.
- **Esperado:** monitores activos e imagen más limpia; total oculto respetado; equipo real manipulable con arrastre o selección/ranura; ojo físico depositado con mancha discreta; X-RAY revela próxima carta real; cámara/colores/acciones se recuperan. Apuesta 20: WIN +20, LOSE −20, PUSH 0, BLACKJACK +30. Resultado de órgano único, recogida y vuelta a apuestas sin auto-reparto; sin fichas, GAME OVER. Compras/básicos/persistencia conservados.
- **Evidencia:** 8477 comprobaciones headless, 586 renderizadas y cuatro del recorrido AVI, sin fallos finales; clic real OMITIR, eventos táctiles, cinco tamaños y siete procesos de guardado. Se corrigieron defectos descubiertos por inspección y nuevas aserciones; no basta con compilar.
- **Diferencias/límites:** maniquí sintético geométrico, extracción sugerida sin herida, X-RAY como contornos/escaneo temporal; crupier conserva menor detalle que la ilustración. Windows D3D12, sin Android/iOS físico ni aceptación artística/escucha humana inferidas. Vídeo real capturado, no se atribuye reproducción humana completa. Sin commit/publicación ni H6.
- **Por qué requiere aceptación:** encargo D-050: «No cierres H5 sin mi aprobación expresa». [AGENTS.md](../AGENTS.md#cierre-de-tareas-y-de-hitos) exige que «el usuario aprueba expresamente cerrarlo». La autorización para terminar el desarrollo no sustituye la aceptación de esta entrega concreta.
- **Cómo responder:** «Apruebo APP-015: acepto el refinamiento y cierro H5; H6 sin iniciar» o «Rechazo APP-015: [H5-REF, Scenario, pasos, observado y ajuste deseado]». No volver a preguntar las reglas ya aprobadas.

## APP-016 — Crupier, CRT, inventario 2D y cierre de H5

- **Estado:** APPROVED, 2026-10-23. Respuesta literal: «Apruebo APP-016: acepto las correcciones y cierro H5; H6 sin iniciar». D-053; H5 COMPLETED. APP-014/015 conservan CHANGES_REQUESTED como historial; no se vuelven a presentar.
- **Hito/tareas:** H5-T11–29 DONE tras verificación y aceptación; corrección final T25–29, H5 COMPLETED. H6–H9 NOT_STARTED.
- **Qué aprobar:** calidad del rostro modelado/manos conectadas, CRT y maniquí ilustrado 2D con arrastre/confirmación, junto con presentación y secuencias anteriores conservadas; aceptación artística y cierre de H5. Sin nuevas reglas ni autorización de H6/commit/publicación.
- **Entrega revisable:** [H5_CORRECTIONS](H5_CORRECTIONS.md), [V-032–035](VALIDATION.md), [PROJECT_STATUS](../PROJECT_STATUS.md). Guía con capturas reales, vídeo actualizado y archivos modificados.
- **Pasos exactos:** abrir project.godot y tests/visual_review.tscn; VisualReview → Scenario 0, Resume Saved desmarcado, F6. Seguir H5-FIX-01–05: observar cara/manos/CRT, Taller → retirar ojo → básico gratis → arrastrar especial a ranura incompatible y después OJO; GUARDAR PIEZA → seleccionar especial → OJO → INSTALAR. Reanudar F8/Resume Saved/F6. Caso 2 para X-RAY/Pedir/victoria; 0/3/4 para pérdida/ambos PUSH; 7 natural; 5 GAME OVER. Repetir lectura a 360×640 y 390×844. Guía incluye tienda y confirmación de compra.
- **Esperado:** cara con volumen y brazos/manos/dedos unidos al repartir; señales CRT visibles; ilustración completa 2D y unidades reales; instalación solo al soltar válidamente o confirmar. Créditos/equipo/mazo persistentes, pagos únicos, retirada completa y BETTING sin auto-reparto. Ojo real y X-RAY conservados.
- **Evidencia/límites:** 697 comprobaciones headless, 577 renderizadas y 4 de recorrido grabado, sin fallos finales. Cinco tamaños, eventos táctiles y vídeo real; sin Android/iOS físico ni escucha humana acreditada. Personaje estilizado con menos detalle que referencia, sin rig facial complejo; diagnósticos secundarios pequeños a distancia. Aceptación artística recibida expresamente; no se inventan recorridos manuales particulares a partir de la respuesta.
- **Por qué requiere aceptación:** encargo del usuario: «No cierres H5 sin mi aprobación expresa»; [AGENTS.md](../AGENTS.md#cierre-de-tareas-y-de-hitos) exige que «el usuario aprueba expresamente cerrarlo». La petición de terminar el desarrollo no sustituye la revisión artística concreta.
- **Formato de respuesta original, ya respondido:** «Apruebo APP-016: acepto las correcciones y cierro H5; H6 sin iniciar» o «Rechazo APP-016: [H5-FIX, escenario, observado y cambio deseado]». No se vuelven a preguntar reglas resueltas.

## APP-017 — Precisión y contrato de fichas y créditos H6

- **Estado:** APPROVED, 2026-10-23. Respuesta literal: «Apruebo APP-017». H6, H5-T01/08/06; Q-H5-04/05.
- **Qué aprobar:** medias fichas exactas con enteros internos; apuestas normales enteras, residual obligatorio igual a reserva incluso con media ficha. El mínimo aplicable residual tiene prioridad sobre mínimo normal. Apuesta comprometida descontada del disponible del jugador, reserva pagable del rival debitada solo al resolver. Créditos enteros, conversión racional y redondeo hacia abajo una vez, sin fracción acumulada entre runs.
- **Documento:** [H6_PLAN, APP-017](H6_PLAN.md#app-017--precisión-y-contrato-económico-proposed). Recomendación: conservar natural 3:2 exacto; alternativa redondeo de fichas enteras. No se fijan cifras definitivas.
- **Revisión de propuesta:** natural 11 con reserva suficiente → beneficio 16.5; reserva 12 → +12 y rival cero. Rival 3/jugador 5/mínimo 10 → apuesta forzada 3 válida; jugador 2 → derrota sin repartir. Beneficio 3/tasa provisional 2:1 → 1 crédito.
- **Esperado:** sin negativos, conservación exacta entre jugadores, sin conceder una última mano all-in al jugador ni duplicar recompensas.
- **Motivo de consulta:** Q-H5-04/05 permanecen OPEN y AGENTS exige aprobación de economía relevante; el permiso de cifras PROVISIONAL no fija precisión/redondeo.
- **Respuesta:** «Apruebo APP-017» o describir los cambios. Implementadas/verificadas posteriormente V-038–040.

## APP-018 — Migración de mesa H5 y entrada a runs

- **Estado:** APPROVED, 2026-10-23. Respuesta literal: «Apruebo APP-018». H6, H5-T01/06/07.
- **Qué aprobar:** conservar mesa v1/v2 como sesión heredada sin atribuir run ni créditos; restaurar exactamente mano/mazo/órgano y permitir su continuidad. Entre manos/GAME OVER, INICIAR RUN… confirma abandonar únicamente fichas de esa mesa sin conversión. Preservar copia y perfil permanente; nueva run con capital configurado, sin regalar órganos. Perfil nuevo entra a inicio/taller; resumen al terminar permite nueva run/taller. Acceso H4 entre manos conservado.
- **Documento:** [H6_PLAN, APP-018](H6_PLAN.md#app-018--migración-y-continuidad-proposed).
- **Revisión:** cargar v2 con consulta/compromiso → misma sesión; cerrar/reabrir no modifica nada. Confirmar inicio entre manos → créditos/inventario idénticos, fichas nuevas del casino y sin beneficio heredado convertible. Alternativa: diseñar una conversión de mesa a rival con reserva/base inicial asignadas explícitamente.
- **Esperado:** ningún reinicio silencioso, premio por migración, pérdida revertida o doble liquidación. APP-007 ya resuelve reanudación de la run; no se consulta otra vez.
- **Motivo:** las mesas anteriores no contienen reserva ni capital inicial de run; asignarlos implícitamente inventaría economía/historial.
- **Respuesta:** «Apruebo APP-018» o indicar otra política. Migración implementada/verificada posteriormente V-039/040.

## APP-019 — Reglas jugables de oferta ×2

- **Estado:** APPROVED, 2026-10-23. Respuesta literal: «Apruebo APP-019». H6, H5-T09/10; Q-H5-07/08/09.
- **Qué aprobar:** primera llegada a turno libre con total 15–19 duro/blando, una evaluación/oferta por mano, probabilidad configurable provisional 25%, RNG independiente. Oferta modal: aceptar obliga a robar una carta real inmediatamente, después turno normal; rechazar gratis, sin otra oferta. Victoria ordinaria final paga beneficio ×2 limitado por reserva; derrota pierde apuesta normal, PUSH 0. Natural sin oferta mantiene 3:2; 21 de más cartas puede obtener ×2. Órganos conservan reglas, ojo fuera del tramo aceptar→robo obligatorio; guardar decisión/robo/sorteo sin repetición al reabrir.
- **Documento:** [H6_PLAN, APP-019](H6_PLAN.md#app-019--oferta-de-riesgo-2-proposed), con condiciones y ejemplos completos.
- **Revisión:** 20 apostadas/reserva 60/victoria → +40; reserva 30 → +30; derrota −20, PUSH 0; natural 3:2 normal. Rechazar no roba; aceptar roba exactamente una, aunque se reinicie después. El riesgo es el robo obligatorio, no una penalización económica inventada.
- **Esperado:** sin usar cartas ocultas/peek para generar oferta, sin manipular probabilidades del mazo y sin créditos directos. Alternativa: infraestructura desactivada hasta definir otra condición de riesgo.
- **Motivo:** apartado 10.2/10.3 del encargo exige aprobación antes de habilitar ×2; D-022 conserva estos detalles como PROPOSED. No basta el permiso de balance provisional.
- **Respuesta:** «Apruebo APP-019» o indicar los cambios. Aprobación recibida; implementación habilitada y verificada V-038–040.

## APP-020 — Revisión de runs, economía y cierre de H6

- **Estado:** APPROVED, 2026-10-24. Respuesta literal: «Acepto todo lo de h6, peudes cerrarlo. empezamos/retomamos h7». D-063 cierra H6; D-064 autoriza H7 por separado.
- **Respuesta histórica previa, 2026-10-24:** «Revisaré antes de aprobar». Se mantiene PENDING y H6 READY_FOR_REVIEW; no supone aprobación, rechazo ni petición de cambios. Esperar su revisión sin volver a solicitar APP-020 mientras tanto. H7 sin iniciar.
- **Hito/tareas aceptados:** H6 COMPLETED; diez tareas H5-T01–10 DONE. D-062 queda histórico; la nueva autorización H7 no nace automáticamente del cierre.
- **Qué aprobar:** entrega completa de H6: cuatro crupieres/variantes sobre H5, reservas/solvencia exacta, extracción neta, derrota, continuidad de órganos, oferta ×2 aprobada, guardado/migración y navegación. Cerrar H6 sin iniciar H7. No se vuelve a pedir aprobación de reglas APP-017/018/019 ni de balance PROVISIONAL autorizado.
- **Documentos:** [H6_REVIEW.md](H6_REVIEW.md), siete recorridos H6-RUN, ocho casos y capturas; [H6_PLAN.md](H6_PLAN.md), arquitectura/estados/configuración; [V-040](VALIDATION.md#v-040--h6-integración-demo-y-regresión), resultados.
- **Pasos:** abrir `C:\dev\organ-black-jack\tests\run_review.tscn`, seleccionar RunReview → Scenario 0, Starting Dealer 1, Resume Saved desmarcado y F6. Iniciar run; entre manos DEV → Preparar victoria → Repartir, Continuar tras rivales 1–3, repetir hasta jefe. Seguir además casos 1–7 de la guía para residual/natural limitado, derrota/básico, ×2/consulta, ambos PUSH y migración; F8 → Resume Saved → F6 comprueba continuidad.
- **Esperado:** jugador 100 → 140 → 200 → 300 → 450, extracción automática final +175 créditos; tienda compra ojo 75 y conserva 100. Extraer tras 1/2/3 concede 20/50/100. Ninguna carta visual anterior, quinto rival, doble pago, robo por reanudar o restauración de órganos perdidos. Derrota conserva créditos previos; mazo y órganos reales, sin reparto automático.
- **Verificación disponible:** 11.071 comprobaciones headless y 314 D3D12, cero fallos finales; 27 capturas H6, cinco ventanas y prueba entre cuatro procesos. Godot 4.7.2 en Windows. Entrada táctil simulada en regresión, sin dispositivo móvil físico ni escucha humana afirmada.
- **Límites explícitos:** balance/tasa/frecuencia PROVISIONAL; variantes reutilizan el personaje H5, no cuatro modelos finales distintos. Mapa/desbloqueos corresponden a H7 (prototipo posterior aislado, D-062); nuevos casinos/recompensas a H11 y no están implementados.
- **Por qué requiere aprobación:** [AGENTS.md](../AGENTS.md), Cierre de tareas y de hitos, exige que «el usuario aprueba expresamente cerrarlo»; apartado 20 del encargo H6: «No declares H6 completado ni aprobado sin mi confirmación explícita».
- **Respuesta:** «Apruebo APP-020: acepto y cierro H6; H7 sin iniciar» o «Rechazo APP-020: [H6-RUN/caso, pasos, observado y cambio deseado]». No se presupone aceptación por silencio.

**Actualización de evidencia APP-020, D-062:** entrada F5/H6 restituida y verificada en V-045; la navegación revisable vuelve a coincidir con esta solicitud. Evidencia conservada; la respuesta posterior D-063 sí aprueba entrega y cierre. Dudas/limitaciones separadas en [H6_PRE_CLOSURE](H6_PRE_CLOSURE.md); reglas APP-017/018/019 permanecen aprobadas.

## APP-021 — Revisión del World Hub y cierre de H7

- **Estado:** APPROVED, 2026-10-25. Respuesta literal: «Apruebo APP-021: acepto y cierro H7; H8 sin iniciar». D-065 registra H7 COMPLETED, H7-T06–10 DONE; H8–H12 NOT_STARTED. La solicitud original se conserva debajo como historial.
- **Hito/tareas:** H7-T06–10, World Hub. Aprobación de entrega técnica/visual y cierre, sin iniciar H8 ni publicar.
- **Qué aprobar:** mapa3D como entrada, selección/panel/cámara, taller/cuerpo/tienda reales, confirmación de casino, tres finales hacia mapa, persistencia/migración y desbloqueo único. La cámara, materiales y geometría provisionales son revisables. No se vuelve a pedir aprobación de reglas D-059/064.
- **Documentos:** [H7_REVIEW.md](H7_REVIEW.md), diez recorridos H7-01–10 y nueve escenarios; [H7_PLAN.md](H7_PLAN.md), arquitectura y límites; [V-048](VALIDATION.md#v-048--h7-mapa-integrado-taller-navegación-y-continuidad), ejecución; V-049, auditoría final.
- **Pasos exactos:** abrir `C:/dev/organ-black-jack/tests/world_review.tscn`, seleccionar **WorldReview → Scenario 0**, dejar **Resume Saved desmarcado**, pulsar **F6**. Seguir mapa → Taller/ENTRAR → tienda/equipo → mapa → Casino01/INICIAR RUN. DEV/PREPARAR VICTORIA + REPARTIR permite recorrer cuatro rivales; después VOLVER AL MAPA. Completar casos de derrota, desbloqueo y reanudación de la guía. F8 → Resume Saved → F6 reanuda solo ese perfil de prueba.
- **Esperado:** sin inicio/reparto automático ni compras duplicadas; unidad equipada conservada, pérdidas definitivas y créditos persistentes. Run completa normal100→450, beneficio350→175 créditos; compra de ojo75 deja100. Caso1: desbloqueo DEV100 sobre175 deja75 permanentemente; caso2 con50 no compra. Entrar al taller no crea run. Reabrir run activa reanuda esa misma; terminal abre mapa sin recompensa adicional.
- **Evidencia:** matriz final393 comprobaciones D3D12 sin fallos,419 headless incrementales identificadas por versión (no casos únicos), siete procesos de continuidad, cinco ventanas y28 PNG reales. Regresión H6/H3/H4 V-045 preservada porque fuentes no cambiaron; no atribuida a nueva ejecución. Godot4.7.2/Windows. Importación actual y auditoría V-049.
- **Límites y decisiones futuras:** sectores02/03 de producción no se venden sin contenido, D-059. Pago único se prueba con acceso DEV al taller real por100 PROVISIONAL; no casino nuevo. Precios/nombres/cantidad/edificios finales siguen PROPOSED. Tacto/áreas seguras simulados; sin móvil físico ni medición de rendimiento móvil. No hay bugs técnicos bloqueantes conocidos; entrega artística aceptada mediante esta respuesta, sin convertir los assets/proyectos futuros en definitivos.
- **Por qué requiere aceptación:** [AGENTS.md](../AGENTS.md), «Cierre de tareas y de hitos», exige que «el usuario aprueba expresamente cerrarlo». El encargo H7 indica «Detente al finalizar para mi revisión y aprobación» y «No marques H7 como completado o aprobado por tu cuenta».
- **Cómo responder:** «Apruebo APP-021: acepto y cierro H7; H8 sin iniciar» o «Rechazo APP-021: [H7-xx, escenario, pasos, observado y cambio deseado]». El silencio no aprueba el cierre.

## APP-022 — Revisión del Encounter Engine y cierre de H8

- **Estado:** CHANGES_REQUESTED,2026-10-25. Respuesta: «Antes de acabar h8, tienes que hacer esto:» y encargo definitivo D-067. La solicitud siguiente es histórica; no solicitar de nuevo aprobación de esta entrega sustituida.
- **Hito/tareas:** H8-T07–12, unidades A–F VERIFIED. Aprobación de entrega y cierre, manteniendo H9 sin iniciar.
- **Qué aprobar:** controlador/objetivos/eventos/ledger, bancarrota compatible H6, presión/fases/habilidad/oferta DEV, integración/HUD/guardado/migración y WorldHub conservado. Valores del laboratorio PROVISIONAL; no fórmulas/habilidades/recompensas definitivas. No repetir D-060/066.
- **Documentos:** [H8_REVIEW](H8_REVIEW.md), diez recorridos H8-01–10, matriz46 y capturas; [H8_PLAN](H8_PLAN.md), contratos/configuración; [V-056](VALIDATION.md#v-056--h8-f-integración-regresión-y-revisión), ejecución y limitaciones.
- **Pasos exactos:** abrir `C:/dev/organ-black-jack/tests/encounter_review.tscn`, seleccionar EncounterReview → Scenario1, Resume Saved desmarcado y F6. DEV → PRESIÓN+20 dos veces → FASE2 → OFERTA DEV → leer/ACEPTAR → DEV PREPARAR WIN → REPARTIR. Después repetir casos de rechazo/cancelación/PUSH/habilidad y reanudación de la guía. Caso0 comprueba mapa→taller→casino→cuatro rivales→resultado→mapa.
- **Esperado:** presión acotada/umbrales únicos, fases/habilidad anunciadas, oferta voluntaria sin reparto ni órgano automático; reserva1 y resolución ensayo4/2/3 según WIN/LOSE/PUSH, sin dinero persistente. Casino normal100→450fichas→175créditos; compra ojo75 deja100. Reinicio conserva cartas/estado/recibos sin duplicar.
- **Evidencia:**11216 comprobaciones headless y364 renderizadas,0 fallos finales; cinco procesos H8, cinco ventanas, nueve capturas propias H8 más regresión H6/H7. Godot4.7.2 Windows/D3D12; sin móvil físico ni evaluación nueva de sonido. No bugs técnicos bloqueantes conocidos.
- **Pendiente fuera del alcance:** fórmulas/efectos/valores definitivos Q-H8-02/03; H9 modos/temporizador/abandono; optimización y publicación móvil. No se exige aprobarlos para revisar H8.
- **Motivo de aceptación:** [AGENTS.md](../AGENTS.md), Cierre de tareas y de hitos, exige que «el usuario aprueba expresamente cerrarlo». El encargo H8 pide detenerse para revisión y no declarar el hito aprobado por cuenta del agente.
- **Respuesta:** «Apruebo APP-022: acepto y cierro H8; H9 sin iniciar» o «Rechazo APP-022: [H8-xx, escenario, pasos, observado y cambio deseado]». El silencio no aprueba nada.

## APP-023 — Ampliación del Encounter Engine y cierre de H8

- **Estado:** APPROVED, 2026-10-26. Respuesta literal: «oka, confirmo. auqnue recuerda que los tests los puedes ejecutar tu mismo. Cierra h8 y dej ah9 sin iniciar». D-068 registra aceptación y cierre H8; H9 sin iniciar. APP-022 conserva CHANGES_REQUESTED histórico.
- **Hito/tareas:** H8-T07–18, alcance D-066/D-067. Doce tareas DONE; H8 COMPLETED. H9/H10 sin iniciar. La solicitud original se conserva como historial debajo; no repetirla.
- **Qué aprobar:** presión y rachas aprobadas, cola/condiciones/umbrales, fases con retornos, habilidades y ofertas múltiples, pipeline/solvencia, barra/avisos, persistencia7/migraciones y regresión. No se vuelve a decidir fórmula ni se fijan efectos/balance definitivos por rival.
- **Documentos:** [H8_REVIEW](H8_REVIEW.md), doce recorridos actuales H8X-01–12 y11 capturas reales; [H8_PLAN](H8_PLAN.md), arquitectura/archivos/límites; [H8_TEST_PLAN](testing/H8_TEST_PLAN.md), cobertura P/F/H/M/E/G; V-063/064 en [VALIDATION](VALIDATION.md).
- **Pasos exactos:** abrir `C:/dev/organ-black-jack/tests/encounter_review.tscn`; seleccionar EncounterReview → Scenario2: H8 completo - presión y ofertas, Resume Saved desmarcado y F6. DEV → PREPARAR WIN → REPARTIR dos veces. Después PREPARAR PUSH → REPARTIR → PLANTARSE. Rechazar primera oferta, aceptar segunda y resolver otro PUSH; F8 → Resume Saved marcado → F6 para continuidad. Completar los demás recorridos de la guía, incluido Scenario0 para mapa/taller/run normal.
- **Esperado:** los dos naturales dan presión20 y45, saldos115 y130; se descubren10 y30 después de recoger cartas. Fase Diagnóstico, dos habilidades; ofertas por prioridad sin reparto automático. Reserva1 una vez; PUSH devuelve marcadores a3 y deja objetivo decisivo sin resolver. Reanudar conserva datos sin repetir pago. Casino normal100→450 y extracción175créditos, ojo75 deja100. Pérdidas/cooldown/consulta siguen usando órganos reales.
- **Evidencia:**11419 comprobaciones headless y405 renderizadas,0 fallos finales; cinco procesos de continuidad, cinco ventanas y11 PNG propios de esta ampliación. Importación limpia, auditoría de35 documentos/111 tareas/143 UID. Godot4.7.2 Windows/D3D12. Recuperación de escritura probada durante aviso, sin desbloqueo ni liquidación duplicada.
- **Límites:** sin móvil físico, benchmark móvil ni nueva evaluación de audio. Solo BANKRUPTCY en producción; efectos/habilidades/ofertas experimentales en perfiles aislados DEV. Modelos sintéticos verifican solvencia/efectos declarados, no implementan los modos H9 ni los personajes definitivos H10. No bugs técnicos bloqueantes conocidos.
- **Por qué requiere aceptación:** [AGENTS.md](../AGENTS.md), «Cierre de tareas y de hitos», exige que «el usuario aprueba expresamente cerrarlo». Se ha completado el trabajo técnico antes de solicitar la aceptación de esta entrega concreta. No se requiere otra decisión de diseño para el alcance actual.
- **Formato original de respuesta, ya resuelto:** «Apruebo APP-023: acepto y cierro H8; H9 sin iniciar» o «Rechazo APP-023: [H8X-xx, escenario, pasos, observado y cambio deseado]». Aprobación expresa recibida; no hay revisión pendiente para este cierre.

El recordatorio del propietario confirma que el agente ejecuta las pruebas técnicas. La evidencia V-063/064 ya procede de ejecuciones del agente; no se atribuye al propietario una ejecución manual ni un dispositivo físico. Cierre documental/integridad V-065, sin cambios del código aceptado.

## APP-024 — Cobertura de pagos H9

- **Estado:** APPROVED,2026-10-26. Respuesta literal: «Conservar el tope por reserva». D-070. H9-T01/T02; reglas económicas, no aceptación del hito.
- **Qué decidir:** si la cobertura máxima del encargo mantiene el tope por reserva aprobado D-055 o exige sustituirlo por pago íntegro y otra regla de residual.
- **Documento/casos:** [H9, APP-024](milestones/H9_ENCOUNTER_FAMILIES.md#app-024--cobertura-económica-de-bankruptcy). Reserva10/apuesta10/natural: ganancia10 limitada o apuesta rechazada; residual3 con mínimo10; ×2 limitado.
- **Recomendación:** conservar tope aprobado y comprobar/mostrar obligación máxima legal antes de apostar, para mantener H0–H8 compatibles. No se vuelve a pedir D-055; se aclara si el encargo nuevo lo sustituye.
- **Respuesta:** «APP-024: conservar tope por reserva» o «APP-024: cobertura íntegra» indicando el final residual sin apuesta financiable. Necesario por la discrepancia de diseño señalada; no cambiar esa parte por inferencia.

## APP-025 — Pausa y abandono de El Collar

- **Estado:** APPROVED,2026-10-26. Respuesta literal: «Apruebo APP-025». D-071. H9-T02, Q-H9-02; no repetir60/5/2 ni órgano50/50.
- **Propuesta concreta:** pausa manual/segundo plano congelan; reanudar mismo proceso explícito. Cerrar proceso tras primer reparto (también pausado) implica derrota al reabrir. Mano indeterminada devuelve compromisos sin sorteo antes de derrota sin extracción; resultado confirmado conserva pago/órgano.
- **Documento/casos/alternativa:** [H9, APP-025](milestones/H9_ENCOUNTER_FAMILIES.md#app-025--ciclo-de-vida-de-el-collar): pausa, llamada/regreso, cierre durante mano o tras resultado. Alternativa: segundo plano derrota inmediata, más severa.
- **Respuesta:** «Apruebo APP-025» o indicar cambio de pausa/segundo plano/recursos. El encargo exige preguntar ante información ausente, y Q-H9-02 dejaba estos supuestos abiertos.

## APP-026 — Last Organ: crítico en cooldown antes de la decisiva

- **Estado:** APPROVED,2026-10-27, D-072. Respuesta literal: «Permitir decisiva en cooldown, sin habilidad (recomendado)». H9-T07. Las reglas H2 hacen que una victoria apostando el órgano lo deje en cooldown hasta el siguiente encuentro. Last Organ permite manos anteriores y exige ganar la decisiva con el órgano crítico; no define el caso de conservarlo en cooldown antes de llegar a ella.
- **Caso revisable:** ojo crítico disponible → apostarlo en una mano normal anterior → WIN → ojo conservado/cooldown → desbloquear decisiva. Mantener estrictamente la elegibilidad actual impediría completar esa decisiva durante el encuentro.
- **Recomendación:** permitir arriesgar ese mismo órgano en cooldown solo en la decisiva de Last Organ, con habilidad bloqueada. No reiniciar cooldown ni sustituir la unidad; WIN conserva, LOSS elimina, PUSH conserva y mantiene cooldown. Las manos normales mantienen todas las restricciones actuales.
- **Alternativa:** reservar el órgano crítico exclusivamente para la decisiva y rechazar su apuesta en manos anteriores. Evita este caso, pero restringe las apuestas previas; la pérdida anticipada por otra consecuencia explícita seguiría siendo derrota.
- **Verificación ejecutada después de aprobar:** V-070 y V-073 cubren identidad/cooldown/habilidad, las tres resoluciones y cancelación durante la decisiva, guardado y continuidad. La decisión está implementada; no se vuelve a solicitar.
- **Respuesta:** «APP-026: permitir decisiva sin habilidad durante cooldown», «APP-026: reservar crítico para la decisiva» o concretar otra regla. Necesario por AGENTS, Desarrollo: «Pregunta antes de resolver ambigüedades relevantes sobre órganos […]»; únicamente se detiene esta política. Collar y el resto de H9 continúan.

## APP-027 — Encounter Families y cierre de H9

- **Estado:** APPROVED,2026-10-29, D-073. Respuesta literal: «Aprueba todo H9 y haz el hito 10 el prompt es:». H9-T01–09 DONE; H9 COMPLETED. H10 autorizado por separado D-074. Los pasos originales se conservan como historial.
- **Qué se aprueba:** entrega de las siete familias configurables, UI/guardado/economía/órganos integrados, Collar60/5/2 y abandono, Last Organ APP-026 y continuidad; aceptación y cierre H9, H10 NOT_STARTED. No balance/personajes definitivos, publicación ni commit.
- **Documento concreto:** [especificación/archivos](milestones/H9_ENCOUNTER_FAMILIES.md), [diez recorridos H9-R01–10](H9_REVIEW.md), [matriz](testing/H9_TEST_PLAN.md), V-074/075/076 en [VALIDATION](VALIDATION.md).
- **Pasos para inspeccionar:** abrir C:/dev/organ-black-jack/tests/family_review.tscn, seleccionar FamilyReview → Scenario0–6, Resume Saved desmarcado y F6. Empezar Scenario1: DEV→PREPARAR WIN→REPARTIR tres veces. Scenario5: apostar ojo→WIN→REPARTIR; aceptar decisiva→arriesgar ojo en cooldown→PUSH→REPARTIR→PLANTARSE; aceptar/repetir con WIN. Scenario6: repartir y esperar5s/2s; pausa y reanudación; F8 y Resume Saved comprueban abandono.
- **Esperado:** Forced escalones10→20→40, saldo115→145→200 y meta cumplida; Last Organ mantiene misma unidad/cooldown sin habilidad, PUSH sin sorteo y WIN terminal; Collar reloj continuo/auto-STAND/autorreparto sin autoórgano, cancelación devuelve indeterminada y cierre aplica derrota una vez. Pagos, cartas, equipo y recibos consistentes al reabrir.
- **Verificación ya ejecutada por el agente:**13343 headless/75 ejecuciones,648 renderizadas/7;60.2s reales y26 procesos independientes, cinco tamaños/28 PNG, auditoría46 documentos/112 tareas/166 UID. Las pruebas técnicas no se trasladan al propietario ni se afirma que haya hecho revisión manual.
- **Límites:** sin móvil físico, exportación release ni benchmark móvil. Datos DEV declarados; F5 conserva Bankruptcy y contenido previo. Sin bug técnico bloqueante conocido. H10 decidirá composición/balance/contenido y necesitará pruebas de sus configuraciones.
- **Por qué se solicita:** [AGENTS.md](../AGENTS.md), «Cierre de tareas y de hitos», exige que «el usuario aprueba expresamente cerrarlo». Trabajo autorizado implementado, probado y documentado antes de pedir esta aceptación.
- **Respuesta:** «Apruebo APP-027: acepto y cierro H9; H10 sin iniciar» o «Rechazo APP-027: [H9-Rxx, pasos, resultado observado y ajuste]». No volver a preguntar APP-024/025/026.

## APP-028 — Órgano crítico del jefe

- **Estado:** APPROVED,2026-10-29; D-075. Respuesta literal: «Ojo especial equipado (recomendado)»; H10-T01/T03/T04.
- **Propuesta, alternativas, casos y respuesta:** [H10_CASINO_01](milestones/H10_CASINO_01.md), sección APP-028.
- **Motivo:** AGENTS requiere consultar decisiones de órganos/recompensas; el prompt H10 exige aclarar contradicciones con diseño aprobado. No es aceptación de entrega H10.

## APP-029 — Recompensas del Casino 01

- **Estado:** APPROVED,2026-10-29; D-076. Respuesta literal: «Bonus inicial de 75 créditos (recomendado)»; H10-T01/T03/T04.
- **Propuesta, alternativas, casos y respuesta:** [H10_CASINO_01](milestones/H10_CASINO_01.md), sección APP-029.
- **Motivo:** AGENTS requiere consultar decisiones de órganos/recompensas; el prompt H10 exige aclarar contradicciones con diseño aprobado. No es aceptación de entrega H10.

## APP-030 — Dirección artística PS1/PS2

- **Estado:** APPROVED,2026-10-29; D-077. Respuesta literal: «Evolución hacia PS2 (recomendado)»; H10-T01/T03/T04.
- **Propuesta, alternativas, casos y respuesta:** [H10_CASINO_01](milestones/H10_CASINO_01.md), sección APP-030.
- **Motivo:** AGENTS requiere consultar decisiones de órganos/recompensas; el prompt H10 exige aclarar contradicciones con diseño aprobado. No es aceptación de entrega H10.


## APP-031 — Entrega y cierre de H10 Casino 01

- **Estado:** APPROVED,2026-10-30, D-078. Respuesta literal: «CIERRA H10». H10-T01–05 DONE; H10 COMPLETED. La solicitud y pasos originales se conservan debajo como historial; no volver a solicitar esta aprobación.
- **Qué se aprueba:** Casino01 de cuatro encuentros, continuación/extracción, jefe con ojo real equipado, bonus75 único, progreso/guardado compatible y presentación entregada. Aceptación del arte propio sobre anatomía H5 y del balance/audio declarados provisionales dentro de este hito; cierre H10. No autoriza H11/H12, publicación ni commit.
- **Documento:** [entrega/archivos](milestones/H10_CASINO_01.md), [revisión H10-R01–16](testing/H10_TEST_PLAN.md), [arte](art/casino-01-art-direction.md), [balance](balance/casino-01-balance.md) y [audio](audio/casino-01-audio.md).
- **Pasos exactos:** Godot→abrir tests/casino_review.tscn→Resume Saved desmarcado→F6→Casino01→INICIAR RUN. DEV→PREPARAR WIN→cerrar DEV→REPARTIR; leer/aceptar ofertas cuando aparezcan. Continuar tras1/2/3; al jefe aceptar decisiva y APOSTAR OJO antes de repartir. Ver resumen con extracción y75 separados→VOLVER AL MAPA. Reabrir con Resume Saved y comprobar marca/importe sin duplicado. Alternativas de extracción/pérdida y capturas indicadas en H10-R03/04/13.
- **Resultado esperado:** cuatro identidades/familias, saldo/órganos conservados según resultado, componentes retirados, desenlace sin quinto rival, premio único y mapa persistente. Las suites ya las ha ejecutado el agente; no se exige al propietario repetir pruebas para validar técnicamente.
- **Evidencia:** V-080/081/082, manifiestos finales y capturas reales; cero fallos finales. Sin móvil físico ni escucha crítica de mezcla; política de apuestas mínimas produce encuentros largos. Recursos gráficos reales, estética aceptada en el alcance de esta entrega; no se presentan esculturas externas o audio final inexistentes.
- **Cómo responder:** «Apruebo APP-031: acepto la entrega y cierro H10; H11 sin iniciar» o «Rechazo APP-031: [H10-Rxx, pasos, observado y ajuste deseado]».
- **Por qué se solicita:** [AGENTS.md, cierre de hitos](../AGENTS.md#cierre-de-tareas-y-de-hitos) exige «y el usuario aprueba expresamente cerrarlo». APP-030 aprobó dirección artística, no esta entrega. La solicitud se realiza tras terminar implementación y verificación.

## APP-032 — Rutas y primeras recompensas H11

- **Estado:** APPROVED,2026-10-30, D-080. Respuesta literal: «Cadena propuesta (recomendado)». H6-T01/02 y H11-T01 (hito H11).
- **Qué se aprueba, alternativas, pasos, esperado y respuesta:** sección APP-032 de [H11_WORLD_EXPANSION](milestones/H11_WORLD_EXPANSION.md). Propuesta concreta para revisar antes de implementar la decisión dependiente.
- **Motivo:** AGENTS requiere consulta de ambigüedades relevantes de economía/progresión/recompensas; el prompt permite balance provisional pero no especifica esta política. La arquitectura y validaciones independientes continúan. No es aceptación de entrega/cierre H11.

## APP-033 — Catálogo orgánico y alcance heredado H11

- **Estado:** APPROVED,2026-10-30, D-081. Respuesta literal: «Catálogo actual (recomendado)». H6-T03/04/05 (hito H11).
- **Qué se aprueba, alternativas, pasos, esperado y respuesta:** sección APP-033 de [H11_WORLD_EXPANSION](milestones/H11_WORLD_EXPANSION.md). Propuesta concreta para revisar antes de implementar la decisión dependiente.
- **Motivo:** AGENTS requiere consulta de ambigüedades relevantes de economía/progresión/recompensas; el prompt permite balance provisional pero no especifica esta política. La arquitectura y validaciones independientes continúan. No es aceptación de entrega/cierre H11.

## APP-034 — Entrega y cierre de H11 World Expansion

- **Estado:** APPROVED, 2026-11-01, D-082 ACCEPTED. Solicitud original del 2026-10-30. H6-T01–05 y H11-T01–03 DONE; H11 COMPLETED.
- **Qué aprobar:** mapa de cinco destinos, tres casinos/doce rivales y siete familias reutilizadas; compras75/150/250 y bonus100/150/200 únicos, guardado10/compatibilidad/recuperación, taller/catálogo actual, tres ambientes y doce apariencias, diálogo/audio y balance provisionales documentados. Aceptación de la entrega y cierre H11. No H12, publicación, remoto o commit.
- **Documento concreto:** [entrega H11](milestones/H11_WORLD_EXPANSION.md), [contenido](game-design/world-expansion.md), [balance medido](balance/world-progression.md), [arte](art/world-expansion-art-direction.md), [pruebas/revisión](testing/H11_TEST_PLAN.md). V-084–088 en [VALIDATION](VALIDATION.md).
- **Pasos exactos para inspeccionar:** abrir `tests/world_expansion_review.tscn`, seleccionar WorldExpansionReview, Casino Number2, Resume Saved desmarcado, F6; INICIAR RUN. DEV→PREPARAR WIN→REPARTIR permite recorrer el contenido con cartas de ensayo. Aceptar ofertas y apostar el ojo son decisiones explícitas. Repetir con Casino Number3 y4. Para ruta económica sin preset, F5 muestra02/03/04 bloqueados y sus requisitos; el test check_h11_world ya completa01 y compra los tres accesos con ingresos reales de las runs.
- **Esperado:** cuatro encuentros por casino, CONTINUAR/EXTRAER después1–3, jefe4 final; nombre/sala/personaje correctos; acceso pagado persiste; reabrir/repetir no duplica primer premio. Last Organ exige la unidad real equipada; Collar mantiene60/5/2 y abandono al reabrir. Ningún órgano gratuito. La demo usa `.godot/h11-review`, no el perfil normal.
- **Verificación ejecutada por el agente:** 71763 comprobaciones headless en98 ejecuciones y1447 D3D12 en9; cero fallos finales;37 PNG únicos, cinco ventanas,384 runs sembradas y diez procesos H11. Importación y demo salida0. No se exige al propietario repetir pruebas técnicas ni se atribuye una prueba manual suya.
- **Límites:** balance provisional (mínimos pueden alargar Bankruptcy), anatomía H5 compartida con apariencias nuevas, audio sintetizado provisional sin escucha crítica, sin móvil físico ni exportación. No bugs técnicos bloqueantes conocidos.
- **Por qué se solicita:** [AGENTS.md](../AGENTS.md), «Cierre de tareas y de hitos», exige que «el usuario aprueba expresamente cerrarlo». Trabajo autorizado concreto implementado y verificado antes de solicitar aceptación.
- **Respuesta recibida:** «Si, cerreamos h11», 2026-11-01. Aceptación y cierre expresos de H11; no se atribuyen pruebas manuales adicionales al usuario. H12 permanece NOT_STARTED. Registro documental e integridad en V-090.

## APP-035 — Alcance audiovisual de v1.0

- **Estado:** APPROVED, registrada2026-11-06; D-084 ACCEPTED; H7-T01–05 en H12. Solicitud del2026-11-04. Respuesta literal: «Apruebo APP-035: recursos actuales e icono para v1.0».
- **Qué aprobar:** excepción explícita para conservar recursos actuales y audio sintetizado en v1.0, más icono propio propuesto. Sin cierre H12, balance, mínimos móviles ni publicación.
- **Documento, alternativas, pasos exactos, esperado y respuesta:** [H12_REVIEW_DECISIONS](release/H12_REVIEW_DECISIONS.md#app-035--alcance-audiovisual-de-v10).
- **Motivo:** [AGENTS.md](../AGENTS.md) exige consultar «cambios de alcance»; H7-T01/04 requieren assets aprobados y el gateB del encargo H12 requiere «Assets finales o excepciones explícitas aceptadas». H10/H11 aceptaron presentación provisional dentro de sus hitos, sin decidir esta excepción de release.

La aceptación corresponde a la excepción audiovisual y el icono; no acredita pruebas físicas ni cierra H12. No volver a solicitar APP-035.
