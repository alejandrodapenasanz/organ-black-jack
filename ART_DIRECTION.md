# Organ Blackjack — dirección artística

**Estado vigente, 2026-11-01:** H0–H11 COMPLETED. H11 aceptado y cerrado APP-034/D-082; ocho tareas DONE. H12 NOT_STARTED. Los apartados de entregas anteriores conservan su contexto histórico; estado operativo en PROJECT_STATUS.


## Estado y referencia
H5 autorizado el 2026-10-22, D-044–049. H4 cerrado APP-013/D-043. La referencia del diseñador fue recibida y observada en el chat el 2026-10-22: composición vertical con cirujano cibernético centrado, lámpara de cinco reflectores arriba, mesa quirúrgica verde, CRT laterales, cartas físicas, bandeja de fichas izquierda y ojo a la derecha, controles metálicos inferiores. Referencia conservada en el chat, sin archivo local identificado. Capturas reales comparadas durante V-025–027; diferencias explícitas en docs/H5_REVIEW. Entrega final aceptada por el diseñador en APP-016/D-053; H5 cerrado el 2026-10-23. Las diferencias documentadas frente a la referencia se conservan. Una imagen de referencia nunca sustituye la escena 3D.

## Lenguaje aprobado
PS1 low-poly pixelado, cyberpunk decadente, horror industrial y tecnología médica obsoleta. Casino 01: antiguo quirófano ilegal convertido en casino, nombre provisional The Operating Room. Referencias Buckshot Roulette (tensión/composición), Boltgun (retro/industrial), Inscryption (objetos físicos), Balatro (lectura/feedback), sin reutilizar sus assets.
Mundo 3D real + HUD 2D nítido; cámara sentada con movimientos cortos controlados; calidad de la entrega final aceptada en APP-016, sin afirmar equivalencia exacta con la referencia. Objetos de órganos según inventario real; rediseño incluye taller, tienda, inventario y catálogo.

## Composición y materiales
- Arriba: lámpara dominante y rostro próximo, cráneo asimétrico, ojo mecánico rojo, mascarilla, uniforme marfil y delantal verde, prótesis negra.
- Centro: mesa ocupa el primer plano, dos filas de cartas legibles, bandejas y fichas físicas; márgenes evitan ocultar valores. Nada revela carta oculta ni el mazo.
- Abajo: controles grandes, marco de terminal, apuesta e implante contextual; inventario accesible.
- Paleta de trabajo: carbón #101715, verde quirúrgico #365d50, acero #72766a, marfil #d6c9aa, ámbar #c29b58, emergencia #b74534. Valores de material técnicos ajustables tras capturas, no reglas de gameplay.
- Superficies con desgaste localizado, rayas, costuras, óxido y variación; evitar ruido que tape números. Atlas de materiales generado con imagegen, procedencia en assets/README.md.
- Fuente técnica pixelada propia para rótulos; texto de ayuda con fuente integrada de Godot cuando mejore lectura. Contraste y tamaños antes que distorsión.
- Luz quirúrgica principal, relleno verdoso, señales rojas y emisión CRT. Pocas luces/sombras. Sin postprocesado pesado ni cambio de renderer.

## Arquitectura y cámara
Conservar Mobile/D3D12 auditado. SubViewport 3D con resolución reducida y muestreo nearest, HUD fuera del viewport para seguir nítido. Escenas por entorno, crupier y presentación; configuración visual reemplazable sin tocar BlackjackEngine.
Cámara única con tween cancelable: general, reparto, órgano, revelación, resultado y taller. Retorno seguro; opción de reducir movimiento. Sin desplazamiento libre ni bloqueos económicos por cámara.

## Lenguaje de objetos y pantallas
Cartas con frontal, dorso y espesor; deslizamiento/giro/recogida sincronizados con controlador. Fichas agrupadas representan visualmente el compromiso, sin contabilidad propia ni equivalencia exacta por pieza. Las pilas de reserva son decoración; el importe exacto está en el HUD. Ojo físico en bandeja: seleccionado/comprometido, cooldown conservado o retirada por pérdida. Tipos sin modelo especial no adquieren habilidad.
Taller: estación de mantenimiento con ranuras y piezas identificables; catálogo: terminal clandestina, precios/descuento/stock/estado legibles, confirmar separado de elegir. Iconos anatómicos coherentes y reutilizables; básicos claramente sin habilidad.
Audio propio: papel, metal/fichas, relé, servos y ambiente de maquinaria tenue, con control de sonido.

