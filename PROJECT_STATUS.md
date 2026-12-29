# Estado operativo de Organ Blackjack

Última actualización: **2026-12-26, Europe/Madrid**. Fuente: inspección del proyecto y ejecuciones actuales, no solo el historial del chat.

## Trabajo activo V3 — terror con vida y órganos

**READY_FOR_REVIEW**, 2026-12-29, D-092–D-095. V3-T01–T06 VERIFIED, pendientes de aceptación del propietario. Última unidad: V3-T06 partida arcade (órgano apostado = poder, experiencia, pantalla final animada, implantar desde la nevera). Escena principal `horror_game.tscn`; modo clásico conservado en `world_hub.tscn`. Evidencia V-101 en [HORROR_ORGANS](docs/v3/HORROR_ORGANS.md). NEXT_ACTION: el propietario prueba con F5 y aprueba o pide ajustes de poderes, experiencia o animaciones. INTERRUPTED_WORK: ninguno. Sin commit.

## Última tarea completada INF-T01 — Subida a GitHub

**DONE**, 2026-12-26, por encargo «Sube este juego a mi perfil de github», D-091/APP-041. Repositorio público: [alejandrodapenasanz/organ-black-jack](https://github.com/alejandrodapenasanz/organ-black-jack). `origin` configurado, `master` sigue `origin/master`. Instantánea de código publicada: `48c4b2cb5019589c5b78638f3f4c90d5db3d4793`, conservando el ancestro `ab6689274ce94fdee742afd769fba91e12f262f4`. Hash local/remoto y los724archivos/204UID coinciden íntegramente; sin cachés/credenciales detectadas ni cambios de gameplay. El registro de cierre se guarda después como actualización documental, sin reescribir la instantánea. Revisión e importación sin caché y tres suites:24130comprobaciones/0fallos, V-100. [Evidencia y comandos](docs/GITHUB_UPLOAD.md). No cierra V2/H12. Las restricciones de commit/remoto de los apartados históricos quedan ampliadas exclusivamente para INF-T01 por este encargo.

V2 contiene código y pruebas posteriores al resumen antiguo (V-097–099, núcleo/duelo/persistencia); los estados de entrega no se dan por completados por subirlos a GitHub. Se conserva ese trabajo en curso y sus límites de validación.

## Trabajo activo V2

**V2 IN_PROGRESS; V2-T02 DONE según ROADMAP.** Encargo maestro adjunto a «Este proyecto es un juego de mobil, pero le quiero hacer cambios». APP-036–040 ya aprobadas mediante D-086–090. Se conserva el baseline histórico `.godot/v2-before.json` (694 archivos, 194 UID); el inventario actual previo a subir es de 724 archivos y 204 UID, incluidos los cambios posteriores.

El núcleo `competitive_round.gd`, el duelo/bots/cartas y persistencia competitiva ya existen; V-097–099 registran sus pruebas y V-100 vuelve a comprobar núcleo/duelo desde una copia sin caché. No implementar otra vez estas unidades ni volver a preguntar sus reglas. Queda reconciliar los estados de tareas V2 con el código posterior e inspeccionar su integración/QA visual y móvil antes de continuar el desarrollo; esta subida conserva el trabajo y no acredita cierre V2.

## Información general histórica H12

**H12 BLOCKED por plataformas, autorizado por el prompt maestro D-083. H0–H11 COMPLETED.**

- **Siguiente tarea:** H8-T01 dentro de H12: concretar equipos/matriz móvil (Q-H8-01). Trabajo técnico/documental y unidad artística consolidados; APP-035 APPROVED/D-084. Faltan toolchain, builds y validación física; no cerrar/publicar.
- **Base aceptada:** H11 completo, APP-034 APPROVED/D-082 el 2026-11-01. Respuesta literal: «Si, cerreamos h11». H10 conserva su cierre APP-031/D-078.
- **Evidencia H9:** V-074/075/076, 13343 headless y648 renderizadas, cero fallos finales. Se conserva; no se atribuyen nuevas ejecuciones a la aceptación.
- **Git:** master, HEAD ab6689274ce94fdee742afd769fba91e12f262f4, sin remotos. Diff acumulado desde H1 preservado; baseline H10 `.godot/h10-before.json`. Sin commit autorizado.
- **Último hito cerrado:** [H11_WORLD_EXPANSION](docs/milestones/H11_WORLD_EXPANSION.md): tres casinos adicionales, doce rivales, progresión y presentación integradas. **Entrega anterior:** [H10_CASINO_01](docs/milestones/H10_CASINO_01.md). APP-028–034 respondidas; no repetir consultas.

## Unidad H12 consolidada — V-094/095/096, 2026-11-06

Última tarea técnica H12-T05: documentos, gates y paquete completados, tras corrección/UX y balance. Regresión vigente **99651comprobaciones headless en104ejecuciones y1500renderizadas en10, cero fallos finales**;12capturas H12,384runs sembradas/33663checks, pack independiente12checks/0. Los resultados Godot son del2026-11-04; se revisan manifiestos/logs e integridad al reanudar, no se vuelven a ejecutar las suites por aceptación documental. Git sigue master/ab66892, sin remoto; diff previo preservado.

APP-035 aceptada literalmente: «Apruebo APP-035: recursos actuales e icono para v1.0», registradaD-084. Diez tareas H12 DONE (cinco unidades nuevas y cinco artísticas heredadas), seis pendientes. Los recursos siguen PROVISIONAL con excepción v1.0 aceptada, no FINAL ficticio. No se atribuye escucha ni pruebas manuales al propietario.

Presets y preflight Android/iOS, ficha/privacidad/QA preparados. APK intentado: salida1 real por SDK/JDK/templates ausentes; sin APK/AAB/IPA instalable. ZIP419entradas/8516155bytes cargado independientemente, sin tests/tools/docs/clasesDEV/secretos y con JSON dinámicos. GateA Windows; B/C bloqueados. [Informe completo](docs/release/RELEASE_READINESS.md).

Discrepancias resueltas: estado aún decía render/pack en curso y APP-035 pendiente; ya terminaron/se aceptó. Inventario anterior77assets pasa a82 al incluir branding. README describía un casino/save9 y ahora refleja cuatro/save10. Última muestra perfNov4 presentaba cargas9.8–15.6s y alta variación: se conserva y repite aisladamenteNov6; no se confunde cadencia de frame_post_draw con FPS visibles/GPU. Mapa81→37drawcalls estable; coste móvil sin medir. Balance conserva parámetros y documenta cola larga2241manos.

No quedan cambios de código a medio aplicar ni regresión de escritorio pendiente. Falta ejecutar las seis tareas de plataforma/entrega según ROADMAP; H12 no está terminado. Pregunta sobre equipos Android/iPhone/Mac enviada y todavía sin respuesta; no repetir APP-035. No siguiente hito, commit ni publicación autorizados.

## Cierre H11 — APP-034/D-082, 2026-11-01

El usuario responde «Si, cerreamos h11», aceptando la entrega APP-034 y autorizando su cierre. H11 COMPLETED, ocho tareas DONE, cero pendientes/bloqueadas. La comprobación previa confirma los 639 archivos del manifiesto verificado sin cambios ni archivos nuevos. Auditoría documental V-090 satisfactoria: `python .godot/h11_closure_audit.py`, salida 0; 72 documentos, 114 tareas, 102 DONE/verificadas, 12 pendientes futuras, 0 bloqueadas, 82 decisiones y 34 aprobaciones. Conservados los 567 archivos no Markdown y 184 UID de la entrega; enlaces y contadores coherentes, `git diff --check` sin errores. Manifiesto `.godot/h11-closure-final.json`.

Se conserva la evidencia de 71763 comprobaciones headless y 1447 D3D12, con cero fallos finales, sin repetir Godot por esta actualización documental. Presentación entregada, anatomía compartida y balance/audio provisionales aceptados dentro del hito. Siguen declarados los límites de escucha crítica, dispositivo físico y exportación. No hay trabajo parcial ni verificaciones pendientes de H11. H12 permanece NOT_STARTED; no commit ni remoto creados.

## Historial de reanudación de H11 — 2026-11-01, V-089

Leídos AGENTS, estado, roadmap, decisiones, aprobaciones y entrega. Los639 archivos del manifiesto verificado permanecían idénticos antes de esta anotación; sin archivos nuevos. Git conserva master/ab6689274ce94fdee742afd769fba91e12f262f4 y el diff acumulado, sin remoto. No hay discrepancia nueva entre implementación y entrega. Se corrige únicamente el rótulo «Documentos siguientes» del plan, cuyos documentos ya están entregados.

Última unidad técnica: H6-T05, regresión/auditoría de entrega V-087/088. No quedan pruebas técnicas pendientes de H11; se conserva evidencia71763 headless+1447 D3D12 sin volver a ejecutarla. Próxima acción documentada: APP-034, aceptación/cierre expreso de la entrega ya revisable. H12 permanece NOT_STARTED. Esta reanudación genérica no se registra como aceptación del producto.

## Entrega H11 — V-084–087, aceptada por APP-034

Cinco ubicaciones: taller/Casino01 iniciales y Casino02 The Debt Factory, Casino03 The Red Market, Casino04 The Black Chapel con cuatro rivales cada uno. Accesos75/150/250 tras completar el anterior; bonus únicos100/150/200, extracción H6 separada. Requisitos AND/OR, flags, guardado10 compatible, recuperación de escritura, siete familias reutilizadas, catálogo orgánico sin cambios. Tres escenarios, doce apariencias sobre anatomía existente, diálogo ES/EN y fallback CAT, tres ambientes sonoros originales provisionales.

Verificación final: **71763 comprobaciones headless en98 ejecuciones y1447 D3D12 en9; cero fallos finales**. Incluye diez procesos nuevos,384 runs sembradas con dos políticas,37 PNG únicos y cinco ventanas. Importación Godot4.7.2 final salida0 sin avisos; escena aislada de revisión abre con salida0. La regresión conserva evidencia de balance no afectada por las correcciones de presentación y registra comandos/logs reales. [Plan y archivos](docs/milestones/H11_WORLD_EXPANSION.md), [matriz/revisión](docs/testing/H11_TEST_PLAN.md), [balance medido](docs/balance/world-progression.md).

Auditoría V-088 satisfactoria:72 documentos,114 tareas y contadores coherentes;511 fuentes anteriores intactas/24 adaptadas,175 UID previos preservados/184 actuales únicos. Assets y escenas base conservados. Manifiesto final `.godot/h11-ready-final.json`.

Corregidos lobby10 sin encuentro, referencia recursiva del tipo de recurso, título fijo de Casino01, encuadre horizontal, validación de escena/metadata y ubicación ausente. La prueba histórica del sector H7 usa su catálogo conservado; el catálogo actual tiene pruebas propias. No bugs técnicos bloqueantes conocidos. Balance provisional: la política de apuesta mínima puede alargar Bankruptcy; audio sin escucha crítica, sin móvil físico/exportación ni afirmación de rendimiento móvil. Presentación aceptada dentro de APP-034/D-082. H12 no iniciado; no commit ni remoto autorizado.

## Cierre H10 — APP-031/D-078, V-083

El usuario ordena «CIERRA H10» el2026-10-30, aceptando la entrega revisable APP-031. H10 COMPLETED, cinco tareas DONE,0 pendientes/bloqueadas. Auditoría documental `python .godot/h10_closure_audit.py`: estados/IDs/enlaces/contadores y conservación de fuentes/175 UID de la entrega aceptada. Manifiesto `.godot/h10-closure-final.json`.

Las27461 comprobaciones headless y848 renderizadas siguen siendo evidencia V-080/081; no se repiten ni se atribuyen nuevas ejecuciones por el cierre documental. Sin cambio de código, recursos, perfil real, renderer o pruebas; se preserva el diff acumulado. Arte entregado y carácter provisional del balance/audio aceptados dentro del hito; límites de móvil físico/escucha/exportación conservados. No inicia H11/H12 ni autoriza commit/remoto/publicación.

## Entrega H10 — V-080/081/082

Cuatro rivales no DEV desde el mapa: Celador/Bankruptcy, Recaudador/Forced Wager, Carnicero/Dismantlement y Cirujano/Last Organ. Conservación de fichas/órganos, extracción1–3, crítico por ojo real equipado y bonus75 único. Guardado9 con compatibilidad1–8 y recuperación idempotente. Cuatro apariencias geométricas propias, componentes visibles, diálogos ES/EN (CAT fallback), eventos de audio y controles de movimiento/silencio.

Pruebas finales:27461 headless +848 D3D12,0 fallos/avisos en manifiestos finales, cinco ventanas/20 PNG H10; continuidad del jefe en4 procesos y fallo real de escritura al conceder bonus. La revisión de capturas identifica y corrige texto de depósito0 en ofertas sin segunda moneda. Modelo económico/mazo/órganos/Workshop, assets previos,166 UID anteriores, AGENTS/prompt/renderer preservados. Ver [archivos y documentos](docs/milestones/H10_CASINO_01.md), [pruebas](docs/testing/H10_TEST_PLAN.md) y [balance medido](docs/balance/casino-01-balance.md).

Limitaciones explícitas: balance provisional (apuestas mínimas pueden alargar los dos primeros encuentros), arte compartiendo anatomía H5 aceptado dentro de la entrega, mezcla sintetizada provisional sin escucha crítica ni dispositivo físico. Sin bug técnico bloqueante conocido ni asset ausente que impida jugar. No se promete rendimiento móvil/exportación ni traducción completa. APP-031 APPROVED/D-078. Recomendado commit local en este punto estable; no se ha creado ninguno.

## Cierre H9 — APP-027/D-073

Aprobación expresa recibida el 2026-10-29; nueve tareas DONE, H9 COMPLETED. H10 autorizado por el mismo mensaje y prompt adjunto, D-074. Sin nuevas pruebas de gameplay por el cierre documental; revisión de manifiestos y conservación de fuentes en V-077. No móvil físico, publicación ni commit.

## Cierre H8 — APP-023/D-068, V-065

Respuesta literal: «oka, confirmo. auqnue recuerda que los tests los puedes ejecutar tu mismo. Cierra h8 y dej ah9 sin iniciar».

Aceptación y cierre registrados el2026-10-26. `python .godot/h8_closure_audit.py` verifica documentación/IDs/contadores/enlaces e integridad:35 documentos,111 tareas,80 DONE/verificadas,31 pendientes de hitos futuros/infraestructura,68 decisiones,23 aprobaciones y26 preguntas(14 OPEN). Los452 archivos no Markdown y143 UID de la entrega aceptada permanecen idénticos; AGENTS y prompt del usuario conservados. Sin nuevo código ni pruebas Godot atribuidas a este cierre. Las pruebas técnicas son responsabilidad del agente; no se exige otra revisión del propietario ni se inventa que haya ejecutado casos manuales. H9 sin iniciar.

## Entrega aceptada H8 — D-067, V-063/064

Presión/fórmula/rachas y cola de umbrales; condiciones persistentes/puntuales; fases con retornos/una transición, habilidades temporales/permanentes y ofertas múltiples con prioridad/caducidad. Pipeline autoritativo conserva pago/órganos, decisiones/revalidación/terminales y presentación separada. Barra industrial, delta/marcas descubiertas/avisos y movimiento reducido. Esquema7 estricto con migración1–6 y recuperación de escritura sin repetir liquidación. Producción BANKRUPTCY y balance H6 conservados; contenido experimental en demo2.

V-063:11419 comprobaciones headless en37 procesos y405 renderizadas en5 procesos,0 fallos finales; cinco procesos de continuidad, cinco tamaños/11 PNG. Importación Godot4.7.2 Windows limpia. No móvil físico ni nueva prueba de audio. Archivos modificados/creados y dependencias en [H8_PLAN](docs/H8_PLAN.md#archivos-de-esta-ampliación); pruebas en [H8_TEST_PLAN](docs/testing/H8_TEST_PLAN.md), pasos/capturas en [H8_REVIEW](docs/H8_REVIEW.md).

Auditoría `python .godot/h8x_ready_audit.py --final`, V-064:35 documentos,111 tareas,67 decisiones,23 aprobaciones,26 preguntas(14 OPEN);390 fuentes anteriores no Markdown intactas,28 adaptadas;126 UID previos preservados/143 actuales únicos. Core/economía/órganos/tienda/arte/renderer/AGENTS/prompt conservados respecto a V-056. Corrige encabezados y preguntas del prototipo, conservando historial. Sin bug técnico bloqueante conocido. La entrega quedó READY_FOR_REVIEW en V-064 y fue aceptada posteriormente mediante APP-023/D-068; H8 COMPLETED. Ningún nuevo commit/remoto, caché versionada ni cambio del perfil real.

## Resumen de todos los hitos

Contadores según [ROADMAP.md](ROADMAP.md): verificadas incluye DONE; pendientes incluye todas las no DONE, también aceptación y bloqueos.

| Hito | Nombre | Estado | Total | Completadas | Verificadas | Pendientes | Bloqueadas | Detalle |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | --- |
| H0 | Fundamentos del proyecto | COMPLETED | 4 | 4 | 4 | 0 | 0 | [H0](ROADMAP.md#h0) |
| H1 | Blackjack jugable y flujo de manos | COMPLETED | 8 | 8 | 8 | 0 | 0 | [H1](ROADMAP.md#h1) |
| H2 | Sistema de apuestas de órganos y ojo cibernético | COMPLETED | 7 | 7 | 7 | 0 | 0 | [H2](ROADMAP.md#h2) |
| H3 | Inventario, equipamiento y sustituciones | COMPLETED | 7 | 7 | 7 | 0 | 0 | [H3](ROADMAP.md#h3) |
| H4 | Taller, tienda y catálogo de órganos | COMPLETED | 5 | 5 | 5 | 0 | 0 | [H4](ROADMAP.md#h4) |
| H5 | Transformación visual y vertical slice artístico | COMPLETED | 19 | 19 | 19 | 0 | 0 | [H5](ROADMAP.md#h5) |
| H6 | Runs, cuatro crupieres, economía de fichas y extracción | COMPLETED | 10 | 10 | 10 | 0 | 0 | [H6](ROADMAP.md#h6) |
| H7 | World Hub, taller y acceso a casinos | COMPLETED | 5 | 5 | 5 | 0 | 0 | [H7](ROADMAP.md#h7) |
| H8 | Encounter Engine | COMPLETED | 12 | 12 | 12 | 0 | 0 | [H8](ROADMAP.md#h8) |
| H9 | Encounter Families | COMPLETED | 9 | 9 | 9 | 0 | 0 | [H9](ROADMAP.md#h9) |
| H10 | Casino 01 definitivo | COMPLETED | 5 | 5 | 5 | 0 | 0 | [H10](ROADMAP.md#h10) |
| H11 | World Progression y expansión | COMPLETED | 8 | 8 | 8 | 0 | 0 | [H11](ROADMAP.md#h11) |
| H12 | Pulido y publicación móvil | BLOCKED | 16 | 10 | 10 | 6 | 5 | [H12](ROADMAP.md#h12) |

**Infraestructura diferida, fuera del alcance H0:** INF-T01 (GitHub), TODO: total 1, completadas 0, verificadas 0, pendientes 1, bloqueadas 0. [Detalle](ROADMAP.md#infra).

**Mantenimiento documental:** DOC-T01/02/03 DONE: total 3, completadas/verificadas 3, pendientes/bloqueadas 0. [Detalle](ROADMAP.md#docs).

**Total combinado:** 115 tareas de hitos + 1 INF + 3 DOC = 119; 112 completadas, 112 verificadas, 7 pendientes, 5 bloqueadas. Contadas por sección vigente, IDs heredados conservados. H0–H11 cerrados.

**H7 cerrado D-065:** D-064 autorizó su reanudación y APP-021 acepta la entrega y cierre. D-062 se conserva como historial; H8 no se inicia automáticamente.

**Numeración histórica D-038, sustituida en planificación futura por D-058:** antiguo H5 → H6, H6 → H7, H7 → H8 (primera transformación adelantada al nuevo H5), H8 → H9. IDs previos de tareas/preguntas permanentes; su sección determina el hito actual. H5-T11–18 son nuevas sin reutilizar H5-T01–10. Historial sin reinterpretación. [Equivalencias y conflictos](docs/ROADMAP_MIGRATION.md).

## Cierre H7 — APP-021/D-065, V-050

Cierre registrado el 2026-10-25 tras aprobación expresa. Auditoría `python .godot/h7_closure_audit.py`, salida 0: 27 documentos/enlaces/anclas, 105 tareas y contadores por hito coherentes, 65 decisiones, 21 aprobaciones, 26 preguntas (15 OPEN). Solo documentación actualizada; los 365 archivos no Markdown y 100 UID permanecen idénticos a la entrega aceptada. AGENTS y prompt del usuario conservados. `git diff --check` satisfactorio; mismo único commit y sin remotos. Manifiesto `.godot/h7-closure-final.json`; pruebas V-048/049 vigentes sin nuevas ejecuciones Godot. No queda ninguna acción pendiente para cerrar H7; H8 no autorizado.

## Historial de entrega H7 antes de aceptación — H7-T10, V-049

Importación actual Godot4.7.2 headless con salida0. Auditoría `python .godot/h7_ready_audit.py` satisfactoria:27 documentos/enlaces/anclas,105 tareas,64 decisiones,21 aprobaciones y26 preguntas(15 OPEN). 348 fuentes previas no Markdown intactas respecto a reanudación;14 fuentes adaptadas del mapa/entrada/pruebas y dos nuevas de navegación. Ningún cambio de core/runs/órganos/tienda/codec/adaptadores H6 en esta unidad. Los99 UID previos intactos,100 actuales únicos. Cambio ajeno de prompt preservado. Logs/capturas completos; no se inventan nuevas ejecuciones Godot de gameplay.

Tras registrar estados finales, auditoría `--final` comprueba68 verificadas y genera `.godot/h7-ready-final.json`. `git diff --check` sin errores; avisos CRLF de archivos previos, sin reescribirlos. Mismo HEAD/rama, sin remoto/commit nuevo ni cachés versionadas. Siguiente acción: revisión APP-021 según [guía H7](docs/H7_REVIEW.md); no autorización de H8.

## Cierre H5 — APP-016/D-053, V-036

Cierre registrado el 2026-10-23 tras aprobación expresa. Auditoría `python .godot/h5_closure_audit.py`, salida 0: 21 documentos/enlaces, 80 tareas, 53 decisiones, 16 aprobaciones y 20 preguntas coherentes. Trece documentos actualizados; 295 archivos no Markdown y 68 UID idénticos a la entrega aceptada. `git diff --check` satisfactorio; mismo único commit y sin remotos. Manifiesto `.godot/h5-closure-final.json`. Evidencia V-025–035 conservada sin repetir suites Godot; sin código parcial ni pendientes del alcance H5. Siguiente hito no autorizado.

## Historial previo al cierre — H5-T28, V-035

Auditoría final ejecutada: `python .godot/h5_model_audit.py`, salida 0. 21 documentos/enlaces, 80 tareas, 52 decisiones, 16 aprobaciones y 20 preguntas coherentes. 50 archivos protegidos y 67 UID previos intactos; 68 UID actuales únicos, ilustración original intacta. Once logs finales limpios, importación, 19 PNG y AVI de 262 frames comprobados; manifiesto `.godot/h5-model-final.json`. `git diff --check` sin errores; aviso de normalización CRLF limitado al archivo ajeno prompt_continuar.txt, conservado. Mismo commit/rama, ningún remoto ni caché versionada. No queda implementación parcial; aceptación APP-016 pendiente.

## Historial de la base H5 — verificación y revisión presentada (V-027)

H5-T11–18 VERIFIED; H5 READY_FOR_REVIEW, APP-014 PENDING. Última tarea de implementación: H5-T18. Entorno, crupier, materiales/luces, cámara, objetos físicos, HUD, taller/tienda y audio implementados. La verificación técnica no convierte la fidelidad artística en aceptada ni cierra el hito.

Hallazgos corregidos y reprobados: geometría no indexada omitida al agrupar con cilindros (delantal), selector detrás de la capa de controles, glifos de menos/guion, ancho de Volver, textos móviles de navegación/órgano y rótulo de apuesta que tapaba manos largas. La prueba de once cartas usa ahora transiciones reales de un motor aislado y verifica separación del HUD. No modifica el perfil, mazo ni contabilidad del controlador. La última revisión 768×1024 detectó además mundo desplazado al cambiar margen sin redimensionar su nodo: se atiende el layout del padre y se comprueba el centrado en los cinco tamaños; T12/T18 reabiertas y verificadas de nuevo.

Evidencia: regresión V-026 conservada; final H5 267 headless y 299 D3D12, tienda 137/143 y entrada 88, sin fallos ni avisos finales. Cámara cancelable/reducida, oculta/revelación, once cartas, recogida, resultado neto único, estados del ojo y nueve reanudaciones comprobados. Cinco resoluciones y capturas inspeccionadas. Muestra estable de 90 frames a 450×800: aproximadamente 16.63 ms/frame en RTX 4050; no equivale a rendimiento móvil. Hay picos en carga/captura/cambio de escena, documentados en V-027.

Archivos de producción previos modificados por H5: scripts/ui/table_ui.gd, card_view.gd, inventory_panel.gd y shop_panel.gd. Nuevos scripts/visual, OperatingTheme/OrganEmblem/WorkbenchPreview, escenas visuales, assets y generador propio. Se amplía tests/check_shop.gd y se añaden pruebas/demo visuales. 49 fuentes protegidas H4 y 43 UID previos intactos; sin cambios de core/sistemas/recursos/project.godot/casino_table.tscn. README, diseño, decisiones, roadmap, dirección, procedencia, revisión y validación sincronizados.

Discrepancia documental corregida: el encabezado aún decía que taller/calidad y la matriz H5 estaban sin terminar, citaba V-024 y conservaba el primer fallo de mute como último resultado. Se conserva ese historial en V-025/026, con resultados posteriores aquí. Los criterios de crupier se alinean con la calidad exigida en D-044/047, sin considerar un placeholder como entrega aceptada.

Auditoría final ejecutada: python .godot/h5_ready_audit.py, salida 0. Dieciocho documentos/enlaces/anclas, 69 tareas, 49 decisiones y 14 aprobaciones coherentes; once logs finales limpios. Conservados 49 archivos protegidos y 43 UID previos; 57 UID actuales y 271 fuentes no Markdown. git diff --check pasa, mismo único commit, ningún remoto ni caché versionada. Manifiesto .godot/h5-ready-final.json. No se solicita otra aprobación de reglas ya resueltas.

## Unidad H5 — taller y regresión funcional (V-026), historial del incremento

H5-T11–18 IN_PROGRESS. Taller/tienda transformados con marcos industriales, iconos por parte corporal, espacios agrupados e inspección 3D de especiales/básicos. Tipografía ampliada después de inspeccionar capturas. Entorno/crupier agrupados por material; órgano físico excluido de la geometría estática para conservar animación y visibilidad independientes. Cartas largas adaptan tamaño/filas sin solaparse y retirada desvanece las superficies.

Regresión headless real: run_tests 5409, check_ui 88, check_resolution 836, check_organs 1361, check_inventory 108, check_inventory_review 104 y check_shop_review 281: 8187 comprobaciones, cero fallos ni avisos finales. Prueba comercial renderizada anterior al último ajuste tipográfico: 138 comprobaciones, cinco tamaños, sin errores; tres capturas revisadas. Avisos anteriores eran reproducción de audio contra el servidor headless; no se reproduce audio allí y se liberan streams al salir. Presentación renderizada conserva sonido.

Auditoría de integridad: 49 fuentes protegidas H4 (core/sistemas/órganos/tienda/recursos y configuración/escena principal) idénticas al inicio H5. Solo cuatro fuentes UI previas modificadas; nuevos scripts visuales/escenas/assets/pruebas adicionales. Audio: cinco WAV mono 22050 Hz sin clipping, comprobación de muestras, no escucha humana.

Prueba específica H5 inicial: 249 comprobaciones, un fallo de aserción sobre pausa de audio sin reproducción en headless; corregida la expectativa para aceptar silencio con stream detenido. Repetición y matriz renderizada en curso. Faltan revisión artística final y documentación/aceptación; no cerrar H5 ni iniciar H6.

## Unidad inicial H5 — integración física (V-025), historial del incremento

Implementados atlas propio, generador de cartas/fuente/texturas/audio, escenas casino_01/dealer, scripts/visual y OperatingTheme. TableUI conecta SubViewport 3D, manos físicas, órgano real, cámara y preferencias separadas del perfil. CardView ignora tamaño cero de la vista 2D oculta.

Prueba D3D12 check_visual_preview: siete comprobaciones, cero fallos y sin errores en la ejecución final. Capturas betting/player/cleared en .godot; inspeccionada player. Fallo previo p_size<=0 corregido y no reproducido. Un intento fue rechazado por límite temporal de la revisión automática; el reintento autorizado sí se ejecutó. Crupier aún pequeño y esquemático, cartas mal espaciadas y taller sin rediseño completo. No constituye fidelidad final ni verificación completa de H5.

## Cierre H4 — APP-013/D-043 (V-024)

Estado: COMPLETED, 2026-10-22. Respuesta literal recibida: «Apruebo APP-013: acepto y cierro H4; H5 sin iniciar». Cinco tareas DONE; 30 criterios satisfechos con evidencia V-020–023 y aceptación expresa. Sin trabajo parcial, bugs bloqueantes conocidos ni decisiones H4 pendientes.

Auditor ejecutado: python .godot/h4_closure_audit.py, salida 0: 14 documentos, 69 tareas (34 DONE/verificadas, 35 pendientes, 0 bloqueadas), 43 decisiones y 13 aprobaciones coherentes. Los 107 archivos no Markdown y 43 UID conservan sus hashes; git diff --check pasa, mismo commit y sin remotos. Registro .godot/h4-closure-final.json.

Cierre exclusivamente documental: PROJECT_STATUS, ROADMAP, DECISIONS, GAME_DESIGN, README, CHANGELOG, docs/APPROVALS, H4_PLAN, H4_REVIEW y VALIDATION sincronizados. Verificación V-024 sobre estados, contadores, enlaces e integridad; fuentes/UID/escenas/configuración intactos. No se repiten suites Godot por este cambio documental ni se atribuyen pruebas manuales concretas no relatadas por el usuario.

## Unidad H4-T05 verificada — revisión final preparada (V-023), historial previo al cierre

Estado al presentar V-023: VERIFIED; después DONE por APP-013/D-043. Consolidada el 2026-10-22. Sin código parcial ni pruebas técnicas pendientes. Nueve escenarios F6 cubren compra/equipo/pérdida/básico/recompra, descubrimiento/desbloqueo, victoria/cooldown, ambas ramas PUSH, GAME_OVER, migración H3, natural y mano sin órgano. Guía de 20 pasos sin editar código; perfiles de revisión aislados y reanudables. DEV +300 requiere acción explícita y no aparece en F5.

**Resultados reales del 2026-10-21:** check_shop_review 281 headless/284 D3D12; run_tests 24 casos/5409; importación final limpia. Tres capturas a 360×640 inspeccionadas por el agente. V-022 añade 38 comprobaciones entre cuatro procesos. Fuentes anteriores conservadas: se reutiliza V-020/021, incluyendo cinco resoluciones, sin presentar estas pruebas anteriores como ejecuciones nuevas.

**Archivos de esta unidad:** tests/shop_review.gd/.tscn, check_shop_review.gd, check_shop_process.gd y tres UID; tests/fixtures/h3_profile_v1.json y README; docs/H4_REVIEW.md, H4_PLAN.md, APPROVALS.md, VALIDATION.md y documentos raíz de seguimiento. Producción, core/renderer/escena principal y UID previos intactos respecto a V-021.

**Auditoría final del 2026-10-22:** python .godot/h4_ready_audit.py, salida 0: 14 documentos, 69 tareas/30 DONE/34 verificadas, 42 decisiones, 13 aprobaciones y 20 preguntas coherentes; 99 fuentes previas intactas, 107 actuales y 43 UID. Dieciséis logs finales limpios; git diff --check satisfactorio, mismo commit y sin remotos. Manifiesto .godot/h4-ready-final.json.

**Discrepancias corregidas:** estado/roadmap/README aún dejaban demo y procesos pendientes; diseño y D-042 también. Se alinean con evidencia real. La guía distingue SALDO TOTAL (incluye apuesta) y disponible, sin cambiar contabilidad H1. V-023 registra auditoría de IDs, estados, enlaces, fuentes y Git. La aceptación personal no se infirió de pruebas automáticas: APP-013 estaba PENDING y recibió aprobación expresa después, D-043.

## H4-T05 — continuidad entre procesos verificada (V-022), incremento anterior

Cuatro procesos independientes, 14 + 10 + 7 + 7 = 38 comprobaciones, cero fallos finales. Compra/equipo/consulta, pérdida/básico y recompra conservan perfil/mesa completos entre cierres; confirmaciones antiguas no compran. Archivo real de pruebas H3 preservado como fixture inmutable: migración sin regalos, pérdida repetida ni cambio de mazo/RNG/fichas. Se mantienen V-020/021 sin repetir sus suites ni tocar producción. Nuevos tests/shop_review.gd/.tscn, check_shop_process.gd y fixture H3; la revisión UI y documentación se completaron después en V-023, arriba. La aceptación posterior APP-013/D-043 completó el cierre.

## Unidad H4-T04 verificada — taller/tienda y mesa (V-021)

Verificado el 2026-10-21; DONE por aceptación APP-013/D-043 el 2026-10-22. La siguiente tarea documentada quedó implementada y comprobada; no se avanza a H5. Taller sobre InventoryPanel, tienda ShopPanel y operaciones mediadas por GameController. Acceso BETTING/GAME_OVER libre de selección/compromiso; durante el turno se conserva consulta de inventario sin transacciones. Seleccionar → confirmar → recibo; otra compra exige selección nueva. Guardado único y reintento de escritura sin repetir compra.

**Resultados reales:** check_shop 5 grupos/132 headless y 138 D3D12; check_ui 88, check_resolution 9 escenarios/836, check_organs 14 escenarios/1361, check_inventory 5 grupos/108, check_inventory_review 8 escenarios/104; cero fallos finales. Cinco ventanas: 360×640, 390×844, 450×800, 768×1024, 1280×720. Seis capturas y revisión visual del agente de tienda móvil/horizontal y taller tras pérdida. Importación final limpia. No se repiten los modelos V-020 ni se atribuyen nuevas pruebas físicas.

**Cobertura:** navegación sin reset, saldo permanente separado, compra consciente/duplicados, desconocido/descubierto/bloqueado, RARE/UNIQUE solo fixtures, equipar comprado, consulta tardía real, pérdida → básico gratuito → recompra/habilidad recuperada, reabrir mesa consultada, GAME_OVER/reinicio, migración v1 desde controlador con copia, fallo de guardado de compra y reintento sin otro débito.

**Archivos de esta unidad:** scripts/ui/shop_panel.gd y UID, inventory_panel.gd, table_ui.gd, scripts/systems/game_controller.gd; tests/check_shop.gd y UID; documentación operativa/diseño/README/changelog/validación. Modelos comerciales de V-020 intactos. Scripts/core, renderer y escena principal no modificados por esta unidad.

**Estado histórico al terminar V-021, sustituido por V-023 arriba. Discrepancias corregidas entonces:** README seguía indicando H4 sin iniciar, sin tienda, rareza sin asignar y guardado v1; diseño dejaba precio/descuento/acceso provisional abiertos pese a APP-010–012; encabezado de estado citaba V-019. Se reflejan implementación y límites actuales, manteniendo historia de H0–H3. Pendiente de H4-T05: demo de revisión manual aislada F6 (el mecanismo DEV está implementado y probado, aún sin esa escena), continuidad comercial en procesos separados, matriz final y solicitud de aceptación.

## Unidad H4 verificada — modelos y guardado (V-020), estado histórico

**Al registrar V-020:** H4-T04 era la siguiente tarea. Completada técnicamente después en V-021, arriba. El párrafo siguiente conserva el estado de aquel incremento, no el pendiente actual.

H4-T01 DONE, APP-010/011/012 aceptadas (D-040–042). H4-T02/03/05 IN_PROGRESS: catálogo/progreso y compra configurables implementados; SaveCodec v2 migra v1 conservando sesión completa, SaveStore preserva copia comprobada antes de migrar. Falta integrar taller/tienda y comprobar acciones reales/recuperación/revisión manual; no se presenta H4 como terminado.

Pruebas ejecutadas Godot 4.7.2, Windows headless: tienda 80, inventario 108, órganos 670 y guardado ampliado 619 comprobaciones, cero fallos. Un callback de la prueba retenía recursos; desconectado y repetición limpia de tienda. Detalles y comandos V-020. No se ha realizado todavía revisión renderizada H4.

Archivos: nuevos organ_catalog.gd, catalog_progress.gd, shop_pricing.gd, organ_shop.gd, resources/shop_pricing.tres y tests/run_shop_tests.gd; ampliados definición/instancia inventario, perfil, codec/store/controlador, recurso ojo y pruebas de guardado. Reglas/pagos/mazo scripts/core intactos; valores comerciales aprobados, ningún especial nuevo.

<a id="hito-activo-h3"></a>
## Seguimiento del último hito cerrado: H3

### H3-T07 — Validación final y preparación de aceptación

Estado: DONE, 2026-10-21. Aprobación expresa APP-009 recibida: «Apruebo APP-009: acepto y cierro H3; H4 sin iniciar», registrada en D-037. Los 24 criterios están trazados a funciones y evidencia en docs/H3_PLAN; no quedan pendientes conocidos de H3. H4 no se inicia.

**Cierre documental V-018:** PROJECT_STATUS, ROADMAP, DECISIONS, GAME_DESIGN, CHANGELOG, README, docs/APPROVALS, docs/H3_PLAN y docs/VALIDATION sincronizados. Las 80 fuentes V-017 y todos sus UID permanecen intactos; no se repiten pruebas Godot ni se modifica gameplay. Sin commit nuevo ni remotos.

**Archivos de esta unidad:** tests/inventory_review.gd/.tscn, tests/check_inventory_review.gd y dos UID nuevos; PROJECT_STATUS, ROADMAP, GAME_DESIGN, README, CHANGELOG, docs/H3_PLAN, docs/APPROVALS y docs/VALIDATION. No se alteran fuentes de producción ni las suites anteriores.

**Verificación V-017:** importación sin errores; ocho casos, 104 comprobaciones headless y 107 D3D12, salida 0. Revisión visual del agente de tres capturas a 360×640. Casos cubren cinco opciones equipadas, un órgano por mano, ojo con 15 y continuidad de consulta, cooldown almacenado al reabrir, ambas ramas PUSH, pérdida/básicos, GAME_OVER y archivo inválido. Comprobadas las 75 fuentes de V-016 intactas; no se repiten regresiones sin cambios.

**Discrepancias corregidas:** la introducción y dependencias de GAME_DESIGN todavía negaban inventario/guardado o dejaban básicos apostables e identidad pendientes, aunque sus secciones H3 ya recogían APP-006/007/008. Se alinean con código y decisiones, sin reglas nuevas. Matriz y NEXT_ACTION ya no remiten a trabajo técnico terminado.

**Aceptación recibida:** APP-009 APPROVED; el usuario acepta y cierra H3. La escena tests/inventory_review.tscn y los pasos de APP-009 quedan como guía reproducible. No se atribuyen ejecuciones manuales concretas adicionales a la respuesta de aceptación; evidencia técnica en V-014–017.

### H3-T01 — Auditoría y decisiones

Estado: DONE. Plan presentado antes de código; APP-005 rechazada, APP-006/007 aprobadas y APP-008 aprobada con aclaración. Cinco espacios; cualquier especial equipado disponible puede elegirse, uno por mano. Solo ojo con habilidad; básicos gratuitos no apostables. No reabrir decisiones. Baseline inicial de 63 archivos: .godot/h3-audit-before.json.

### H3-T02/03/04 — Inventario, equipo y básicos

Estado: DONE; aceptación APP-009/D-037. OrganInventory conserva identidad/contador y notifica cambios; OrganEquipment mantiene cinco espacios, compatibilidad y una instancia por espacio. La pérdida elimina propiedad y equipo. OrganReplacementSystem entrega/reutiliza un básico por tipo corporal, sin habilidad, coste ni apuesta. PlayerProfile es la fuente compartida por inventario y mesa.

V-014: 108 comprobaciones de modelo y 670 de órganos, cero fallos. Integración V-016 cubre acciones reales de inventario, elegir un corazón fixture mientras el ojo sigue equipado, compromiso único, pérdida de la pieza elegida y bloqueos de equipo. Las otras partes no reciben habilidades nuevas; los cinco básicos son solo reemplazos. No existe taller completo.

### H3-T05/06 — Guardado e integración con mesa/UI

Estado: DONE; aceptación APP-009/D-037. GameController carga y autoguarda operaciones completas; las dos liquidaciones se completan antes de guardar RESOLUTION. SaveCodec v1 separa perfil y sesión, valida antes de reconstruir y conserva orden/cursor del mazo, cartas, uso de consulta, tokens y RNG. SaveStore escribe temporal/renombra, verifica integridad y preserva guardados inválidos. Reintentar recupera un fallo de escritura sin repetir la acción; crear perfil vacío exige dos pasos explícitos y conserva copia del original.

TableUI/OrganPanel/InventoryPanel reutilizan la mesa vertical, permiten inventario entre manos/GAME_OVER y consulta de inventario sin cambios durante turno. Selector de cualquier especial equipado, uno por mano; básico no aparece como elegible. El resultado muestra el órgano arriesgado aunque quede otro disponible. Reiniciar conserva pérdidas/equipo, inicia otro encuentro y no regala un ojo. Las cartas retiradas no reaparecen al cargar BETTING/GAME_OVER.

**Verificación:** V-015, codec aislado 251 comprobaciones; V-016, cinco grupos/108 headless y 118 D3D12 con diez capturas, cero fallos. Carga desde cuatro cortes de reparto, turno del jugador/crupier, resolución y GAME_OVER; consulta con 15 y carta exacta; perfil vacío, error de escritura, confirmación y copia de corrupto. Tres procesos separados: 2+9+4 comprobaciones, sin recuperación de pérdidas ni nueva liquidación. Regresión H1/H2 5409/88/836/1361 sin fallos. Importación final sin errores y UID generados.

**Archivos de la unidad:** scripts/systems/game_controller.gd, player_profile.gd, save_codec.gd y save_store.gd; scripts/organs/organ_definition.gd, organ_inventory.gd, organ_equipment.gd, organ_replacement_system.gd y organ_wager_system.gd; scripts/ui/table_ui.gd, organ_panel.gd e inventory_panel.gd; casino_table.tscn, scenes/table_ui.tscn y cinco recursos organic_*.tres. Tests: run_inventory_tests, run_save_tests, check_inventory, check_save_process y aislamiento/actualización de fixtures H1/H2. UID conservados; scripts/core y reglas/pagos no cambian.

**Discrepancias corregidas:** APP-008 pendiente en fichas antiguas pese a estar aprobada; NEXT_ACTION apuntaba a modelos ya verificados; README todavía anunciaba reinicio con otro ojo y ausencia de guardado. Se distingue ahora implementación/verificación de aceptación. El histórico H0/H1/H2 conserva su alcance original.

H3-T07 completa verificación, aceptación y cierre APP-009/D-037. H3 COMPLETED, sin iniciar otro hito.

## Corrección posterior al cierre de H2

Las fichas desde aquí hasta NEXT_ACTION conservan evidencia histórica de sus unidades; las funciones y autorizaciones posteriores H3 se describen arriba.

### H2-T07 — Apuesta durante el turno

Estado: DONE

- **Alcance autorizado:** permitir apostar el órgano también tras el reparto, cuando el jugador aún puede actuar y no comprometió otro. Mantener opción previa. Apostar lo pone en riesgo inmediatamente; Consultar es otra acción manual, con una consulta por mano.
- **Archivos modificados:** organ_wager_system.gd, game_controller.gd, organ_panel.gd, tests/run_organ_tests.gd, tests/check_organs.gd y ocho documentos de diseño/decisiones/uso/seguimiento. Núcleo blackjack, pagos y orden del mazo no cambian.
- **Último paso verificable:** V-012: suites H2 (28 casos/670 comprobaciones y 14 escenarios/1361 + smoke F6 headless), regresión H1 (5409/88/836) y render D3D12 (1404 comprobaciones); todas con salida 0. Reparto sin órgano → apostar/consultar/pedir, compromiso tras Hit, bloqueos/duplicados, naturales sin órgano, ambos PUSH y game over cubiertos. Capturas inspeccionadas y documentación auditada.
- **Pendiente:** nada de esta corrección técnica autorizada. Cierre histórico APP-004 conservado; no se solicita otro cierre ni se atribuye aceptación manual nueva. Android/iOS físicos siguen fuera de la evidencia. H3 requiere otro encargo. Registros `.godot/h2-t07-*.log`.

## Seguimiento histórico del cierre de H2

### H2-T01 — Decisiones y alcance

Estado: DONE

- **Archivos:** GAME_DESIGN, DECISIONS, ROADMAP, docs/APPROVALS. D-025/026 registran el encargo; APP-003 aprobada literalmente el 2026-10-19 y D-027 resolvió usos, no activación, naturales y selección entre manos. D-029 sustituye después solo la limitación temporal del compromiso.
- **Verificado/criterios:** reglas contrastadas con la implementación; Q-H2-01/02 resueltas. D-007/013 y propuesta D-009 sustituidas con trazabilidad. Ninguna decisión H2 pendiente; la aceptación de gameplay no se confunde con esta aprobación de reglas.
- **Dependencias/pendientes:** H1 cerrado, autorización H2 recibida. Nada de diseño pendiente para el ojo; H3–H8 no autorizados.

### H2-T02 — Modelo e inventario mínimo

Estado: DONE

- **Archivos:** scripts/organs/organ_definition.gd, organ_instance.gd, organ_inventory.gd, encounter_context.gd; resources/organs/cybernetic_eye.tres y UID generados.
- **Implementado:** tipo/instancia separados, IDs únicos dentro de la partida sin reutilización, estados AVAILABLE/COMMITTED/COOLDOWN/LOST, inventario mínimo y contexto de crupier; ojo de prueba sin rareza comercial asignada.
- **Evidencia/criterios:** V-010, identidad, eliminación, múltiples unidades del mismo tipo y continuidad comprobadas. Guardado/equipamiento H3 fuera de alcance.
- **Pendiente/dependencias:** nada del alcance H2; aceptado en APP-004/D-028. D-025/026 satisfechas; guardado/equipamiento permanecen en H3.

### H2-T03 — Selección y compromiso

Estado: DONE

- **Archivos:** scripts/organs/organ_wager_system.gd, scripts/systems/game_controller.gd, UI/escenas de órganos.
- **Implementado originalmente:** selección opcional en BETTING; Repartir confirma cero/uno, no sustituible en curso. Nueva mano sin órgano preseleccionado; importe de fichas conservado. H2-T07 añade el primer compromiso durante el turno, sin permitir sustituciones.
- **Evidencia/criterios:** V-010, H2-01/02/03, inputs reales y dobles clics. Corregido Array no tipado en rama condicional de selección; 754 comprobaciones de integración posteriores sin fallos.
- **Pendiente/dependencias:** nada; aceptado en APP-004/D-028, H2-T01/02 satisfechas.

### H2-T04 — Ojo cibernético

Estado: DONE

- **Archivos:** scripts/organs/organ_ability_system.gd, scripts/ui/organ_panel.gd, integración del controlador.
- **Implementado:** una consulta manual por mano con órgano comprometido, PLAYER_TURN y sin busy. Muestra rango/palo reales; no extrae ni reordena; pedir/plantarse limpia la vista para no mostrar una siguiente carta obsoleta.
- **Evidencia/criterios:** H2-04/05/06, límites/estados, comparación completa del orden restante, ratón y capturas D3D12. Sin efecto en pagos.
- **Pendiente/dependencias:** nada del alcance aceptado APP-004/D-028; D-014/026/027 y selección verificadas. Tacto físico sigue H8.

### H2-T05 — Resolución y continuidad

Estado: DONE

- **Archivos:** organ_wager_system.gd, game_controller.gd, organ_panel.gd/table_ui.gd y escenas.
- **Implementado:** victoria/cooldown por encuentro, pérdida/eliminación, PUSH RNG independiente configurable 0.5 y único por token de mano; no uso/naturales incluidos. Cambio DEV de crupier libera solo cooldowns; otra mano no repone el ojo; Nueva partida crea otra partida.
- **Evidencia:** H2-07–19, nueve escenarios y extremos configurables 0.0/1.0 comprobados en V-010. El sorteo se hace una vez incluso en esos extremos; semilla inyectable y producción aleatoria independiente.
- **Pendiente/dependencias:** nada; APP-004/D-028 aprobada, H2-T03/04 y APP-003 satisfechas.

### H2-T06 — Pruebas y revisión

Estado: DONE

- **Archivos:** tests/run_organ_tests.gd, tests/check_organs.gd, tests/organ_review.gd/.tscn, README y docs/VALIDATION/APPROVALS; seguimiento persistente.
- **Terminado:** regresión H1 y matriz H2, error de selección corregido y reprobado, nueve escenarios con entradas reales y render D3D12, capturas inspeccionadas.
- **Unidad terminada:** evidencia V-010 y revisión presentadas; respuesta del usuario «Apruebo APP-004: acepto y cierro H2; H3 sin iniciar», registrada en D-028. H2 pasó por READY_FOR_REVIEW a COMPLETED. Verificación documental de ese cierre en V-011, sin cambiar fuentes entonces; corrección posterior separada en H2-T07/V-012.
- **Pendiente exacto:** nada de H2-T06. Los cambios posteriores reciben seguimiento propio; no repetir cierres ni iniciar H3.
- **Criterios/dependencias:** tests H2-01–20, naturales, no uso, ambos PUSH, duplicados, cooldown/pérdida, resoluciones y regresión satisfechos; aceptación y cierre expresos recibidos. No hay permiso para commit/publicación.

## Tarea documental transversal

### DOC-T02 — Sustituciones orgánicas básicas aprobadas

Estado: DONE

- **Alcance:** registrar las siete reglas y el ejemplo del usuario como D-030 ACCEPTED; actualizar GAME_DESIGN, criterios H3/H4 y seguimiento. No volver a preguntar gratuidad ni habilidades. Apostar básicos y acceso exacto al taller siguen OPEN.
- **Inspección terminada:** H2 elimina la unidad perdida; no existe reemplazo básico ni taller. El Resource distingue tipo/parte corporal/habilidad. Código y modificaciones anteriores preservados; baseline de 63 archivos en `.godot/doc-t02-before.json`.
- **Archivos:** DECISIONS, GAME_DESIGN, ROADMAP, PROJECT_STATUS, CHANGELOG, docs/APPROVALS y docs/VALIDATION. Reglas y ejemplo documentados; criterios de lógica H3 y taller completo H4 separados. Q-H3-01 parcialmente resuelta; 20 preguntas, 17 OPEN, seis de ellas parcialmente resueltas.
- **Verificación:** V-013, `python .godot/doc_t02_check.py`, salida 0: IDs, estados, enlaces y contadores coherentes; 50 archivos de fuentes conservan el digest V-012 y los 21 UID. Solo siete documentos modificados respecto al baseline de esta unidad, sin commits ni remotos nuevos.
- **Pendiente:** nada documental. Reemplazos/equipamiento/taller todavía no implementados. Apostar básicos y acceso exacto siguen OPEN, sin preguntar ahora; gratuidad y falta de habilidades están resueltas. No se ejecutaron de nuevo suites Godot porque las fuentes no cambiaron.

### DOC-T01 — Rectificación de combate, economía y riesgo ×2

Estado: DONE

- **Descripción/archivos:** AGENTS, GAME_DESIGN, DECISIONS, ROADMAP, PROJECT_STATUS, CHANGELOG, README, docs/VALIDATION y nuevo docs/APPROVALS. Alcance exclusivamente documental; no implementación de H5 ni inicio de H2.
- **Documentado:** D-018–D-021 ACCEPTED, D-017 histórico SUPERSEDED, D-022/023 PROPOSED y D-024 protocolo ACCEPTED; criterios H5 y contratos H4/H6, 20 preguntas con IDs, ejemplo de mínimo excepcional y transferencias ×2, historial de aprobaciones H0/H1 preservado.
- **Pendiente:** nada de DOC-T01. Decisiones de implementación futuras siguen OPEN y no bloquean el cierre de esta tarea documental.
- **Verificación:** V-009, salida 0: 9 documentos, 9 hitos, 57 tareas, 24 decisiones, 20 preguntas; enlaces/estados/contadores, seis ejemplos de tabla y un natural comprobados. Los 31 archivos no documentales (incluidos assets/configuración/UID) y el único commit coinciden con baseline; H0/H1/H2 conservan sus fichas y alcance. Las suites Godot anteriores se conservan, sin nuevas ejecuciones.
- **Criterios:** reglas completas y trazables, preguntas futuras OPEN sin respuestas inventadas, dependencias sin ampliar H2, cierres H0/H1 intactos; solo Markdown modificado, ningún commit ni publicación.
- **Dependencias/bloqueos:** encargo explícito del usuario; sin bloqueos documentales. No se requiere nueva aprobación para transcribir lo ya confirmado. Las preguntas H2–H8 no bloquean DOC-T01.

### H0-T03 — Contexto persistente

Estado: DONE

- **Descripción/archivos:** seis documentos raíz, README y `docs/VALIDATION.md`.
- **Implementado:** protocolos, tareas H0–H8, estados, criterios, preguntas, trazabilidad histórica y evidencia de suites actuales.
- **Pendiente:** nada de esta tarea; mantenimiento continuo según AGENTS. El versionado se sigue por separado en H0-T04.
- **Pruebas/resultado:** inspección y V-001–V-005 satisfactorias; V-006: ocho documentos, 52 tareas, nueve hitos, diez decisiones, doce preguntas (una resuelta) y 26 hashes, sin inconsistencias detectadas ni cambios de fuentes.
- **Criterios:** documentación coherente que permita reanudar sin chat, con evidencia y sin cambios de gameplay.
- **Dependencias:** encargo e inspección. **Bloqueos:** ninguno. **Decisiones del usuario:** ninguna necesaria para documentar lo conocido; las desconocidas se registran abiertas.

### H0-T04 — Git local y primer commit estable

Estado: DONE

- **Descripción/archivos:** `.gitignore`, configuración local `.git/config`, documentos persistentes y primer snapshot de fuentes/UID/escenas/assets del H1 verificado.
- **Implementado:** repositorio inicializado sin historia anterior, identidad del usuario configurada solo localmente, exclusiones ampliadas y primer commit local estable creado/verificado. D-011–D-015 y criterios H2–H6 rectificados; D-009 sigue PROPOSED; H2–H8 siguen TODO/NOT_STARTED.
- **Pendiente:** nada de H0-T04 ni del cierre H0, aprobado en D-016. GitHub queda en INF-T01, sin ejecutar.
- **Pruebas/resultado:** V-001–V-006 conservadas; suites Godot no repetidas, 26 hashes de fuentes intactos. V-007 pasó: 8 documentos, 53 tareas, 15 decisiones, 12 preguntas, 39 candidatos, 11 UID, 19 exclusiones y 0 fallos. Índice final y commit verificados con 0 fallos; detalle V-008 debajo.
- **Criterios:** satisfechos: commit local real de H1/documentación, exclusiones efectivas, UID conservados, sin señales de secretos detectadas ni remote/push, identidad real y referencia verificable. El cierre se basa en commit e integridad comprobados, no solo en `git init`.
- **Dependencias:** H0-T03 y D-015, autorización recibida; identidad recibida. **Bloqueos:** ninguno pendiente tras resolver identidad y propietario de `.git` (detalle en validación). **Decisiones pendientes:** ninguna para H0; cierre expresamente aprobado en D-016.
- **Autorreferencia e historial del diff:** el hash no puede incluirse literalmente en el mismo commit que lo determina. El commit contiene el estado honesto previo al commit (H0-T04 IN_PROGRESS). Después se registraron hash/cierre y D-016, y DOC-T01 modificó nueve documentos sin fuentes. El encargo posterior D-026 autoriza ahora fuentes y documentación H2: esos cambios se añaden a las anotaciones anteriores. Sigue habiendo un único commit; H2 y el diseño H5 están en la copia de trabajo sin commit nuevo, y H5 no está implementado.

### V-008 — Verificación real del primer commit local

- `git rev-parse HEAD`: `ab6689274ce94fdee742afd769fba91e12f262f4`; `git rev-list --count HEAD`: **1**. Coincide con el único commit raíz; no se sustituyó historia previa.
- Autor y committer: `alejandrodapenasanz <alejandrodapenasanz@gmail.com>`, datos proporcionados por el usuario; `user.name`/`user.email` configurados solo en `.git/config`.
- `git fsck --full`: salida **0**, sin incidencias. Índice/árbol: **39 archivos**, incluidos **11 UID**, escenas, scripts, suites, assets y documentos; sin cachés, temporales ni credenciales detectadas. `git remote`: vacío.
- `git diff --cached --check` y `git diff --check`: salida **0**. Se comparó cada blob preparado y después cada archivo del commit con el contenido de trabajo usando los atributos Git; sin diferencias inesperadas. `.gitattributes` normaliza EOL a LF (aviso sobre `prompt_continuar.txt`); no se reescribió ese archivo de trabajo ni las fuentes.
- Comprobadores temporales: `.godot/verify_local_commit.py --index` antes, y sin ese argumento después; salidas **0**. Logs locales `.godot/git-index-check.log` y `.godot/git-commit-check.log`. En aquella verificación, `--allow-annotation` permitió exclusivamente PROJECT_STATUS/ROADMAP y verificó el resto contra el commit; después, D-016 añade DECISIONS/CHANGELOG al diff documental esperado. No son dependencias del juego ni archivos versionados.

### Cierre formal de H0 — D-016

El 2026-10-18 el usuario respondió: «Apruebo el cierre de H0; H2 sigue sin iniciar». H0 pasó de READY_FOR_REVIEW a COMPLETED, con cuatro tareas DONE y evidencia técnica V-001–V-008. Ese cierre no autorizó H2, otro commit ni GitHub/remote/push. H2 recibió después autorización independiente D-026; el cierre histórico se conserva en DECISIONS y CHANGELOG.

**Verificación documental del cierre (2026-10-19):** `python .godot/context_check_docs.py` en Windows: salida 0, 8 documentos, 9 hitos, 52 tareas de hitos, 16 decisiones, 12 preguntas y 26 hashes de fuentes, sin fallos. INF-T01 conserva su estado TODO y sus contadores separados. `git diff --check`: salida 0. Estado/historial comprobados: mismo commit estable, únicamente los cuatro documentos indicados modificados. Logs locales `.godot/h0-closure-doc-check.log` y `.godot/h0-closure-git-check.log` conservan la comprobación de estados y alcance. No se repitieron suites Godot ni se modificaron fuentes; no queda trabajo pendiente del cierre H0.

## Historial de decisiones y cuestiones abiertas al cerrar H2

Este apartado conserva el contexto de H2; estado vigente H5 y preguntas en GAME_DESIGN/DECISIONS. Referencias a H5/H7 de este historial usan la numeración anterior a D-038.

D-011/012/014 siguen vigentes: cuatro rivales, categorías/recompra y activación manual. D-025 sustituye D-007/013 en resolución de órganos; D-026 elige ojo/autoriza H2 y D-027/APP-003 completa sus reglas. H2 está implementado. D-018–D-021 conservan combate/economía/×2 futuros: nada de H5 está implementado.

**Trazabilidad/contradicciones:** no se encontró registro local ni en HEAD del antiguo ×2 en créditos. D-017 lo reconstruye exclusivamente desde el encargo del usuario, con fecha/ID originales desconocidos y estado SUPERSEDED por D-021. No se presentan ambas reglas como vigentes. D-011 tenía pendientes ahora resueltos por D-018–D-020; se enlazan sin borrar historia. El H1 de saldo único y apuestas pares se conserva como prototipo: no satisface aún solvencia dual o apuestas residuales, y no se reabre por ello. Casos especiales pendientes no se resuelven por inferencia.

**Propuestas:** cerebro D-023 y aparición/condiciones del desafío D-022 siguen PROPOSED y fuera de H2. D-009 está SUPERSEDED por D-026; el ojo sí está elegido. No se duplica penalización al perder ni se decide natural ×2.

**Preguntas:** 20 IDs; 5 resueltas, 15 OPEN (5 parcialmente resueltas, 10 pendientes). Q-H2-01/02 resueltas; sustitución Q-H2-03 y cerebro Q-H2-04 fuera del ojo. Las demás pertenecen a H3–H8 y no bloquean H2. Registro canónico en GAME_DESIGN.

H2 mantiene seis IDs de tarea y no inicia H3/H5. El encargo fija PUSH 0.5 y cooldown por crupier; APP-003 fija una consulta sin coste extra. H5 consumirá estos contratos sin exigir anticipar otro saldo, oferta ×2 o cerebro. H7 conserva el arte final.

## Seguimiento detallado del último hito activo: H1

Historial H1: las tareas DONE y su cierre D-010 se conservan. La autorización posterior independiente D-026 inicia H2 sin reabrir H1. Las fichas siguientes describen el alcance histórico H1, no niegan las funciones posteriores H2.

### H1-T01 — Cartas, baraja y puntuación

Estado: DONE

- **Descripción/archivos:** `scripts/core/playing_card.gd`, `deck.gd`, `hand.gd`; cartas únicas y puntuación.
- **Implementado:** 52 cartas, mezcla, peek/extracción, valores y ases flexibles; natural de dos cartas.
- **Pendiente:** nada dentro de H1-T01; política de sustitución por habilidades en H2-T04.
- **Pruebas/resultado:** V-002, ases, figuras, naturales, baraja, mezcla y conservación de cartas: PASS.
- **Criterios:** valores correctos y extracción sin duplicados; satisfechos.
- **Dependencias:** H0-T02. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para esta tarea.

### H1-T02 — Motor, reglas y turnos

Estado: DONE

- **Descripción/archivos:** `scripts/core/blackjack_engine.gd`; resolución independiente de UI.
- **Implementado:** seis estados, hit/stand, crupier S17, naturales prioritarios, exceso/empates, rechazo fuera de fase y accesos técnicos para futuras habilidades.
- **Pendiente:** nada de reglas básicas; no hay rivales configurables ni habilidades activas.
- **Pruebas/resultado:** V-002, comparación, naturales, S17, 21 no natural y transiciones: PASS.
- **Criterios:** reglas G-BJ-01–G-BJ-06 y transiciones válidas; satisfechos.
- **Dependencias:** H1-T01. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para H1-T02.

### H1-T03 — Apuestas y liquidación

Estado: DONE

- **Descripción/archivos:** `scripts/core/blackjack_engine.gd`; compromiso y saldo entero.
- **Implementado:** 100 iniciales, pares 10–40 asequibles, devolución/premio único, ajuste de apuesta al saldo y game over bajo 10.
- **Pendiente:** nada del prototipo; moneda persistente y extracción en H5.
- **Pruebas/resultado:** V-002/004/005, pagos, apuestas inválidas, saldo impar, doble acción y ajuste 20 → 14 con saldo 15: PASS.
- **Criterios:** sin negativos ni doble liquidación; neto y retorno bruto correctos; satisfechos.
- **Dependencias:** H1-T02. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para H1-T03.

### H1-T04 — Mesa provisional y controles

Estado: DONE

- **Descripción/archivos:** `casino_table.tscn`, `scenes/table_ui.tscn`, `scripts/ui/`, `scripts/systems/game_controller.gd`, `project.godot`.
- **Implementado:** UI vertical, carta oculta, controles, bloqueo de entrada, fin de partida y reinicio.
- **Pendiente:** tacto/áreas seguras físicos en H8-T02; no se atribuye esa validación a H1.
- **Pruebas/resultado:** V-002 escena; V-003 eventos de ratón/layout; V-005 render/capturas: PASS en Windows.
- **Criterios:** manos completas, acciones según estado y UI dentro de ventanas ensayadas; satisfechos para el prototipo.
- **Dependencias:** H1-T03. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para la mesa básica.

### H1-T05 — Regresión automatizada

Estado: DONE

- **Descripción/archivos:** `tests/run_tests.gd`, `tests/check_ui.gd`, `tests/check_resolution.gd`.
- **Implementado:** pruebas autónomas, 500 manos deterministas, integración controlador/mesa, nueve escenarios de cierre y códigos de salida.
- **Pendiente:** ampliar cuando cambien funcionalidades; no repetir por rutina si la evidencia sigue aplicando.
- **Pruebas/resultado:** V-002–V-005 ejecutadas en esta auditoría, cero fallos; límites y comandos en el registro de validación.
- **Criterios:** cobertura requerida por H1, ejecución satisfactoria y evidencia real; satisfechos.
- **Dependencias:** H1-T01–H1-T04. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna técnica.

### H1-T06 — Animación de resultado y retirada

Estado: DONE

- **Descripción/archivos:** `scripts/ui/table_ui.gd`, `scripts/ui/hand_view.gd`, `scripts/systems/game_controller.gd`, `scenes/table_ui.tscn`, `tests/check_resolution.gd`.
- **Implementado:** resultado por color, neto, contador, pausa, pila central y fade; desaparecen las cartas visuales sin modificar manos del motor.
- **Pendiente:** nada; Q-H1-01 resuelta mediante D-010.
- **Pruebas/resultado:** V-004/005, resultado, interpolación, recogida, inputs repetidos y mazo: PASS; capturas de resultado/pila/mesa vacía revisadas.
- **Criterios:** secuencia, neto y mesa vacía comprobados; presentación aceptada por el usuario en D-010.
- **Dependencias:** H1-T04/05. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna en este alcance.

### H1-T07 — Regreso directo a apuestas

Estado: DONE

- **Descripción/archivos:** `scripts/systems/game_controller.gd`, `scripts/ui/table_ui.gd`, `tests/run_tests.gd`, `tests/check_resolution.gd`.
- **Implementado:** después de recoger, BETTING o GAME_OVER; apuesta conservada/ajustada, selector editable y reparto manual; señal/acción Siguiente mano eliminada.
- **Pendiente:** nada; flujo aceptado mediante D-010.
- **Pruebas/resultado:** V-002/004/005, espera, retorno sin clic ni reparto automático, apuesta editable, ajuste y game over: PASS; captura de mesa vacía con Repartir revisada.
- **Criterios:** requisitos cumplidos técnicamente y aceptados en D-010.
- **Dependencias:** H1-T06. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para H1. El punto de decisión posterior queda en el controlador para H5.

### H1-T08 — Aceptación y cierre de H1

Estado: DONE

- **Descripción/archivos:** revisar H1 en `ROADMAP.md`, esta ficha, `docs/VALIDATION.md` y el juego actual.
- **Implementado:** evidencia revisada y aprobación explícita registrada en D-010; H1 cerrado.
- **Pendiente:** nada. Nuevos cambios deberán recibir tareas propias y conservar este cierre histórico.
- **Pruebas/resultado:** V-001–V-005 satisfactorias; respuesta del usuario: «Aprobar el cierre de H1; H2 sigue sin iniciar» (2026-10-18).
- **Criterios:** tareas obligatorias DONE, aceptación cumplida, pruebas vigentes, sin bugs bloqueantes y cierre expresamente autorizado.
- **Dependencias:** H1-T01–H1-T07, todas DONE. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para cerrar H1; H2 se autorizó después en D-026.

## Historial de hallazgos fuera de H1

Registro anterior a H4/H5; el estado actual y sus pendientes están al comienzo de este documento.

- **Git local:** H0-T04 DONE, commit verificado y sin remote. INF-T01 separa GitHub futuro. La ausencia de Git en V-001–V-006 permanece como evidencia histórica; el error de propietario se resolvió sin historial perdido ni configuración global de confianza.
- **Sin TODO/FIXME de implementación encontrados**; «TODO EMPIEZA CON UNA APUESTA» es texto visible. No prueba ausencia absoluta de bugs.
- **Habilidad actual:** ojo sobre peek; revelar/sustituir siguen sin órgano asociado. Q-H2-03 solo aplica a una futura sustitución de cartas.
- **Persistencia H3 integrada; sin export presets ni paquetes móviles:** H3-T05 y H8-T04. `Node3D` sin entorno/arte final: H8.
- **Dudas de producto:** 15 preguntas OPEN en [GAME_DESIGN.md](GAME_DESIGN.md); APP-008 resuelve equipo H3. Q-H3-02 resuelta por APP-007. No se rellenan valores desconocidos.
- `prompt_continuar.txt` ya existía y se conserva; sus referencias documentales ahora pueden resolverse.

## NEXT_ACTION

**INF-T01 completada:** no queda trabajo de subida pendiente. Próxima unidad de desarrollo: retomar V2 desde las fuentes y evidencias V-097–100, reconciliar sus estados de tareas e inspeccionar integración/QA visual antes de implementar más. No repetir decisiones APP-036–040 ni reconstruir núcleo/duelo existentes. Los requisitos móviles H12 siguen pendientes como se indica debajo; esta petición de subida no inicia otro hito.

**H8-T01, dentro de H12:** resolver Q-H8-01 con equipos Android/iPhone disponibles (modelo/OS) y acceso a Mac/Xcode; concretar matriz y mínimos tras medición. La pregunta ya está pendiente. Luego H8-T04: entorno/identidades/firma, construir paquetes QA; H8-T02/03/05: matriz física H12-M01–10 y rendimiento. No repetir suites de escritorio salvo cambio/fallo relevante. APP-035 ya APPROVED; no volver a pedirla. H8-T06 solo tras candidato y autorización expresa de distribución/cierre.

## INTERRUPTED_WORK

**INF-T01 sin trabajo parcial ni procesos pendientes:** publicación y cotejo Git/GitHub completados. Solo se han editado README, PROJECT_STATUS, ROADMAP, DECISIONS, GAME_DESIGN, CHANGELOG, docs/APPROVALS, docs/VALIDATION y añadido docs/GITHUB_UPLOAD; código/assets/UID previos conservados byte a byte. V2 mantiene trabajo en curso, ahora versionado, con integración/QA visual/móvil y conciliación documental pendientes; no se declara terminado. Para reanudar, leer docs/v2/IMPLEMENTATION_ROADMAP.md y V-097–100, inspeccionar scripts/competitive, scripts/ui/duel_panel.gd y scripts/world antes de elegir la unidad faltante. No ejecutar helpers históricos que sobrescriben documentos ni modificar el perfil del jugador. La descripción H12 siguiente es histórica y no niega V2.

**No hay código parcial ni procesos de pruebas en curso.** H12 bloqueado por requisitos externos identificados, no cerrado. Última unidad completa: H12-T05 y aceptación artísticaD-084; archivos y evidencias en docs/milestones/H12_POLISH_AND_RELEASE.md y V-094–096. Regresión99651headless/1500D3D12,12checks pack, benchmarks7checks por ejecución;82assets catalogados,184UID previos conservados/194actuales. Baselines .godot/h12-before.json y h12-resume-20261106.json; auditoría final .godot/h12-delivery-audit.json. No modificar perfil real.

Pendiente: equipos/matriz, toolchain y credenciales locales autorizadas, APK/AAB/iOS, instalación/QA física, mínimos y perf/thermal, ficha/privacidad/soporte/clasificación definitivos y aceptación/publicación. Sin APK válido; el ZIP no lo sustituye. Reanudar desde H8-T01; no ejecutar de nuevo helpers temporales h12_*checkpoint*, h12_docs_update.py, h12_reports.py o h12_finalize.py (sobrescriben estado histórico). Mantener riesgos de balance y variabilidad de medición desktop. No commit/remoto/publicación; recomendar commit local solo como punto estable técnico, sin hacerlo.
