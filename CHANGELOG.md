# Historial de cambios significativos

## 2026-12-29 — V3: partida arcade, experiencia y pantalla final

D-095. El órgano apostado da su poder durante la mano (MIRADA, LECTURA, TRUCO, SEGUNDO ALIENTO, TODO O NADA; nivel 1–3 por familia) y el rival hace lo mismo; ya no hay usos con coste de vida. Al ganar tu órgano vuelve y el del rival vuela al BOTÍN; al perder te lo arrancan (−25 vida). Victoria/derrota/rendición conservan el botín; experiencia y niveles con créditos. Nueva pantalla final animada (golpe de título, rayos, órganos con partículas, contador de créditos, barra de experiencia y subida de nivel). Inventario: IMPLANTAR o VENDER. Guardado v3. Pruebas 78 + 46 sin fallos.

## 2026-12-28 — V3: arenas, tienda por arena y fuente Home Video

D-094. Menú principal como carrusel de 4 arenas/edificios (Quirófano, Fábrica de Deudas, Mercado Rojo, Capilla Negra) que se compran en orden con créditos (0/150/400/900); 16 rivales reutilizando los crupieres de los 4 casinos. Tienda con catálogo de 20 órganos (orgánicos, cibernéticos, bestiales, abisales), cada familia desbloqueada por su arena, con pasivas de vida máxima, armadura y robo de vida. Guardado v2 con migración de v1. Fuente Home Video Regular (CC0) en toda la interfaz. 82+31 comprobaciones sin fallos.

## 2026-12-26 — V3: duelo 1v1 y escenario a pantalla completa

D-093: el rival deja de ser una banca con reglas fijas y pasa a ser un jugador. Duelo de 21 con una carta secreta por bando; el rival decide con información limitada, usa sus órganos pagando su vida (100) y puede morir desangrado. La sala 3D ocupa toda la pantalla. Turno del rival reproducido paso a paso sin desvelar resultados. 63+24 comprobaciones sin fallos.

## 2026-12-26 — V3: terror con vida y órganos

Nueva escena principal `horror_game.tscn` (D-092). Vida 100 por partida; cada mano apuestas un órgano (cerebro, ojo, pulmón, corazón, mano): perder la mano lo arranca y quita 25 de vida; usar su poder cuesta vida (8–15 orgánico, ½ cibernético, ¼ abisal). Cuatro rivales con órganos de calidad creciente; los órganos ganados se venden en el mercado negro para reponer o mejorar. Barra inferior estilo cartas con corazón de vida. Estilo terror (sala oscurecida, filtro, temblor). La presión/tensión pasa a ser solo interna, también en el HUD clásico (pruebas de presentación actualizadas). V-101: 57+24 comprobaciones nuevas y regresión relacionada sin fallos. [Diseño](docs/v3/HORROR_ORGANS.md).

## 2026-12-26 — INF-T01: subida pública a GitHub completada

D-091/APP-041 autorizan conservar el historial y subir la instantánea actual a `alejandrodapenasanz/organ-black-jack`, público. INF-T01 DONE: origin/master configurados, instantánea48c4b2c publicada y los724archivos/204UID cotejados con GitHub. Incluye el trabajo V2 existente sin declararlo terminado. Revisión de archivos e historial sin coincidencias de los patrones de credenciales buscados; cachés/exportaciones excluidas. Importación Godot 4.7.2 desde copia sin caché y tres suites headless: 24130 comprobaciones/0 fallos, V-100. Se corrigen resúmenes desactualizados de aprobaciones V2 y su contador; no se modifica código, recursos ni reglas de juego. Publicación efectiva y hashes en [GITHUB_UPLOAD](docs/GITHUB_UPLOAD.md).

## 2026-11-06 — H12: excepción artística aceptada y consolidación

APP-035 APPROVED/D-084: recursos actuales e icono aceptados para v1.0, sin cambiar su condición PROVISIONAL ni atribuir pruebas físicas. Diez tareas DONE; seis de plataforma/entrega pendientes, cincoBLOCKED. H12 BLOCKED, GateA Windows; B/C no alcanzados. Consolidados1500checks renderizados y pack419entradas/12checks junto a99651headless. Nueva medición aislada por variabilidad de la muestraNov4, sin volver a ejecutar regresión ya válida. Presets/docs/auditoría preparados; Android export falla explícitamente por entorno, iOS sin Mac. No cierre, commit ni publicación.

## 2026-11-04 — H12: pulido y preparación de release

- Guía contextual14temas, ajustes desde mapa/mesa, preferencias atómicas y licencias offline. Audio ambiente/efectos independiente, movimiento reducido y límite30/60FPS.
- Áreas seguras compartidas/paneles adaptables, controles principales132, pausa/back/foco y reanudación explícita. Collar conserva sus reglas. Corregido crash de márgenes al redimensionar.
- Mapa estático reduce81→37llamadas de dibujo en diagnóstico Windows; sin cambiar renderer ni arte de los casinos. Nuevo icono vectorial y variantes propuestas; aceptación APP-035 pendiente.
- Regresión headless99651checks/0,384runs de balance reproducible, paquete independiente y presets/preflight. Documentación completa de UX, QA, rendimiento, assets, balance, Android/iOS y tiendas. Resultados finales de render y auditoría en VALIDATION.
- GateA Windows; RC/StoreReady pendientes de móvil/builds/firma y aceptación. Sin balance nuevo, cambios de reglas, perfil real, commit ni publicación.

## 2026-11-01 — H11 aceptado y cerrado

Respuesta expresa «Si, cerreamos h11»: APP-034 APPROVED/D-082 ACCEPTED. H11 COMPLETED, ocho tareas DONE, cero pendientes/bloqueadas. Estados, contadores, diseño y guías sincronizados; cierre documental e integridad V-090. La evidencia de 71763 comprobaciones headless y 1447 D3D12 se conserva sin repetir suites. Presentación entregada y balance/audio provisionales aceptados con sus límites documentados. H12 sigue NOT_STARTED; sin nuevo commit, remoto o publicación.

## 2026-10-30 — H11 World Expansion listo para revisión

