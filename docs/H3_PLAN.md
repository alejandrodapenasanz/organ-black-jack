# H3 — Auditoría y plan revisable

**Numeración posterior D-038:** este plan conserva alcance/referencias históricas H3, ya cerrado. Economía/runs antes H5 ahora H6; recompensas antes H6 ahora H7; primera entrega visual H5 y ampliación H8 sustituyen el antiguo H7; móvil antes H8 ahora H9. [Equivalencias](ROADMAP_MIGRATION.md).

Plan presentado el 2026-10-19; actualizado 2026-10-21. H3 COMPLETED: H3-T01–07 DONE. APP-006/007/008 y aceptación/cierre APP-009 aprobadas; APP-005 rechazada. Evidencia técnica V-014–017 y cierre documental V-018/D-037. H4 sin iniciar.

## Auditoría inicial H2 y reutilización

| Componente existente | Evidencia y cambio previsto |
| --- | --- |
| `OrganDefinition` / `resources/organs/cybernetic_eye.tres` | Resource con `type_id`, `body_part`, `ability_id`, rareza y presentación. Conservar; añadir distinción básico/especial y compatibilidad sin catálogo nuevo. |
| `OrganInstance` | ID de unidad independiente y estados AVAILABLE/COMMITTED/COOLDOWN/LOST. Conservar identidad; separar pertenencia/equipamiento de disponibilidad. |
| `OrganInventory` | Dictionary de instancias; admite duplicados de tipo, IDs monotónicos, pérdida elimina la instancia. Ampliar notificaciones, validaciones y reconstrucción sin duplicados; persistir el generador de IDs. |
| `OrganWagerSystem` | Selección previa y primer compromiso en PLAYER_TURN, resolución protegida por token, RNG independiente, cooldown por encuentro. Conservar; validar elegibilidad con inventario/equipamiento real. |
| `OrganAbilitySystem` | Consulta una vez en PLAYER_TURN libre, sin extraer carta. Mantener; el órgano básico no tendrá `peek_next_card`. |
| `EncounterContext` | ID de crupier, independiente de manos/tiempo. Conservar; reconstruir coherentemente según APP-007. |
| `GameController` | Integra órganos, habilidad y animación; conserva un único `eye`, crea otro al iniciar/reiniciar. Sustituir ese acoplamiento por perfil/equipamiento real; nuevo reparto/reinicio no regalará piezas persistentes. |
| `OrganPanel` / `TableUI` | Señales de intención selección/consulta y render desde modelo. Reutilizar tema, botón y feedback; inventario comparte los mismos datos. |

Al realizar la auditoría inicial no existían equipamiento, guardado ni taller. Evidencia posterior de modelos H3: V-014/015. HEAD local único `ab6689274ce94fdee742afd769fba91e12f262f4`, con cambios H2/documentación todavía sin commit; no sobreescribirlos.

**Precisión del adjunto 2.4:** la frase «antes del reparto cuando el estado lo permita» no corresponde a una activación actualmente habilitada. D-014/027 y código solo permiten Consultar en PLAYER_TURN; antes de repartir se selecciona el órgano. D-029 permite comprometerlo después de recibir las cartas, incluso tras Pedir si sigue el turno. Se conservará ese contrato, sin habilitar Consultar en BETTING por implicación ni volver a preguntar la regla ya aprobada.

## Arquitectura propuesta

| Archivo/clase previstos | Responsabilidad |
| --- | --- |
| `scripts/organs/organ_inventory.gd` ampliado | Única colección autoritativa de instancias; eventos de alta/baja/cambio. La UI no guarda copias de propiedad. |
| `scripts/organs/body_slot_definition.gd`, `resources/body_slots/` | Espacios definidos por Resource e IDs estables; equipo simultáneo múltiple D-035, anatomía según APP-008. Los espacios/órganos de tests son fixtures, no catálogo aprobado. |
| `scripts/organs/organ_equipment.gd` | Mapa `slot_id → instance_id`; consulta el inventario y valida compatibilidad, unicidad y cambios permitidos. Pérdida limpia la referencia equipada en la misma operación. |
| `scripts/organs/organ_replacement_system.gd`, `resources/organs/organic_eye.tres` | Solicitud idempotente del básico, sin habilidad/coste y sin restauración de especiales; entrega/condiciones según APP-006. |
| `scripts/systems/player_profile.gd` | Propiedad persistente de inventario y equipamiento; no otra colección paralela de órganos. Perfil único APP-007; dotación inicial aprobada APP-008. |
| `scripts/persistence/profile_codec.gd`, `profile_store.gd` | Datos versionados por IDs, validación antes de aplicar, escritura temporal y reemplazo seguro. Separar propiedad/equipamiento de disponibilidad temporal/encuentro; sin referencias a nodos ni serialización de Resources arbitrarios. |
| `scripts/persistence/table_session_codec.gd` | Reanudación aprobada APP-007: snapshot mínimo de mesa H1/H2 con mano, baraja, apuestas, uso y resolución. No implementar progresión de cuatro rivales ni economía H5. |
| `scenes/inventory_panel.tscn`, `scripts/ui/inventory_panel.gd` | Vista vertical reutilizable: unidades reales, equipamiento, detalles, acciones válidas y reemplazo provisional aprobado. Sin compra, venta ni catálogo completo. |
| `tests/run_inventory_tests.gd`, `check_inventory.gd`, `inventory_review.tscn` | Modelo/persistencia con directorio aislado, integración/ratón/layout y casos deterministas para revisión F6. Nunca usar el guardado real del jugador en tests. |

