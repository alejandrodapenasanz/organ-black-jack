# H8 — Revisión de la ampliación D-067

**H8 COMPLETED; APP-023 APPROVED/D-068.** Entrega aceptada y cerrada el2026-10-26. Esta guía conserva los recorridos reproducibles; no requiere otra confirmación. H9 sin iniciar. Usa perfiles aislados, nunca el perfil personal. [Arquitectura](H8_PLAN.md), [esquema](architecture/encounter-config-schema.md), [matriz automática](testing/H8_TEST_PLAN.md) y [evidencia](VALIDATION.md).

Evidencia final V-063/064: **11419 comprobaciones headless y405 renderizadas,0 fallos finales**, importación y auditoría satisfactorias. Cinco ventanas, cinco procesos de continuidad y11 PNG. Sin dispositivo móvil físico. [APP-023](APPROVALS.md#app-023--ampliación-del-encounter-engine-y-cierre-de-h8).

## Abrir la entrega actual

1. Abrir `C:/dev/organ-black-jack/tests/encounter_review.tscn` en Godot4.7.2.
2. Seleccionar **EncounterReview → Scenario2: H8 completo - presión y ofertas**. Dejar **Resume Saved desmarcado** y pulsar **F6**.
3. Empezar con presión0,100fichas y crupier con100. No hay marcas descubiertas. La barra está encima del crupier y deja visibles rostro/monitores.
4. **DEV** abre las herramientas; **CERRAR DEV** vuelve a la mesa. Las cifras/efectos de este escenario son ensayos aislados, no balance definitivo.
5. **F8 → Resume Saved marcado → F6** continúa el mismo caso. Desmarcar recrea solo `.godot/h8-review/case-2.json`. Scenario0 conserva mapa/balance normal; Scenario1 conserva el laboratorio anterior.

## Recorridos actuales

| ID | Pasos | Esperado |
| --- | --- | --- |
| H8X-01 | Caso2 nuevo; comprobar barra. DEV → PREPARAR WIN → REPARTIR. | Natural ganador: presión20, delta+20 durante resultado; cartas se retiran antes del aviso. Se descubre10; saldo115, sin otro pago. |
| H8X-02 | Repetir PREPARAR WIN → REPARTIR. | Segundo natural: +25, presión45, saldo130. Aviso de30 y fase Diagnóstico; dos habilidades activas. No transición encadenada. |
| H8X-03 | DEV → PREPARAR PUSH → REPARTIR → PLANTARSE. | Presión45, racha conservada; aparece ENSAYO PRIORITARIO, sin nueva mano. RECHAZAR muestra SEGUNDO ENSAYO, sin coste. |
| H8X-04 | ACEPTAR segundo ensayo, pulsar de nuevo; preparar PUSH → REPARTIR → PLANTARSE. | Reserva1 una vez, disponibles2. PUSH devuelve: disponibles3/reserva0, objetivo decisivo sin resolver, apuestas normales disponibles; nunca reparto automático. |
| H8X-05 | Caso2 nuevo; repetir hasta oferta. ACEPTAR → PREPARAR WIN o LOSE → REPARTIR. | Natural WIN devuelve reserva+bonus: ensayo4. LOSE deja2; no toca créditos permanentes. Reabrir no vuelve a liquidar. |
| H8X-06 | Tras H8X-03 rechazar ambas ofertas. DEV → PRESIÓN−20 dos veces y PREPARAR PUSH → REPARTIR → PLANTARSE. | Presión5 y retorno explícito a Observación. La habilidad temporal de esa fase se desactiva; la permanente continúa. No se restauran recursos. |
| H8X-07 | Desde H8X-06 subir+20 dos veces; preparar PUSH y resolver. | Umbral30 vuelve a reaccionar;10 no vuelve a ejecutarse. Solo una marca por valor descubierto. Un final definitivo cancela pendientes. |
| H8X-08 | AJUSTES → REDUCIR MOVIMIENTO. Cambiar presión y jugar una mano. | Barra inmediata, texto/delta conservados, sin destellos ni sacudidas añadidas. SEGUIR acelera avisos; no cambia dinero ni resultado. |
| H8X-09 | F8 y reanudar con oferta visible, tras aceptar y durante turno. | Misma oferta/depósito/cartas/mazo/equipo. No se elige órgano ni reparte automáticamente. Un aviso pendiente puede volver a mostrarse sin repetir efectos. |
| H8X-10 | Caso0 nuevo → Casino01; preparar WIN con DEV y repartir, CONTINUAR tras rivales1–3. | Flujo normal100→140→200→300→450; final175créditos, regreso al mapa, tienda ojo75 deja100. Presión se reinicia por rival. |
| H8X-11 | Caso2 nuevo: apostar ojo antes o después de repartir, consultar manualmente; probar WIN/LOSE/PUSH. | Carta real sin consumo, riesgos/cooldown/pérdida aprobados; no presión extra por órgano. Taller/equipo siguen usando inventario real. |
| H8X-12 | Redimensionar360×640,390×844,450×800,768×1024 y1280×720; abrir oferta y avisos. | Barra/acciones legibles, cara y cartas visibles; ratón/tacto conservan controles. Dispositivo físico no verificado por el agente. |

El juego normal no configura aún las habilidades/ofertas definitivas del Casino01. Los casos de créditos reales, apuesta fija, efectos reversibles y solvencia alternativa se comprueban con las suites de modelos declaradas en la matriz; no se inventan nuevos contenidos de producción para mostrarlos.

## Evidencia visual real

- [Mesa y presión](../.godot/h8x-pressure-initial.png), [delta durante resultado](../.godot/h8x-pressure-result.png), [aviso tras recogida](../.godot/h8x-pressure-notice.png).
- [Fase y dos habilidades](../.godot/h8x-pressure-phase-reduced.png), [oferta prioritaria](../.godot/h8x-offers-priority.png), [segunda oferta](../.godot/h8x-offers-second.png).
- [360×640](../.godot/h8x-pressure-360x640.png), [390×844](../.godot/h8x-pressure-390x844.png), [450×800](../.godot/h8x-pressure-450x800.png), [768×1024](../.godot/h8x-pressure-768x1024.png), [1280×720](../.godot/h8x-pressure-1280x720.png).

Son capturas del viewport real de Godot. Permanecen como evidencia temporal en `.godot/`, fuera de Git. No se generan imágenes conceptuales. La estética/renderer H5 se conserva; no hay contenido H9/H10 ni pruebas en móvil físico. La aceptación del propietario está registrada en APP-023/D-068, separada de las comprobaciones ejecutadas por el agente.

## Historial de revisión V-056 — sustituido por D-067

Lo siguiente conserva la solicitud APP-022 y sus recorridos anteriores. Sus limitaciones de presión manual/módulos singulares no describen la entrega actual y sus cifras no se suman a las pruebas nuevas.

# H8 — Revisión del Encounter Engine

**Estado histórico al recibir D-067 (sustituido por la entrega actual):** el propietario solicita completar P/F/H/M/E/G antes del cierre. H8 IN_PROGRESS; APP-022 CHANGES_REQUESTED. El contenido inferior registra la entrega anterior V-056, no acredita la ampliación. Nuevos contratos y seguimiento T13–18 en PROJECT_STATUS/ROADMAP.


Entrega técnica verificada, pendiente de aceptación APP-022. H9 no iniciado. [Arquitectura y configuración](H8_PLAN.md), [pruebas V-056](VALIDATION.md#v-056--h8-f-integración-regresión-y-revisión).

## Abrir la revisión

1. Abrir `C:/dev/organ-black-jack/tests/encounter_review.tscn` en Godot4.7.2.
2. Seleccionar **EncounterReview → Scenario**: **0 Mapa y bancarrota** conserva el balance normal; **1 Laboratorio DEV de encuentros** empieza directamente en una mesa aislada.
3. Dejar **Resume Saved desmarcado** y pulsar **F6**. **F8** detiene. Para continuar exactamente ese caso, marcar **Resume Saved** antes de F6. Desmarcarlo recrea únicamente el perfil de prueba.
4. **DEV** abre las herramientas. **CERRAR DEV** devuelve la vista de la mesa. **ESTADO Y EVENTOS** muestra estado, secuencia y umbrales; la salida de Godot contiene el snapshot completo del encuentro, sin red.

Los perfiles están en `.godot/h8-review/case-0.json` y `case-1.json`; nunca se utiliza el perfil personal. F5 mantiene mapa/casino normales y carece de herramientas H8 DEV. La demo requiere build debug y una ruta `.godot/`.

Laboratorio PROVISIONAL: jugador10 fichas, primera reserva2, apuesta mínima1, presión0–100, umbrales30/70. Fase2 requiere30. Diagnóstico: coste10 de presión, duración2 manos confirmadas, cooldown1 mano; solo informa visualmente. Oferta: tres marcadores de ensayo, reserva1, victoria devuelve1+bonus1, derrota consume1, PUSH devuelve1. Estos marcadores no son fichas ni créditos y no se convierten en nada. Una oferta por rival, tampoco reaparece tras rechazar/cancelar. La fórmula automática de presión sigue desactivada en Casino01.

## Diez recorridos

| ID | Acciones exactas | Resultado esperado / fallo reconocible |
| --- | --- | --- |
| H8-01 | Caso0 → Casino01 → INICIAR RUN. DEV → PREPARAR WIN → REPARTIR. | BANKRUPTCY muestra reserva real; primer rival termina en decisión, jugador140. No quinto rival ni mano después de victoria. Un clic repetido no paga de nuevo. |
| H8-02 | Caso1 nuevo → DEV → PRESIÓN +20 dos veces → CERRAR DEV. Luego −20 y CONSUMIR10. | Dial40→20→10, fichas10/créditos0 intactos. Consumo superior al disponible se rechaza sin cambio. |
| H8-03 | Caso1 nuevo → +20 dos veces; ESTADO Y EVENTOS. Bajar40 y subir40. Después subir hasta80. | Umbral30 una vez; oscilación no lo repite; al80 aparece70 una vez. Secuencia contiene PRESSURE_THRESHOLD. Reanudar conserva ambos sin eventos nuevos. |
| H8-04 | Caso1 nuevo → FASE2 antes de presión30; luego +20 dos veces → FASE2. | Primer intento no cambia nada. Segundo muestra Diagnóstico DEV; evento PHASE_CHANGED único. Otro intento no crea fase ni vuelve atrás. |
| H8-05 | Desde H8-04 → DIAGNÓSTICO → CERRAR DEV. Repetir activación; luego DESACTIVAR. | Presión40→30 una vez; texto verde ACTIVO2MANOS. Repetir no cobra. Desactivar entra cooldown1; una mano PUSH completa lo libera. Sin desactivar, dos manos lo agotan. El final de encuentro limpia el efecto. |
| H8-06 | Caso1 nuevo → +20 dos veces → FASE2 → OFERTA DEV. Leer condiciones → ACEPTAR. DEV → PREPARAR WIN → REPARTIR. | Antes de aceptar, nada reservado. Después: disponibles2/reserva1 y BETTING; solo Repartir da cartas. WIN/natural deja ensayo4/reserva0; pago normal independiente. Repetir desde caso nuevo con PREPARAR LOSE deja ensayo2 y PUSH deja3. Si aparece RIESGO×2 al hacer PUSH, RECHAZAR y PLANTARSE. |
| H8-07 | Caso1 nuevo, preparar oferta como H8-06 → RECHAZAR. Alternativa: aceptar y DEV → CANCELAR OFERTA ANTES DE REPARTIR. | Rechazo conserva3 y permite blackjack. Cancelación devuelve la reserva una vez. No nueva oferta ese rival. Tras repartir, cancelar no hace nada. |
| H8-08 | Caso1 nuevo → apostar ojo opcionalmente → DEV PREPARAR LOSE → REPARTIR. Revisar taller. Repetir caso nuevo con WIN y PUSH. | Solo el órgano realmente comprometido se pierde; victoria conserva/cooldown, PUSH50/50 aprobado. No consultar no evita pérdida. No regalar ojos al reanudar. Oferta DEV sin selección manual nunca apuesta un órgano. |
| H8-09 | Caso0 nuevo → casino. Repetir DEV PREPARAR WIN → REPARTIR, CONTINUAR tras cada rival1–3. | Saldos al vencer:140/200/300/450; final175 créditos. Reserva/fichas no negativas; cooldown se libera al siguiente rival; solo cuatro rivales. H6×2 sigue separado de ofertas DEV. |
| H8-10 | Tras H8-09 → VOLVER AL MAPA → Taller → tienda → elegir ojo → confirmar75. F8 → Resume Saved → F6. | Mapa, créditos100, compra persistente y sin segunda extracción. Sin run nueva automática. Taller/cuerpo/tienda y selección de casino siguen siendo los reales. |

Para probar continuidad en los puntos críticos, usar F8/Resume Saved/F6 con oferta visible, después de aceptar, durante turno libre y tras resolver. Deben conservarse cartas, recursos, umbrales, fase, habilidad y eventos. Nunca debe repartirse o liquidarse una segunda vez por abrir el juego.

La aceptación manual de estos recorridos corresponde al propietario. El agente ejecutó pruebas automatizadas y revisó capturas reales; no se atribuye al propietario ninguna revisión todavía.

## Cobertura de los 46 criterios automáticos

| Criterios del encargo | Comprobación ejecutada |
| --- | --- |
| 1 BANKRUPTCY;2 progreso;3 victoria única;4 derrota única;5 bloqueo terminal;6 entrega a run | run_encounter_tests, check_runs y check_world_review. Objetivo sintético solo en test demuestra independencia de saldo, sin implementar modo nuevo. |
| 7 aumentar;8 reducir;9 consumir;10 límites;11 umbral;12 no duplicación;13 reset | run_pressure_tests y check_encounter_review; guardado/reanudación y corrupción también check_encounter_recovery. |
| 14 fase inicial;15 transición válida;16 inválida;17 sin ciclos;18 eventos únicos | run_phase_tests, validación de definición y fase guardada; cola ordena eventos derivados. |
| 19 habilidad válida;20 inválida;21 restricción por fase;22 desactivar;23 limpiar | run_phase_tests y check_encounter_review; duración/cooldown por mano confirmada, duplicados y cierre. |
| 24 oferta disponible;25 no disponible;26 aceptar;27 rechazar;28 cancelar;29 recursos;30 resolución única | run_offer_tests, check_encounter_review y cinco procesos check_encounter_process. WIN/natural, LOSE y PUSH; corrupción de recompensa rechazada. |
| 31 no negativos;32 pago único;33 órgano único;34 PUSH;35 natural;36 cooldown;37 lógica antes de animación | run_tests, run_economy_tests, run_organ_tests, check_organs, check_resolution, run_encounter_tests y run_run_save_tests. |
| 38 inicioCasino;39 cuatro rivales;40 fichas;41 extracción;42 derrota;43 mapa;44 órganos persistentes;45 créditos;46 regresiónH6/H7 | check_world_hub/review/navigation/recovery, check_runs/run_review/run_recovery/h6_entry; suites de inventario, tienda, guardado y WorldModel. Final450→175créditos→compra75→100 verificado. |

## Evidencia real disponible

Capturas de Godot, no imágenes conceptuales; temporales excluidos de Git:

- [Presión y mesa390×844](../.godot/h8-pressure-390.png), [450×800](../.godot/h8-pressure-450.png).
- [Fase y diagnóstico activo](../.godot/h8-phase-ability.png).
- [Oferta360×640](../.godot/h8-offer-360x640.png), [390×844](../.godot/h8-offer-390x844.png), [450×800](../.godot/h8-offer-450x800.png), [600×960](../.godot/h8-offer-600x960.png), [720×1280](../.godot/h8-offer-720x1280.png).
- [PUSH decisivo recogido](../.godot/h8-decisive-push-collected.png).
- Regresión capturada de nuevo en H8: [cuatro rivales/final](../.godot/h7-review-boss-result.png), [mapa con créditos](../.godot/h7-review-map-earned-credits.png), [compra real](../.godot/h7-review-shop-earned-credits.png). El prefijo del archivo conserva la suite H7 que produjo la captura.

V-056:11216 comprobaciones headless y364 renderizadas, sin fallos finales. Nueve PNG propios H8, más capturas de regresión. Windows/Godot4.7.2/Mobile-D3D12/RTX4050. Se revisaron encuadre, dial, fase, términos/botones, mesa vacía, recibo y compra. Sin dispositivo móvil físico ni nueva prueba de sonido; no se afirma rendimiento móvil.

## Límites y entrega

No bugs técnicos bloqueantes conocidos. Pendientes: tu aceptación APP-022 y decisiones futuras de fórmulas/umbrales/reacciones, habilidades y costes/consecuencias definitivas Q-H8-02/03. El laboratorio demuestra infraestructura; no convierte sus valores ni la habilidad visual en contenido final de Casino01. Solo BANKRUPTCY funciona en producción. El Collar, su temporizador, abandono y otros modos siguen sin implementar, H9 NOT_STARTED.

La transacción distingue estados de mano y registra el recibo ya aplicado. La cancelación de mano existe como contrato probado de registro, sin botón de abandono ni política económica de reversión; H9 deberá incorporar su política aprobada al punto de confirmación síncrono del motor. La cancelación de **oferta antes de repartir** sí está implementada y devuelve únicamente marcadores DEV.

Archivos nuevos: `scripts/encounters/` (objetivos/configuración/controlador/eventos/transacción/presión/fases/habilidad/oferta/codec), HUD/dial/modal en `scripts/ui/`; `tests/encounter_review.*`, suites de modelo, UI, recuperación y procesos. Adaptados `scripts/runs/{run_session,run_dealer_definition,run_casino_config,run_risk_offer,run_save_codec}.gd`, `scripts/organs/organ_wager_system.gd`, `scripts/systems/{game_controller,save_codec}.gd`, `scripts/world/world_hub.gd`, `scripts/ui/table_ui.gd` y `tests/check_h6_entry.gd`. En BlackjackEngine solo cambia el comentario que distingue solvencia de objetivo; pagos/mazo/arte intactos respecto al inicio H8.

Seguimiento actualizado en PROJECT_STATUS/ROADMAP/DECISIONS/GAME_DESIGN/CHANGELOG/README/VALIDATION/APPROVALS, con ajustes de encabezados vigentes en planes anteriores. Sin commit, remote, push ni publicación. Se recomienda un commit local tras aceptar la entrega, sujeto a autorización.
