# H4 — Taller, tienda y catálogo

Inicio autorizado: 2026-10-21, D-039. H0–H3 cerrados; H4 COMPLETED, APP-013/D-043 (2026-10-22); H5–H9 NOT_STARTED. Se amplía el perfil H3 existente, sin reconstruir blackjack ni adelantar runs.

## Auditoría de inicio y alcance — antes de implementar H4

- OrganDefinition ya distingue tipo, anatomía, habilidad y rareza; OrganInstance representa unidades físicas. PlayerProfile comparte inventario/equipo/reemplazos con GameController.
- H3 tiene cinco espacios, cinco básicos y un único especial funcional: ojo cibernético. No existen precios, créditos, descubrimientos, catálogo comercial ni tienda.
- SaveCodec v1 conserva perfil y mesa completa; SaveStore valida integridad y escribe por temporal/renombrado. Hay que migrar, no reiniciar.
- Inventario ya valida compatibilidad, reemplazos gratuitos y cambios entre manos/GAME_OVER. Reutilizar InventoryPanel como base del taller, conservando consulta de inventario durante PLAYER_TURN.
- Repo local master, único commit ab6689274ce94fdee742afd769fba91e12f262f4. Cambios anteriores preservados; baseline de 95 archivos en .godot/h4-before.json. No crear commits/remotos.
- La documentación de DOC-T03 decía H4 NOT_STARTED: queda sustituida operativamente por este encargo. Su evidencia histórica no se reescribe.
- Precio, rareza del ojo, descuento, acceso comercial y registro inicial/migrado no estaban aprobados. APP-010–012 recibieron después aprobación expresa: reglas vigentes D-040–042. En aquel punto faltaba implementarlas; ejecución final verificada V-020–023, abajo.

## Incrementos y criterios verificables

| Tarea | Incremento | Verificación requerida |
| --- | --- | --- |
| H4-T01 | Auditoría y decisiones APP-010–012, contratos H6 sin implementar runs. | Reglas aceptadas separadas de propuestas; ninguna pregunta repetida. |
| H4-T02 | Metadatos de catálogo y progreso de descubrimiento/desbloqueo/pérdida independientes de unidades. | COMMON/RARE/UNIQUE en fixtures; descubrir no crea propiedad; pérdida conserva progreso. |
| H4-T03 | Créditos y precios configurables, compra única, confirmación y unidades almacenadas. | Fondos/lock/exclusivo/duplicados/recompra; precio mostrado = debitado; fichas intactas. |
| H4-T04 | Taller desde mesa, catálogo/tienda y navegación móvil, básicos H3. | Acciones reales y bloqueos, volver sin reset, compra/equipo/consulta/pérdida/básico/recompra. |
| H4-T05 | SaveCodec v2 y migración v1, regresiones, demo manual y cierre. | Roundtrip de todas las fases, migración, error de guardado sin segunda compra, procesos separados, render/tamaños y aceptación expresa. |

APP-010, APP-011 y APP-012 aprobadas expresamente el 2026-10-21; se implementan sus propuestas principales. Las alternativas quedan como historial de la consulta, no reglas vigentes.

## Reglas comerciales aprobadas — APP-010–012

### APP-010 — Precio y descuento

Propuesta: ojo COMMON, precio base 100 créditos; descuento configurable 25% para cualquier tipo COMMON/RARE descubierto, desbloqueado y comercial. Precio entero redondeado hacia arriba, mínimo 1; ojo elegible cuesta 75. No exigir compra anterior: el ojo inicial ya cuenta como tipo conocido si APP-012 se acepta. El descuento depende del tipo descubierto, no de haber perdido o comprado una unidad antes. UNIQUE y exclusivos nunca se venden ordinariamente; básicos gratuitos fuera de esta compra.

Alternativas concretas: 10% (90) o 50% (50), manteniendo base 100; el usuario puede fijar otros valores. 25% deja visible el incentivo sin reducir a la mitad el coste. No es economía definitiva de runs.

### APP-011 — Acceso y compras

Propuesta: taller/tienda entre manos BETTING y GAME_OVER, sin animación, selección ni compromiso pendiente; conservar inventario de solo lectura durante el turno. Stock ilimitado de tipos comerciales desbloqueados, sin crafting/venta. Elegir artículo y confirmar el precio compra una unidad almacenada, sin equiparla automáticamente. Tras éxito se muestra recibo y se exige volver a elegir para comprar otra; eventos repetidos de la misma confirmación no cobran otra vez. Cambiar de pantalla nunca crea unidades.

