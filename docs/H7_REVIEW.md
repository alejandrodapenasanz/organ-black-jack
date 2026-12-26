# H7 — Revisión del World Hub

Entrega técnica y artística aceptada el 2026-10-25 mediante APP-021/D-065: H7 COMPLETED. H8 sin iniciar. Esta guía conserva los recorridos y evidencias de la entrega aceptada, sin solicitar otra revisión de cierre. [Arquitectura y límites](H7_PLAN.md), [pruebas V-048](VALIDATION.md#v-048--h7-mapa-integrado-taller-navegación-y-continuidad), [solicitud APP-021](APPROVALS.md#app-021--revisión-del-world-hub-y-cierre-de-h7).

## Preparación sin tocar tu partida

1. Abrir `C:/dev/organ-black-jack/project.godot` en Godot 4.7.2.
2. Abrir `tests/world_review.tscn`, seleccionar **WorldReview → Scenario 0**, dejar **Resume Saved desmarcado** y pulsar **F6**. La ventana indica PERFIL DE PRUEBA.
3. Para otro caso: F8, cambiar Scenario, F6. Para reanudar: F8, marcar Resume Saved, F6 **sin cambiar escenario**. Desmarcarlo recrea deliberadamente solo ese caso.
4. Esta demo guarda en `.godot/h7-review/case-N.json`. DEV solo existe en debug y en esta demo. F5 abre el mapa con tu perfil normal y, si hay run activa, la reanuda; no sirve para reiniciar pruebas aisladas.

DEV permite añadir 300 créditos, preparar victoria/derrota entre manos y restablecer únicamente accesos de prueba. Preparar no reparte: cerrar DEV y pulsar REPARTIR. Restablecer accesos no devuelve créditos ni repone órganos. Juego y guardado siguen usando los sistemas reales.

## Escenarios del Inspector

| Scenario | Preparación | Uso |
| --- | --- | --- |
| 0 | Mapa normal, 0 créditos, ojo inicial, balance H6 real 100/40/60/100/150. | Ciclo completo y cuatro rivales. |
| 1 | 175 créditos, ACCESO DEV al taller por 100 PROVISIONAL. | Compra única y persistencia del desbloqueo. |
| 2 | 50 créditos, mismo acceso. | Fondos insuficientes sin cobro. |
| 3 | 81 créditos y nueva run con capital 10. | Derrota rápida, pérdida real y reposición básica. |
| 4 | Mesa heredada con ojo comprometido y consulta usada. | Reanudar sin abandonar fichas silenciosamente. |
| 5 | Run activa, total 13, ojo usado; siguiente carta real 4. | Consulta persistida, Pedir → 17 y oferta ×2. |
| 6 | Extracción terminada con 1 crédito, configuración pequeña de pruebas. | Reinicio al mapa sin otra recompensa. |
| 7 | Victoria final guardada con 10 créditos, configuración de pruebas. | Reinicio sin repetir jefe/recompensa. |
| 8 | Derrota guardada y ojo perdido, configuración de pruebas. | Mapa con pérdida persistente. |

## Diez recorridos manuales

### H7-01 — Inicio y selección

Scenario 0 nuevo → F6. Debe aparecer un mapa 3D industrial con calle, edificios y cuatro iconos: Taller/Casino 01 disponibles y sectores 02/03 bloqueados. Créditos 0. Pulsar edificio o icono: enfoque breve, perímetro resaltado y panel con nombre, descripción, estado y acción. Cancelar vuelve al mapa; no comienza una run ni reparte. Probar ventanas 360×640, 390×844, 450×800, 768×1024 y 1280×720; la prioridad es vertical.

### H7-02 — Taller y regreso

Mapa → Taller → **ENTRAR AL TALLER**. Debe verse el maniquí 2D existente con ojo equipado, inventario y catálogo. **VOLVER AL MAPA** hace una transición breve. Repetir entrada/salida: créditos y unidades intactos, ninguna run creada. Pulsaciones rápidas durante la transición no abren dos pantallas.

### H7-03 — Comprar un órgano

Scenario 0 nuevo: DEV → **DEV +300 CRÉDITOS** → CERRAR DEV. Taller → ENTRAR AL TALLER → **CATÁLOGO Y TIENDA**. Elegir OJO CIBERNÉTICO → confirmar compra 75. Debe quedar 225 y una segunda unidad almacenada; el recibo no permite comprar otra por doble clic. Volver al cuerpo y al mapa. F8 → Resume Saved → F6: mismas 225 y dos unidades, sin un tercer ojo.

### H7-04 — Preparar equipamiento

Continuar H7-03. Taller: seleccionar la unidad comprada en la bandeja, pulsar ranura OJO y **INSTALAR**; también se puede arrastrar a esa ranura y confirmar. La pieza anterior queda almacenada. Volver al mapa. Casino 01 → INICIAR RUN: se conserva la unidad elegida, no se crea otra. Durante el turno el inventario permite consultar, sin cambiar equipo cuando las reglas lo impidan.

### H7-05 — Iniciar Casino 01

Scenario 0 nuevo. Seleccionar Casino 01 **solo muestra información**. Pulsar INICIAR RUN: transición, introducción del rival y apuestas con 100 fichas, reserva rival 40, créditos 0. La run se inicia una vez aunque se pulse rápido. Cambiar apuesta y pulsar REPARTIR para obtener cartas. No hay reparto automático al abrir la app o confirmar casino.

### H7-06 — Derrota y pérdida

Scenario 3 nuevo → Casino 01 → INICIAR RUN. Antes de repartir, apostar el ojo. DEV → PREPARAR DERROTA → REPARTIR. Pierdes las 10 fichas y el ojo frente al natural del crupier. Tras resultado/recogida aparece derrota con **VOLVER AL MAPA**. Créditos 81 sin extracción. Taller: especial ausente; seleccionar ranura vacía y solicitar básico gratis. El básico carece de consulta y no se puede apostar. F8/Resume Saved/F6 conserva pérdida y básico. Nueva run no concede otro especial.

### H7-07 — Extracción y victoria final

Scenario 0 nuevo sin añadir créditos. Casino 01 → INICIAR RUN → DEV/PREPARAR VICTORIA → REPARTIR. Al vaciar al primer rival quedan 140 fichas. **EXTRAER** concede 20 créditos; resultado → VOLVER AL MAPA conserva 20. Reabrir no suma otros 20.

Para victoria final, recrear Scenario 0 y repetir victoria preparada/REPARTIR, eligiendo CONTINUAR en rivales 1–3. Si una victoria no vacía al rival, preparar otra entre manos. Progresión esperada 100 → 140 → 200 → 300 → 450; jefe extrae automáticamente 175 créditos, sin quinto rival. VOLVER AL MAPA → Taller/Tienda → comprar ojo 75 deja 100. Reiniciar conserva 100 y dos unidades. Casos 6/7 comprueban directamente mapa tras un terminal guardado.

### H7-08 — Desbloquear una ubicación

Scenario 1 nuevo. Seleccionar **ACCESO DEV**, que conduce al taller real. Panel: coste 100 PROVISIONAL y saldo 175. **DESBLOQUEAR** deja 75 y muestra recibo. Doble clic no cobra otra vez ni entra automáticamente. VOLVER AL MAPA → seleccionar de nuevo → ENTRAR AL TALLER. F8/Resume Saved/F6: sigue disponible con 75. DEV/RESTABLECER ACCESOS bloquea solo este acceso sin reembolso ni cambios de inventario.

Scenario 2: mismo coste 100 y solo 50 disponibles; acción deshabilitada, sin cobro. En el mapa normal los sectores 02/03 **no se venden todavía**, porque no tienen contenido; no representan casinos nuevos. Esto respeta D-059. Precios, nombres y contenidos definitivos permanecen abiertos para H11.

### H7-09 — Persistencia y migración

Reanudar casos 1 y 0 después de comprar/equipar: créditos, unidad y acceso se mantienen. Cerrar durante una run y reabrir con Resume Saved muestra su misma fase/mazo/consulta, no una run nueva. Caso 5 → Pedir: la carta real 4 consultada lleva 13 → 17; aparece oferta ×2. Aceptar roba la siguiente real 2 y deja 19; Plantarse resuelve normalmente. No se puede consultar de nuevo ni robar al reiniciar. Caso 4 conserva mesa heredada/consulta; tras terminar, iniciar run requiere confirmar abandonar únicamente fichas heredadas. Casos 6/7/8 reabren mapa con recompensa o pérdida conservada y sin repartir.

Migración v2/v3 y fallos de escritura/corrupción se probaron con archivos aislados; no dañes tu perfil para repetirlos manualmente. Copias y resultados en V-048.

### H7-10 — Regresión y legibilidad

Jugar manos desde Casino 01: apostar/consultar ojo antes o durante el turno permitido, Pedir/Plantarse, esperar resultado y retirada completa. Debe volver a apuestas o decisión/resultado correcto H6; conservar entra en cooldown, perder elimina, PUSH mantiene 50/50. Distinguir créditos y fichas. Revisar cuerpo/arrastre/tienda/X-RAY y transiciones sin tapar acciones. Fixtures de ambos PUSH y natural siguen en la [guía H6](H6_REVIEW.md); su aceptación anterior no se reabre. Ratón y tacto simulado pasaron; prueba física móvil pendiente de H12.

## Cobertura automática del encargo

| Criterios del apartado 10 | Evidencia |
| --- | --- |
| 1–4: inicio y ubicaciones iniciales/bloqueadas | check_world_map, check_world_hub, check_world_navigation. |
| 5–8: compra única, descuento, insuficiencia, persistencia | run_world_tests (V-044), check_world_hub/recovery/process/review. |
| 9–12: compra, inventario, equipo y pérdida definitiva | check_world_hub/process/review; regresión H3/H4 V-045 conservada. |
| 13–14: casino inicia una vez, taller nunca inicia | check_world_navigation, check_world_hub. |
| 15–18: tres finales, retorno y recompensa única | check_world_hub/process/review, casos 6/7/8. |
| 19: guardados H6 | check_world_recovery, check_h6_entry, siete procesos. |
| 20: blackjack sin regresión | V-045 vigente; run completa, órganos y ×2 desde hub V-048. |

393 comprobaciones renderizadas en la matriz final, sin fallos; 419 headless incrementales registradas por ejecución y versión. No son casos distintos sumables. La regresión anterior de 3658 se conserva, no se afirma repetirla en esta reanudación. Importación y auditoría de documentación/integridad V-049.

## Evidencias reales disponibles

Capturas de Godot, no imágenes conceptuales. Archivos locales `.godot/` excluidos de Git:

- [Mapa 390×844](../.godot/h7-map-390x844.png), [mapa 450×800](../.godot/h7-map-450x800.png).
- [Selección de taller](../.godot/h7-navigation-workshop-selected.png), [selección de casino](../.godot/h7-navigation-casino-selected.png).
- [Básico tras pérdida](../.godot/h7-review-basic-after-loss.png), [tienda tras comprar con créditos ganados](../.godot/h7-review-shop-earned-credits.png).
- [Desbloqueo DEV](../.godot/h7-review-unlock-dev.png), [fondos insuficientes](../.godot/h7-review-insufficient.png).
- [Resultado del jefe](../.godot/h7-review-boss-result.png), [mapa con 175 ganados](../.godot/h7-review-map-earned-credits.png).
- [Legado con ojo](../.godot/h7-review-legacy-eye.png), [oferta tras consulta reanudada](../.godot/h7-review-risk-resumed.png).

Inventario completo: `h7-map-*.png` (5), `h7-hub-*.png` (12), `h7-review-*.png` (9), `h7-navigation-*.png` (2). No vídeo H7 nuevo. Materiales/edificios son geometría provisional autorizada; no arte final de todas las ubicaciones. La entrega artística fue aceptada por el propietario mediante APP-021/D-065.

## Archivos y sistemas de la entrega

Entrada: project.godot/world_hub.tscn. Mundo: scripts/world/world_hub, world_map_view, world_location, world_catalog, world_unlocks, world_marker_icon y resources/world/world_map.tres. El prototipo ya aportaba adaptadores en PlayerProfile/SaveCodec/GameController/RunPanel/TableUI; se reutilizan sin cambiar economía, mazo, órganos ni tienda en esta reanudación.

Pruebas/demo: tests/run_world_tests, check_world_map/hub/recovery/process/review/navigation, world_review.gd/.tscn y check_h6_entry. La prueba de navegación y su UID son nuevos; otras se amplían. Estado, roadmap, diseño, decisiones, changelog, README, dirección artística, planes/revisiones/aprobaciones y validación sincronizados. Assets/crupier H5 y prompt_continuar.txt del usuario conservados.

## Pendientes y aceptación

No hay fallos técnicos bloqueantes conocidos en el alcance probado. Aprobación expresa APP-021 recibida; H7 COMPLETED, sin revisión de cierre pendiente. Sin Android/iOS físico, rendimiento térmico ni escucha humana probados. Catálogo/precios/edificios definitivos siguen PROPOSED; no bloquean el mecanismo validado con acceso DEV ni autorizan vender contenido ausente. H8 no se inicia.

**Respuesta recibida:** «Apruebo APP-021: acepto y cierro H7; H8 sin iniciar». D-065 registra el cierre; no autoriza otro hito ni commit.
