# Auditoría H12

Auditoría inicial2026-11-01 y actualización2026-11-04. Código inspeccionado, importación salida0; regresión headless final99651checks/0fallos. No se confunde aceptación histórica con pruebas nuevas.

| Hito | Estado documental | Estado real inspeccionado | Pruebas reproducibles | Bloqueos de release |
| --- | --- | --- | --- | --- |
| H0 | COMPLETED | Godot4.7.2, entrada world_hub, Mobile/D3D12; sin plugins/autoloads | Importación actual y check_h6_entry | Exportación móvil ausente |
| H1 | COMPLETED | Motor, S17,52cartas, ases, pagos, bloqueo y recogida | run_tests/check_resolution | Ninguno detectado en reglas |
| H2 | COMPLETED | Ojo real/peek, pérdida/cooldown/PUSH50:50 | run_organ_tests/check_organs | Tacto físico pendiente |
| H3 | COMPLETED | Identidad/equipo/básico, guardado atómico y recuperación explícita | run_inventory_tests/run_save_tests/check_save_process | Ciclo móvil físico pendiente |
| H4 | COMPLETED | Compra por75, confirmación única, básico gratuito | run_shop_tests/check_shop_process | Ninguno detectado |
| H5 | COMPLETED | Escena3D, anatomía/atlas/CRT, inventario ilustrado | check_visual_refinement/check_organ_sequences | Arte/audio aceptados previamente, no FINAL de release |
| H6 | COMPLETED | Run4, reserva, medias fichas, extracción, ×2 | run_economy_tests/run_run_save_tests/check_run_process | Balance provisional |
| H7 | COMPLETED | Mapa3D/taller/runs; H12 extiende safe areas a mesa/paneles | run_world_tests/check_world_* | Tacto/áreas seguras físicas pendientes |
| H8 | COMPLETED | Cola/presión/fases/habilidades/ofertas/guardado | run_*pressure*,run_*phase*,run_pipeline_rules_tests | Ninguno detectado |
| H9 | COMPLETED | Siete familias, reloj monotónico e inyectable, pausa/abandono Collar | run_h9_* / check_h9_* | Suspensión física pendiente |
| H10 | COMPLETED | Casino01,4identidades/objetivos, bonus75 único | run_h10_tests/check_h10_casino | Mezcla/balance provisionales |
| H11 | COMPLETED | Casino02–04,12rivales, cadena/precios/premios/guardado10 | run_h11_*/check_h11_* | Balance/arte/audio finales pendientes |

## Hallazgos y prioridades

No P0 en inspección inicial; H12-B008 apareció durante desarrollo, se reprodujo y corrigió. Regresión headless final sin fallos. P1/P2 y carencias se registran en [BUG_REGISTER](BUG_REGISTER.md). README conserva afirmaciones antiguas de un casino/guardado9: rectificar instrucciones actuales preservando historia.

Economía: enteros en medias fichas (SCALE2), apuestas ordinarias en fichas enteras y natural exacto3:2. Residual impar solo permite all-in; pago limitado a reserva antes de fracciones (D-055/070). Créditos permanentes separados; no sustituir por el uso coloquial del prompt. Reglas Last Organ y abandono Collar siguen D-071/072.

Persistencia: JSON envelope/checksum, temporal+rename, validación previa a reconstrucción, copias migración; no recupera silenciosamente una copia que resucite órganos. La auditoría inicial encontró ajustes ConfigFile no atómicos y sin tutorial; H12 añade almacenamiento atómico, validación, reintento y guía sin modificar JSON de juego. Sin servicios de red, plugins, autoloads ni dependencias runtime externas detectados en scripts/configuración; auditoría de paquete móvil pendiente.

Presentación: no splash/menu separado; el mapa ya es entrada. Reutilizarlo para ajustes/reglas. No añadir pantalla redundante. ES visible, diálogos EN y fallback CAT; no interfaz completa EN/CAT. Recursos procedurales y3imágenes generadas documentados en assets/README. No borrar atlas/card_view/fixtures por aparentar no uso: cargas dinámicas y compatibilidad los conservan.

Entorno: Windows, Godot4.7.2.stable.official.ed1daf0bf, Python3.13.15. No SDK/JDK/adb/export_templates encontrados en PATH/rutas habituales. Sin macOS/Xcode/dispositivos accesibles. Preparar presets y comandos con bloqueos explícitos; no declarar builds.

## Resultado y siguiente unidad

Ajustes, guía, áreas seguras, pausa/back, licencias, optimización de mapa, simulación, presets y documentación implementados. [Informe/gates](../release/RELEASE_READINESS.md). QA de escritorio respaldado por manifiestos; falta la matriz física, builds y decisión artística. No se repite trabajo verificado salvo cambios relevantes.
