# H9 — Encounter Families

Estado COMPLETED, APP-027/D-073 aceptados el2026-10-29. Fuente original: encargo74d9e215 de2026-10-26/D-069. H8 cerrado APP-023/D-068. H10 autorizado separadamente D-074 y documentado en [Casino01](H10_CASINO_01.md); H11 autorizado posteriormente D-079 y H12 sin iniciar. Los apartados de alcance siguientes describen el encargo H9, que no incluía personajes H10.

## Auditoría inicial conservada (antes de implementar H9)

| Área | Fuente existente | Integración requerida |
| --- | --- | --- |
| Blackjack | scripts/core/blackjack_engine.gd, Hand/Deck | Mantener cartas, S17, naturales y tokens; añadir cancelación sin resultado para Collar. No split/double disponibles. |
| Contabilidad | RunEconomy, RunSession, RunSaveCodec | Medias fichas enteras, retorno limitado por reserva, extracción de beneficio; APP-024 antes de cambiar cobertura. Gastos/pagos especiales con recibos en economía existente. |
| Órganos | OrganWagerSystem/Inventory/Equipment | Una unidad real por mano, pérdida/cooldown/sorteo existentes; cancelación sin sorteo y contrato decisivo Last Organ. |
| Perfil | PlayerProfile/SaveStore/SaveCodec7 | Créditos permanentes separados; migración y copias, no reinicios/regalos. |
| Encuentros | EncounterController/Objective/Definition/SaveCodec | BANKRUPTCY único restaurador actual. Añadir estrategias declarativas y restauradores permitidos, sin clases desde JSON. |
| Eventos | EncounterEvent/HandTransaction/RuleQueue | Puntos de integración tras liquidar órgano/dinero, contadores una vez y terminal antes de colas/fase. |
| Presentación | TableUI/EncounterHUD/OfferPanel/RunPanel, GameController | Extender progreso/acciones y avisos existentes; reloj autoritativo independiente de animación. |
| Pruebas | tests/run_*, check_*, fixtures aislados | V-063/064 vigentes; ampliar por familia y regresión afectada, separar headless/render/móvil. |

Git/H8 inspeccionados: código idéntico al manifiesto de cierre; prompt_continuar.txt contiene un cambio del propietario inspeccionado y preservado, sin tratarlo como cambio propio. Baseline .godot/h9-before.json incluye ese cambio. Mismo único commit y sin remoto. No perfil real de usuario en verificaciones.

## Reglas y tareas autorizadas

| Familia / tarea | Contrato confirmado | Estado de implementación H9 |
| --- | --- | --- |
| Bankruptcy / T01 | Reserva cero después de satisfacer obligaciones; victoria antes de insolvencia. Máximo pago financiable, política APP-024. | Cobertura/aviso implementados;46+1006 headless, V-066. Render verificado V-075. |
| Forced Wager / T03 | Secuencia finita, WIN/LOSS avanzan, PUSH repite; secuencia completa Y meta económica. Requisitos futuros mutables declarados. | Implementado; pruebas incrementales V-068–073. Integración final verificada V-074/075. |
| Price of Freedom / T04 | Moneda/precio explícitos; PAGAR Y SALIR voluntario, pago único/victoria posterior. Capacidad de pagar evita derrota por no poder apostar. | Modelo/guardado/UI implementados,58 headless V-067; render verificado V-075. |
| Hand Countdown / T05 | Mano resuelta incluida PUSH consume; cancelación no. Meta económica gana incluso última mano, luego agotamiento pierde. | Motor/guardado8 y45 headless, V-066. UI/render final verificados V-075. |
| Dismantlement / T06 | INTACT/AVAILABLE/EXTRACTED; dependencias y decisivas, obligatorios para victoria, reintento/PUSH y recompensas declarados. | Implementado; pruebas incrementales V-068–073. Integración final verificada V-074/075. |
| Last Organ / T07 | Unidad crítica del jugador validada; pérdida anticipada derrota, decisiva WIN/LOSS/PUSH según D-069, cancelación conserva. | Implementado; pruebas incrementales V-068–073. Integración final verificada V-074/075. |
| El Collar / T02 |60s reales/5s/2s, igualdad inicial sin tocar créditos persistentes, cancelación/reembolso, muerte súbita, pausa y abandono. | Implementado y probado V-072/073; APP-025 aceptada. Regresión final verificada V-074/075. |

