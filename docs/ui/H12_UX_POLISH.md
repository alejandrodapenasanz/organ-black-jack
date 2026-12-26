# H12 — UX y aprendizaje contextual

Implementado en Windows/Godot 4.7.2, 2026-11-01–04. Evidencia V-092–094; validación física pendiente. Se conserva el mapa como entrada, la estética industrial, la mesa3D y los resultados liquidados por el modelo.

| Recorrido | Cambio y resultado observable |
| --- | --- |
| Mapa → Ajustes / Guía | Un único menú compartido con la mesa, accesible fuera de la run. No recrea perfil, saldo ni mundo. |
| Primera experiencia | Consejo opcional según contexto; no bloquea el primer reparto. Catorce temas consultables, leídos persistentes y siguiente consejo aún no completado. |
| Mesa / órganos / resultado | Explica cartas/ases, pedir/plantarse, fichas frente a créditos, natural3:2, límites por reserva, órgano comprometido y pérdidas permanentes. |
| Encuentros | Presión/fases sin revelar umbrales secretos; continuar/extraer, taller, mapa y contrato especial del Collar. |
| Créditos | Avisos de motor/componentes obtenidos de Engine, consultables offline en el mismo menú. |
| Ajustes | Silencio, ambiente/música y efectos independientes; movimiento reducido; límite30/60FPS persistente. |
| Atrás / Escape | Cierra ajustes, vuelve de tienda, cierra taller/cancela arrastre, cierra destino seleccionado o pausa run; no extrae ni abandona automáticamente. |
| Pausa ordinaria | Overlay con reanudación explícita; pérdida de foco/suspensión solicita pausa. Bloquea acciones de gameplay mientras existe. |
| El Collar | Mantiene D-071: pausa propia, tiempo real y abandono al reabrir. Consultar ajustes no pausa por sí solo; advertencia visible. |
| Pantallas estrechas / notch | Área segura compartida en mapa, mesa, ajustes, inventario, tienda, ofertas y resumen; texto desplazable y salida accesible. |

`PlayerGuide` contiene los textos; `PresentationPreferences` conserva claves anteriores y se guarda por temporal+rename en `<perfil>.presentation.cfg`. Un archivo incompleto/corrupto no se sustituye silenciosamente. Error y reintento se muestran; no modifica JSON de gameplay ni su versión. Los controles principales de paneles se amplían a132 unidades lógicas:44px en ventana360 con ancho lógico1080. Los puntos físicos requieren comprobar densidad real.

## Revisión reproducible

Ejecutar `tests/check_h12_release.gd` mediante el runner H12. Usa `.godot/h12-release`, no el perfil normal. Prueba cinco ventanas360×640/390×844/450×800/768×1024/1280×720, insets simulados, ajustes reabiertos, pausa y un resultado conservando snapshot. Las capturas `.godot/h12-*.png` son del juego renderizado, no mockups.

Para inspección interactiva aislada: abrir `tests/world_expansion_review.tscn`, Resume Saved desmarcado, F6; Ajustes→Guía, leer tema, cerrar/reabrir. Desde una mesa ordinaria, Escape→Reanudar. Desde mapa/taller, Atrás recorre la jerarquía. No se exige al propietario repetir suites técnicas.

## Límites

Interfaz de producción en español; diálogos EN existentes y fallback CAT no equivalen a traducción completa. No se anuncia soporte EN/CAT en tienda. No se implementa cambio de velocidad de las secuencias: alteraría la relación con el tiempo real del Collar; movimiento reducido ya reduce desplazamiento de cámara. Sin vibración ni flashes nuevos. Validar contraste en pantalla de móvil, lectura con brillo bajo, tamaño táctil y lector de pantalla antes de hacer afirmaciones de accesibilidad completa.