- Cinco destinos y tres casinos nuevos con doce rivales, siete familias reutilizadas; costes75/150/250 y bonus100/150/200 aprobados APP-032, sin órganos de premio APP-033.
- Requisitos compuestos, progreso/flags por casino y guardado10 compatible; compra/premio idempotentes con recuperación. Taller e inventario conservan reglas.
- Tres ambientes, doce apariencias geométricas sobre anatomía existente, diálogo ES/EN/fallbackCAT, audio original provisional y mapa ampliado. Corrige título de casino y encuadre horizontal.
- 71763 comprobaciones headless en98 ejecuciones y1447 D3D12 en9; cero fallos finales;37 PNG únicos y384 runs de balance. Mínimos pueden alargar Bankruptcy; sin móvil físico/escucha crítica/exportación.
- H11 READY_FOR_REVIEW,1 tarea DONE/7 VERIFIED; APP-034 pendiente de aceptación/cierre. Sin nuevo commit ni H12.


## 2026-10-30 — Inicio autorizado de H11 World Expansion

D-079 autoriza tres casinos adicionales y expansión configurable sobre H7–H10. Auditoría confirma entrega H10 íntegra; H11-T02/03 añaden seguimiento de arquitectura/presentación sin renumerar IDs heredados. APP-032/033 documentan rutas/recompensas/alcance orgánico pendiente. Arquitectura independiente en curso; todavía no se atribuye nuevo gameplay ni pruebas Godot. H12 sin iniciar.

## 2026-10-30 — H10 aceptado y cerrado

Respuesta expresa «CIERRA H10»: APP-031 APPROVED/D-078 ACCEPTED. H10 COMPLETED, cinco tareas DONE,0 pendientes/bloqueadas. Estados, contadores, diseño y guías sincronizados; auditoría documental V-083 conserva código/recursos/175 UID y evidencia27461 headless+848 renderizadas sin nuevas ejecuciones Godot. Balance/audio provisionales y límites de la entrega conservados. Sin nuevo commit, remoto, publicación ni inicio H11/H12.

## 2026-10-30 — H10 Casino01 implementado y verificado

- F5 desde mapa carga cuatro rivales: Celador/Bankruptcy, Recaudador/Forced Wager, Carnicero/Dismantlement y Cirujano/Last Organ; presión/fases/habilidades/ofertas configuradas sin motor paralelo ni mazo alterado.
- APP-028/029/030: crítico real equipado, bonus75 único al primer jefe y evolución visual PS2 sobre base H5. Persistencia9/compatibilidad1–8, progreso de casino, extracción y recuperación sin duplicados; sin desbloqueos futuros.
- Cuatro apariencias propias, componentes extraíbles, diálogo ES/EN/fallbackCAT, seis sonidos originales/eventos/mute y movimiento reducido. Ofertas sin segunda moneda muestran consecuencias sin cartera ficticia de0 recursos.
- Corregidos snapshots terminales con avisos de presión retirados, validación de GAME_OVER sin apuesta financiable y rechazo seguro de config malformada. Regresión completa:27461 headless/82 ejecuciones +848 D3D12/8,0 fallos finales.64 runs medidas; documentación/arte/audio/límites y auditoría V-080/081/082.
- H10 READY_FOR_REVIEW, cinco tareas VERIFIED, APP-031 pendiente. Sin commit, publicación, perfil real modificado, móvil físico ni inicio H11/H12.

## 2026-10-28 — H9: integración de siete familias

- Estrategias configurables Bankruptcy/cobertura, Forced Wager/secuencia del jugador, pago voluntario Price of Freedom, Hand Countdown, componentes Dismantlement, crítico Last Organ y reloj El Collar. Misma contabilidad, inventario y pipeline H8.
- APP-024/025/026 implementadas: cap conservado, pausa/abandono Collar y crítico en cooldown solo decisivo/sin habilidad. Cancelaciones con recibo y devolución única; no sorteo ni cartas rebobinadas.
- SaveCodec8, Factory cerrado, validación contextual/recibos/reservas y recuperación. UI muestra metas/requisitos/acciones/reloj; interrupción segura de animaciones y cartas. Precio imposible/entrada inválida explicados, extracción aún accesible.
- Demo F6 family_review, suites por familia y runner opcional; siete especificaciones, arquitectura/esquema/matriz/guía. V-074/075:13343 headless y648 renderizadas,0 fallos finales;28 capturas y auditoría V-076. H9 READY_FOR_REVIEW/APP-027 PENDING; no atribuir aceptación/cierre a esta verificación. F5 conserva contenido H6/H8; H10 no iniciado.

## 2026-10-26 — Inicio autorizado de H9 Encounter Families

D-069 autoriza siete familias completas, sin H10. Auditoría confirma H8 íntegro; se añaden T09/plan y se conservan IDs T01–08, sustituyendo conceptos antiguos Forced Wager/Last Organ. APP-024/025 documentan políticas aún abiertas; no se cambia economía/abandono silenciosamente.112 tareas totales. Todavía no se atribuye nueva implementación ni pruebas Godot a esta auditoría inicial.

## 2026-10-26 — H8 aceptado y cerrado

APP-023 APPROVED/D-068 ACCEPTED. Respuesta literal: «oka, confirmo. auqnue recuerda que los tests los puedes ejecutar tu mismo. Cierra h8 y dej ah9 sin iniciar».

H8 COMPLETED, doce tareas H8-T07–18 DONE y cero pendientes del hito; H9–H12 NOT_STARTED. Estado/roadmap/aprobaciones/diseño/guías sincronizados. Cierre documental e integridad V-065: código aceptado,452 archivos no Markdown y143 UID sin cambios; evidencia V-063/064 vigente, sin nueva ejecución de suites Godot. Las pruebas técnicas las ejecuta el agente; no se exige otra confirmación del cierre. Sin nuevo commit, remoto ni publicación.

## 2026-10-26 — H8 ampliado D-067 implementado y verificado

