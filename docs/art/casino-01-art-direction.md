# Arte de Casino 01

APP-030/D-077 aprueba evolución hacia low-poly PS2 conservando escenario/cirujano H5 y renderer Mobile/D3D12. La aceptación de esa dirección se distingue de la aprobación posterior de la entrega: APP-031/D-078,2026-10-30 («CIERRA H10»). Las capturas son render real de Godot, no mockups.

Recursos implementados: escenario industrial quirúrgico H5 con mesa, lámpara, CRT, instrumental, bandejas, cartas, fichas y ojo; anatomía propia [DealerVisual](../../scripts/visual/dealer_visual.gd); cuatro composiciones [CasinoDealerStyle](../../scripts/visual/casino_dealer_style.gd). No se localizaron modelos Meshy/GLB/FBX que sustituir. No hay modelos externos ni licencias nuevas de terceros.

| Personaje | Geometría y lectura propia |
| --- | --- |
| Celador | Proporción estrecha, delantal cuero, identificación01, bolsillo/instrumental sencillo |
| Recaudador | Torso ancho, traje oscuro con solapas/corbata, visor contable luminoso, placas de mano |
| Carnicero | Volumen mayor, delantal, herramienta industrial, auxiliar de hombro y regulador torácico desmontables |
| Cirujano | Proporción alta/estrecha, instrumental y estetoscopio, placa Director; cabeza reflejada para ojo derecho rojo, brazo izquierdo mecánico conservado |

Se comparten cara/manos y pivotes del modelo aceptado; son geometría nativa usada por el juego, no espacios vacíos esperando importación. Materiales/texturas compactas H5 se reutilizan; no se declara cuatro esculturas independientes ni nuevo rig de animación. La presentación entregada fue aceptada mediante APP-031/D-078; no se afirma equivalencia exacta con una escultura externa o el concepto. No existe una dependencia de asset ausente para jugar.

Reparto, gestos de resultado/presión, idle, cartas, recogida y secuencias de órgano integrados. Reducir movimiento cancela gestos activos y mantiene postura; consecuencias visuales del Carnicero se reconstruyen desde estado persistido. Sin modificar motor ni contabilidad.

Verificación de escritorio: cinco ventanas360×640,390×844,450×800,768×1024,1280×720; revisión de capturas en [H10_TEST_PLAN](../testing/H10_TEST_PLAN.md). No exportación/dispositivo físico ni garantía de rendimiento móvil. Nuevas esculturas, animaciones esqueléticas o texturas externas no se han añadido como requisitos pendientes de H10.
