# H6 — Runs, economía y cuatro enfrentamientos

**Estado vigente, 2026-11-01:** H0–H11 COMPLETED. H11 aceptado y cerrado APP-034/D-082; ocho tareas DONE. H12 NOT_STARTED. Los apartados de entregas anteriores conservan su contexto histórico; estado operativo en PROJECT_STATUS.


Encargo completo del diseñador recibido el 2026-10-23. H5 COMPLETED por APP-016/D-053, comprobado en fuentes/documentos; este encargo autoriza H6, no H7 ni cierre anticipado. Tareas heredadas H5-T01–10 pertenecen a H6 según D-038 y conservan IDs.

## Auditoría inicial

BlackjackEngine paga y administra fichas enteras con mínimos 10/40 y paso 2 de H1; no hay reserva del rival ni run. GameController guarda comandos completos, liquida órgano una vez, espera resultado/retirada y llama next_hand. EncounterContext solo identifica enfrentamientos; advance_encounter libera cooldowns sin restaurar pérdidas. PlayerProfile ya contiene créditos y unidades autoritativas; OrganShop opera esa misma billetera. SaveCodec v2 valida sesión completa y migración v1; SaveStore conserva copia y escritura temporal/checksum. No modificar el perfil real en pruebas.

H5 aporta TablePresentation, cámara, displays, secuencias del ojo, DealerAnatomy y AnatomicalStation 2D. Se conservan; nuevas pantallas industriales se superponen al mundo y reciben estado real. Variantes provisionales de crupier reutilizan geometría, sin reglas ni ventajas ocultas.

Git: único HEAD ab6689274ce94fdee742afd769fba91e12f262f4; copia con cambios H2–H5 sin commit. Baseline .godot/h6-before.json. No commit/publicación autorizados. Cierre H5 comprobado, no inferido.

## Fases y siguiente unidad

| Fase | IDs permanentes | Trabajo |
| --- | --- | --- |
| H6-A | H5-T01/02 | Contratos, RunSession/estados, configuración y navegación. |
| H6-B | H5-T08 | Reserva, transferencia única, cap y mínimo residual. |
| H6-C | H5-T03/04 | Cuatro definiciones, introducción/variantes y continuidad. |
| H6-D | H5-T05/06 | Decisión tras 1–3, jefe automático, crédito neto y guardado. |
| H6-E | H5-T04/07 | Equipo/pérdidas y cooldown al cambiar de rival o finalizar. |
| H6-F | H5-T09/10 | Política ×2 aprobada; infraestructura aislada si sigue pendiente. |
| H6-G | H5-T07 | HUD, demo sin tocar F5, regresión, evidencia y manual. |

H6-A–G implementadas; configuración V-037, modelos V-038, codec V-039 e integración/demo/regresión V-040. APP-017/018/019 aceptadas. La revisión y el cierre siguen pendientes en APP-020; el prototipo H7 posterior se conserva detenido y fuera de F5 por D-062.

## Balance PROVISIONAL autorizado para pruebas

Valores de trabajo, **no decisiones permanentes ACCEPTED**: capital del jugador 100 fichas; rivales 40, 60, 100, 150; mínimo 10, máximo 40, paso 2; conversión 2 fichas de beneficio por crédito. Centralizados en resources/runs/casino_01.tres, con definiciones de rivales y validación. Ninguna compra de fichas. Cuatro nombres de prueba Cirujano I/II/III/Jefe, sin recompensas o habilidades nuevas. Mismas reglas S17/3:2 existentes.

Config inválida (capital bajo mínimo, reservas no crecientes, parámetros negativos/cero, rival ausente) se rechaza antes de empezar; no se concede una run imposible. Política de configuración provisional no cambia el balance definitivo OPEN.

<a id="app-017--precisión-y-contrato-económico-proposed"></a>
## APP-017 — Precisión y contrato económico (ACCEPTED)