Mantener `casino_table.tscn`, renderer, orientación, motor económico, orden de mazo y `.gd.uid` existentes. No añadir plugins, servicios ni autoloads globales por comodidad. Los archivos se crearán al implementar funcionalidad real, no como sistemas vacíos.

## Decisiones recibidas

Las respuestas y propuestas completas están en [APPROVALS.md](APPROVALS.md). No hay aprobación implícita.

- **APP-005 REJECTED / D-032 SUPERSEDED:** el usuario confirma varios órganos equipados simultáneamente, eligiendo uno por mano (D-035 ACCEPTED). La propuesta revisada APP-008 / D-036 ACCEPTED confirma cinco espacios, elegibilidad, cambios y dotación; cualquier equipado elegible, uno por mano. No quedan decisiones necesarias pendientes.
- **APP-006 APPROVED / D-033 ACCEPTED:** solicitud manual entre manos/GAME_OVER, equipa básico en espacio vacío; uno del tipo poseído, reutiliza el existente, sin reservas extra y no apostable. D-030 mantiene gratuidad/ausencia de habilidad. Acceso definitivo al taller H4/H6 abierto (numeración vigente D-038).
- **APP-007 APPROVED / D-034 ACCEPTED:** perfil único, autoguardado por operación, reanudar mesa incluso a mitad de mano conservando compromiso/cooldown/uso/resultado. GAME_OVER no borra inventario ni regala otro ojo; archivo inválido preservado con recuperación explícita. Dotación inicial de perfil depende de APP-008.

## Orden de trabajo y unidades verificables

1. **H3-T01:** auditoría, este plan, decisiones pendientes registradas y aprobaciones. Antes de código, presentar estado/reutilización/arquitectura/orden/riesgos/primera acción al usuario.
2. **H3-T02:** ampliar inventario existente con identidad reconstruible y eventos; unidades del mismo tipo independientes, alta/baja/estado y pérdida real. Tests de modelo antes de UI.
3. **H3-T03:** compatibilidad y mapa de equipamiento, reglas aprobadas y apuesta conectada; limpiar selección/equipamiento de una unidad perdida sin permitir cambiar una comprometida.
4. **H3-T04:** básico y entrega aprobada, duplicados/repetición rechazados, efecto inexistente y especial perdido eliminado.
5. **H3-T05:** codec/almacenamiento y carga al inicio; perfil y estado temporal separados, IDs versionados, datos ausentes/inválidos, reinicio y estrategia de migración. La política APP-007 determina la reanudación.
6. **H3-T06:** inventario/equipamiento en UI vertical integrada, acciones bloqueadas según reglas, feedback de pérdida/cooldown y acceso al reemplazo de prueba aprobado.
7. **H3-T07:** matriz H3-01–24, regresión H1/H2, pruebas de guardado en procesos nuevos, render/capturas y revisión manual identificada. H3 solo se propone para cierre; requiere aceptación expresa del usuario.

**Trazabilidad:** el T06 anterior agrupaba integración, recuperación y cierre. El nuevo encargo asigna T06 a UX/UI: conserva la integración y traslada explícitamente pruebas/recuperación/cierre al nuevo T07. No se borran criterios ni IDs históricos.

## Matriz H3-T07 consolidada