## Consistencia y límites
Futuro casino cambia entorno, luz, materiales, crupier, cámara y audio mediante composición, sin copiar reglas. Esa primera entrega H5 no incluía H6/H7; sus integraciones posteriores se describen al final. Los importes 50/1250 y órganos decorativos de la referencia NO sustituyen fichas, créditos, cinco espacios o catálogo H4. Sin gore explícito, placeholders centrales como entrega final ni créditos de gameplay nuevos.
Comparar resultado con referencia por encuadre, silueta, atmósfera, materiales, luz, mesa/cartas/bandejas, HUD y lectura móvil. Registrar discrepancias sin atribuir aprobación artística. Móvil físico/rendimiento de dispositivo siguen H9.

## Aceptación visual
H5-VIS-01 mesa/encuadre; 02 crupier; 03 cámara y reducción; 04 reparto/cartas largas/oculta; 05 fichas/resultado; 06 ojo/pérdida/PUSH; 07 taller/equipo; 08 tienda/catálogo; 09 audio/resoluciones; 10 persistencia/reanudación. Pasos reproducibles de los diez recorridos y capturas regenerables en [docs/H5_REVIEW.md](docs/H5_REVIEW.md). Cierre requiere aprobación expresa.


## Implementación y decisiones técnicas

Se conserva Mobile/D3D12 de H4: no se cambia renderer por estética. Un foco con sombra y dos rellenos, emisión en CRT/lámparas, superficies compartidas y agrupado estático por material. Cartas/órganos y grupos animados quedan separados. Cámara y presentación pueden sustituirse junto a casino_01/dealer sin duplicar reglas. Resolución reducida y nearest aportan pixelación; se omiten jitter/dithering de pantalla agresivos para preservar rangos/palos. El catálogo conserva la inspección de modelos; el taller usa la ilustración anatómica 2D D-051.

La font pixelada propia se reserva a rótulos/acciones principales; cifras de manos y detalles usan fuente integrada legible. El selector sobre la mesa no modifica el tamaño del viewport al repartir. Tipos básicos y especiales son estados/datos H4; sus nuevas imágenes no otorgan habilidades. Audio sintetizado de primera capa, mezcla subjetiva para revisión manual.

## Refinamiento autorizado D-050

El diseñador confirma que le gusta la dirección actual; conservar identidad, modelos y materiales. Reducir ruido constante/aliasing, no eliminar pixelación intencionada. Monitores ambientales legibles/animados, displays físicos de manos, maniquí sintético industrial con compartimentos y bandeja inferior. Ojo: instrumento en primer plano, entrega física y sangre estilizada localizada sin heridas; activación X-RAY fría/escaneo/contornos y retorno. Parámetros técnicos centralizados sin nuevos menús públicos innecesarios. Implementado y comprobado en V-028–030; capturas, AVI y recorrido vigente en docs/H5_REFINEMENT.md. Se conserva la pixelación del mundo; atlas usan mipmaps/filtrado lineal para reducir aliasing. Maniquí geométrico y X-RAY de contornos deliberadamente estilizados. APP-015 recibió CHANGES_REQUESTED por D-051; este párrafo conserva la entrega V-030, no la acepta.

## Correcciones aprobadas D-051

Historial H5-T25 VERIFIED (V-031): mascarilla frontal ajustada a mejillas/mandíbula, tela verde legible y entonces puente nasal con las UV del rostro; el aro oscuro y la nariz saliente no eran nuevos implantes. Ojo, prótesis, carácter y luces conservados. Capturas reales y límites en [docs/H5_CORRECTIONS.md](docs/H5_CORRECTIONS.md).

El diseñador sustituye expresamente el maniquí geométrico 3D por ilustración anatómica 2D original, cuerpo frontal completo con proporciones humanas y cinco zonas existentes; sin muñeco articulado, robot genérico ni placeholder de formas. Asset original imagegen assets/ui/anatomical_body_v1.png integrado en AnatomicalStation sin cuerpo/viewport 3D oculto; cinco zonas y piezas reales, arrastre y selección/ranura/INSTALAR, V-033. T26 simplifica los CRT con ECG/pulso y porcentaje grandes, fuente pixelada, scanlines 0.04, inclinación/elevación para móviles altos; V-034. D-052 añade cara esculpida sin fotografía, brazos/palmas continuos y diez dedos conectados; V-032. H5 COMPLETED, APP-016 APPROVED/D-053. H6 se autorizó y cerró después, sin alterar esta aceptación artística.

