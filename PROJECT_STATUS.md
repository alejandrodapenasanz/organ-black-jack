# Estado operativo de Organ Blackjack

Última actualización: **2026-10-18, Europe/Madrid**. Fuente: inspección del proyecto y ejecuciones actuales, no solo el historial del chat.

## Información general

- **Hito activo:** H0 — IN_PROGRESS, rectificación documental y Git local autorizados. **Último hito cerrado: H1 — COMPLETED**, aprobado por el usuario el 2026-10-18 (D-010). H2–H8 siguen NOT_STARTED.
- **Tarea activa:** H0-T04 — IN_PROGRESS. Git inicializado e identidad facilitada por el usuario configurada localmente; preparando/verificando el primer commit autorizado (D-015). H0-T03 y H1-T08 siguen DONE.
- **Último commit estable:** aún ninguno en esta instantánea previa al primer commit. Repositorio local en `C:\dev\organ-black-jack`, rama `master`, sin remotos. El hash real y cierre de la tarea se registrarán después de crear y verificar el commit.
- **Estado general:** prototipo Windows jugable; blackjack, pulido y regreso automático a apuestas comprobados. Sin órganos, inventario, tienda, runs, extracción, progresión, guardado ni arte 3D final.
- **Godot real:** `4.7.2.stable.official.ed1daf0bf`; Mobile/D3D12 y Jolt. Proyecto declara familia 4.7. La emulación de ratón desde tacto está activa por defecto efectivo, aunque no figure como ajuste explícito.
- **Última ejecución de pruebas:** 2026-10-18; V-001–V-005 en [docs/VALIDATION.md](docs/VALIDATION.md). Importación correcta; 5409 comprobaciones principales, 88 de UI, 836 de resolución headless y 863 de resolución con D3D12/capturas; cero fallos.
- **Bloqueos técnicos conocidos de H1:** ninguno reproducido. Pulido/cierre H1 aprobados; ninguna tarea H1 pendiente. Git local autorizado por D-015; inicio de H2 y GitHub/remote/push (INF-T01) requieren autorización independiente.
- **No verificado:** dispositivos Android/iOS, áreas seguras y tacto físicos, exportaciones/firma y rendimiento móvil. El guardado aún no existe. Se siguen en H8/H3.

## Resumen de todos los hitos

Contadores según [ROADMAP.md](ROADMAP.md): verificadas incluye DONE; pendientes incluye todas las no DONE, también aceptación y bloqueos.