- Presión universal0–100 con fórmula/rachas aprobadas, cola revalidada y descubrimiento visible; condiciones AND/OR/hechos, fases con retornos y múltiples habilidades/ofertas deterministas.
- Pipeline conserva pagos/órganos antes de efectos y una transición por resolución. Decisiones/costes/PUSH/cancelación idempotentes; solvencia según objetivo con acciones legítimas, sin otra economía.
- Barra industrial y avisos secuenciales, movimiento reducido, oferta con términos explícitos; demo2 aislada. H9/H10 y sus contenidos no implementados.
- Guardado7 estricto y migraciones1–6/copias, cursor de avisos, depósitos y tokens; recuperación de error de escritura conserva bloqueo y no repite pagos. UID/arte/renderer/perfil real preservados.
- V-063:11419 headless y405 renderizadas,0 fallos finales; cinco procesos de continuidad, cinco ventanas y11 PNG. Documentación/esquema/matriz/guía actualizados, sin móvil físico. Auditoría V-064 satisfactoria:35 documentos,111 tareas,143 UID; H8 READY_FOR_REVIEW/APP-023 pendiente. Ningún commit/publicación.

## 2026-10-25 — Ampliación definitiva H8 solicitada

D-067 acepta reglas P/F/H/M/E/G y orden de resolución; APP-022 pasa a CHANGES_REQUESTED, H8 vuelve a IN_PROGRESS. Nuevos T13–18 y cierre T12 reabierto;111 tareas totales. Se conserva la implementación/verificación anterior como baseline, sin atribuirle los nuevos requisitos. Sin cambios de código ni pruebas nuevas en este registro inicial; H9/H10 sin iniciar.

## 2026-10-25 — H8 Encounter Engine preparado para revisión

- BANKRUPTCY separado de economía; RunSession consume resultado normalizado. Eventos confirmados/ordenados, ledger de mano y terminales idempotentes antes de animación. Pagos/mazo y reglas H6 conservados.
- Presión configurable con dial/umbrales únicos; fases sin ciclos, diagnóstico con duración/cooldown y oferta opcional de recursos DEV, vinculada al blackjack real. Perfiles aislados, ningún efecto definitivo nuevo en Casino01.
- Snapshotv5 conserva encuentro/componentes sin replay; copia/migración de partidas anteriores y validación de recursos/estados. HUD/nombre de rival/modal legible, arte/cámara H5 conservados.
- V-056:11216 headless +364 renderizadas,0 fallos finales; cinco procesos y cinco ventanas; guía de diez recorridos/matriz46/capturas. Auditoría final y documentación rectificada. Sin móvil físico ni uso de perfil real.
- H8 READY_FOR_REVIEW,APP-022 pendiente. H9 sin iniciar. Sin commit/publicación; historia y UID preservados.

## 2026-10-25 — Inicio autorizado de H8

D-066 autoriza Encounter Engine A–F tras cierre H7. Auditoría encuentra acoplamientos de bancarrota en RunSession/RunSaveCodec y confirma pagos/órganos anteriores a animación. Se registra baseline íntegro H7 y plan incremental; sistemas de presión/fases/habilidades/ofertas de desarrollo separados del contenido normal. H9 sin iniciar; todavía no se atribuyen implementación ni nuevas pruebas.

## 2026-10-25 — H7 aceptado y cerrado

APP-021 APPROVED, D-065 ACCEPTED: «Apruebo APP-021: acepto y cierro H7; H8 sin iniciar». H7 COMPLETED y cinco tareas H7-T06–10 DONE. Estado/roadmap/planes/revisión/diseño/arte sincronizados; evidencia V-048/049 preservada sin repetir pruebas de gameplay. Cierre documental e integridad V-050: fuentes y UID de la entrega sin cambios. No queda aprobación ni trabajo parcial H7. H8–H12 NOT_STARTED; sin nuevo commit, remoto o publicación.

## 2026-10-25 — H7 integrado y preparado para revisión

- F5 WorldHub: mapa3D industrial con edificios/iconos seleccionables, enfoque suave, panel contextual y entrada explícita a taller/casino. Transiciones bloquean acciones duplicadas; resultado vuelve al mapa sin iniciar otra run.
- Perfil único: tienda/cuerpo H3–H5, economía/órganos H6 y persistencia v4 reutilizados. Migración conserva copias/datos. Desbloqueo permanente único en créditos, sin cobrar destinos ausentes; acceso DEV real permite verificar compra con precio provisional.
- Nueve escenarios F6 y diez recorridos H7, siete procesos de continuidad,393 comprobaciones renderizadas finales sin fallos y28 PNG. Headless incremental y regresión intacta diferenciados en V-048. Importación/auditoría final V-049.
- Corregidas referencias vigentes a H6 pendiente/H7 suspendido; historia D-062 conservada. H7 READY_FOR_REVIEW, APP-021 pendiente, sin cierre ni H8. Sin perfil real utilizado, móvil físico probado, commit o publicación.

## 2026-10-24 — H6 cerrado; H7 reanudado expresamente

APP-020 APPROVED/D-063: «Acepto todo lo de h6, peudes cerrarlo. empezamos/retomamos h7». Diez tareas H6 DONE, sin pendientes; evidencia V-037–041/V-045–046 conservada. D-064 autoriza completar World Hub; suspensión D-062 histórica. Selección/panel/entrada explícita, enfoque y transiciones amplían el prototipo; no reglas H8/H9. Baseline de cierre contrastado sin repetir suites ni cambiar fuentes. No commit/publicación.

## 2026-10-24 — Rectificación D-062: cerrar H6 antes de avanzar

- El propietario aclara que el master prepara el cierre actual y las dudas, no autoriza pasar de hito. H6 vuelve a ser el único activo; APP-020 sigue pendiente y no se crea una aprobación H7.
- F5 restituido a casino_table. Se conserva sin borrar el prototipo H7 escrito bajo la interpretación anterior, separado de producción y con perfil .godot aislado. Extensiones optativas y compatibilidad v4 permanecen; H6 normal conserva v3, reglas/economía y navegación.
- Reorganización D-058 y diseño futuro D-059–061 conservados; referencias de roadmap/estado/diseño/readme/planes/aprobaciones sincronizadas. Dudas de H6 frente a futuras en docs/H6_PRE_CLOSURE.md.
- V-045: 3.658 comprobaciones de regresión existentes y 21 de entrada H6 headless, más 24 renderizadas, sin fallos finales. Tres capturas reales de entrada/mesa/recibo inspeccionadas. No nuevas mecánicas, perfil real, commit o publicación.

## 2026-10-24 — Reorganización e inicio de H7 World Hub

