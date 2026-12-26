# H11 — World Expansion

2026-11-01. Autorizado D-079 y cerrado por D-082; H11 COMPLETED, APP-034 APPROVED. H0–H11 COMPLETED, H12 NOT_STARTED. Implementación, pruebas y aceptación se registran por separado.

## Auditoría y alcance

H10 aceptado APP-031/D-078,594 archivos idénticos al cierre antes de iniciar H11. Git master/ab6689274ce94fdee742afd769fba91e12f262f4, sin remotos, diff acumulado preservado. Godot4.7.2/Mobile/D3D12; mazo y economía comunes. Baseline .godot/h11-before.json. Evidencia previa27461 headless+848 renderizadas sin nuevas ejecuciones por esta lectura.

En la base H10 auditada, WorldLocation/WorldCatalog/WorldUnlocks/WorldHub cubrían identidad, posición, disponibilidad/pago único y navegación a la mesa/taller. RunSession mantiene cuatro rivales; familias existentes cubren los siete objetivos. CasinoProgress solo registra Casino01; SaveCodec9 y RunSaveCodec restringen casino/content a H10. El mapa usa dos sectores sin contenido y no hay requisitos compuestos. Solo existe ojo especial COMMON; no nuevos RARE/UNIQUE aprobados. Personajes y entornos son geometría nativa propia; no modelos Meshy importados.

Plan: ampliar esos recursos y validadores, conservar IDs/versiones anteriores y comprobar migra/reapertura. Un único perfil/cartera/run. Escenas conocidas del catálogo local, nunca rutas ejecutables de JSON. Localización describe casino/configuración/presentación; selección comunica requisito/coste y confirma una compra única. Datos de progreso satisfacen requisitos; pérdida de run no revoca accesos. Se conservan desbloqueos de IDs antiguos aunque no sean destinos activos del nuevo catálogo.

## Contenido implementado — BALANCE PROVISIONAL

Casino01/taller permanecen como están. Casino02: Forced Wager, Price of Freedom, Bankruptcy, Hand Countdown. Casino03: Dismantlement, Last Organ, Forced Wager, Bankruptcy. Casino04: Hand Countdown, Last Organ, Dismantlement, Collar. Cuatro posiciones fijas y jefe4. Siete familias reales, presión/fases/ofertas explícitas, nada de ventajas ocultas. Identidades y parámetros de las doce fichas están documentados desde sus recursos ejecutables en casino-02/03/04.

Last Organ reutiliza selección de ojo especial equipado por unidad real al entrar al encuentro (APP-028/D-075), sin regalo/básico. Sin ojo apto, continuación explica requisito y permite extracción. APP-026 conserva cooldown/PUSH decisivo. Collar conserva60/5/2, pausa y abandono aprobados. No se vuelve a preguntar esas reglas.

Capital y apuestas se configuran por casino; extracción mantiene2:1 sobre beneficio neto. Workshop, precios, inventario/pérdidas y categorías conservan H4. UI de encuentros, cartas/cámara/órganos, movimiento reducido y audio comunes. Ambientes industriales diferenciados por geometría/atrezzo/paleta/luces; recursos provisionales identificados, no arte final atribuido automáticamente.

## APP-032 — Ruta de desbloqueos y premios iniciales

**APPROVED**, D-080, H6-T01/02 y H11-T01. Respuesta: «Cadena propuesta (recomendado)». Propuesta concreta: Casino02 requiere completarCasino01 y pagar75 créditos; Casino03 completarCasino02 y pagar150; Casino04 completarCasino03 y pagar250. Todos bloqueados inicialmente salvoCasino01/taller. Pago único permanente. Se puede volver libremente a cualquier casino desbloqueado. Comprar acceso nunca concede capital fuera del contrato normal de run.

Primera victoria de jefes02/03/04: +100/+150/+200 créditos respectivamente, una vez por perfil, además de extracción H6. Rivales1–3 y victorias posteriores solo extracción existente. Casino01 conserva75. Valores configurables PROVISIONAL. No regalos de órganos ni desbloqueos automáticos que eviten pago. Alternativa: mismos premios, acceso por pago sin exigir casino previo (menos lineal).