## Integración visual H6 — D-054

Se conserva el cirujano aceptado: rostro modelado, brazos/palmas y dedos conectados, texturas, monitores, luz y cámara. `DealerVisual.apply_variant` añade distintivos, depósitos, refuerzos y hombreras del jefe, con acentos distintos en las cuatro definiciones; no concede reglas nuevas. Son variantes provisionales del mismo personaje, no cuatro modelos finales.

`TablePresentation` añade un display físico `DealerReserve` junto a los dispositivos de manos; consume la reserva real y refresca solo cuando cambia el texto. `RunPanel` reutiliza tema industrial para introducción, riesgo con total público, elección tras victoria y resumen. Composición vertical y panel desplazable; alternativa centrada en horizontal. Nuevos elementos no cambian renderer, resolución ni assets de H5.

Evidencia Windows D3D12 y cinco tamaños en [H6_REVIEW](docs/H6_REVIEW.md), V-040. H6 aceptado APP-020/D-063; no implica aceptación de balance definitivo ni rendimiento móvil físico.

## H7 World Hub — entrega D-059/064

Mapa3D industrial low-poly: calle, cuatro edificios, conducciones, cajas y fondo, con materiales pixelados y una luz direccional. Cámara elevada ortográfica aproximadamente isométrica, enfoque suave y perímetro físico iluminado. Iconos derivados del tipo y tema industrial; selección táctil sin depender de hover. Panel inferior vertical conserva visible el edificio; áreas seguras consideradas. SubViewport a mitad de resolución/nearest, sin postprocesado nuevo ni ruido aleatorio añadido. Procesamiento de cámara solo durante enfoque; mundo oculto no dibuja.

Taller/Casino01 disponibles; sectores futuros informativos sin venta de contenido ausente. Identidad/diseño/nombres/importe/número final de edificios PROPOSED. La composición geométrica de esta entrega fue aceptada expresamente mediante APP-021/D-065. No fija el arte definitivo de ubicaciones futuras. No se sustituyen cirujano, anatomía2D, CRT, X-RAY ni cámara de casino aceptados en H5.

V-048: cinco ventanas,393 comprobaciones D3D12 y28 PNG reales. Se inspeccionaron mapa390×844/450×800, selección y taller/tienda/resultados. [Capturas y revisión](docs/H7_REVIEW.md). Tacto/áreas seguras simulados, sin móvil físico, medición de rendimiento móvil ni vídeo nuevo. H10 concretará personajes/casinos definitivos; H12 arte/pulido restante. D-062 queda histórico.


## H8 ampliado — presión y decisiones

Franja industrial sobre el crupier: objetivo público, presión0–100/número, delta durante resultado, marcas solo tras descubrirlas, fase y número de habilidades activas. Layout reserva su altura para no tapar cara/cartas. Barra interpola0,28s; movimiento reducido elimina la interpolación. Avisos breves con SEGUIR se presentan tras recoger cartas y bloquean reparto; panel de ofertas declara términos antes de aceptar. No cambio de renderer, assets, monitores, personaje ni cámara H5. V-063:405 comprobaciones renderizadas, cinco tamaños y11 capturas reales; entrega H8 aceptada por APP-023/D-068, sin prueba física móvil. [Revisión actual](docs/H8_REVIEW.md).

## Evolución H10 — D-077 / APP-030

El usuario aprueba evolucionar hacia PS2 manteniendo escenario/cirujano como base y renderer actual. Este criterio sustituye la exigencia exclusivamente PS1 para el contenido H10; no reabre la aceptación histórica H5. Cuatro composiciones geométricas propias, cambios de componentes, diálogo y gestos en [dirección Casino01](docs/art/casino-01-art-direction.md). Entrega visual aceptada y H10 cerrado mediante APP-031/D-078 el2026-10-30. Se conservan las limitaciones documentadas; la aceptación no atribuye pruebas adicionales.

## Expansión H11

Tres ambientes y doce apariencias sobre anatomía existente, dirección PS2 D-077 y alcance D-079. [Detalle y límites](docs/art/world-expansion-art-direction.md). Geometría nativa con atlas existente; no sustitución de renderer ni importación de modelos externos.