Los 24 criterios tienen resultado técnico **PASS** en [VALIDATION.md](VALIDATION.md), V-014–017. La aceptación del diseñador y el cierre están registrados por separado en [APP-009](APPROVALS.md#app-009--revisión-manual-y-cierre-de-h3). Rutas de suites relativas a `tests/`.

| ID | Criterio comprobado | Prueba reproducible y evidencia |
| --- | --- | --- |
| H3-01 | Inventario muestra unidades reales. | `check_inventory.gd::_inventory`, ratón/UI, V-016. |
| H3-02 | Alta válida con identidad propia. | `run_inventory_tests.gd::_identity_events`, V-014. |
| H3-03 | Dos unidades del mismo tipo independientes. | `_identity_events`; `check_inventory_review.gd::_multiple`, V-014/017. |
| H3-04 | Equipar pieza compatible. | `run_inventory_tests.gd::_equipment`; UI `_inventory`, V-014/016. |
| H3-05 | Rechazar espacio incompatible sin mutar. | `_equipment`, V-014. |
| H3-06 | Una instancia no ocupa dos espacios. | `_equipment`, configuración de prueba con dos espacios compatibles, V-014. |
| H3-07 | Apostar cualquier especial equipado disponible, uno por mano. | `_wagers` recorre cinco tipos; `check_inventory::_selection` y review `_multiple` prueban selección real y compromiso posterior al reparto, V-014/016/017. |
| H3-08 | Pérdida elimina propiedad y equipo. | `_wagers`, `_selection`, review casos 0/2/4/5, V-014/016/017. |
| H3-09 | Victoria conserva unidad en cooldown. | `_wagers`; `run_save_tests.gd::_outcomes`; review caso 1, V-014/015/017. |
| H3-10 | PUSH favorable disponible y fichas devueltas. | H2 `run_organ_tests.gd`, `_outcomes`, review caso 3 al 0.5 real, V-014/015/017. |
| H3-11 | PUSH desfavorable elimina; devuelve fichas una vez. | Mismas suites, review caso 4 y reanudar RESOLUTION en `check_inventory::_resume`, V-014–017. |
| H3-12 | Otro crupier libera cooldown. | `_wagers`; review caso 1 tras desequipar, guardar/cargar y reequipar, V-014/017. |
| H3-13 | Otro crupier no restaura pérdidas. | `_wagers`, `_outcomes`, GAME_OVER/reinicio en `_resume_phases`, V-014–016. |
| H3-14 | Básico gratuito y único del tipo/reutilizado. | `_basics` recorre cinco tipos; `_inventory`, review casos 2/4/5, V-014/016/017. |
| H3-15 | Básico sin habilidad, no apostable, no restaura especial. | `_basics`, `_resume` y review tras pérdida, V-014/016/017. |
| H3-16 | Guardar/cargar propiedad, equipo e IDs. | `run_save_tests.gd::_phases`, `_inventory`, comparación completa de snapshots review, V-015–017. |
| H3-17 | Reiniciar conserva inventario/pérdidas sin nuevo ojo. | `_resume_phases`, `check_save_process.gd` en tres procesos; review caso 5, V-016/017. |
| H3-18 | Sin duplicación/resurrección al reconstruir. | `_restore`, `_invalid`, `_outcomes`, tres procesos y snapshots review, V-014–017. |
| H3-19 | Archivo ausente crea solo primer perfil. | `_storage`; `_inventory` crea uno y reapertura conserva IDs/cantidad, V-015/016. |
| H3-20 | Inválido/versión desconocida preservados y recuperación explícita. | `_invalid`, `_storage`; UI `_recovery` (confirmación, copia, fallo de escritura); review caso 6, V-015–017. |
| H3-21 | Apostar ojo después del reparto. | H2 `check_organs.gd` casos late; `_resume`; review caso 1, V-016/017. |
| H3-22 | Apostar/consultar con 15. | `_phases`, `_resume`, review caso 1 y captura, V-015–017. |
| H3-23 | Consultar no extrae; Pedir recibe carta exacta aun tras cierre. | H2 modelo, `_phases`, `_resume`, tres procesos, review caso 1, V-014–017. |
| H3-24 | Sin órganos mantiene blackjack H1. | `run_tests.gd` 24 casos/5409 comprobaciones; H2 modelo; review caso 7, V-014/016/017. |

Extensiones verificadas: solicitudes/doble clic, guardados por operación completa, cierre durante compromiso/resolución, IDs/tipos/espacios/versión inválidos, cooldown almacenado tras reinicio y equipo no duplicado. Los tests usan rutas aisladas; las fuentes de producción de V-016 no cambian durante V-017.

## Riesgos y límites

- Guardar propiedad y equipo por separado podría restaurar una pérdida o dejar una referencia fantasma. Validar/aplicar una transacción coherente.
- Recrear `OrganInventory` o el ojo en cada reinicio del controlador anularía la persistencia. La dotación inicial debe distinguir perfil nuevo de otra mesa/partida.
- Reconstruir el contexto con ID distinto podría liberar cooldowns; reconstruir el token de mano incorrectamente podría repetir PUSH o pagos. Conservarlos según APP-007.
- Desacoplar `eye` del controlador no debe bloquear la apuesta posterior al reparto ni activar la consulta automáticamente.
- Los básicos no son especiales degradados que puedan recuperar su habilidad. Las reglas comerciales de H4 y UNIQUE no cambian.
- V-014/015 acreditan modelos y V-016 la regresión del controlador/UI; V-017 comprueba los casos manuales. Dispositivos físicos pendientes H9 (antes H8).

**Siguiente acción:** H4 previsto, NOT_STARTED; después H5 visual D-038. H3 cerrado APP-009/D-037, sin pendientes; no repetir suites intactas ni iniciar hitos sin encargo.

## Concreción técnica durante implementación

Se reutiliza una configuración de espacios en OrganEquipment, sin clase Resource adicional vacía. SaveCodec y SaveStore están en scripts/systems: perfil y sesión son secciones de un único snapshot atómico. InventoryPanel construye nodos Godot reutilizables desde script. Hay cinco recursos básicos, uno por tipo aprobado; no son nuevas habilidades ni especiales. Las filas de arquitectura anteriores conservan el planteamiento inicial, estas son las rutas reales.
