# Pruebas H11

Godot4.7.2.stable.official.ed1daf0bf, Windows; renderer Mobile/D3D12 NVIDIA RTX4050 Laptop. Sin dispositivo Android/iOS ni exportación. Todos los perfiles de prueba bajo `.godot/`; no se modifica `user://organ_profile.json`.

| Suite | Cobertura |
| --- | --- |
| run_h11_world_tests | AND/OR/flags/conteo, referencias/ciclos, compra condicionada/doble, lobby10 y flags ilegítimas |
| run_h11_content_tests | Doce rivales, jefes, extracción1–3, derrota en cada posición, replay/reapertura, críticos, recibos y casino desconocido |
| run_h11_shop_tests | Pérdida/básico gratuito/recompra75/equipo por ID en tres casinos; COMMON/RARE/UNIQUE heredados |
| run_h11_balance_tests | 192 runs con mazos sembrados por política; mínima y `--aggressive` máxima legal |
| check_h11_process | Diez procesos: primera victoria01, pago/entrada02, mano interrumpida, ojo03 interrumpido, premio, Collar04 reabierto/abandono/reintento,4 recibos/3 flags |
| check_h11_world | UI mapa/cuatrocasinos/taller/regreso01, cinco ventanas, compra doble, fallo de guardado de compra y bonus,40 capturas, apariencias/diálogos |
| validate_h11.py | Regresión H0–H10 con los nuevos casos y manifiestos separados |

Ejecución: `python tools/validate_h11.py --godot <ruta consola Godot> --mode headless` y después `--mode rendered`. Para una corrección concreta usar `--only <suite>`. No ejecutar ambos modos a la vez: comparten perfiles de prueba. Cada fila del manifiesto conserva comando, log, salida y checks. Las mediciones ya ejecutadas pueden conservarse al repetir solo las suites afectadas; nunca inventar una ejecución.

Recorrido visual aislado: abrir `tests/world_expansion_review.tscn`, seleccionar nodo WorldExpansionReview, Casino Number2–4, Resume Saved desmarcado, F6. El preset concede solamente acceso DEV dentro de `.godot/h11-review`, no progreso ni premios reales. INICIAR RUN; DEV→PREPARAR WIN→REPARTIR fuerza cartas de prueba. Aceptar ofertas y seleccionar ojo son acciones explícitas. Para comprobar la ruta económica real usar F5 con perfil propio o `check_h11_world`, que completa01 y compra02/03/04 con sus ingresos.

Revisar controles, escenarios, nombres, condiciones, extracción y final. El agente ejecuta las pruebas técnicas; la aceptación artística y el cierre expreso corresponden al propietario. Ver resultados actuales y límites en [VALIDATION](../VALIDATION.md) y [PROJECT_STATUS](../../PROJECT_STATUS.md).

Aceptación y cierre recibidos el 2026-11-01: APP-034 APPROVED/D-082, «Si, cerreamos h11». H11 COMPLETED. V-090 audita documentación e integridad de la entrega; conserva los resultados existentes sin repetir Godot ni exigir otra revisión del propietario.
