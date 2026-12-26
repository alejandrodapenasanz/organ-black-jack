# H8 — Encounter Engine completo

Alcance D-066 ampliado por D-067. H8-T13–18 implementan presión aprobada, cola, condiciones, fases, habilidades y ofertas sobre BlackjackEngine/RunEconomy/RunSession. H0–H8 cerrados; H8 aceptado por APP-023/D-068. H9 se autorizó después por D-069 y cerró APP-027/D-073; H10 tiene su entrega en [Casino01](milestones/H10_CASINO_01.md). Este documento conserva la entrega H8; la extensión vigente está en [arquitectura H9](architecture/encounter-families.md) y esquema8. Estado operativo y evidencia final en PROJECT_STATUS y VALIDATION; no queda aprobación pendiente para este cierre.

## Arquitectura actual

RunSession posee un EncounterController por rival y consume su resultado normalizado. BlackjackEngine/RunEconomy liquidan la mano una vez; OrganWagerSystem resuelve el órgano real. El encuentro registra hechos públicos confirmados, racha y presión. Las animaciones no pagan ni roban cartas.

La cola procesa los cruces después del resultado y la recogida, revalida candidatos y aplica lotes atómicos. Las ofertas suspenden el siguiente reparto hasta decidir; sus consecuencias se confirman antes de arbitrar una transición por resolución. Los hechos puntuales se conservan durante esa decisión y caducan al terminar. Los avisos bloquean la siguiente apuesta; reconocer un aviso descubre el umbral, sin repetir el efecto lógico.

Presión0–100 universal: victoria10/natural ganador20; segunda victoria consecutiva+5, tercera y siguientes+10; derrota−10 reinicia racha; PUSH0 conserva. No presión por apostar órganos/fichas/créditos. Valor100 no termina universalmente el encuentro. Los umbrales y efectos concretos pertenecen a cada definición.

Fases/habilidades/ofertas son listas finitas sin máximo mecánico. Prioridad descendente y orden de configuración desempatan; presión ordena antes por valor de umbral. Retornos de fase explícitos, habilidades temporales/permanentes, ofertas opcionales/repetibles/caducables y PUSH decisivo sin objetivo resuelto por defecto. El contrato de insolvencia distingue apostar sin fondos de una acción alternativa legítima.

## Componentes y configuración

| Área | Código / contrato |
| --- | --- |
| Reglas y hechos | EncounterDefinition, EncounterObjective/BankruptcyObjective, EncounterEvent, HandTransaction |
| Presión y cola | PressureProfile/System, PressureThreshold, EncounterRuleQueue |
| Condiciones/efectos | EncounterCondition, EncounterEffect, EncounterEffectState; no scripts ejecutables desde JSON |
| Fases | EncounterPhase/Transition, PhaseController; token único por mano y retornos explícitos |
| Habilidades | EncounterAbilityDefinition/Ability/AbilitySet; estado único por ID, conflictos/caducidad |
| Ofertas | EncounterOfferDefinition/Offer/OfferSet; depósitos en perfil, mismo blackjack y resultado único |
| Persistencia | SaveCodec7, RunSaveCodec, EncounterSaveCodec; migración1–6 con copia, sin ejecutar efectos al cargar |
| UI | EncounterHUD/PressureBar/EncounterNotice/EncounterOfferPanel y TableUI; GameController coordina guardado y presentación |

[Esquema detallado](architecture/encounter-config-schema.md), [orden de resolución](architecture/encounter-engine.md), [presión](game-design/pressure-system.md), [fases/habilidades](game-design/dealer-phases-and-abilities.md), [ofertas](game-design/special-offers-and-decisive-hands.md), [matriz de pruebas](testing/H8_TEST_PLAN.md).

Producción conserva los cuatro rivales BANKRUPTCY, balance H6 y ×2 aprobado; incorpora presión/barra sin inventar habilidades, umbrales ni recompensas finales de rivales. `tests/encounter_review.gd::expanded_config` es la configuración completa aislada: escenario2, jugador100, reservas100/200/300/400, apuesta10–100 paso10, sin ×2 aleatorio; reglas10/30, retorno explícito y dos habilidades/ofertas de ensayo. No se concede dinero real del perfil normal.

## Persistencia y presentación

Version7 exige cola, rachas, conjuntos, hechos de resolución, cursor de avisos, efectos y tokens. v5/v6 siguen migrándose; la mano activa aún recibe su futura presión una vez, pero no se reconstruyen beneficios ni rachas históricas inexistentes. Las ofertas canceladas del prototipo conservan su cierre. Identificadores StringName se serializan como String. v1–4 mantienen contratos anteriores, con copia antes del primer guardado actualizado.

La barra se sitúa en una franja propia inmediatamente sobre el crupier: no tapa cara, cartas ni monitores. Muestra valor exacto, delta de la mano durante resultado y marcas ya descubiertas. Los avisos son texto industrial secuencial y acelerable mediante SEGUIR; reducir movimiento hace instantánea la barra y conserva texto/delta sin destellos. No se cambia renderer, escena3D, arte H5 ni animaciones de reparto/órganos.