Alternativa: acceso solo GAME_OVER, más restrictivo y menos útil para el recorrido de prueba. Este acceso H4 es provisional: el acceso entre runs definitivo se decidirá en H6.

### APP-012 — Descubrimiento, créditos y migración

Propuesta:
- Perfil nuevo: 0 créditos, un ojo equipado como H3; ese tipo descubierto y desbloqueado. Los básicos se descubren al solicitarlos. No se regalan más unidades.
- Descubrir por sí solo no crea unidad ni desbloquea; desbloquear es una operación explícita que requiere descubrimiento. No hay recompensas de jefes ni fuentes de créditos de gameplay.
- H3 v1 → H4 v2: conservar exactamente mesa, mazo, fichas, unidades, equipo, cooldown, consulta y resolución/RNG. Añadir 0 créditos y cero compras. Registrar como descubiertos solo los tipos presentes en inventario o en el último órgano de la sesión; si entre ellos hay ojo cibernético, desbloquearlo. El último órgano perdido permite registrar una pérdida conocida; no inventar pérdidas anteriores. Un perfil vacío sin historial sigue vacío y sin desbloqueos.
- Guardar copia del archivo v1 antes de reemplazarlo; migración validada y repetible sin regalos ni compras.
- Desarrollo: escena de revisión aislada con acción explícita para conceder 300 créditos y descubrir/desbloquear el ojo. No altera el perfil normal ni aparece en una exportación final. Permite probar los estados desconocido/descubierto/bloqueado y el recorrido completo sin esperar H6.

Alternativa de migración: registro comercial completamente vacío en perfiles H3 y habilitación manual explícita en la demo. Evita inferencias, pero un ojo que ya posees aparecería desconocido comercialmente.

## Límites

Solo ojo especial y cinco básicos reales. RARE/UNIQUE de pruebas son fixtures aislados, sin habilidades inventadas ni contenido falso en la tienda normal. H5 recibe dirección PS1 low-poly pixelada, cyberpunk decadente, humanos deformados/cibernéticos y Casino 01 ciberquirófano ilegal reconvertido; no se construye ese arte en H4. Sin runs, extracción, conversión de fichas, jefes, nuevas habilidades, venta ni crafting.

## Estado de verificación

V-020: modelos de tienda 80, inventario 108, órganos 670 y guardado ampliado 619 comprobaciones headless sin fallos. V-021: integración de taller/tienda 132 headless/138 D3D12; regresiones UI 88, resolución 836, órganos UI 1361, inventario UI 108 y revisión H3 104; cero fallos. Cinco resoluciones y seis capturas; revisión visual del agente de tienda móvil/horizontal y taller. H4-T02/03/04 VERIFIED.

V-022: cuatro procesos independientes, 38 comprobaciones de compra/equipo/consulta/pérdida/recompra y migración de un archivo real H3, sin fallos. V-023: demo F6 de nueve escenarios, 281 comprobaciones headless y 284 D3D12, tres capturas inspeccionadas; regresión completa blackjack 5409 comprobaciones, sin fallos. No se repiten suites V-020/021 cuyos archivos siguen intactos.

## Arquitectura entregada

- **Definiciones:** OrganDefinition Resource y OrganCatalog; una definición compartida por tipo. Metadatos anatómicos, habilidad, rareza, precio, condiciones, disponibilidad/exclusividad e icono provisional. Solo ojo y cinco básicos reales.
- **Propiedad:** OrganInventory conserva instancias/IDs; OrganEquipment asigna unidades compatibles a los cinco espacios; OrganReplacementSystem reutiliza la lógica gratuita aprobada en H3.
- **Perfil único:** PlayerProfile agrupa catálogo, inventario/equipo, créditos y CatalogProgress. Descubrimiento/desbloqueo/compras/pérdidas no se confunden con unidades; perder una no borra el conocimiento.
- **Comercio:** ShopPricing Resource configura porcentaje; OrganShop calcula ofertas y valida cada confirmación de un solo uso antes de debitar y añadir una unidad. No autoequipa.
- **Presentación:** InventoryPanel como taller y ShopPanel como catálogo/tienda. Emisión de intenciones al GameController; la UI no crea unidades ni hace contabilidad. Confirmación separada del botón de elegir.
- **Integración:** GameController valida fase/bloqueos, guarda operaciones completas y decide el retorno a BETTING/GAME_OVER. Compra y resultado de blackjack tienen liquidaciones independientes, cada una única.
- **Persistencia:** mismo SaveStore con temporal/renombrado/checksum; SaveCodec v2 incluye comercio y valida la sesión completa. Migración v1 conservadora APP-012 y copia original antes de sustituir.
- **Revisión:** shop_review.tscn ofrece nueve casos F6 y reanudación; check_shop_review y check_shop_process validan los recorridos y procesos independientes. Nada toca el perfil normal.