T09: auditoría/contratos/configuración; T08: integración final, documentación, demo y aceptación. IDs anteriores conservados. Los conceptos antiguos de Forced Wager/Last Organ y prototipos de B–F quedan sustituidos por D-069, no por decisión técnica del agente.

## Contrato técnico de implementación

Extender EncounterObjective con configuración validada, inicialización contextual, restricciones/acciones/evaluación/progreso y snapshot mutable. Restaurador explícito por identificador permitido. Cada familia mantiene solo progreso propio; dinero/órganos siguen en RunEconomy/BlackjackEngine/PlayerProfile/OrganInventory. Ofertas y consecuencias utilizan H8.

La familia recibe resultados confirmados una vez, después de economía y órgano. El controlador incluye hechos públicos en la evaluación; no lee cartas futuras ni paga desde señales visuales. Prioridad: liquidar → objetivo/terminal → cola → oferta/decisión → terminal → una fase → presentación → apuesta. Congelar requisito de mano comprometida; modificaciones solo futuras.

Persistencia: registrar configuración familiar y estado/recibos/tokens, validar contra mano/mazo/saldo reales. Aceptar snapshots H8 sin reconstruir progreso ficticio. Nueva versión solo cuando el contrato integrado requiera nuevos campos. El Collar tendrá marcador durable de ejecución/abandono, reloj monotónico e inyección de tiempo para tests; APP-025 decide ciclo móvil/compromisos antes de habilitarlo.

No asignar familias a los cuatro personajes definitivos de producción. Escenas/fixtures aislados con parámetros explícitos demostrarán las siete; las cifras de prueba no fijan balance H10.

## APP-024 — Cobertura económica de Bankruptcy

APPROVED, D-070/APP-024. Se conserva el tope por reserva; las alternativas siguientes son historial de la decisión. H9-T01 e integración de apuestas. D-055/H8 pagan ganancia limitada por reserva: reserva10/apuesta10/natural gana10 (retorno20), anunciado como tope. El nuevo encargo exige cubrir el máximo pago legal antes de aceptar; no especifica si elimina ese tope. Interpretaciones incompatibles:

- Conservar máximo legal limitado por reserva (recomendado para compatibilidad): publicar/verificar tope antes de apostar; residual igual a reserva sigue válido, ×2/natural no generan deuda.
- Sustituir por cobertura íntegra: reserva10 no acepta apuesta10 cuyo natural promete15, ni ×2 no financiable. Exige además decidir el final cuando queda reserva positiva sin apuesta posible; no inventar victoria o devolución.

Pasos/casos revisables: comparar reserva10, apuesta10, natural; reserva3/jugador5/mínimo10, residual3; oferta×2 con reserva menor que2×apuesta. Se espera que la política elegida sea explícita/financiada antes de compromiso, sin cambiar mazo. Responder «APP-024: conservar tope por reserva» o concretar cobertura íntegra y regla residual. D-070 confirma conservar el tope; implementación autorizada.

## APP-025 — Ciclo de vida de El Collar

APPROVED, D-071/APP-025. Propuesta aceptada íntegramente; no repetir esta solicitud. H9-T02. Ya aprobados: pausa real congela, animaciones no, cierre/abandono derrota. Propuesta para concretar casos abiertos Q-H9-02:

