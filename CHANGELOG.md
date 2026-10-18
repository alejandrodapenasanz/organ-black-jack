# Historial de cambios significativos

Sin versión publicada. Las entradas anteriores al registro se reconstruyen del estado local y las solicitudes conservadas; no se les asigna una fecha de implementación o número de versión no comprobado. El estado real del primer commit autorizado está en PROJECT_STATUS; las entradas históricas sin Git no se reescriben como si ya hubieran estado versionadas.

## 2026-10-18 — Rectificación confirmada y versionado local

### Added

- D-011–D-015, aprobadas por el usuario: cuatro rivales por run; categorías COMMON/RARE/UNIQUE y recompra; máximo un órgano opcional; activación manual; autorización Git local. D-009 sigue PROPOSED.
- INF-T01 para GitHub posterior con autorización independiente, fuera del cierre H0. Se conservan las 52 tareas de hitos y sus IDs; 53 tareas contando infraestructura.
- Contratos por acordar de identidad persistente, inventario/recompensas y economía tienda/runs, sin sistemas anticipados.

### Changed

- Criterios de H2/H4/H5/H6 y dependencias H2–H6; preguntas parcialmente resueltas sin ocultar pendientes. Continuidad mínima de H2 tras pérdida, reemplazo definitivo H3, feedback mínimo por mecánica y arte final H7.
- Alcance monetario aclarado: 10–40 confirmado para H1, sin fijar balance de futuros casinos/rivales/runs.
- Git local inicializado e identidad configurada con datos del usuario; `.gitignore` ampliado para cachés, temporales, builds y credenciales. Primer commit autorizado sujeto a preflight; su resultado/hash real y estados posteriores constan en PROJECT_STATUS. No habrá un commit adicional solo para incluir su propio hash.
- H1 conserva COMPLETED; H2–H8 NOT_STARTED. Ninguna modificación de código, escenas o valores del blackjack. La documentación de cierre H0 se actualizará solo tras verificar el commit.

### Fixed

- Identidad Git ausente resuelta con datos expresos del usuario. El primer repositorio vacío creado bajo la cuenta del sandbox causó un error de propietario: se preservó en caché y se reinicializó bajo la cuenta de Windows del usuario, sin historia previa ni cambios globales de confianza.
- No se crean remotos ni se publica código; abrir el login del navegador, solicitado después, no autoriza esas operaciones. Verificación específica en V-007 y en la ficha H0-T04.

## 2026-10-18 — Sistema de contexto persistente

### Added

- `AGENTS.md`, `PROJECT_STATUS.md`, `ROADMAP.md`, `GAME_DESIGN.md`, `DECISIONS.md` y este historial; tareas estables H0–H8, protocolos de sesión, interrupción, preguntas y cierre.
- Registro de validación en `docs/VALIDATION.md` y preguntas de diseño pendientes. H0-T03.

### Changed

- README como guía de ejecución y mapa técnico, enlazado al estado y diseño canónicos.
- H1 auditado y presentado para revisión; posteriormente cerrado por aprobación expresa del usuario en esta misma sesión. H1-T06/07/08 a DONE; H2–H8 siguen sin iniciar. D-008 y D-010. No se borra el registro del paso por revisión.

### Fixed

- Diferencia entre cifras históricas y suites actuales documentada con nuevas ejecuciones; ausencia de repositorio Git registrada expresamente.
- No se modifica gameplay, escenas, pruebas de juego ni configuración; no se crea repositorio ni commit.

## Anterior al registro — Retorno directo a apuestas

### Changed

- Tras recoger las cartas se pasa a BETTING o GAME_OVER; apuesta conservada o ajustada al saldo y nuevo reparto exclusivamente manual. H1-T07; D-006 sustituye D-005.

### Removed

- Botón/acción Siguiente mano y bloqueo temporal asociado al cambio de ese botón a Repartir.

## Anterior al registro — Pulido del final de mano

### Added

- WIN/LOSE/PUSH/BLACKJACK, indicador de beneficio neto, contador interpolado, lectura del resultado y recogida central con desvanecimiento. H1-T06.
- Pruebas de fases visuales, saldo, entradas repetidas, mesa vacía, reinicio y conservación del mazo.

### Changed

- Saldo libre instantáneo sustituido por saldo total animado; la liquidación económica siguió en el motor. D-004 sustituye D-003.

## Anterior al registro — Prototipo de blackjack

### Added

- Núcleo modular, baraja de 52 cartas, ases flexibles, naturales, crupier S17 y estados de juego. H1-T01/02.
- Apuestas enteras, pagos 1:1/3:2, empates, fin de partida y reinicio. H1-T03/04.
- Mesa provisional vertical sobre la escena existente, cartas dibujadas y pruebas autónomas. H1-T04/05.

### Changed

- Configuración de escena principal y referencia vertical, conservando la escena 3D base y renderer. H0-T02.
