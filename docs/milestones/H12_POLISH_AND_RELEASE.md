# H12 — Polish, Optimization & Release

Autorizado D-083 el 2026-11-01; BLOCKED por plataformas al2026-11-06. Objetivo v1.0 Release Candidate, sujeto a evidencia. H0–H11 aceptados, sin reabrir sus cierres. La base real se preserva en `.godot/h12-before.json`; Git conserva el diff acumulado desde ab66892.

## Alcance y secuencia

1. H12-T01: auditoría de fuentes, herramientas, pruebas y activos; matriz H0–H11.
2. H12-T02: P0/P1 e integridad, regresión y propiedades.
3. H12-T03 y H7-T01–05: UX, aprendizaje contextual, accesibilidad y pulido audiovisual del contenido existente.
4. H8-T01–03 y H12-T04: matriz móvil, ciclo de vida, medición y balance reproducible.
5. H8-T04–06/H12-T05: preparación de exportación, QA, tiendas y gates.

No añadir casinos/familias/órganos ni alterar reglas. Ajustes técnicos equivalentes autorizados; balance/diseño relevante requiere decisión identificada. Dispositivos/firma/cuentas y assets finales se comprobarán antes de atribuir resultados.

## Entrega técnica, 2026-11-04

GateA PLAYABLE verificado en Windows. B/C bloqueados por herramientas/dispositivos, builds y datos de distribución; arte aceptado por D-084. Regresión104ejecuciones/99651checks headless y10/1500D3D12,0fallos;12capturas H12,384runs de balance, pack independiente12checks. V-091–096 en [VALIDATION](../VALIDATION.md). Ninguna prueba física ni build móvil se infiere de estos resultados.

Implementación: guía14temas, preferencias atómicas compatibles y mezcla independiente, límite30/60, pausa ordinaria/back/foco, áreas seguras compartidas/paneles responsivos y controles132, licencias offline, mapa estático invalidado al cambiar, branding vectorial/variantes de exportación. No cambios en modelos de blackjack/encuentros/órganos/economía, catálogo, guardado10, probabilidades, contenido o renderer.

Archivos principales nuevos: `scripts/ui/mobile_safe_area.gd`, `presentation_preferences.gd`, `presentation_options.gd`, `player_guide.gd`; tests de preferencias/UI/balance/pack/performance H12; tools de auditoría/runner/preflight/iconos, `export_presets.cfg` y `assets/branding`. Adaptados TableUI, GameController, WorldHub/WorldMapView, TablePresentation y paneles de inventario/tienda/oferta/resumen/HUD. `tests/check_world_map.gd` conserva su fixture históricoH7; mundo actual tiene QA H11. `project.godot` solo cambia referencia de icono. UID y base previa conservados.

## Documentos de entrega

| Área | Documento |
| --- | --- |
| Auditoría / bugs | [H12_AUDIT](../quality/H12_AUDIT.md), [BUG_REGISTER](../quality/BUG_REGISTER.md) |
| UX / accesibilidad | [UX](../ui/H12_UX_POLISH.md), [checklist](../accessibility/ACCESSIBILITY_CHECKLIST.md) |
| Rendimiento / balance | [medidas](../performance/MOBILE_PERFORMANCE.md), [simulaciones](../balance/H12_BALANCE_REPORT.md) |
| Arte | [inventario](../art/FINAL_ASSET_INVENTORY.md), [APP-035](../release/H12_REVIEW_DECISIONS.md) |
| Plataformas | [Android](../release/ANDROID_RELEASE.md), [iOS](../release/IOS_RELEASE.md) |
| Tiendas / privacidad | [metadatos](../release/STORE_LISTINGS.md), [privacidad](../release/PRIVACY_AND_PERMISSIONS.md) |
| QA / gates | [plan](../testing/H12_TEST_PLAN.md), [informe final](../release/RELEASE_READINESS.md) |

## Pendientes reales

APP-035 APPROVED/D-084: presentación/audio actuales e icono aceptados con excepción v1.0, sin FINAL por defecto. Unidad artística consolidada; no volver a preguntar. Q-H8-01: concretar equipos reales y medir antes de fijar mínimos. ToolchainAndroid/JDK/templates y Mac/Xcode/firma ausentes; APK intentado con salida1 explícita, ZIP de contenido no equivale a APK. Identidad/cuentas/URL de soporte y privacidad, capturas móviles, rating/cuestionarios, escucha crítica y aceptación de candidato/publicación pendientes.

No se cierra H12 ni se marca RC. Diez tareas DONE: cinco unidades nuevas y cinco artísticas aceptadasD-084; seis de plataforma/entrega pendientes. Las unidades nuevas concretan trabajo técnico/documental verificable; no absorben ni eliminan las once heredadas con sus criterios móviles/artísticos. No hay trabajo de código a medio aplicar; reanudar desde la siguiente tarea del estado operativo cuando se resuelva su dependencia.