| Hito | Nombre | Estado | Total | Completadas | Verificadas | Pendientes | Bloqueadas | Detalle |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | --- |
| H0 | Configuración y entorno | IN_PROGRESS | 4 | 3 | 3 | 1 | 0 | [H0](ROADMAP.md#h0) |
| H1 | Blackjack funcional y pulido | COMPLETED | 8 | 8 | 8 | 0 | 0 | [H1](ROADMAP.md#h1) |
| H2 | Órganos y apuestas | NOT_STARTED | 6 | 0 | 0 | 6 | 0 | [H2](ROADMAP.md#h2) |
| H3 | Inventario, equipamiento y reemplazos | NOT_STARTED | 6 | 0 | 0 | 6 | 0 | [H3](ROADMAP.md#h3) |
| H4 | Taller, tienda y catálogo | NOT_STARTED | 5 | 0 | 0 | 5 | 0 | [H4](ROADMAP.md#h4) |
| H5 | Runs, rivales, extracción y economía | NOT_STARTED | 7 | 0 | 0 | 7 | 0 | [H5](ROADMAP.md#h5) |
| H6 | Casinos y recompensas | NOT_STARTED | 5 | 0 | 0 | 5 | 0 | [H6](ROADMAP.md#h6) |
| H7 | Entorno 3D y presentación | NOT_STARTED | 5 | 0 | 0 | 5 | 0 | [H7](ROADMAP.md#h7) |
| H8 | Optimización, móviles y distribución | NOT_STARTED | 6 | 0 | 0 | 6 | 0 | [H8](ROADMAP.md#h8) |

**Infraestructura diferida, fuera del alcance H0:** INF-T01 (GitHub), TODO: total 1, completadas 0, verificadas 0, pendientes 1, bloqueadas 0. [Detalle](ROADMAP.md#infra). Total del catálogo: 52 tareas de hitos + 1 transversal = 53; ningún ID anterior eliminado o renumerado.

## Tarea documental transversal

### H0-T03 — Contexto persistente

Estado: DONE

- **Descripción/archivos:** seis documentos raíz, README y `docs/VALIDATION.md`.
- **Implementado:** protocolos, tareas H0–H8, estados, criterios, preguntas, trazabilidad histórica y evidencia de suites actuales.
- **Pendiente:** nada de esta tarea; mantenimiento continuo según AGENTS. El versionado se sigue por separado en H0-T04.
- **Pruebas/resultado:** inspección y V-001–V-005 satisfactorias; V-006: ocho documentos, 52 tareas, nueve hitos, diez decisiones, doce preguntas (una resuelta) y 26 hashes, sin inconsistencias detectadas ni cambios de fuentes.
- **Criterios:** documentación coherente que permita reanudar sin chat, con evidencia y sin cambios de gameplay.
- **Dependencias:** encargo e inspección. **Bloqueos:** ninguno. **Decisiones del usuario:** ninguna necesaria para documentar lo conocido; las desconocidas se registran abiertas.

### H0-T04 — Git local y primer commit estable

Estado: IN_PROGRESS

- **Descripción/archivos:** `.gitignore`, configuración local `.git/config`, documentos persistentes y primer snapshot de fuentes/UID/escenas/assets del H1 verificado.
- **Implementado:** repositorio inicializado sin historia anterior, identidad de autor facilitada por el usuario y configurada solo localmente, exclusiones ampliadas; D-011–D-015 y criterios H2–H6 rectificados. D-009 sigue PROPOSED; H2–H8 siguen TODO/NOT_STARTED.
- **Pendiente:** validar y preparar contenido, crear el primer commit autorizado y comprobar objeto/árbol/historial/autor/remotos; solo entonces pasar esta tarea a DONE y H0 a READY_FOR_REVIEW.
- **Pruebas/resultado:** auditoría previa V-001–V-006 conservada; suites Godot no repetidas, 26 hashes de fuentes intactos. V-007 pasó: 8 documentos, 53 tareas, 15 decisiones, 12 preguntas, 39 candidatos, 11 UID, 19 exclusiones y 0 fallos. Pendiente comprobar índice y commit antes de cerrar la tarea.
- **Criterios:** commit local real de H1 y documentación actualizada, exclusiones efectivas, UID conservados, sin secretos detectados ni remote/push, identidad real y referencia verificable. No basta con `git init` para dar la tarea por terminada.
- **Dependencias:** H0-T03 y D-015, autorización recibida; identidad recibida. **Bloqueos:** ninguno pendiente tras resolver identidad y propietario de `.git` (detalle en validación). **Decisiones pendientes:** solo cierre de H0 tras verificar; no repetir autorización para commit local.
- **Autorreferencia:** el hash no puede incluirse literalmente en el mismo commit que lo determina. Esta instantánea precommit conservará el estado previo; después se anotarán hash real, resultados y estados finales en los documentos operativos, sin un segundo commit para registrar ese hash. El diff documental posterior será explícito, no un cambio de gameplay.

## Rectificación confirmada y cuestiones abiertas

D-011: cuatro rivales con jefe 4 y Continuar/Extraer tras 1–3. D-012: COMMON/RARE recomprables con descuento tras descubrimiento según reglas comerciales; UNIQUE sin recompra normal. D-013: cero o un órgano, no sustituible, separado de fichas. D-014: habilidad manual solo durante turno propio. D-015: primer commit local autorizado, GitHub separado.

Q-H2-02, Q-H4-01, Q-H5-01 y Q-H6-01 parcialmente resueltas; Q-H1-01 resuelta y siete preguntas pendientes (once conservan cuestiones abiertas). Faltan primer órgano/efecto/usos/costes, selección/confirmación/reutilización/caso sin activar, política condicional de cartas, anatomía/guardado, contratos monetarios, precios/descuentos, derrota de rivales y recompensas, UNIQUE especial, arte/plataformas. No se solicitan ahora decisiones de H4–H8.

H2 debe poder seguir probándose tras perder el primer órgano sin implementar H3; identidad persistente y contratos inventario/comercio/recompensas se acordarán en las tareas indicadas. UI mínima puede acompañar cada mecánica; H7 conserva el arte definitivo. Importes 10–40 confirmados solo para H1.

## Seguimiento detallado del último hito activo: H1

Las tareas básicas DONE se apoyan en código/pruebas y la confirmación previa de funcionamiento. La aceptación del pulido y cierre formal se obtuvo separadamente en esta sesión: D-010. No hay autorización para el siguiente hito.

### H1-T01 — Cartas, baraja y puntuación

Estado: DONE

- **Descripción/archivos:** `scripts/core/playing_card.gd`, `deck.gd`, `hand.gd`; cartas únicas y puntuación.
- **Implementado:** 52 cartas, mezcla, peek/extracción, valores y ases flexibles; natural de dos cartas.
- **Pendiente:** nada dentro de H1-T01; política de sustitución por habilidades en H2-T04.
- **Pruebas/resultado:** V-002, ases, figuras, naturales, baraja, mezcla y conservación de cartas: PASS.
- **Criterios:** valores correctos y extracción sin duplicados; satisfechos.
- **Dependencias:** H0-T02. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para esta tarea.

### H1-T02 — Motor, reglas y turnos

Estado: DONE

- **Descripción/archivos:** `scripts/core/blackjack_engine.gd`; resolución independiente de UI.
- **Implementado:** seis estados, hit/stand, crupier S17, naturales prioritarios, exceso/empates, rechazo fuera de fase y accesos técnicos para futuras habilidades.
- **Pendiente:** nada de reglas básicas; no hay rivales configurables ni habilidades activas.
- **Pruebas/resultado:** V-002, comparación, naturales, S17, 21 no natural y transiciones: PASS.
- **Criterios:** reglas G-BJ-01–G-BJ-06 y transiciones válidas; satisfechos.
- **Dependencias:** H1-T01. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para H1-T02.

### H1-T03 — Apuestas y liquidación

Estado: DONE

- **Descripción/archivos:** `scripts/core/blackjack_engine.gd`; compromiso y saldo entero.
- **Implementado:** 100 iniciales, pares 10–40 asequibles, devolución/premio único, ajuste de apuesta al saldo y game over bajo 10.
- **Pendiente:** nada del prototipo; moneda persistente y extracción en H5.
- **Pruebas/resultado:** V-002/004/005, pagos, apuestas inválidas, saldo impar, doble acción y ajuste 20 → 14 con saldo 15: PASS.
- **Criterios:** sin negativos ni doble liquidación; neto y retorno bruto correctos; satisfechos.
- **Dependencias:** H1-T02. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para H1-T03.

### H1-T04 — Mesa provisional y controles

Estado: DONE

- **Descripción/archivos:** `casino_table.tscn`, `scenes/table_ui.tscn`, `scripts/ui/`, `scripts/systems/game_controller.gd`, `project.godot`.
- **Implementado:** UI vertical, carta oculta, controles, bloqueo de entrada, fin de partida y reinicio.
- **Pendiente:** tacto/áreas seguras físicos en H8-T02; no se atribuye esa validación a H1.
- **Pruebas/resultado:** V-002 escena; V-003 eventos de ratón/layout; V-005 render/capturas: PASS en Windows.
- **Criterios:** manos completas, acciones según estado y UI dentro de ventanas ensayadas; satisfechos para el prototipo.
- **Dependencias:** H1-T03. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para la mesa básica.

### H1-T05 — Regresión automatizada

Estado: DONE

- **Descripción/archivos:** `tests/run_tests.gd`, `tests/check_ui.gd`, `tests/check_resolution.gd`.
- **Implementado:** pruebas autónomas, 500 manos deterministas, integración controlador/mesa, nueve escenarios de cierre y códigos de salida.
- **Pendiente:** ampliar cuando cambien funcionalidades; no repetir por rutina si la evidencia sigue aplicando.
- **Pruebas/resultado:** V-002–V-005 ejecutadas en esta auditoría, cero fallos; límites y comandos en el registro de validación.
- **Criterios:** cobertura requerida por H1, ejecución satisfactoria y evidencia real; satisfechos.
- **Dependencias:** H1-T01–H1-T04. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna técnica.

### H1-T06 — Animación de resultado y retirada

Estado: DONE

- **Descripción/archivos:** `scripts/ui/table_ui.gd`, `scripts/ui/hand_view.gd`, `scripts/systems/game_controller.gd`, `scenes/table_ui.tscn`, `tests/check_resolution.gd`.
- **Implementado:** resultado por color, neto, contador, pausa, pila central y fade; desaparecen las cartas visuales sin modificar manos del motor.
- **Pendiente:** nada; Q-H1-01 resuelta mediante D-010.
- **Pruebas/resultado:** V-004/005, resultado, interpolación, recogida, inputs repetidos y mazo: PASS; capturas de resultado/pila/mesa vacía revisadas.
- **Criterios:** secuencia, neto y mesa vacía comprobados; presentación aceptada por el usuario en D-010.
- **Dependencias:** H1-T04/05. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna en este alcance.

### H1-T07 — Regreso directo a apuestas

Estado: DONE

- **Descripción/archivos:** `scripts/systems/game_controller.gd`, `scripts/ui/table_ui.gd`, `tests/run_tests.gd`, `tests/check_resolution.gd`.
- **Implementado:** después de recoger, BETTING o GAME_OVER; apuesta conservada/ajustada, selector editable y reparto manual; señal/acción Siguiente mano eliminada.
- **Pendiente:** nada; flujo aceptado mediante D-010.
- **Pruebas/resultado:** V-002/004/005, espera, retorno sin clic ni reparto automático, apuesta editable, ajuste y game over: PASS; captura de mesa vacía con Repartir revisada.
- **Criterios:** requisitos cumplidos técnicamente y aceptados en D-010.
- **Dependencias:** H1-T06. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para H1. El punto de decisión posterior queda en el controlador para H5.

### H1-T08 — Aceptación y cierre de H1

Estado: DONE

- **Descripción/archivos:** revisar H1 en `ROADMAP.md`, esta ficha, `docs/VALIDATION.md` y el juego actual.
- **Implementado:** evidencia revisada y aprobación explícita registrada en D-010; H1 cerrado.
- **Pendiente:** nada. Nuevos cambios deberán recibir tareas propias y conservar este cierre histórico.
- **Pruebas/resultado:** V-001–V-005 satisfactorias; respuesta del usuario: «Aprobar el cierre de H1; H2 sigue sin iniciar» (2026-10-18).
- **Criterios:** tareas obligatorias DONE, aceptación cumplida, pruebas vigentes, sin bugs bloqueantes y cierre expresamente autorizado.
- **Dependencias:** H1-T01–H1-T07, todas DONE. **Bloqueos:** ninguno. **Decisiones pendientes:** ninguna para cerrar H1; H2 no autorizado.

## Hallazgos y pendientes fuera de H1

- **Git local:** H0-T04 en curso autorizado; no hay remote. INF-T01 separa la configuración futura de GitHub. La auditoría inicial sin Git se conserva como evidencia histórica.
- **Sin TODO/FIXME de implementación encontrados**; «TODO EMPIEZA CON UNA APUESTA» es texto visible. No prueba ausencia absoluta de bugs.
- **Accesos de habilidad sin órganos:** capacidad deliberadamente parcial; Q-H2-01/02/03 debe definir usos y política de cartas.
- **Sin persistencia, export presets ni paquetes móviles:** H3-T05 y H8-T04. `Node3D` sin entorno/arte final: H7.
- **Dudas de producto:** registro Q-H2-01 a Q-H8-01 en [GAME_DESIGN.md](GAME_DESIGN.md); no se rellenan valores desconocidos.
- `prompt_continuar.txt` ya existía y se conserva; sus referencias documentales ahora pueden resolverse.

## NEXT_ACTION

**Acción autorizada en curso: completar H0-T04.** Verificar documentación, fuentes sin cambios y exclusiones; revisar índice, crear un único commit local, verificarlo y registrar su hash real. H0 quedará READY_FOR_REVIEW y se solicitará aprobación de cierre, sin marcarlo COMPLETED por iniciativa del agente.

- **Revisar:** estado Git, `.gitignore`, identidad local, índice, V-007 y documentos rectificados. No repetir suites Godot si los hashes de fuentes siguen coincidiendo y no hay otra causa.
- **Tras verificar el commit:** actualizar estados/contadores y referencia real. No crear commits adicionales solo para autorreferenciar el hash. GitHub/remote/push siguen sin autorización.
- **Primera tarea propuesta para H2, sin ejecutarla:** H2-T01. Tras autorización separada, elegir órgano/efecto y resolver usos, posibles costes, selección/confirmación, reutilización, no activación y continuidad tras pérdida; Q-H2-03 solo para sustitución. Las reglas D-013/014 ya están confirmadas y no se vuelven a preguntar.

## INTERRUPTED_WORK

**No hay gameplay parcial ni H2 iniciado.** H0-T04 está en ejecución documental/Git: documentos rectificados, repositorio e identidad preparados; faltan preflight final, commit y verificación posterior. Si se interrumpe, comprobar primero `git log`/estado para no crear otro commit si ya se completó; continuar desde NEXT_ACTION sin repetir el cierre H1. La autorización local D-015 sigue vigente.
