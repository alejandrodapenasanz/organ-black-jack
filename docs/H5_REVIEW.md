# H5 — Revisión de Casino 01

**Documento de la base anterior V-025–027.** APP-014 recibió cambios solicitados. APP-015 recibió después CHANGES_REQUESTED. La entrega final está en [H5_CORRECTIONS](H5_CORRECTIONS.md), V-031–035; aceptada y cerrada por APP-016/D-053, V-036. H5 COMPLETED, H6 sin iniciar. Las afirmaciones de archivos intactos de esta base no incluyen la integración visual posterior de GameController.

Entrega 3D de The Operating Room, con reglas H0–H4 conservadas. Guía de [APP-014](APPROVALS.md#app-014--revisión-artística-y-cierre-de-h5), CHANGES_REQUESTED, conservada para trazabilidad; H6/H7 no iniciados. Versión utilizada: Godot 4.7.2 en Windows, renderer Mobile/D3D12. Evidencia técnica en [VALIDATION.md](VALIDATION.md), V-025–027; dirección en [ART_DIRECTION.md](../ART_DIRECTION.md).

## Abrir la demo aislada

1. Importar/abrir project.godot en Godot.
2. Abrir tests/visual_review.tscn. Seleccionar el nodo VisualReview.
3. Elegir Scenario; dejar Resume Saved desmarcado para crear el caso desde su comienzo.
4. Pulsar F6. No utiliza el perfil normal: los archivos de esta demo están en .godot/h5-review.
5. Para reanudar, F8 → activar Resume Saved → F6. Para reiniciar ese caso, desmarcarlo antes de F6. Ajustes de presentación se conservan en un archivo separado junto al perfil del caso.

F5 usa el perfil normal y 0 créditos iniciales. La demo permite DEV +300 en la tienda de forma explícita. DEV → simula otro crupier y libera cooldown; no es progresión H6.

## Casos del selector Scenario

Detener con F8, cambiar Scenario y desmarcar Resume Saved antes de cada caso nuevo. Apuesta inicial 20; no hace falta comprar para los casos visuales salvo donde se indica. Los PUSH conservan la probabilidad real 0.5; la demo fija solo su semilla.

| Scenario | Recorrido breve y resultado |
| --- | --- |
| 0 · Compra y recompra tras pérdida | Repartir → Apostar ojo → Consultar → Plantarse: LOSE −20, 80 fichas, ojo perdido. VIS-08 añade comprar/equipar antes de jugar para revisar el circuito comercial. |
| 1 · Descubrimiento y desbloqueo | Taller → Tienda → DEV +300 → Descubrir ojo: conocido pero bloqueado, sin propiedad. Desbloquear → Elegir → Confirmar: una unidad almacenada y 225 créditos. |
| 2 · Consulta y victoria | Repartir → Apostar ojo → Consultar 4 ♣ → Pedir → Plantarse: 19 contra 17, WIN +20, 120 fichas y ojo en cooldown. |
| 3 · PUSH favorable | Repartir → Apostar ojo → Plantarse: 18 contra 18, PUSH 0, 100 fichas, ojo conservado disponible. |
| 4 · PUSH desfavorable | Igual recorrido: PUSH 0 y 100 fichas, pero ojo perdido. Reabrir no repite sorteo. |
| 5 · GAME OVER y taller | Comienza con 20 fichas. Repartir → Apostar ojo → Plantarse: 0 fichas, ojo perdido y GAME OVER; taller accesible, Nueva partida no regala un especial. |
| 6 · Migración H3 con consulta usada | Empieza en turno con 15, ojo comprometido y consulta 2 ♣ usada. Reabrir conserva esos datos. Pedir → Plantarse: PUSH desfavorable, 100 fichas, ojo perdido, sin doble liquidación. |
| 7 · Blackjack natural | Apostar ojo antes de Repartir: BLACKJACK +30, 130 fichas, ojo en cooldown sin oportunidad de consulta. Sin apostar ojo, el natural no lo arriesga. |
| 8 · Mano sin órgano | Repartir → Plantarse sin apostar órgano: WIN +20, 120 fichas; ojo inicial intacto y disponible. |

## Recorrido de aceptación

| ID | Pasos exactos | Resultado esperado |
| --- | --- | --- |
| H5-VIS-01 | Scenario 0. Observar la mesa vacía. Usar −/+ y Repartir. | Quirófano real 3D, cirujano, lámpara de cinco reflectores, CRT, maquinaria, mesa verde y bandejas. La apuesta es editable; no hay reparto automático ni cambio brusco de encuadre al ocultar el selector. |
| H5-VIS-02 | Observar unos segundos y repartir. Plantarse. | Respiración/giro de cabeza leves, mano mecánica al repartir y reacción corta al resultado. Rostro asimétrico, ojo rojo, mascarilla, uniforme desgastado y delantal verde. Comparar su nivel de estilización con la referencia. |
| H5-VIS-03 | Abrir Ajustes, activar Reducir movimiento, volver y jugar. Reabrir la demo con Resume Saved. | Cámara permanece en su encuadre general con reducción activa; preferencia conservada. Al desactivarla, movimientos cortos y retorno seguro. No cámara libre. |
| H5-VIS-04 | Scenario 0: Repartir; observar dorso del crupier y las dos manos. Pedir una vez y Plantarse. | Cartas físicas con anverso/dorso/espesor; deslizamiento desde el crupier y revelación al resolver. Valores legibles. La prueba check_visual cubre además una mano legal de once cartas, sin solapamientos, y genera su captura. |
| H5-VIS-05 | Scenario 2: Repartir → Pedir → Plantarse. Scenario 0: Repartir → Plantarse. Scenario 3: Repartir → Plantarse. Scenario 7: Repartir. | WIN +20, LOSE −20, PUSH 0 y BLACKJACK +30 respectivamente, con apuesta 20. Contador interpolado, cartas visibles aproximadamente un segundo, recogida/fade, mesa vacía y regreso a apuestas. Son beneficios netos; no pagos brutos. |
| H5-VIS-06 | Scenario 2: Repartir → Apostar ojo → Consultar → Pedir → Plantarse. Repetir Scenario 0 sin Pedir. Repetir Scenario 3 y 4 con ojo apostado. | Una instancia real en la bandeja, consulta separada, pulso breve. Victoria conserva en cooldown; derrota retira y elimina la unidad. PUSH 3 conserva disponible, PUSH 4 pierde. Nunca se arriesga un segundo órgano ni se repite el sorteo. |
| H5-VIS-07 | Tras perder el ojo en Scenario 0: Taller → Básico gratis en Ojo. Seleccionar la pieza en Tus órganos. | Bandeja de inspección, cinco espacios, compatibilidad, estado y equipamiento legibles. Ojo orgánico sin metal/habilidad/apuesta. Guardar y equipar conservan identidad; no recuperan el especial perdido. |
| H5-VIS-08 | Scenario 0 nuevo: Taller → Catálogo y tienda → DEV Añadir 300 créditos → Elegir ojo → Confirmar. Volver, seleccionar comprado, Equipar. Perderlo, pedir básico, volver y comprar otra unidad. | Créditos 300 → 225 → 150. Cada confirmación almacena una unidad; no autoequipar, doble compra ni regalo. Precio base 100 y descuento 25%. Estados descubierto/bloqueado/insuficiente y básicos identificados. Scenario 1 permite revisar descubrimiento/desbloqueo. |
| H5-VIS-09 | Con sonido del equipo activo, jugar/repartir/consultar. Abrir Ajustes → Sonido, desactivar y volver. Probar ventanas 360×640, 390×844, 450×800, 768×1024 y 1280×720. | Papel, fichas, relé, servo y zumbido tenue; silencio al desactivar. Controles accesibles, textos sin cortes, HUD nítido. Horizontal conserva composición vertical centrada; taller/catálogo usan el ancho disponible. Valorar subjetivamente la mezcla sonora. |
| H5-VIS-10 | Scenario 6 (consulta H3 ya usada): observar, F8 → Resume Saved → F6; Plantarse. Scenario 5: Repartir → Apostar ojo → Plantarse. | Reanudar conserva cartas, mazo y consulta; no se repite. GAME OVER después de recogida, taller accesible y Nueva partida conserva pérdidas/equipo sin otro ojo gratuito. |

En cada mano, probar clics rápidos durante reparto/resultado: no deben cambiar saldo dos veces ni iniciar otra mano. Durante el turno se permite consultar inventario, con cambios de equipo/tienda bloqueados conforme a H4.

## Comparación honesta con la referencia

La entrega reproduce la composición general y los elementos identificativos: quirófano verde/metal, lámpara superior, crupier humano con implante y prótesis, CRT laterales, cartas sobre la mesa y bandejas. Todo ello es geometría iluminada; no se usa la referencia como fondo.

Diferencias visibles que deben revisarse: personaje más estilizado y de menor densidad geométrica que la ilustración; postura y cara no son una reproducción exacta; iluminación menos contrastada para leer cartas; menos objetos pequeños y desgaste fino; HUD reorganizado para conservar controles táctiles y reglas H4. No aparecen órganos/habilidades adicionales ni importes de la imagen de referencia. El catálogo conserva los cinco tipos corporales aprobados, no los pictogramas anatómicos diferentes de la ilustración.

Estas diferencias se presentan para aceptación artística explícita. No se afirma que la fidelidad alta quede aprobada por pasar pruebas. Tampoco se atribuye escucha humana a la validación de muestras de audio. Si se rechaza algún aspecto, indicar ID VIS, escenario, pasos y ajuste deseado; H5 sigue abierto.

## Capturas reproducibles

Ejecutar tests/check_visual.gd con --capture y renderer normal genera .godot/h5-betting-ANCHOxALTO.png, h5-eleven-cards.png y h5-case-N-turn/result/cleared.png. tests/check_shop.gd --capture genera h4-shop-ANCHOxALTO.png y h4-workshop-after-loss.png; conserva el nombre histórico de la suite aunque representa el arte H5 actual. Son archivos locales ignorados por Git, regenerables, no assets del juego.

Capturas locales de esta entrega: [mesa y ojo](../.godot/h5-case-0-turn.png), [once cartas](../.godot/h5-eleven-cards.png), [tableta centrada](../.godot/h5-betting-768x1024.png), [tienda](../.godot/h4-shop-360x640.png), [taller tras pérdida](../.godot/h4-workshop-after-loss.png). Si se borra la caché, se regeneran con los comandos de VALIDATION.

## Qué se entrega

| Área | Implementación concreta |
| --- | --- |
| Arquitectura | CasinoEnvironment y DealerVisual en escenas propias; TablePresentation solo lee modelos. HUD fuera del SubViewport de resolución reducida. |
| Entorno | Sala, mesa, lámpara, CRT, cables/tuberías, armarios, bandejas, herramientas y luz quirúrgica. Geometría estática agrupada por material. |
| Personaje | Cabeza/perfiles, rostro texturizado, implante rojo, uniforme/delantal y brazos/manos asimétricos; idle y gestos. |
| Cámara | Pose general y cues cortos de reparto/órgano/revelación/resultado/taller; un tween activo y reducción configurable. |
| Cartas | 52 caras originales y dorso, espesor, reparto/revelación/recogida, disposición de hasta once sin taparse. |
| Fichas | Pilas y movimiento de compromiso/cobro/pérdida. Agregación decorativa; importe exacto en HUD y contabilidad solo en motor. |
| Órganos | Ojo cibernético 3D propio; vínculo por instancia real; estados/retirada/pulso. Previsualizaciones de cinco básicos sin habilidades nuevas. |
| HUD | Tema industrial, fuente pixelada propia, texto auxiliar legible, apuestas/acciones/saldo/créditos/neto y ajustes. |
| Taller | Estación de inspección 3D, espacios corporales, selección/detalles y acciones H3/H4 conservadas. |
| Tienda | Terminal, catálogo con emblemas, estado/rareza/precio/compatibilidad, confirmación separada y recibo. |
| Audio | Cinco WAV sintetizados propios y silencio configurable; sin recursos de terceros. |
| Assets | Dos atlas imagegen propios; fuente/cartas/CRT/marcos/audio regenerables con Python estándar. Procedencia en assets/README.md. |
| Guardado | Perfil H4 v2 intacto; preferencias visuales separadas, perfiles de revisión aislados. |
| Pruebas | Suites existentes y check_visual; resultados exactos/comandos en VALIDATION. |
| Límites | Windows headless y D3D12; móvil físico/exportación H9 pendientes. Sin runs H6, casinos H7, commit ni publicación. |
| Cierre | Requiere aceptación de esta entrega por el diseñador; no inicia H6. |