D-058 conserva H0–H6 y sus estados, mueve progresión a H11 y arte/móvil a H12; añade H7 mapa/taller/casinos, H8 Encounter Engine, H9 modos y H10 Casino 01 definitivo. 105 tareas, IDs previos preservados. H6 sigue pendiente APP-020. D-059 acepta navegación/inventario/desbloqueos, D-060 principios de encuentros y D-061 El Collar futuro; no implementar H8/H9 antes de aceptar H7. Auditoría V-042 realizada, luego mapa/integración V-043/044 y demo parcialmente comprobada. Desarrollo anticipado detenido por aclaración D-062; no hay aceptación H7.

## 2026-10-24 — H6 implementado y verificado, pendiente de aceptación

- RunSession con cuatro rivales, introducción, continuación/extracción tras 1–3, jefe automático, derrota y resumen. Configuración provisional validada: 100 iniciales, reservas 40/60/100/150, apuesta 10–40 paso 2 y conversión 2:1.
- RunEconomy usa medias fichas exactas, compromiso del jugador y reserva rival, pago limitado y residual obligatorio. Extracción de beneficio neto una sola vez a los créditos reales de PlayerProfile/tienda. APP-017/018/019 aceptadas como D-055/056/057.
- Oferta ×2 con evaluación independiente 15–19, aceptación/robo obligatorio atómicos, rechazo gratis y persistencia. Conserva naturales 3:2, riesgo de órgano, pérdidas y cooldown; D-022 pasa a SUPERSEDED.
- SaveCodec v3 y RunSaveCodec preservan configuración/fase/mazo/oferta/recibos. Mesas v1/v2 se conservan con copia, entrada a run confirmada sin convertir fichas heredadas. Recuperación de escritura no repite la operación económica.
- UI industrial y display físico de reserva; cuatro variantes aditivas sobre el cirujano H5. Assets, modelo anatómico, shaders y renderer anteriores intactos. Sin H7, nuevas habilidades ni controles DEV en F5.
- Demo F6 de ocho escenarios y pruebas propias; fixtures anteriores se fijan a mesa heredada. V-037–040: 11.071 checks headless, 314 renderizados, 27 capturas H6 y cinco resoluciones; sin fallos finales. Importación final limpia. Sin móvil físico.
- Errores encontrados y corregidos: copia compartida de reglas externas, tipos numéricos JSON, fase transitoria al pasar de rival y Array[int] de la demo. Pruebas pertinentes repetidas satisfactoriamente.
- H6 READY_FOR_REVIEW, APP-020 PENDING. Dos contratos DONE y ocho tareas VERIFIED; total 80, 55 DONE, 63 verificadas, 25 pendientes, cero bloqueadas. Documentación, decisiones y preguntas alineadas con código. H7–H9 sin iniciar; sin commit/publicación.
- Auditoría V-041: 23 documentos/enlaces, 279 archivos protegidos y 68 UID anteriores intactos, 85 UID actuales únicos; 27 archivos previos modificados, 38 añadidos, sin eliminaciones. Mismo HEAD/ningún remoto, diff --check limpio.

## 2026-10-23 — H6 autorizado y auditado

Encargo completo D-054: runs, cuatro rivales, reservas, extracción, derrota y ofertas ×2 según reglas aprobadas. H5 cerrado y arte preservado. Balance/tasa provisional autorizados; APP-017/018/019 concretan precisión, migración y desafío, sin repetir decisiones previas. Plan H6-A–G; implementación y pruebas todavía pendientes. H7 no iniciado.

## 2026-10-23 — Cierre de H5 aprobado

- Respuesta expresa «Apruebo APP-016: acepto las correcciones y cierro H5; H6 sin iniciar» registrada como APP-016 APPROVED y D-053 ACCEPTED.
- H5 COMPLETED, sus diecinueve tareas H5-T11–29 DONE. H0–H5 cerrados; H6–H9 NOT_STARTED. Sin trabajo ni aceptación pendientes de H5.
- Cierre documental V-036; se conservan las pruebas V-025–035 sin repetir Godot ni atribuir revisiones manuales concretas no descritas. Fuentes, assets, UID y configuración intactos.
- Contadores: 80 tareas, 53 completadas/verificadas, 27 pendientes, 0 bloqueadas. Sin commit/publicación; recomendado commit local sujeto a autorización.

## 2026-10-23 — H5: crupier modelado, inventario 2D y CRT corregidos

- D-052/T29: cara construida en geometría sin fotografía, brazo/palma continuos y dedos unidos; reparto desde hombro fijo. Soporte de mallas sin UV en agrupado.
- T27: ilustración anatómica original integrada sin viewport/modelo 3D; cinco zonas, equipo real, arrastre ratón/tacto y selección/ranura/INSTALAR explícito. Persistencia H3/H4 intacta.
- T26: ECG/porcentaje grandes, tipografía pixelada y menos scanlines; orientación/posición ajustada tras detectar recorte a 390×844 y ocultación por hombros.
- T28: V-032–035, 697 comprobaciones headless, 577 renderizadas y 4 de vídeo actual, sin fallos finales; capturas/AVI/guía H5_CORRECTIONS. Correcciones iniciales reprobadas, sin repetir modelos intactos.
- Documentación actualizada; APP-016 PENDING. H5 READY_FOR_REVIEW, no COMPLETED; H6 sin iniciar. Cambio ajeno de prompt_continuar.txt preservado. Sin commit/publicación.

## 2026-10-23 — H5-T25: rostro corregido y verificado

Mascarilla tubular oscura reemplazada por tela frontal curvada, pliegues y sujeciones ajustados; puente nasal integrado con UV de cabeza. Conservados ojo, prótesis, luz y cámara. 48 comprobaciones específicas y 332 de regresión visual renderizada, sin fallos; capturas reales y V-031. T25 VERIFIED, siguiente T26 (CRT); T27 maniquí 2D y T28 entrega pendientes. No cierre H5, commit ni inicio H6.

## 2026-10-23 — Corrección visual H5 autorizada

D-051/T25–28: diagnóstico del rostro, CRT legibles y sustitución aprobada del maniquí por ilustración 2D. APP-015 CHANGES_REQUESTED; pruebas de la nueva entrega pendientes, sin cierre H5 ni inicio H6.

## 2026-10-23 — H5: claridad, maniquí y secuencias del ojo

