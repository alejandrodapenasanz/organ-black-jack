# H5 — Refinamiento visual y revisión del diseñador

**Entrega anterior V-030:** APP-015 recibió CHANGES_REQUESTED. Correcciones finales en [H5_CORRECTIONS](H5_CORRECTIONS.md); aceptadas y cerradas mediante APP-016/D-053, V-036. Esta guía conserva la entrega previa, no atribuye aprobación a APP-015.

Encargo D-050: conservar la dirección actual y refinar imagen, monitores, displays, inventario anatómico y secuencias del ojo. No autoriza otras habilidades, reglas/economía, H6 ni cierre. Base V-027 y snapshot .godot/h5-ref-before.json; no se repiten pruebas intactas sin motivo.

## Diagnóstico de la base

No hay shader de grano/dithering ni postproceso permanente. Dos atlas detallados con NEAREST y sin mipmaps generan aliasing al proyectarse sobre geometría pequeña; el SubViewport usa shrink 2 y HUD nearest. Monitores comparten PNG estático. Totales son Label 2D sobre el mundo. OrganVisual sigue instancias; inventario/equipo realizan operaciones en OrganEquipment/ReplacementSystem y guardado en GameController. Animaciones actuales son tweens cortos, no un coordinador de secuencias.

## Unidades y decisiones técnicas

1. T19: parametrizar muestreo/resolución/CRT, mipmaps y filtrado para reducir ruido, conservar atlas fuente; dos pantallas dinámicas de baja resolución con actualización limitada y datos claramente ambientales.
2. T21 (prioritario): maniquí sintético 3D con cinco hitboxes UI táctiles, bandeja de instancias y acciones contextuales. Arrastre y selección+ranura pasan por señales existentes; nada escribe inventario aparte. Validar de nuevo al soltar, aunque el estado haya cambiado durante el gesto.
3. T22/23 (prioritarios): secuenciador independiente, bloqueo visual combinado con bloqueo lógico, tokens de eventos y cleanup. Ojo entregado con instrumento, conservación/pérdida, X-RAY usando el resultado de OrganAbilitySystem. Omisión conserva pose final y estado real. Reabrir sincroniza sin repetir acciones económicas.
4. T20: dos dispositivos 3D próximos a cartas; texto legible, información pública/ases y pequeños destellos; quitar etiquetas visibles duplicadas. Considerar manos largas al posicionar carcasas.
5. T24: H5-REF-01–07, ratón y eventos táctiles sintetizados, regresión afectada, cinco resoluciones, capturas reales y guía. Móvil físico queda explícitamente sin comprobar.

Estas son elecciones técnicas dentro del encargo, no reglas nuevas. Implementación actual descrita a continuación; evidencia en VALIDATION. Renderer y versión conservados; atlas no se sustituyen por imágenes conceptuales. Los datos ficticios de los CRT no se usan para blackjack.

## Criterios de comprobación

| ID | Evidencia necesaria |
| --- | --- |
| H5-REF-01 | Capturas antes/después, monitores con gráficos/números/cambios y coste medido. |
| H5-REF-02 | Total público/oculta/ases/Hit/resultados/mesa vacía, sin HUD permanente duplicado; lectura vertical. |
| H5-REF-03 | Equipar/retirar/cancelar drag, compatibilidad/bloqueos, básicos, identidad/duplicados, reanudar, ratón/tacto y alternativa por selección. |
| H5-REF-04 | Instrumento/entrega/mancha, retorno cámara, compromiso único y cancelación segura. |
| H5-REF-05 | X-RAY temporal, carta consultada real, mazo/cursor invariantes, retorno y skip. |
| H5-REF-06 | WIN/LOSE/PUSH ambas ramas, cooldown, propiedad y vista sincronizadas, sin doble pago. |
| H5-REF-07 | Regresión pertinente H1–H4, tienda/equipo/créditos/guardado/navegación; logs reales. |

APP-014 recibió cambios solicitados; H5 sigue abierto hasta nueva aceptación expresa.

## Sistemas implementados

