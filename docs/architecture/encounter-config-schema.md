# Esquema del Encounter Engine

Definiciones Godot Resource y snapshots JSON validados; no scripts, rutas ejecutables ni tipos arbitrarios cargados desde un guardado. El contrato de encuentros H9 usa esquema8; SaveCodec.VERSION ahora es9 para el contenido H10. [Campos de Casino01 y compatibilidad](casino-01-run-flow.md). Versiones1–7 conservan sus contratos y migran sin inventar progreso familiar; un objetivo nuevo etiquetado v7 se rechaza. Lobby y mesa heredada sin encuentro mantienen sus versiones anteriores. La copia previa se conserva antes de escribir la versión nueva.

| Recurso | Campos principales y contrato |
| --- | --- |
| EncounterDefinition | Identidad/perfil normal o DEV, objetivo, PressureProfile, fases inicial+resto, transiciones, habilidades y ofertas. IDs únicos y referencias válidas. Los campos singulares ability/offer permiten importar el prototipo; se normalizan al mismo conjunto real. |
| PressureProfile | Fórmula P1_P6, enabled por defecto, inicial0 y límites0–100, reglas PressureThreshold. thresholds enteros heredados se adaptan a avisos identificados. event_deltas arbitrarios se rechazan. |
| PressureThreshold | ID, valor1–100, prioridad, repeatable, reversible, condition, effects y exit_effects. Un reversible exige salida declarada; cancelar candidato no lo consume. |
| EncounterCondition | ALL/ANY/NOT/COMPARE/EVENT. Comparadores eq/ne/ge/le/gt/lt; campos pressure, streak, hands, credits, organs, equipped, player_chips, reserve, phase, outcome, flag. Fichas en medias fichas enteras. Eventos con nombre de EncounterEvent.Kind y vida de la resolución. |
| EncounterTransition | ID, origen, destino, prioridad, condición, requires_request y presentación. Retornos explícitos permitidos; máximo una confirmación por resolución. |
| EncounterPhase | ID/nombre y efectos de entrada/salida. next_id/required_pressure importan el enlace manual antiguo; no prohíben retornos ni imponen ocho fases. |
| EncounterAbilityDefinition | ID/nombre/descripción, fases, prioridad/grupo de conflicto, condiciones/validez, automatic, repeatable, permanent, coste de presión, duración/cooldown, efectos/salida. Reglas temporales duraderas declaran limpieza; los efectos puntuales no se revierten implícitamente. |
| EncounterOfferDefinition | ID/nombre/descripción/fase, condiciones/validez, prioridad/caducidad/repetición/opcional, moneda/coste/bonus, decisive, apuesta de blackjack opcional, efectos por decisión y resultado. PUSH no resuelve objetivo por defecto. |
| EncounterEffect | ANNOUNCE, PRESSURE, REQUEST_PHASE, ACTIVATE_ABILITY, DEACTIVATE_ABILITY, OPEN_OFFER, SET_FLAG, ECONOMIC_MODIFIER, FINISH_ENCOUNTER, OBJECTIVE_MODIFIER. Incluye mensaje visible. Referencias por ID; modificador ordinario1/2, cierre VICTORY/DEFEAT. Modificador familiar solo admite el target de su estrategia. No comandos de robo oculto ni reposición de órganos. |

Los arrays son finitos pero no tienen un máximo fijo de gameplay. Prioridad numérica mayor gana; orden de declaración desempata. Las reglas de presión se ordenan primero por valor ascendente. El límite de una ejecución de cada dirección de cruce por resolución y el token de activación por habilidad evitan feedback recursivo. Una condición persistente se reevalúa en otra mano; un evento puntual no se arrastra a la siguiente.

## Estado mutable v7

- Encuentro: identidad, estado/resultado, ledger de mano, objetivo, contadores/eventos públicos, presión/racha/delta, fase/token de transición, conjuntos de habilidades/ofertas, cola y efectos declarativos pendientes.
- Cola: estados por ID, candidatos, candidato emitido, ejecuciones confirmadas, valores descubiertos, resolución y serial. Solo el reconocimiento de presentación descubre una marca. Los registros consumidos y presentados son distintos.
- Ofertas: estado/ID, depósitos, contadores de aceptación/rechazo/WIN/LOSE/PUSH/devolución, caducidad, mano real y consecuencias pendientes. Créditos pertenecen al perfil; el snapshot no crea otra cartera. Se rechazan dos ofertas activas simultáneas.
- Presentación: cursor de avisos e índice de aviso→token de umbral. Cargar un aviso pendiente puede volver a mostrar su texto, pero no vuelve a ejecutar sus efectos. Ocultar o acelerar presentación no paga.
- Reglas de encuentro: indicadores públicos, modificador de futura mano, solicitudes y mensajes. `hand_modifier` congela el valor de la mano confirmada; naturales y ×2 H6 respetan el liquidador existente.
- Run: reserva actual y reservas no reclamadas de rivales anteriores. La conservación incluye ese registro; no se transforman en fondos del jugador al continuar.