- Menos aliasing con mipmaps; ECG/diagnóstico vivos y displays físicos públicos de blackjack, sin total HUD duplicado.
- Maniquí sintético con equipo real, drag ratón/tacto sobre cuerpo o ranuras, alternativa selección/contextual y básico gratuito existente.
- Secuencias independientes de apuesta, X-RAY, retorno y pérdida; instrumento, mancha localizada, skip/cancelación y reanudación sin duplicar estado. GameController guarda antes de animar y bloquea acciones incompatibles.
- V-028–030, regresión headless/render, siete procesos de persistencia, capturas y AVI reales. Guía H5_REFINEMENT, APP-015 pendiente de aceptación. H5 READY_FOR_REVIEW, H6 sin iniciar; no se alteran reglas/core/guardado ni se publica.

## Refinamiento H5 autorizado tras APP-014

- El usuario pide no cerrar H5 y autoriza D-050/T19–24: claridad/monitores, displays, maniquí y secuencias de órganos. Dirección actual conservada; sin cambios de reglas ni inicio H6.
- Se registró diagnóstico y baseline; implementación y pruebas posteriores en V-028–030. V-027 conserva la evidencia anterior.

## 2026-10-22 — H5: Casino 01 y presentación física

- D-044 inicia H5; D-045–049 registran mundo 3D/HUD, cámara controlada, fidelidad, órganos físicos e interfaces completas. H0–H4 conservan cierre; H6–H9 no iniciados.
- Entorno quirúrgico, cirujano con implantes, texturas propias, lámpara/CRT/bandejas, cámara cancelable y reducción de movimiento. Agrupado estático conserva geometría indexada y no indexada; órgano/carta independientes.
- Cartas 3D con dorso/espesor/revelación/recogida y manos largas, fichas agregadas y órgano vinculado a la instancia real. Contabilidad, mazo, reglas, catálogo y SaveCodec intactos.
- HUD industrial, apuesta sobre mesa, taller con inspección 3D, emblemas/espacios y catálogo/confirmación/recibo. Botón Volver mantiene ancho legible; letras de navegación/órgano ampliadas y rótulo de apuesta fuera de manos largas y mundo centrado tras cambios de margen en tableta; feedback de compra y sonidos propios con control de silencio.
- Tests visuales y demo aislada H5, regresión existente, capturas y documentación de procedencia/diferencias. Detalle de ejecuciones y límites en V-025–027. H5 READY_FOR_REVIEW, ocho tareas VERIFIED; APP-014 pendiente de aceptación artística y cierre expreso. Sin commit ni publicación.


Sin versión publicada. Las entradas anteriores al registro se reconstruyen del estado local y las solicitudes conservadas; no se les asigna una fecha de implementación o número de versión no comprobado. El estado real del primer commit autorizado está en PROJECT_STATUS; las entradas históricas sin Git no se reescriben como si ya hubieran estado versionadas.

## 2026-10-22 — Cierre de H4 aprobado

- Respuesta expresa «Apruebo APP-013: acepto y cierro H4; H5 sin iniciar», registrada en APP-013 APPROVED y D-043 ACCEPTED.
- H4 COMPLETED, sus cinco tareas DONE, sin pendientes ni bugs bloqueantes conocidos. H0–H4 cerrados; H5–H9 NOT_STARTED.
- Diez documentos de seguimiento/diseño/aceptación sincronizados. V-024 comprueba cierre e integridad de 107 fuentes/43 UID; V-020–023 técnicas vigentes sin repetir suites ni atribuir pruebas manuales adicionales.
- Contadores: 69 tareas, 34 DONE/verificadas, 35 pendientes, cero bloqueadas. Sin commit ni publicación; cierre no autoriza H5.

## 2026-10-22 — H4-T05: verificación completa y revisión preparada

- Consolidados V-022/023 con ejecuciones Godot del 2026-10-21: cuatro procesos/38 comprobaciones; nueve escenarios F6/281 headless y 284 D3D12; regresión blackjack 24 casos/5409. Cero fallos finales; tres capturas revisadas por el agente.
- Escena shop_review y suites check_shop_review/check_shop_process; fixture H3 auténtico e inmutable con procedencia. Recorrido compra → equipo → consulta → pérdida → básico → recompra → consulta → reanudar sin tocar el perfil del jugador.
- Guía manual de 20 pasos y casos complementarios, matriz H4-C01–30 y arquitectura/archivos; APP-013 PENDING. Corregido seguimiento que todavía dejaba demo/procesos pendientes y aclarado SALDO TOTAL frente a disponible en la guía.
- H4 READY_FOR_REVIEW; H4-T01 DONE y H4-T02–05 VERIFIED. Todo trabajo técnico terminado; falta aceptación personal y cierre expresos, sin bugs bloqueantes conocidos ni reglas H4 por resolver.
- Producción V-021 intacta: no se repiten suites verificadas sin cambios. H0–H3 cerrados y H5–H9 NOT_STARTED. Sin commit ni publicación.

## 2026-10-21 — H4: comercio persistente e integración del taller

- Encargo D-039 inicia H4; APP-010/011/012 aceptadas, D-040–042: ojo COMMON base 100, descuento configurable 25%, acceso provisional entre manos/GAME_OVER, compra almacenada, créditos separados y migración H3 explícita. Dirección futura PS1/cyberpunk documentada para H5 sin implementarla.
- Catálogo/progreso de tipos separados de unidades, créditos y compras con confirmación de uso único. Pérdidas conservan descubrimiento/desbloqueo; cinco básicos gratuitos H3 y habilidad real del ojo preservados. Sin nuevos especiales ficticios.
- SaveCodec v2 carga H3 v1 manteniendo mesa/mazo/RNG/consulta/compromisos/fichas; copia original verificada antes de sustituir. Se guardan créditos/compras/descubrimientos/pérdidas. Reintentar escritura no repite transacciones.
- InventoryPanel se reutiliza como taller; ShopPanel añade catálogo, estados/costes y confirmación. Controller valida acceso y persiste operaciones. Controles DEV de créditos/descubrimiento/desbloqueo solo con habilitación explícita en perfil aislado/debug; F5 normal no los muestra.
- V-020 modelos/guardado y V-021 UI/regresiones/render satisfactorios; detalles reproducibles en VALIDATION. H4-T02/03/04 VERIFIED. H4-T05 pendiente de demo F6, prueba comercial entre procesos y aceptación manual; H4 no cerrado. H0–H3 conservados; H5–H9 sin iniciar. Sin commit ni publicación.