Verificación: perfil nuevo ve requisitos/costes; saldo suficiente sin requisito no compra; completar previo habilita compra; confirmar descuenta una sola vez; reabrir/pérdida conserva acceso. Jefe concede bonus una vez; repetición solo neto. Rechazo/ajuste debe indicar coste/requisito/premio a cambiar. Respuesta: «APP-032: cadena propuesta» o «APP-032: pago sin requisito previo».

## APP-033 — Alcance de órganos y tareas heredadas

**APPROVED**, D-081, H6-T03/04/05. Respuesta: «Catálogo actual (recomendado)». El roadmap heredado esperaba contenido COMMON/RARE/UNIQUE; el prompt H11 exige no crear especiales sin especificación. Recomendación: expansión con catálogo actual y recompensas de créditos/progreso. Mantener y verificar distinción descubrimiento/compra/propiedad/equipo/pérdida, descuento COMMON/RARE y bloqueo de recompra UNIQUE, sin inventar órganos ni regalar ojos. Las tareas heredadas se ajustan con trazabilidad a validación/integración de esas reglas, dejando nuevos tipos/fuentes RARE/UNIQUE como diseño futuro OPEN.

Alternativa: añadir recompensas de órganos existentes; antes de implementarlas hace falta identificar qué unidad/tipo, hito, frecuencia y límite. No inventar un nuevo RARE/UNIQUE para satisfacer una casilla antigua. Verificación recomendada: perder ojo→básico gratuito sin habilidad→recompra real por75→equipo conserva ID, no premio orgánico oculto. Respuesta: «APP-033: catálogo actual» o especificar recompensa orgánica concreta.

## Tareas y verificación

H6-T01: auditoría/política. H11-T02: catálogo/configuración/requisitos/validaciones y guardado compatible. H6-T02: mapa/desbloqueos/runs nuevos. H11-T01: tres casinos/doce crupieres y balance. H6-T03/04: integración de catálogo/recompensas según APP-033. H11-T03: arte/diálogo/audio/UI. H6-T05: matriz de victoria/extracción/pérdida por rival, todas familias, compras repetidas, corrupción/procesos/recuperación, cinco ventanas y regresión H0–H10; cierre expreso recibido APP-034/D-082.

Documentación disponible: world-expansion, fichas casino02/03/04, world-locations/casino-content-schema/world-unlock-system, world-progression, arte/narrativa/UI y H11_TEST_PLAN. Preferir ampliar equivalentes existentes. No introducir servicios sin especificación. No H12.

## Ejecución final

IMPLEMENTED/VERIFIED, V-084–087: 71763 comprobaciones headless en98 ejecuciones y1447 D3D12 en9; cero fallos finales. Importación y demo aislada salida0.37 PNG únicos,384 runs sembradas, diez procesos H11. Sin bug técnico bloqueante conocido; balance/audio provisionales, sin móvil físico ni escucha crítica. APP-032/033 implementadas; [APP-034](../APPROVALS.md#app-034--entrega-y-cierre-de-h11-world-expansion) APPROVED/D-082 acepta la entrega y cierra H11 el 2026-11-01: «Si, cerreamos h11». Ocho tareas DONE. Auditoría documental de cierre V-090, sin repetir Godot. H12 NOT_STARTED.

Fuentes nuevas principales: resources/casino_02/03/04, resources/world_expansion, scripts/world/world_requirement.gd, scripts/visual/world_expansion_scenery.gd y world_expansion_dealer_style.gd, assets/audio/world_expansion, tests/run_h11_*, check_h11_*, world_expansion_review.tscn, tools/validate_h11.py. Se amplían los adaptadores existentes de mundo/run/guardado/UI y se conserva world_map_h7 como fixture. No nuevo engine/economía/autoload.

## Documentación implementada

- [Mundo y reglas](../game-design/world-expansion.md); [Casino02](../game-design/casino-02.md), [Casino03](../game-design/casino-03.md), [Casino04](../game-design/casino-04.md).
- [Localizaciones](../architecture/world-locations.md), [esquema](../architecture/casino-content-schema.md), [desbloqueos](../architecture/world-unlock-system.md).
- [Balance medido](../balance/world-progression.md), [arte](../art/world-expansion-art-direction.md), [narrativa/audio](../narrative/world-expansion.md), [mapa/UI](../ui/world-map-expansion.md), [matriz y revisión](../testing/H11_TEST_PLAN.md).