- **Claridad y monitores:** RetroSettings centraliza resolución, filtrado, tamaño/frecuencia CRT y scanlines. Atlas originales con mipmaps y LINEAR_WITH_MIPMAPS; mundo a media resolución y salida pixelada. No se añade grano/dithering. MedicalMonitor genera ECG, respiración, BPM y diagnóstico en dos SubViewports 384×224 a 10 Hz; datos marcados como simulación, sin RNG de juego. Se suspenden detrás de paneles.
- **Displays:** HandDisplay contiene carcasa, tornillos y pantalla 384×160. Recibe exclusivamente texto público de TableUI, nunca Hand o Deck. Respeta `10 + ?`, ases blandos y naturales. Actualiza al cambiar lectura, destello de 0.22 s. Labels HUD anteriores ocultos. Dispositivo del jugador en el borde frontal; encuadre algo más bajo para mostrarlo sin tapar cartas, incluidas manos de once cartas.
- **Maniquí:** AnatomicalStation representa las cinco ranuras de OrganEquipment en un soporte sintético 3D. OrganVisual sigue las instancias reales; no hay inventario paralelo. Renderiza al cambiar datos/tamaño o durante instalación. Las zonas del cuerpo y los botones laterales aceptan el mismo destino. Verde compatible, rojo incompatible, equipo atenuado en consulta.
- **Entrada:** InventoryPanel gestiona ratón y ScreenTouch/ScreenDrag, preview compacto y supresión del ratón emulado tras tacto. En la bandeja, un swipe vertical rápido desplaza la lista; mantener 180 ms antes de mover recoge la pieza, para que inventarios largos sigan siendo accesibles. Revalida al soltar; Escape, cierre, pérdida de foco o cambio de permisos cancelan el gesto. Alternativas: seleccionar pieza y pulsar ranura, EQUIPAR, GUARDAR PIEZA y BÁSICO GRATIS. Emite las operaciones H3/H4 existentes, sin duplicar unidades ni alterar guardado.
- **Secuencias:** OrganSequencePlayer coordina cámara, instrumento, órgano, audio, cartel y shader. Apuesta 1.35 s, visión 1.8 s, retorno/conservación/pérdida 0.75 s. Movimiento reducido fija cámara y acorta duración al 65%. OMITIR/cancelación aplican una sola vez la misma pose final. El ojo queda en bandeja, con impacto y mancha localizada; no se muestran heridas.
- **X-RAY:** usa la carta entregada por OrganAbilitySystem, representada como carta grande dentro de una visión fría con contornos/scanlines. Shader temporal de cinco muestras; no roba, sustituye ni predice otra carta. La indicación textual existente conserva la consulta después del efecto.
- **Autoridad:** GameController guarda el comando antes de iniciar la secuencia y bloquea acciones incompatibles. Fichas/órgano ya están liquidados antes del retorno/pérdida visual. Después, recogida y BETTING o GAME OVER. Reabrir restaura sin repetir apuesta/consulta ni premios. Si se cerró durante una resolución ya liquidada, puede volver a presentar su resultado y retirar cartas; nunca vuelve a liquidarlo. Core, SaveCodec, catálogo, pagos y formato de persistencia intactos.

## Revisión manual paso a paso

Abrir project.godot y `tests/visual_review.tscn`; seleccionar **VisualReview**, escoger **Scenario**, dejar **Resume Saved** desmarcado y pulsar **F6**. Perfiles aislados en `.godot/h5-review`, sin modificar el guardado normal de F5. Esperar a que termine cada animación o pulsar OMITIR. Para reanudar: F8, marcar Resume Saved y F6; para reiniciar ese caso, desmarcarlo.

| ID | Caso y pasos | Resultado esperado |
| --- | --- | --- |
| H5-REF-01 | Caso 0, observar mesa unos segundos; Inventario y volver. | Menos ruido constante, cara/mesa reconocibles, dos CRT con gráficos/números animados distintos de blackjack. |
| H5-REF-02 | Caso 2: Repartir → Pedir → Plantarse. Caso 7: Apostar ojo antes de Repartir. | Jugador 15 → 19; crupier `9 + ?` hasta revelación. Caso 7 BLACKJACK, 21. Lecturas físicas sin otro total flotante; vacías tras retirada. |
| H5-REF-03 | Caso 0: Inventario → arrastrar ojo instalado a bandeja → BÁSICO GRATIS → arrastrar especial almacenado al corazón y luego al ojo. GUARDAR PIEZA → seleccionar especial → pulsar OJO → INSTALAR EN OJO (confirmación D-051). F8/reanudar/Inventario. | Rechazo de corazón sin mutación; especial sustituye básico, que queda almacenado. Funcionan cuerpo y botones. Equipo/ambas unidades persisten. Durante mano solo consulta. |
| H5-REF-04 | Caso 0: Repartir → Apostar ojo. Intentar Pedir/otra apuesta durante la secuencia. Repetir usando OMITIR. | Instrumento deposita ojo/mancha y cámara retorna; un compromiso y ninguna carta extra. Antes del reparto, la selección sigue siendo retirable. |
| H5-REF-05 | Caso 2: Repartir → Apostar ojo → Consultar → esperar/OMITIR → Pedir → Plantarse. | X-RAY muestra 4 ♣; Pedir recibe exactamente esa carta, 15 → 19. Consulta única sin consumo; colores/cámara/controles se recuperan. |
| H5-REF-06 | Casos 0, 2, 3 y 4: Repartir → Apostar ojo; en 2 Consultar/Pedir; Plantarse. | 0 pierde órgano y 20 fichas; 2 conserva en cooldown y gana 20; 3 PUSH conserva disponible; 4 PUSH pierde órgano. PUSH neto 0 y un sorteo. Inventario sincronizado. |
| H5-REF-07 | Caso 0 tras perder: Inventario → BÁSICO GRATIS → Catálogo → DEV +300 → seleccionar ojo → confirmar 75 → volver → seleccionar compra → Equipar → volver. Repartir/Apostar/Consultar; F8/reanudar. Casos 5 y 6 para GAME OVER/migración. | Básico sin habilidad; compra deja 225 créditos y recupera habilidad con otra unidad. Reanudar conserva mazo/consulta/créditos/propiedad. Caso 5 no permite otra apuesta sin fichas, sí taller; caso 6 conserva consulta usada sin regalos. Recorrido comercial 300 → 225 → 150 en H4_REVIEW. |