## 2026-10-21 — Roadmap reorganizado: nuevo H5 visual

- DOC-T03 DONE, D-038 ACCEPTED: no H4.5; nuevo H5 de transformación visual y vertical slice artístico después de H4. Runs/economía pasan a H6; casinos/recompensas a H7; ampliación artística/animaciones/audio a H8; móvil/pruebas/lanzamiento a H9.
- H0–H3 conservan cierre, H4 mantiene NOT_STARTED y H5–H9 NOT_STARTED. Ocho tareas nuevas H5-T11–18 cubren las doce metas visuales, sin reciclar IDs. Las tareas/preguntas previas mantienen identidad bajo sus nuevas secciones; tabla y reparto del arte en docs/ROADMAP_MIGRATION.
- Actualizadas referencias futuras de diseño/estado/README; aprobaciones, decisiones anteriores, pruebas y entradas históricas intactas, con equivalencia explícita. Primera entrega visual H5 y ampliación H8 separadas; una run de cuatro enfrentamientos y contratos H4/H6 preservados.
- V-019 comprueba 69 tareas (29 DONE/verificadas, 40 pendientes, cero bloqueadas), diez hitos, 38 decisiones, nueve aprobaciones, enlaces/historia e integridad de 80 fuentes. Solo documentación; sin código, escenas, assets, nuevas pruebas Godot, commits ni inicio de hitos.

## 2026-10-21 — Cierre de H3 aprobado

- Respuesta expresa «Apruebo APP-009: acepto y cierro H3; H4 sin iniciar», registrada en APP-009 APPROVED y D-037 ACCEPTED.
- H3 COMPLETED, sus siete tareas DONE. H0/H1/H2 conservan cierre; H4–H8 NOT_STARTED. Contadores: 60 tareas, 28 DONE/verificadas, 32 pendientes, cero bloqueadas.
- Nueve documentos de seguimiento/diseño/aceptación actualizados. V-018 contrasta integridad de las 80 fuentes de V-017; no cambia código ni se repiten pruebas Godot. Sin commit ni publicación.

## 2026-10-20 — H3-T07: comprobaciones completas y revisión preparada

- Matriz H3-01–24 vinculada a pruebas y evidencia V-014–017. Ocho casos F6 en `inventory_review.tscn`, con guardado aislado y opción de reanudar; cinco espacios y segundo ojo de prueba, consulta con 15, victoria/cooldown, pérdida/básico, PUSH, GAME_OVER, datos inválidos y juego sin órganos.
- Nueva suite `check_inventory_review.gd`: 104 comprobaciones headless y 107 con D3D12, cero fallos. Incluye cooldown desequipado/guardado/reabierto/reequipado y selección de cualquiera de los cinco tipos. Tres capturas inspeccionadas; 75 fuentes anteriores intactas, evidencia previa conservada sin repetirla.
- Corregidas contradicciones restantes en introducción/dependencias de GAME_DESIGN sobre inventario, guardado, básicos apostables e identidad. No hay reglas nuevas.
- H3 READY_FOR_REVIEW, T01 DONE y T02–07 VERIFIED; APP-009 PENDING para revisión y cierre. Total 60 tareas: 22 DONE, 28 verificadas, 38 pendientes, cero bloqueadas. No queda trabajo técnico conocido de H3; no se atribuye aceptación al usuario, no se inicia H4 ni se hace commit.

## 2026-10-20 — H3: integración de inventario, equipo y guardado verificada

- Reanudada la unidad H3-T05/06; APP-006/007/008 aprobadas y APP-005 rechazada registradas sin volver a pedir reglas. Inventario/equipo compartidos con la mesa, cinco espacios y selector genérico de un especial por mano; solo ojo con habilidad de producción.
- Básicos gratuitos no apostables, reutilizables y sin habilidades; la pérdida elimina la unidad especial y vacía el espacio. UI vertical de inventario y acciones bloqueadas durante manos/selecciones.
- Perfil y sesión local v1: reanuda cartas/mazo/fichas/consulta/compromiso/RNG/resultado; reiniciar conserva pérdidas y no regala otro ojo. Recuperación explícita con copia del original, sin restaurar automáticamente un guardado antiguo.
- V-014/015 conservadas (108/670/251 comprobaciones de modelos). V-016: 5409/88/836/1361 de regresión; integración cinco grupos/108 headless y 118 render; tres procesos 2+9+4. Cero fallos finales. Las primeras referencias antiguas Footer en fixtures se corrigieron y reejecutaron; dos llamadas interrumpidas por límite del revisor no se contaron como pruebas.
- Corregidos documentos que aún negaban el guardado o mostraban APP-008 pendiente. H3-T02–06 VERIFIED; H3 continúa IN_PROGRESS, H3-T07 TODO. 60 tareas: 22 DONE, 27 verificadas, 38 pendientes, 0 bloqueadas. Sin cierre manual, sin H4, sin commit/publicación.

## 2026-10-19 — Inicio autorizado y auditoría H3

- D-031 ACCEPTED registra el nuevo encargo H3. H0/H1/H2 conservan cierre; H3 IN_PROGRESS, H4–H8 sin iniciar. H3-T01 audita los componentes reales y el acoplamiento a un ojo del controlador, reinicio provisional y ausencia de equipamiento/persistencia.
- Nuevo docs/H3_PLAN: reutilización, arquitectura, orden de unidades, matriz H3-01–24 y riesgos de pérdida/cooldown/PUSH/consulta. Precisión: consulta solo PLAYER_TURN D-014/027; la selección antes de reparto no es activación. D-029 conservado.
- APP-005/006/007 PENDING y D-032/033/034 PROPOSED: espacios/equipamiento, entrega básica y guardado/reanudación. D-030 no se reabre. No se implementan reglas por silencio ni se solicitan cierres anteriores.
- Roadmap conserva IDs y documenta cambio exigido por el plan: T06 se centra en UX/UI/integración; pruebas/recuperación/cierre pasan al nuevo T07. 60 tareas totales, sin implementación H3 nueva todavía.
- Solo documentación en esta unidad; fuentes anteriores, escena, renderer y UID preservados. Sin commits ni remotos nuevos.