**ACCEPTED por APP-017/D-055:** contabilidad exacta en medias fichas mediante enteros internos (2 unidades = 1 ficha), sin floats económicos. Apuestas normales en fichas enteras, paso configurable entero; excepción residual admite media ficha si esa es toda la reserva. El natural calcula beneficio 3:2 exacto, limitado por reserva antes de devolver apuesta; si la apuesta residual es media ficha, el cap evita crear cuartos de ficha. No redondear fichas pagadas.

El jugador compromete su apuesta (se resta del disponible); saldo total incluye compromiso. La reserva del crupier es pagable y no se debita al apostar: se transfiere solo el beneficio real en resolución. Apuesta normal ≤ saldo jugador y reserva rival; si 0 < rival < mínimo, apuesta obligatoria igual a toda su reserva, incluso si ambos tienen menos del mínimo normal. Si jugador no cubre ese mínimo aplicable, pierde; sin all-in del jugador. Resolver mano/órgano y retirar antes de decidir fin de enfrentamiento/run.

Créditos enteros: conversión racional configurada, redondeo hacia abajo una vez en extracción; no guardar fracción de crédito entre runs. Se muestra el mismo cálculo central en estimación/recibo. Ejemplos revisables:

- Ganar 20 contra reserva 60: jugador 100 → 120, rival 60 → 40.
- Natural con apuesta 11: beneficio 16.5 si hay fondos; con reserva 12, beneficio 12 y rival cero.
- Rival 3, jugador 5, mínimo 10: apuesta forzada 3; ganar deja jugador 8/rival cero y permite elegir; no se declara derrota por comparar primero con 10.
- Rival 3, jugador 2: run perdida antes de repartir, sin all-in jugador.
- Beneficio 3 fichas, tasa provisional 2:1: 1 crédito; 0 o beneficio negativo: 0.

La alternativa histórica de fichas enteras con redondeo no fue elegida. Regla aprobada e implementada/verificada en V-038–040.

<a id="app-018--migración-y-continuidad-proposed"></a>
## APP-018 — Migración y continuidad (ACCEPTED)

APP-007 ya aprueba reanudar al cerrar: se extiende al contexto completo de run, oferta/decisiones y recompensas registradas. No se solicita otra aprobación de esa política. Perfil permanente y sesión se confirman juntos; fallar guardado bloquea y reintenta escritura sin repetir operación.

**ACCEPTED por APP-018/D-056.** La sesión H5 no tiene reserva de rival ni capital inicial de run. Regla aprobada: conservarla como mesa heredada, sin inventar una run ni conversión a créditos. Al abrir tras migración se restaura exactamente y puede terminarse/jugarse con las reglas anteriores. Entre manos o en GAME OVER aparece **INICIAR RUN…** con confirmación de abandonar las fichas de esa mesa, sin convertirlas, manteniendo todos los créditos, unidades, compras y pérdidas. La nueva run empieza con el capital provisional del casino. Copia v2/v1 preservada antes de escribir nueva versión. No reinicio silencioso ni regalos de órganos.

Perfil nuevo: pantalla exterior de inicio y taller, con una sola unidad inicial H3 y 0 créditos. Tras terminar run: resumen con nueva run/taller; fichas finales registradas en recibo pero no disponibles para otra. Taller mantiene acceso H4 entre manos libres y se añade fuera de run como exige el encargo; durante mano solo consulta. Entrar/salir no genera créditos. Al iniciar encuentro nuevo se liberan cooldowns, pérdidas permanecen.

Revisión: v2 con mano/consulta pendiente → mismo mazo, apuesta, ojo y fichas; cierre/reapertura no cambia nada. Confirmar inicio nuevo entre manos → créditos e inventario idénticos, ficha de mesa sustituida por capital inicial configurado, sin beneficio extraíble heredado. Alternativa: definir conversión explícita de la mesa antigua en primer rival, que requeriría atribuirle una reserva/capital inicial inexistentes.