## Matriz final de aceptación técnica

V-020: modelos/guardado; V-021: interfaz/integración/tamaños; V-022: procesos comerciales y archivo H3 auténtico; V-023: demo final/regresión/inspección visual. VERIFIED no implica aceptación manual.

| ID | Criterio | Implementación y evidencia |
| --- | --- | --- |
| H4-C01 | Definición separada de unidad física; múltiples ejemplares sin IDs duplicados. | OrganCatalog/Inventory; run_inventory_tests, run_shop_tests V-020. |
| H4-C02 | Anatomía, rareza, habilidad/condiciones, precio, disponibilidad e icono previstos por tipo. | OrganDefinition + recursos; tipos reales revisados y catálogo V-021. |
| H4-C03 | COMMON/RARE elegibles; UNIQUE/exclusivos fuera de venta ordinaria. | OrganCatalog/OrganShop; modelos y fixtures visuales V-020/021. Sin contenido ficticio en producción. |
| H4-C04 | Desconocido, descubierto y desbloqueado diferenciados; descubrir no concede propiedad ni desbloqueo. | CatalogProgress; V-020/021; demo 1 V-023. |
| H4-C05 | Pérdida quita propiedad/equipo, conserva conocimiento y registra una sola pérdida. | Inventory, Equipment, Progress; V-020–023. |
| H4-C06 | Créditos persistentes separados de fichas; 0 iniciales, sin conversión/recompensas anticipadas. | PlayerProfile/Shop/Codec; V-020/021/022 y demo 5. |
| H4-C07 | Precio mostrado = débito, descuento 25% configurable, redondeo hacia arriba/mínimo 1. | ShopPricing, resources/shop_pricing.tres; V-020/021 y recibo V-023. |
| H4-C08 | Validar tipo/disponibilidad/exclusividad/desbloqueo/precio/fondos antes de comprar. | OrganShop.offer/confirm; run_shop_tests V-020. |
| H4-C09 | Doble clic, reentrada, token obsoleto o precio cambiado no duplican compra. | Token consumido antes de señales, confirmación separada; V-020/021/022/023. |
| H4-C10 | Otra compra explícita crea otra unidad almacenada; sin autoequipar. | Shop + Inventory; V-020/021, demo 0/1. |
| H4-C11 | Equipar compatible; rechazar inexistente, incompatible o misma unidad en dos espacios. | H3 OrganEquipment intacto; 108 comprobaciones V-020 y taller V-021/023. |
| H4-C12 | Básicos gratis, sin habilidad/apuesta/venta; máximo uno poseído por tipo y reutilización. | ReplacementSystem H3, cinco recursos; V-020/021 y demo 0. |
| H4-C13 | Taller/tienda solo BETTING/GAME_OVER libre de selección/compromiso/animación; inventario consultable en turno. | Guardas de Controller + UI; V-021 y demo 5. |
| H4-C14 | Navegar sin reset/duplicación; paneles desplazables y controles accesibles en cinco resoluciones. | TableUI/InventoryPanel/ShopPanel; V-021, capturas y clics reales. |
| H4-C15 | Guardar créditos, compras, catálogo, unidades/equipo y toda la mesa actual. | SaveCodec v2; 619 comprobaciones V-020, recargas V-021/023. |
| H4-C16 | Guardado por operación completa; fallo/reintento no repite compra ni liquidación. | Controller checkpoints + SaveStore; V-021. |
| H4-C17 | Cargar H3 sin borrar progreso; copia anterior y migración explícita, sin regalos. | Codec/Store; V-020/021, archivo histórico V-022 y demo 6 V-023. |
| H4-C18 | Cerrar/reabrir procesos conserva compras, créditos, compromiso, consulta y pérdidas. | Cuatro procesos independientes, 38 comprobaciones V-022. |
| H4-C19 | Un órgano por mano, también después del reparto; consultar es otra acción manual. | Wager/Ability existentes; V-020/021; demos 0/2 V-023. |
| H4-C20 | Ojo comprado consulta carta real sin consumir/reordenar; no repite consulta al cargar. | Ability + Deck; V-020/021/022, demos 0/2/6. |
| H4-C21 | Victoria/natural conservan unidad en cooldown hasta siguiente crupier; guardar/reequipar no lo borra. | Wager/Equipment/Codec; V-020/021; demos 2/7 V-023. |
| H4-C22 | Perder comprado impide usarlo; básico no devuelve habilidad; otra compra sí la recupera. | Recorrido completo demo 0 V-023 y check_shop V-021. |
| H4-C23 | PUSH justo 50/50 único, ambas ramas; favorable disponible inmediatamente; créditos intactos. | RNG separado y semillas de prueba a 0.5; V-020/021, demos 3/4/6 V-023. |
| H4-C24 | Blackjack sin órgano, naturales, netos, mazo y pagos básicos siguen correctos. | run_tests 24 casos/5409 comprobaciones V-023; V-021 resolución/órganos, demo 8. |
| H4-C25 | GAME_OVER conserva créditos y acceso taller; Nueva partida no regala otro especial ni borra compras. | V-021, demo 5 V-023. |
| H4-C26 | DEV explícito, desactivado en partida normal/export final; perfiles de revisión aislados. | Guardas Controller + ShopReview debug; V-021/023. |
| H4-C27 | Solo ojo especial y cinco básicos; sin cerebro nuevo, runs, tienda de UNIQUE, crafting ni venta. | Catálogo real auditado; fixtures RARE/UNIQUE exclusivos de tests. |
| H4-C28 | Godot 4.7.2 y UI vertical conservados; sin plugins ni cambio de renderer/core/UID previos. | Importación limpia, render D3D12 y auditoría de hashes V-023. Móvil físico sigue H9. |
| H4-C29 | Recorrido manual de 20 pasos, casos complementarios y reanudar sin editar código. | docs/H4_REVIEW.md + shop_review.tscn, nueve escenarios automatizados V-023; aceptación del diseñador APPROVED APP-013/D-043. |
| H4-C30 | Documentación coherente, reglas ACCEPTED separadas de ejecución, arte futuro documentado sin iniciar H5. | D-039–042, roadmap/estado/README/changelog; auditoría V-023. Cierre APPROVED APP-013/D-043; auditoría V-024. |