- Pausa manual y pasar a segundo plano/perder foco congelan ambos relojes; volver al mismo proceso exige REANUDAR. La pantalla de ajustes por sí sola no pausa el duelo.
- Cerrar o matar el proceso después del primer reparto cuenta como abandono, incluso si estaba pausado: al reabrir, derrota de run sin créditos nuevos. Antes del primer reparto no se ha iniciado el duelo.
- Mano sin resultado al abandonar: liberar compromisos de fichas/órgano sin sorteo, aplicar derrota de run y ninguna extracción. Mano confirmada conserva exactamente su pago/pérdida. No inventar otra pérdida de órgano.

Alternativa: segundo plano también cuenta como abandono; más severo ante llamadas/cambios de aplicación. La política de mano/pausa puede indicarse por separado. Verificar: primer reparto→pausa→reanudar no cambia restante; segundo plano→mismo proceso según política; cierre a mitad de mano→reabrir derrota una sola vez, sin crédito/órgano adicional; cierre tras resultado conserva recibo. Responder «Apruebo APP-025» o indicar cambios. D-071 autoriza esta implementación; no hay decisión pendiente aquí.

## Criterios finales

Las siete familias deben poder configurarse, restaurarse y jugarse con objetivo/progreso visibles; acciones/cancelaciones/terminales únicos, sin bloqueo de run. Pruebas de los casos del apartado15 del encargo y regresión H0–H8; documentación por familia, arquitectura/esquema/matriz, resultados reales y límites. Ninguna prueba ni aceptación se infiere de compilación. Cierre requiere aceptación expresa, AGENTS; no H10.

## Evidencia incremental

V-066–073: las siete estrategias implementadas y probadas incrementalmente. T08 ejecuta regresión final/render y prepara aceptación; no confundir IMPLEMENTED con cierre. [Matriz H9](../testing/H9_TEST_PLAN.md), [revisión](../H9_REVIEW.md), [arquitectura](../architecture/encounter-families.md), [esquema8](../architecture/encounter-config-schema.md).

## Especificaciones y entrega

[Bankruptcy](../game-design/encounters/bankruptcy.md), [Forced Wager](../game-design/encounters/forced-wager.md), [Price of Freedom](../game-design/encounters/price-of-freedom.md), [Hand Countdown](../game-design/encounters/hand-countdown.md), [Dismantlement](../game-design/encounters/dismantlement.md), [Last Organ](../game-design/encounters/last-organ.md), [El Collar](../game-design/encounters/el-collar.md).

APP-026/D-072 resuelve el crítico en cooldown: misma unidad arriesgable solo en la decisiva, sin habilidad; PUSH/cancelación conservan estado previo. No queda decisión de diseño bloqueante para H9. Precio y apuesta especial de ensayo, contenido/recompensas y composición de personajes definitivos pertenecen a H10.

Integración: dinero/órgano confirmados antes de objetivo; victoria antes de insolvencia y efectos posteriores. Configuración/guardado validan tipos, referencias, contabilidad y tokens. Collar cancela trabajo visual por epoch y su devolución no consume un resultado ni rebobina el mazo. Factory cerrado y SaveCodec8 conservan versiones1–7. Producción/arte/renderer/HUD base conservados; demo aislada de las siete familias, sin modificar perfiles reales.

Historial canónico en CHANGELOG.md y roadmap en ROADMAP.md de raíz según AGENTS; no duplicarlos dentro de docs. Los archivos de esta entrega se enumeran abajo; evidencia final V-074/075/076. H9 recibió aceptación expresa APP-027/D-073; H10 se autorizó después, D-074.

## Evidencia final y límites

13343 comprobaciones headless/75 ejecuciones y648 renderizadas/7,0 fallos finales;28 capturas reales/cinco tamaños. Documentos/IDs/contadores/UID auditados V-076. Nueve tareas DONE; aceptación APP-027/D-073 recibida. H10 tiene autorización independiente D-074. Sin móvil físico, exportación release ni benchmark móvil. No bug técnico bloqueante conocido.