<a id="app-019--oferta-de-riesgo-2-proposed"></a>
## APP-019 — Oferta de riesgo ×2 (ACCEPTED)

**ACCEPTED por APP-019/D-057:** una evaluación por mano en la primera llegada a PLAYER_TURN libre con total 15–19, duro o blando, sin natural. Probabilidad configurable provisional 25%, RNG independiente de mazo y PUSH; evaluación/oferta/decisión persistidas, cerrar no vuelve a sortear. No se usa un porcentaje de victoria ni se inspecciona la carta tapada o siguiente para decidir elegibilidad.

- Oferta modal antes de otra acción. Aceptar obliga a robar **una** carta real inmediatamente; no se permite habilidad entre aceptar y ese robo. Luego continúa el turno normal si no hay bust/21.
- Riesgo: ese robo obligatorio. Rechazar no roba ni penaliza; ninguna segunda oferta/evaluación en la mano.
- Si finalmente gana ordinariamente: beneficio min(2 × apuesta, reserva pagable). Perder descuenta solo la apuesta normal. PUSH: beneficio 0 y órgano 50/50 habitual. Órgano ganado: cooldown, perdido: eliminación; ninguna excepción.
- Natural no recibe oferta: no abre PLAYER_TURN; mantiene 3:2 normal sin ×2. Un 21 de tres o más cartas tras aceptar puede ganar con ×2, no es natural.
- Ojo permitido antes de la oferta si su activación ya ocurrió o después del robo obligatorio si sigue el turno; revela carta real sin consumir. La aceptación nunca altera el mazo. No se retira un órgano comprometido.
- Ejemplos: apuesta 20/reserva 60/victoria aceptada → +40, rival 20; reserva 30 → +30, rival cero. Derrota → −20, no −40. PUSH → 0. Reiniciar tras aceptar conserva carta/decisión, no vuelve a robar por reanudar.

Esta variante fue aprobada y está habilitada en partidas normales. La frecuencia sigue siendo un parámetro PROVISIONAL; umbral, robo y resultado están ACCEPTED. V-038–040 comprueban el flujo y su persistencia. La alternativa histórica de mantenerla desactivada no fue elegida.

Se conservan anclas explícitas de las propuestas para no romper los enlaces originales. Las tres fichas fueron aprobadas expresamente el 2026-10-23; la verificación posterior tiene sus propios registros.

## Verificación y arquitectura implementada

Modelos: conservación jugador+rival+apuesta, cap exacto, residuales y mínimos, naturales/PUSH, cuatro rivales/no quinto, extracción única/neto, derrota/nueva run, oferta/aceptación/rechazo/guardado. Integración: pagos/órganos ya guardados antes de animación; bloqueo hasta recogida; continuidad de equipo/cooldown, créditos reales de tienda y reanudación entre procesos. UI: siete recorridos H6-RUN y variantes de cinco tamaños, demo con mazos completos conocidos fuera de F5. Evidencias anteriores se reutilizan cuando el código permanece intacto; suites afectadas se repiten.

Estado de ejecución: configuración, economía, flujo, oferta, controlador, UI y demo implementados/verificados V-037–040. Recorridos y capturas reales en [H6_REVIEW.md](H6_REVIEW.md). Aceptación de entrega y cierre pendientes; no declarar H6 COMPLETED.

### Responsabilidades