Repetir lectura/navegación en 360×640, 390×844 y una ventana más ancha. Revisar personalmente ritmo, sonido, contraste y calidad artística: las pruebas automáticas no sustituyen esa aceptación.

## Evidencia real disponible

Capturas y vídeo proceden de Godot, no de imágenes conceptuales. Se conservan localmente en `.godot/`, excluidos de Git y regenerables.

| Vista | Archivo desde la raíz |
| --- | --- |
| Mesa limpia/displays, cinco tamaños | `.godot/h5-ref-displays-360x640.png` y variantes 390x844/450x800/768x1024/1280x720 |
| ECG y terminal (SubViewports reales) | `.godot/h5-ref-monitor-0.png`, `h5-ref-monitor-1.png` |
| Maniquí/arrastre sobre cuerpo | `.godot/h5-ref-mannequin.png`, `h5-ref-drag-touch.png`, `h5-ref-drag-mouse.png` |
| Entrega, tres instantes | `.godot/h5-ref-wager-0.png`, `h5-ref-wager-1.png`, `h5-ref-wager-2.png` |
| Ojo/mancha, acercamiento de cámara real | `.godot/h5-ref-eye-tray-detail.png` |
| Visión cibernética | `.godot/h5-ref-xray.png` |
| Once cartas sin solapar dispositivos | `.godot/h5-eleven-cards.png` |
| Grabación real reparto/apuesta/X-RAY/pérdida/retirada | `.godot/h5-ref-eye.avi`, 450×800, 30 FPS, Movie Maker de Godot |

Desde la raíz, con `$godotExe` definido como en README:

```powershell
& $godotExe --path . --script res://tests/check_visual_refinement.gd -- --capture
& $godotExe --path . --script res://tests/check_organ_sequences.gd -- --capture
& $godotExe --path . --script res://tests/check_visual.gd -- --capture
& $godotExe --path . --script res://tests/record_eye_sequence.gd --write-movie .godot/h5-ref-eye.avi --fixed-fps 30
```

## Archivos de esta iteración

Se compara con el baseline del refinamiento `.godot/h5-ref-before.json`, no con el único commit de H1, que también muestra todo el trabajo anterior.

- Nuevos: `scripts/ui/anatomical_station.gd`; `scripts/visual/retro_settings.gd`, `medical_monitor.gd`, `hand_display.gd`, `organ_sequence_player.gd`; `assets/shaders/cyber_vision.gdshader`; sus UID. Pruebas nuevas `tests/check_visual_refinement.gd`, `check_organ_sequences.gd`, `record_eye_sequence.gd` y UID.
- Adaptadores: `scripts/ui/inventory_panel.gd`, `table_ui.gd`, `workbench_preview.gd`; `scripts/visual/casino_environment.gd`, `surgical_camera.gd`, `surgical_mesh.gd`, `table_presentation.gd`; `scripts/systems/game_controller.gd`; importadores de `operating_room_atlas.png` y `surgeon_atlas.png`. Los PNG fuente no cambian.
- Pruebas adaptadas: `check_inventory.gd`, `check_inventory_review.gd`, `check_organs.gd`, `check_save_process.gd`, `check_shop.gd`, `check_shop_process.gd`, `check_shop_review.gd`, `check_visual.gd`, `check_visual_preview.gd` en tests.
- Documentos: PROJECT_STATUS, ROADMAP, GAME_DESIGN, DECISIONS, CHANGELOG, README, ART_DIRECTION; docs/VALIDATION, APPROVALS, H5_REFINEMENT, H5_PLAN y H5_REVIEW. Core, modelos H2–H4, recursos, configuración, escena principal y UID anteriores conservados.

## Límites y diferencias de la entrega

Maniquí sintético geométrico, sin anatomía realista ni animación corporal. Extracción sugerida con instrumento y movimiento, sin herida. X-RAY es un filtro temporal de contornos y la carta real, no una simulación volumétrica. El crupier conserva su estilización y menor detalle que la ilustración original; no se reconstruye su dirección artística.

Windows headless y Mobile/D3D12/RTX 4050 Laptop. Tacto mediante eventos Godot, sin dispositivo físico Android/iOS. Rendimiento de escritorio orientativo, no presupuesto móvil. No se acredita escucha humana ni aceptación artística del diseñador. Sin plugins, dependencias nuevas, H6, commit o publicación. Resultados reproducibles en [VALIDATION](VALIDATION.md); cierre solo tras aceptación expresa en [APPROVALS](APPROVALS.md).
