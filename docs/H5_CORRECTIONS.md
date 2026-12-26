# H5 — Crupier modelado, CRT legibles e inventario 2D

Entrega D-051/D-052, 2026-10-23. Implementación y verificación técnica terminadas; **H5 COMPLETED**, [APP-016](APPROVALS.md#app-016--crupier-crt-inventario-2d-y-cierre-de-h5) aprobada expresamente el 2026-10-23, D-053. APP-014/015 conservan CHANGES_REQUESTED. H6 sin iniciar.

## Cambios y arquitectura

- **Crupier:** DealerAnatomy construye cráneo, pómulos, puente nasal, órbita, párpados, ojo humano, orejas y cicatriz. La cara no utiliza fotografía proyectada. Cada brazo continúa hasta su palma; los cinco dedos nacen dentro de ella. El reparto gira desde un hombro fijo. Conserva máscara frontal, lente roja, prótesis, vestuario, luces y cámara. SurgicalMesh admite las mallas de color uniforme sin UV. T29, V-032.
- **CRT:** ECG amplio, pulso grande y SpO2; terminal con esquema, 67% y diagnóstico breve. Fuente pixelada propia, mayor contraste, scanlines de 0.10 a 0.04. Dispositivos elevados/orientados para evitar hombros y recortes. Mantienen 384×224, 10 Hz y pausa detrás del taller; resolución global y luces intactas. T26, V-034.
- **Inventario:** AnatomicalStation usa la ilustración original [anatomical_body_v1.png](../assets/ui/anatomical_body_v1.png), sin cuerpo, cámara ni SubViewport 3D ocultos. Cinco zonas normalizadas y botones enlazados; OrganEmblem refleja la instancia equipada y distingue básico/especial. Espacios vacíos sin órganos ficticios. T27, V-033.
- **Interacción:** ratón o pulsación táctil mantenida para arrastrar; soltar valida y equipa. Alternativa: pieza → ranura → **INSTALAR EN…**. Retirar hacia bandeja o GUARDAR PIEZA. Compatibilidad, explicación de rechazos, instalación breve y desplazamiento táctil de bandeja. InventoryPanel usa las operaciones H3/H4 existentes; no hay inventario paralelo.
- **Continuidad:** reparto, retirada, apuesta/activación separadas, X-RAY, omisión, conservación/pérdida y BETTING se conservan. Pagos, mazo, propiedad, créditos y persistencia siguen en sus modelos originales. Sin nuevas dependencias, órganos ni habilidades.

T25/V-031 identificó la mascarilla tubular oscura y nariz superpuesta; sustituyó la máscara por tela frontal ajustada. D-052 reemplaza después el rostro fotoproyectado por geometría. Sus capturas anteriores son históricas.

## Evidencia real

Archivos locales ignorados por Git, obtenidos de Godot. La ilustración fuente es un asset; estas capturas muestran su integración real.

| Vista | Archivo |
| --- | --- |
| Mesa y CRT actuales | [Vista normal](../.godot/h5-model-clean-table.png) |
| Pantalla alta, cartas/displays/CRT | [390×844](../.godot/h5-model-displays-390x844.png) |
| Rostro con volumen | [Tres cuartos](../.godot/h5-model-face-three-quarter.png) |
| Brazo/palma/dedos | [Mano humana](../.godot/h5-model-hand-human.png), [prótesis](../.godot/h5-model-hand-mechanical.png) |
| Contenido de CRT | [ECG](../.godot/h5-model-monitor-0.png), [implantes](../.godot/h5-model-monitor-1.png) |
| Ilustración 2D integrada | [360×640](../.godot/h5-model-mannequin-360x640.png) |
| Arrastre | [Tacto simulado](../.godot/h5-model-drag-touch.png), [ratón](../.godot/h5-model-drag-mouse.png) |
| Reparto, apuesta, X-RAY, pérdida y recogida actuales | [AVI real](../.godot/h5-model-eye.avi), 450×800, 30 FPS, 262 fotogramas |
| Fotogramas del AVI extraídos sin editar | [Transferencia](../.godot/h5-model-movie-frame-050.jpg), [X-RAY](../.godot/h5-model-movie-frame-100.jpg), [ojo en bandeja](../.godot/h5-model-movie-frame-150.jpg) |

Maniquí y displays también capturados en 390×844, 450×800, 768×1024 y 1280×720. Primeros planos de cara/manos anteriores al último reajuste CRT: su geometría no cambió después. Mesa/displays y vídeo contienen CRT finales. El agente inspeccionó las vistas enlazadas; no se atribuye reproducción humana completa del AVI ni escucha subjetiva.

Regenerar desde la raíz, con el ejecutable definido en README:

```powershell
& $godotExe --path . --script res://tests/check_dealer_visual.gd -- --capture
& $godotExe --path . --script res://tests/check_visual_refinement.gd -- --capture
& $godotExe --path . --script res://tests/record_eye_sequence.gd --write-movie .godot/h5-model-eye.avi --fixed-fps 30
```

## Revisión manual paso a paso

Abrir project.godot y [tests/visual_review.tscn](../tests/visual_review.tscn). Seleccionar **VisualReview → Scenario 0**, dejar **Resume Saved** desmarcado y pulsar **F6**. Perfil aislado en .godot/h5-review, independiente de F5. Cambiar caso con F8 → Scenario → F6. Reanudar con F8 → Resume Saved marcado → F6.

| ID | Pasos | Resultado esperado |
| --- | --- | --- |
| H5-FIX-01 | Caso 0. Observar cara/manos; Repartir → Plantarse. Comparar primeros planos. | Nariz/órbita construidas, ojos visibles, máscara ajustada. Muñecas/palmas/dedos unidos; el reparto no separa brazo y manga. |
| H5-FIX-02 | Caso 0. Observar CRT unos segundos, ventanas 360×640 y 390×844. | ECG/pulso, figura/67% visibles, señales animadas ambientales distintas de blackjack. Sin recorte ni hombro sobre cifras principales. |
| H5-FIX-03 | Antes de repartir: Taller → arrastrar OJO instalado a bandeja → BÁSICO GRATIS. Arrastrar especial almacenado a CORAZÓN y luego OJO. | Ilustración completa 2D. Corazón rechaza sin mutar; ojo instala especial y conserva básico almacenado. Créditos intactos. |
| H5-FIX-04 | GUARDAR PIEZA → seleccionar especial → OJO → comprobar que todavía no se instala → INSTALAR EN OJO. F8/reanudar y abrir inventario. Repetir arrastre con pulsación mantenida en dispositivo táctil. | Confirmación explícita; equipo y dos unidades persisten. Durante mano solo consulta. Automatización táctil mediante eventos, sin prueba en móvil físico acreditada. |
| H5-FIX-05 | Caso 2: Repartir → Apostar ojo → Consultar → Pedir → Plantarse. Repetir con OMITIR. | X-RAY muestra 4 ♣ real; Pedir recibe esa carta, 15 → 19. WIN +20, cooldown, retirada y BETTING con apuesta conservada. Repartir requiere clic. |
| H5-FIX-05, resultados | Casos 0/3/4: Repartir → Apostar ojo → Plantarse. Caso 7: Apostar ojo antes de Repartir. Caso 5: jugar hasta GAME OVER. | 0 pierde ojo y 20 fichas; 3 PUSH conserva disponible, 4 PUSH pierde; neto 0. Natural +30 con apuesta 20. GAME OVER impide otra apuesta insuficiente y permite taller. Sin duplicaciones al omitir/reanudar. |
| H5-FIX-05, tienda | Caso 0 tras perder: Taller → BÁSICO GRATIS → Catálogo → DEV +300 → elegir ojo → confirmar 75 → volver → seleccionar compra → OJO → INSTALAR. Reanudar. | Básico sin habilidad, especial con nuevo ID, 225 créditos y equipo conservados. Comprar no autoequipa; reiniciar no regala especial. |

Recorrido conservado para reproducir la entrega aceptada; no se solicita otra revisión para cerrar H5. [H5_REFINEMENT](H5_REFINEMENT.md) y [H4_REVIEW](H4_REVIEW.md) conservan los demás escenarios; la instalación mediante selección usa la confirmación explícita actual.

## Pruebas y límites

[V-032–035](VALIDATION.md): última ejecución de cada suite afectada, **697 comprobaciones headless**, **577 renderizadas** (68 crupier + 177 refinamiento + 332 regresión) y **4 del recorrido grabado**, sin fallos finales. Errores iniciales de UV y dos recortes CRT corregidos/reprobados; no contados como pasadas. Modelos H1–H4 intactos: evidencia anterior conservada, sin presentar pruebas antiguas como nuevas.

Windows/Godot 4.7.2.stable.official.ed1daf0bf, Mobile/D3D12, RTX 4050 Laptop; sin Android/iOS físico. Muestra de 90 frames anterior al último ajuste CRT: 16.66 ms/frame, 179 draws, 43180 primitivas; picos de transición hasta 87.58 ms. No garantía móvil ni medición final comparativa.

Crupier low-poly estilizado, con menos detalle fino que la ilustración de referencia; sin rig esquelético ni animación facial compleja. Diagnósticos secundarios pequeños a distancia; cifras principales distinguibles. Inventario ilustrado con piezas/feedback interactivos; inspección 3D del catálogo conservada. Sin bugs técnicos conocidos tras estas comprobaciones. **Aceptación artística y cierre aprobados por APP-016/D-053.**

## Archivos de esta corrección

- Nuevo scripts/visual/dealer_anatomy.gd y UID; dealer_visual.gd y surgical_mesh.gd modificados.
- CRT: medical_monitor.gd, casino_environment.gd, retro_settings.gd.
- Inventario: scripts/ui/anatomical_station.gd, inventory_panel.gd, organ_emblem.gd; asset original existente integrado sin editarlo.
- Pruebas: tests/check_dealer_visual.gd y check_visual_refinement.gd. Otras suites ejecutadas sin modificarlas.
- Seguimiento: PROJECT_STATUS, ROADMAP, DECISIONS, GAME_DESIGN, CHANGELOG, README, ART_DIRECTION, procedencia, H5_PLAN/H5_REFINEMENT/H5_CORRECTIONS, APPROVALS y VALIDATION.

Preservada la modificación ajena de prompt_continuar.txt detectada al reanudar. Sin commit/remoto/publicación; se recomienda un commit local en este punto estable, sujeto a autorización.