- `RunCasinoConfig`/`RunDealerDefinition`/`RunBlackjackRules`: recursos validados. `copy_configuration()` congela también los recursos externos de reglas; editar el recurso no cambia una run en curso.
- `RunEconomy`: reserva del rival, mínimos/residual, apuesta válida, formato de medias fichas y recibo único por mano. El saldo del jugador sigue perteneciendo a `BlackjackEngine`; no existe un segundo saldo paralelo del jugador.
- `RunSession`: recorrido y resultado de run, lista de pérdidas reales, transición posterior a recogida y extracción a `PlayerProfile.credits`. `RunRiskOffer` conserva una evaluación, decisión y RNG independiente por mano.
- `GameController`: valida intenciones, bloquea durante secuencias y guardado, confirma dinero/órganos antes de animar. Tras recoger llama `after_collection`; el token de ronda evita repetir fin de mano. Reintentar escritura guarda el estado ya calculado, no ejecuta de nuevo premios o compras.
- `RunPanel`/`TableUI`: inicio, introducción, elección, riesgo y recibo industrial. Muestra total público en la oferta, estimación centralizada, reserva real, residual obligatorio y aviso de beneficio limitado. `TablePresentation` añade display físico de reserva y `DealerVisual` aplica variantes sobre el crupier H5.
- `RunSaveCodec` + `SaveCodec`: snapshot v3 validado de perfil/sesión/run, config congelada, recibos, índices, fases, RNG y ofertas. Conservación de capital y coherencia entre fase/mano/órgano validadas antes de restaurar. Solo referencias de recursos locales conocidas; no se cargan rutas arbitrarias desde JSON. `SaveStore` mantiene su escritura atómica y checksum.

### Estados y guardado

`LOBBY → INTRO → PLAYING`; manos ordinarias vuelven a apuestas después de recoger. Reserva cero: `DECISION` para rivales 1–3, `COMPLETED` con extracción automática para jefe 4. `CONTINUAR → INTRO` conserva fichas/mazo, renueva reserva y libera cooldown; `EXTRAER → EXTRACTED`. Falta del mínimo aplicable produce `LOST`, incluso al continuar después de una victoria residual si el siguiente mínimo ya no es financiable. Los tres estados terminales conservan recibo, permiten taller/nueva run y rechazan apuestas. `LEGACY` restaura mesas v1/v2 sin atribuirles economía nueva.

Se guarda al terminar cada operación aceptada, antes de representar su animación; reabrir puede repetir presentación pendiente, nunca liquidación. La decisión ×2 y su robo obligatorio son una operación síncrona: el snapshot contiene ambos o ninguno. El fin de run, créditos y pérdidas se confirman juntos. Copia `.v1-<sha256>.bak` o `.v2-<sha256>.bak` antes de migrar; sin conversión de fichas heredadas. Fallar lectura/escritura conserva archivo y muestra recuperación explícita.

### Ajustar balance sin cambiar código

Editar `resources/runs/casino_01.tres` para capital, mínimo/máximo/paso, razón de conversión, frecuencia ×2 y cuatro definiciones ordenadas. Valores monetarios del recurso son fichas enteras; el runtime usa dos unidades por ficha. Mantener `provisional_balance = true` mientras no se apruebe balance definitivo. El validador rechaza reservas no crecientes, capital inicial bajo mínimo y parámetros inválidos. Nueva run toma una copia de la configuración; una guardada reanuda la suya. No habilitar reglas distintas de S17/3:2 ni nuevas condiciones sin aprobación.

### Alcance y límites

Sin plugins, autoloads, renderer nuevo, otras habilidades ni casinos. Cuatro variantes reutilizan anatomía, animación y materiales H5; no equivalen a cuatro personajes finales independientes. Pruebas Windows headless y D3D12; eventos táctiles simulados en regresión, sin móvil físico. Demo exclusivamente F6/debug con perfiles `.godot/h6-review`; F5 no ofrece controles DEV. Balance definitivo, progresión/recompensas H11 y rendimiento móvil H12 permanecen futuros según D-058.

## Historial de alcance D-062 y cierre posterior

D-062 suspendió el prototipo H7 y restituyó F5 a casino_table para revisar H6 (V-045). APP-020/D-063 aceptó después H6 y D-064 autorizó H7. F5 ahora WorldHub; la demo H6 conserva su contrato y fuentes económicas intactas. [Auditoría histórica previa al cierre](H6_PRE_CLOSURE.md), [arquitectura H7 actual](H7_PLAN.md).