El decoder construye modelos aislados, valida identidades/valores/recibos/estado cruzado y solo entonces sustituye la sesión. No emite eventos ni liquida al cargar. Los StringName se codifican como String para que decode directo y JSON tengan el mismo contrato. v7 exige los campos completos; no admite omitir la cola, racha, avisos o conjuntos para reiniciar un efecto.

## Configuración familiar v8

`EncounterDefinition.snapshot().family` es obligatorio e incluye `id/name`; `objective` conserva el mismo ID como verificación cruzada. Perfil `bankruptcy/development` identifica el contexto normal/DEV, no limita el identificador de familia. Recursos editables equivalen a estos campos; nombres de snapshots se consultan en `configuration/snapshot` de cada clase.

| ID | Campos específicos obligatorios | Progreso persistente |
| --- | --- | --- |
| bankruptcy | Ninguno adicional; economía/configuración de run | Reserva inicial, manos resueltas, último token, terminal |
| forced_wager | target_units; steps[{id,wager_units,allow_raise,organ_id,fallback_units}] | completed[{hand,outcome}], amounts, active{hand,step,wager}, modifier_token |
| price_of_freedom | currency (1 fichas internas,2 créditos), price | current_price, modifier_token, paid enlazado al recibo económico |
| hand_countdown | target_units, initial_hands | remaining, adjustment, modifier_token |
| dismantlement | components[{id,name,type,mandatory,dependencies,offer,unlock,retry_loss,consequences,reward}] | states por ID, extractions{hand,applied,reward_unit}, failed |
| last_organ | critical_id de unidad, decisive_offer | decisive_hand, won_hand, lost_hand; contrato orgánico de mano en sesión |
| collar | duration_ms60000, decision_limit_ms5000, between_hands_ms2000, sudden_wager_units, automatic_bet_policy, initial_balance_policy | mode,remaining_ms,decision_ms,wait_ms,decision_key,decision_fired,paused,first_hand,sudden_hand,final_result,abandoned |

Importes `_units`, metas y apuestas en medias fichas enteras; `price` depende de moneda; milisegundos enteros. No usar valores flotantes monetarios. Los componentes serializan `component_id` como `id`, `component_type` como `type` y `offer_id` como `offer` y `reward_type` como `reward`; el código del recurso es la referencia exacta. Límite defensivo:64 escalones y32 componentes por definición, enteros limitados por RunSaveCodec.LIMIT. No se generan unidades ni habilidades nuevas al restaurar.

`OBJECTIVE_MODIFIER` requiere target `hands`, `price` o `future_wagers` según familia, importe y mensaje. El serial en effects y objetivo debe coincidir. Configuración valida campos/IDs/dependencias/ofertas y efectos; entrada contextual valida crítico/recompensa/precio y muerte súbita financiable. Una apuesta futura puede volverse imposible por pérdidas reales: se aplica derrota o alternativa explícita, no se reescribe el saldo.

Estado nuevo: `economy.family_payments` con token/moneda/antes/después/importe/mano/rival; `economy.cancellations` con mano/apuesta/reserva/rival; `run.introduced_reserves` además de retired_reserves. Se valida conservación entre encuentros. `session.decisive_policy` guarda ID/mano/cooldown de origen; excepción solo en Last Organ, habilidad bloqueada si origen tenía cooldown. No cambiar IDs enum previos: nuevos estados/eventos se añaden al final.

El reloj guardado no se reinicia ni mide tiempo offline. Después del decode silencioso, el controlador confirma abandono Collar si corresponde y persiste antes de interactuar. H3–H8 mantienen reanudación normal. [Arquitectura H9](encounter-families.md), [pruebas](../testing/H9_TEST_PLAN.md).

## Límites de extensión

Las siete familias tienen implementación/factory; producción sigue usando Bankruptcy hasta contenido autorizado H10. El esquema no decide composición de los cuatro crupieres, precios/recompensas definitivos ni órganos futuros. H9 usa `tests/fixtures/family_fixtures.gd` y `tests/family_review.tscn`; H8 conserva su demo de presión/ofertas.

Configuración ejecutable: `tests/encounter_review.gd::expanded_config`, escenario2 aislado. No modifica los cuatro rivales normales ni sus precios/recompensas aprobados. [Diseño de fases](../game-design/dealer-phases-and-abilities.md), [ofertas](../game-design/special-offers-and-decisive-hands.md), [presión](../game-design/pressure-system.md).