- DOC-T02 registra D-030 ACCEPTED: especial perdido eliminado; básico gratuito del mismo tipo corporal obtenido en taller, sin habilidad ni restauración del especial. Recuperar el efecto requiere otro ejemplar especial. Ejemplo ojo cibernético → ojo normal documentado.
- Diseño y criterios H3/H4 distinguen lógica de reemplazo en H3 de taller/tienda completos H4. No se reabren gratuidad/habilidades; básicos apostables y acceso exacto al taller siguen OPEN. Q-H3-01 pasa a parcialmente resuelta, sin perder su ID.
- Cambio documental: no implementa reemplazos, no inicia H3 ni modifica código, escenas o pruebas. Se conservan cierres H0/H1/H2 y modificaciones anteriores sin commit.
- V-013 verifica fuentes intactas y coherencia: 59 tareas, 21 DONE/verificadas, 38 pendientes; 30 decisiones, 20 preguntas (17 OPEN, seis parcialmente resueltas). DOC-T02 DONE; sin nuevas ejecuciones Godot.

## 2026-10-19 — H2-T07: apostar el órgano durante el turno

- Corregida la restricción a BETTING: se puede repartir sin órgano y apostar el ojo tras ver las cartas, también después de Pedir si el turno continúa y terminó la animación. Selección previa conservada.
- Compromiso inmediato e irreversible; Consultar sigue siendo manual y separado. Máximo uno por mano; bloqueos, cooldown/pérdida, pagos y orden de cartas conservados. No se cambia el núcleo blackjack ni las animaciones.
- D-029 y GAME_DESIGN fijan el flujo para evitar regresiones; README y aprobaciones históricas remiten a la corrección sin borrar decisiones anteriores ni exigir repetir APP-004.
- V-012: modelo 28 casos/670 comprobaciones; integración 14 escenarios/1361 headless y 1404 renderizadas; regresión H1 5409/88/836. Cero fallos, capturas revisadas. H2-T07 DONE; 58 tareas, 20 DONE/verificadas, 38 pendientes. H3–H8 sin iniciar; sin commit ni publicación.

## 2026-10-19 — Cierre de H2 aprobado

- Respuesta expresa «Apruebo APP-004: acepto y cierro H2; H3 sin iniciar», registrada en APP-004 y D-028.
- H2 pasa de READY_FOR_REVIEW a COMPLETED; H2-T02–06 pasan a DONE y H2-T01 permanece DONE. H0/H1 conservan su cierre y H3–H8 siguen NOT_STARTED.
- Estado, roadmap, decisiones, aprobaciones, diseño, README y validación sincronizados. Contadores: 57 tareas, 19 DONE/verificadas, 38 pendientes y 0 bloqueadas.
- V-011 verifica documentación e integridad de los 50 archivos de fuentes respecto a V-010. No se repiten pruebas Godot ni se modifica gameplay; ningún commit nuevo ni publicación.

## 2026-10-19 — H2: ojo cibernético y apuesta de órganos

- D-025/026 registran la autorización H2 y sustituyen el empate conservador de D-007/013 y la propuesta D-009. APP-003 aprobada: una consulta por mano sin coste extra, riesgo también sin activar/en naturales y selección explícita para cada nueva apuesta de órgano.
- Añadidos definición Resource, instancia con ID, inventario mínimo de partida, contexto de crupier, sistema de apuesta y habilidad. Un ojo de prueba al empezar partida; victoria conserva en cooldown por crupier, derrota elimina; PUSH usa un único RNG independiente inicialmente 50/50, favorable disponible y desfavorable perdido.
- Integración del controlador con el flujo H1 y nuevo panel de ojo: selección, compromiso, consulta real, estados/riesgos y resultados. Consulta no extrae ni reordena; Pedir recibe la carta mostrada. Animaciones, fichas y motor de blackjack conservados.
- Control de desarrollo para siguiente crupier: libera cooldowns sin recuperar pérdidas ni cambiar fichas/mazo. Sin inventario completo, tienda, cerebro, progresión de rivales, ×2 ni mecánicas H3–H8.
- Nuevas suites de modelo/integración H2 y escena F6 de revisión determinista. Error de Array sin tipo en selección detectado por inputs reales, corregido y comprobado. Evidencia V-010; revisión y cierre separados de la aprobación de reglas.
- Seguimiento actualizado tras detectar fichas atrasadas que aún afirmaban ausencia de órganos y APP-003 pendiente. H0/H1 se mantienen cerrados; ningún commit nuevo, remote ni publicación.

## 2026-10-19 — Combate, economía y riesgo ×2: rectificación documental

- DOC-T01 consolida reglas futuras sin reabrir H0/H1 ni iniciar H2. D-018–D-021: resistencia por fichas, saldos progresivos/continuidad, apuestas y pagos solventes, derrota a cero/mínimo, fichas temporales/créditos permanentes, extracción neta y ×2 pagado por el crupier en fichas.
- D-017 reconstruye el antecedente ×2 en créditos a partir del encargo del usuario y queda SUPERSEDED por D-021. No se encontró un registro local previo ni en HEAD; no se atribuye fecha/ID originales o implementación. D-011 se conserva y enlaza las nuevas concreciones.
- D-022 conserva como PROPOSED aparición/condiciones/derrota del desafío; D-023 registra cerebro cibernético PROPOSED sin sustituir D-009 ni elegir primer órgano. Añadidas Q-H2-04 y Q-H5-03–Q-H5-09; preguntas anteriores preservadas y respuestas parciales actualizadas.
- H5-T08/09/10 añaden liquidación solvente, definición de desafío y oferta ×2 futura; dependencias de economía, encuentros, UI y órganos explícitas. H4 usa créditos y H6 parametriza casinos. Alcance y tareas H2 sin cambios.
- D-024 formaliza aprobaciones identificadas; creado docs/APPROVALS con APP-001/002 como IDs asignados ahora a cierres históricos ya aceptados. Ninguna nueva aprobación pendiente para la rectificación.
- Actualizados diseño, roadmap, seguimiento, validación, AGENTS y README. Solo documentación: fuentes, escenas, assets y configuración intactos; ningún commit nuevo ni publicación.

## 2026-10-18 — Cierre de H0 aprobado