## Alcance y límites

Solo BANKRUPTCY tiene objetivo/restaurador de producción; los objetivos sintéticos son pruebas del contrato, no modos nuevos. H9 añadirá sus familias con reglas autorizadas. El Collar usará60segundos reales incluyendo animaciones; aquí no se implementa reloj, interrupción, autorreparto ni abandono.4–8/8–12manos siguen siendo metas de diseño, no condiciones automáticas.

Sin plugins externos, otro inventario, otro mazo ni segunda economía. Sin móvil físico probado. El contenido/precios/habilidades específicos Q-H8-03 siguen OPEN para hitos posteriores; fórmula y contratos generales Q-H8-02 ya están resueltos por D-067.

## Trazabilidad de la primera entrega

T07–11 y V-051–056 acreditan el prototipo anterior: presión manual DEV, fases acíclicas y módulos singulares. APP-022 recibió CHANGES_REQUESTED. D-067 sustituye esas limitaciones; no se borra aquella evidencia ni se presenta como validación de la ampliación. T13–18/V-057 en adelante documentan la implementación actual. Los IDs de tareas se conservan; T12 concluyó con la aceptación APP-023/D-068 y la auditoría de cierre V-065.

## Archivos de esta ampliación

Comparación con la entrega V-056, no con el único commit H1; se conservan los cambios anteriores del proyecto. Los UID nuevos acompañan a sus scripts, sin regenerar los anteriores.

### Modificados

- `ART_DIRECTION.md`
- `CHANGELOG.md`
- `DECISIONS.md`
- `GAME_DESIGN.md`
- `PROJECT_STATUS.md`
- `README.md`
- `ROADMAP.md`
- `docs/APPROVALS.md`
- `docs/ENCOUNTERS_PLAN.md`
- `docs/H6_PLAN.md`
- `docs/H6_PRE_CLOSURE.md`
- `docs/H6_REVIEW.md`
- `docs/H8_PLAN.md`
- `docs/H8_REVIEW.md`
- `docs/ROADMAP_MIGRATION.md`
- `docs/VALIDATION.md`
- `scripts/encounters/encounter_ability.gd`
- `scripts/encounters/encounter_ability_definition.gd`
- `scripts/encounters/encounter_controller.gd`
- `scripts/encounters/encounter_definition.gd`
- `scripts/encounters/encounter_objective.gd`
- `scripts/encounters/encounter_offer.gd`
- `scripts/encounters/encounter_offer_definition.gd`
- `scripts/encounters/encounter_phase.gd`
- `scripts/encounters/encounter_save_codec.gd`
- `scripts/encounters/phase_controller.gd`
- `scripts/encounters/pressure_profile.gd`
- `scripts/encounters/pressure_system.gd`
- `scripts/runs/run_save_codec.gd`
- `scripts/runs/run_session.gd`
- `scripts/systems/game_controller.gd`
- `scripts/systems/save_codec.gd`
- `scripts/ui/encounter_hud.gd`
- `scripts/ui/encounter_offer_panel.gd`
- `scripts/ui/table_ui.gd`
- `tests/check_encounter_process.gd`
- `tests/check_encounter_recovery.gd`
- `tests/check_encounter_review.gd`
- `tests/check_h6_entry.gd`
- `tests/encounter_review.gd`
- `tests/fixtures/run_fixtures.gd`
- `tests/run_offer_tests.gd`
- `tests/run_phase_tests.gd`
- `tests/run_pressure_tests.gd`

### Creados

- `docs/architecture/encounter-config-schema.md`
- `docs/architecture/encounter-engine.md`
- `docs/game-design/dealer-phases-and-abilities.md`
- `docs/game-design/pressure-system.md`
- `docs/game-design/special-offers-and-decisive-hands.md`
- `docs/testing/H8_TEST_PLAN.md`
- `scripts/encounters/encounter_ability_set.gd`
- `scripts/encounters/encounter_condition.gd`
- `scripts/encounters/encounter_effect.gd`
- `scripts/encounters/encounter_effect_state.gd`
- `scripts/encounters/encounter_offer_set.gd`
- `scripts/encounters/encounter_rule_queue.gd`
- `scripts/encounters/encounter_transition.gd`
- `scripts/encounters/pressure_threshold.gd`
- `scripts/ui/encounter_notice.gd`
- `scripts/ui/pressure_bar.gd`
- `tests/check_pressure_presentation.gd`
- `tests/run_ability_set_tests.gd`
- `tests/run_encounter_queue_tests.gd`
- `tests/run_h8_integrity_tests.gd`
- `tests/run_pipeline_rules_tests.gd`
- `tests/run_pressure_rules_tests.gd`
- `tests/run_transition_rules_tests.gd`