Configuraciones DEV no fijan balance o contenido de los cuatro personajes. Se conserva arte/HUD/cámara existente, sin producción de assets H10. Validación de precio rechaza imposibilidad demostrable; no resuelve matemáticamente la alcanzabilidad de cualquier grafo arbitrario de condiciones futuras. Nuevas configuraciones H10 deben añadir sus pruebas de recorrido.

## Archivos de la entrega H9

Comparación con baseline de inicio H9; no con el único commit H1. Los .gd.uid nuevos acompañan a sus scripts y los143 anteriores se conservan. El cambio ajeno de prompt_continuar.txt se excluye de esta autoría. Cachés/capturas/logs en .godot/, sin versionar.

### Fuentes existentes adaptadas

- `scripts/core/blackjack_engine.gd`
- `scripts/encounters/encounter_controller.gd`
- `scripts/encounters/encounter_definition.gd`
- `scripts/encounters/encounter_effect.gd`
- `scripts/encounters/encounter_effect_state.gd`
- `scripts/encounters/encounter_event.gd`
- `scripts/encounters/encounter_objective.gd`
- `scripts/encounters/encounter_offer.gd`
- `scripts/encounters/encounter_rule_queue.gd`
- `scripts/encounters/encounter_save_codec.gd`
- `scripts/organs/organ_ability_system.gd`
- `scripts/organs/organ_wager_system.gd`
- `scripts/runs/run_economy.gd`
- `scripts/runs/run_save_codec.gd`
- `scripts/runs/run_session.gd`
- `scripts/systems/game_controller.gd`
- `scripts/systems/save_codec.gd`
- `scripts/ui/encounter_hud.gd`
- `scripts/ui/encounter_notice.gd`
- `scripts/ui/organ_panel.gd`
- `scripts/ui/run_panel.gd`
- `scripts/ui/table_ui.gd`
- `tests/check_shop_process.gd`
- `tests/run_h8_integrity_tests.gd`

### Fuentes nuevas

- `scripts/encounters/families/collar_objective.gd`
- `scripts/encounters/families/dismantlement_component.gd`
- `scripts/encounters/families/dismantlement_objective.gd`
- `scripts/encounters/families/encounter_objective_factory.gd`
- `scripts/encounters/families/forced_wager_objective.gd`
- `scripts/encounters/families/forced_wager_step.gd`
- `scripts/encounters/families/hand_countdown_objective.gd`
- `scripts/encounters/families/last_organ_objective.gd`
- `scripts/encounters/families/price_of_freedom_objective.gd`
- `tests/check_h9_collar.gd`
- `tests/check_h9_families.gd`
- `tests/check_h9_process.gd`
- `tests/family_review.gd`
- `tests/family_review.tscn`
- `tests/fixtures/family_fixtures.gd`
- `tests/run_h9_bankruptcy_tests.gd`
- `tests/run_h9_cancellation_tests.gd`
- `tests/run_h9_collar_tests.gd`
- `tests/run_h9_countdown_tests.gd`
- `tests/run_h9_dismantlement_tests.gd`
- `tests/run_h9_forced_tests.gd`
- `tests/run_h9_freedom_tests.gd`
- `tests/run_h9_integrity_tests.gd`
- `tests/run_h9_last_organ_tests.gd`
- `tools/validate_h9.py`

### Documentación modificada o creada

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
- `docs/H9_REVIEW.md`
- `docs/ROADMAP_MIGRATION.md`
- `docs/VALIDATION.md`
- `docs/architecture/encounter-config-schema.md`
- `docs/architecture/encounter-families.md`
- `docs/game-design/encounters/bankruptcy.md`
- `docs/game-design/encounters/dismantlement.md`
- `docs/game-design/encounters/el-collar.md`
- `docs/game-design/encounters/forced-wager.md`
- `docs/game-design/encounters/hand-countdown.md`
- `docs/game-design/encounters/last-organ.md`
- `docs/game-design/encounters/price-of-freedom.md`
- `docs/milestones/H9_ENCOUNTER_FAMILIES.md`
- `docs/testing/H9_TEST_PLAN.md`