## Archivos del hito

**Producción nuevos:** scripts/organs/organ_catalog.gd, catalog_progress.gd; scripts/shop/organ_shop.gd, shop_pricing.gd; scripts/ui/shop_panel.gd; resources/shop_pricing.tres, con UID de los scripts.

**Producción ampliados:** scripts/organs/organ_definition.gd, organ_inventory.gd; scripts/systems/player_profile.gd, game_controller.gd, save_codec.gd, save_store.gd; scripts/ui/inventory_panel.gd, table_ui.gd; resources/organs/cybernetic_eye.tres.

**Pruebas nuevas:** tests/run_shop_tests.gd, check_shop.gd, shop_review.gd/.tscn, check_shop_review.gd, check_shop_process.gd y UID; tests/fixtures/h3_profile_v1.json y su README. Ampliado tests/run_save_tests.gd.

**Documentación:** nuevos docs/H4_PLAN.md y H4_REVIEW.md; actualizados PROJECT_STATUS, ROADMAP, GAME_DESIGN, DECISIONS, README, CHANGELOG, docs/APPROVALS y VALIDATION. Los cambios H2/H3 ya existentes se conservan; no se adjudican a H4. No se crean commits ni remotos.

## Estado final y límites

Todo el desarrollo y verificación técnica H4 están terminados. No hay bugs bloqueantes conocidos ni decisiones de reglas H4 pendientes. **COMPLETED**, con [APP-013](APPROVALS.md#app-013--revisión-manual-y-cierre-de-h4) APPROVED y D-043 ACCEPTED el 2026-10-22. H4-T01–05 DONE; sin pendientes H4. Evidencia técnica V-020–023 y cierre documental V-024.

Guía completa: [H4_REVIEW.md](H4_REVIEW.md). H5 visual, H6 runs/economía/extracción y H7 casinos/recompensas permanecen NOT_STARTED; Android/iOS físicos y rendimiento móvil siguen H9. No convertir estas limitaciones de hitos futuros en trabajo pendiente de H4.