- Aprobación expresa del usuario registrada en D-016: «Apruebo el cierre de H0; H2 sigue sin iniciar».
- H0 pasa de READY_FOR_REVIEW a COMPLETED; sus cuatro tareas permanecen DONE. H1 sigue COMPLETED y H2–H8 NOT_STARTED; contadores de tareas sin cambios.
- Actualizados PROJECT_STATUS, ROADMAP, DECISIONS y este historial. Se conservan las anotaciones posteriores al primer commit; no se crea otro commit ni se modifica gameplay, escenas o configuración.

## 2026-10-18 — Rectificación confirmada y versionado local

### Added

- D-011–D-015, aprobadas por el usuario: cuatro rivales por run; categorías COMMON/RARE/UNIQUE y recompra; máximo un órgano opcional; activación manual; autorización Git local. D-009 sigue PROPOSED.
- INF-T01 para GitHub posterior con autorización independiente, fuera del cierre H0. Se conservan las 52 tareas de hitos y sus IDs; 53 tareas contando infraestructura.
- Contratos por acordar de identidad persistente, inventario/recompensas y economía tienda/runs, sin sistemas anticipados.

### Changed

- Criterios de H2/H4/H5/H6 y dependencias H2–H6; preguntas parcialmente resueltas sin ocultar pendientes. Continuidad mínima de H2 tras pérdida, reemplazo definitivo H3, feedback mínimo por mecánica y arte final H7.
- Alcance monetario aclarado: 10–40 confirmado para H1, sin fijar balance de futuros casinos/rivales/runs.
- Git local inicializado e identidad configurada con datos del usuario; `.gitignore` ampliado para cachés, temporales, builds y credenciales. Primer commit autorizado sujeto a preflight; su resultado/hash real y estados posteriores constan en PROJECT_STATUS. No habrá un commit adicional solo para incluir su propio hash.
- H1 conserva COMPLETED; H2–H8 NOT_STARTED. Ninguna modificación de código, escenas o valores del blackjack. La documentación de cierre H0 se actualizará solo tras verificar el commit.

### Fixed

- Identidad Git ausente resuelta con datos expresos del usuario. El primer repositorio vacío creado bajo la cuenta del sandbox causó un error de propietario: se preservó en caché y se reinicializó bajo la cuenta de Windows del usuario, sin historia previa ni cambios globales de confianza.
- No se crean remotos ni se publica código; abrir el login del navegador, solicitado después, no autoriza esas operaciones. Verificación específica en V-007 y en la ficha H0-T04.

## 2026-10-18 — Sistema de contexto persistente

### Added

- `AGENTS.md`, `PROJECT_STATUS.md`, `ROADMAP.md`, `GAME_DESIGN.md`, `DECISIONS.md` y este historial; tareas estables H0–H8, protocolos de sesión, interrupción, preguntas y cierre.
- Registro de validación en `docs/VALIDATION.md` y preguntas de diseño pendientes. H0-T03.

### Changed

- README como guía de ejecución y mapa técnico, enlazado al estado y diseño canónicos.
- H1 auditado y presentado para revisión; posteriormente cerrado por aprobación expresa del usuario en esta misma sesión. H1-T06/07/08 a DONE; H2–H8 siguen sin iniciar. D-008 y D-010. No se borra el registro del paso por revisión.

### Fixed

- Diferencia entre cifras históricas y suites actuales documentada con nuevas ejecuciones; ausencia de repositorio Git registrada expresamente.
- No se modifica gameplay, escenas, pruebas de juego ni configuración; no se crea repositorio ni commit.

## Anterior al registro — Retorno directo a apuestas

### Changed

- Tras recoger las cartas se pasa a BETTING o GAME_OVER; apuesta conservada o ajustada al saldo y nuevo reparto exclusivamente manual. H1-T07; D-006 sustituye D-005.

### Removed

- Botón/acción Siguiente mano y bloqueo temporal asociado al cambio de ese botón a Repartir.

## Anterior al registro — Pulido del final de mano

### Added

- WIN/LOSE/PUSH/BLACKJACK, indicador de beneficio neto, contador interpolado, lectura del resultado y recogida central con desvanecimiento. H1-T06.
- Pruebas de fases visuales, saldo, entradas repetidas, mesa vacía, reinicio y conservación del mazo.

### Changed

- Saldo libre instantáneo sustituido por saldo total animado; la liquidación económica siguió en el motor. D-004 sustituye D-003.

## Anterior al registro — Prototipo de blackjack

### Added

- Núcleo modular, baraja de 52 cartas, ases flexibles, naturales, crupier S17 y estados de juego. H1-T01/02.
- Apuestas enteras, pagos 1:1/3:2, empates, fin de partida y reinicio. H1-T03/04.
- Mesa provisional vertical sobre la escena existente, cartas dibujadas y pruebas autónomas. H1-T04/05.

### Changed

- Configuración de escena principal y referencia vertical, conservando la escena 3D base y renderer. H0-T02.

## 2026-10-26 — H8-T16, fases y habilidades configurables

- Transiciones explícitas de retorno con prioridad, desempate estable y máximo una por resolución; se elimina la restricción acíclica del prototipo.
- Conjunto de habilidades por ID, condiciones, validez, conflictos, duración, permanencia y repetición; lotes de efectos validados y estados persistidos sin ejecutar acciones al cargar.
- V-060:215 comprobaciones headless finales satisfactorias. Integración global de ofertas/pipeline/UI pendiente T17/T18; H8 no cerrado.

## 2026-10-26 — H8-T17, resolución entre manos y ofertas

- Cola determinista y finita, decisiones múltiples priorizadas, hechos puntuales conservados hasta decisión y una transición final; terminal cancela pendientes.
- Depósitos de créditos del perfil, consecuencias idempotentes, PUSH sin objetivo resuelto, decisiones inmediatas y contrato de insolvencia. RunSession conserva recursos no reclamados sin concederlos al jugador.
- V-061:1196 headless finales; HUD/avisos/migración ampliada y revisión final pendientes T18/T12.

## 2026-10-29 — Cierre H9 y comienzo H10

- APP-027 aprobada expresamente, H9 COMPLETED y nueve tareas DONE; D-073.
- H10 autorizado por prompt maestro, D-074; auditoría/diseño H10-T01 en curso. Evidencia anterior preservada, sin commit ni inicio H11/H12.
