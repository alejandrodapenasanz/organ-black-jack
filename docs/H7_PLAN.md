# H7 — World Hub, taller y acceso a casinos

Actualización: 2026-10-25. H6 COMPLETED por APP-020/D-063. H7 autorizado D-064, implementado/verificado y cerrado por APP-021/D-065. H8–H12 NOT_STARTED. El prototipo detenido por D-062 se reutilizó; la suspensión es histórica. [Guía](H7_REVIEW.md), [evidencia V-048](VALIDATION.md#v-048--h7-mapa-integrado-taller-navegación-y-continuidad).

## Auditoría y equivalencias reales

El proyecto usa GameController/RunSession; no existe ni se añade un RunManager paralelo. BlackjackEngine administra fichas del jugador, RunEconomy la reserva rival. PlayerProfile conserva créditos/inventario/equipo/catálogo. OrganWagerSystem resuelve una vez; OrganAbilitySystem consulta el mazo real. TablePresentation y OrganSequencePlayer solo representan estado confirmado. Taller/AnatomicalStation/ShopPanel reutilizan los mismos objetos.

F5 ahora abre world_hub.tscn, que instancia casino_table.tscn conservada. Godot 4.7.2, Mobile, resolución lógica vertical1080×1920 y assets/UID se mantienen. HEAD local ab6689274ce94fdee742afd769fba91e12f262f4; no commit/remoto/publicación nuevos. Baseline .godot/h7-resume-before.json; edición ajena de prompt_continuar.txt preservada.

| Fase | ID permanente | Resultado |
| --- | --- | --- |
| A: auditoría/arquitectura | H7-T06 | Contratos D-059/064 y cierre H6, V-047. |
| B: mapa/interacción | H7-T07 | WorldMapView/WorldMarkerIcon, geometría, cámara y entradas. |
| C: datos/desbloqueos | H7-T09 | WorldLocation/WorldCatalog/WorldUnlocks, perfil y codec v4. |
| D: taller | H7-T08 | Paneles H3/H4 compartidos, compra/equipo sin run. |
| E: casino/runs | H7-T09 | Confirmación, reanudación y tres finales con regreso. |
| F: validación | H7-T10 | Suites/demo, diez recorridos, capturas y auditoría. |

Son equivalencias, no renumeraciones; H7-T01–05 siguen en H12. VERIFIED acredita pruebas; DONE/COMPLETED exige aceptación posterior.

## Composición y navegación

WorldHub compone una mesa/GameController y una capa de mapa/paneles. Los paneles reales se reubican; no se copia inventario ni billetera. WorldMapView renderiza un mundo3D en SubViewport; casino oculto detiene dibujo y ambiente sonoro. Sin plugins/autoloads ni carga arbitraria de escenas desde JSON.

Navigation expone WORLD_MAP, LOCATION_SELECTED, WORKSHOP, RUN_LOADING, IN_RUN, RUN_RESULTS y RETURNING_TO_MAP, derivados de fase RunSession/paneles/transición. No es una segunda máquina económica persistida. Seleccionar edificio/icono abre descripción/estado/créditos/acción. ENTRAR AL TALLER abre cuerpo; INICIAR RUN llama una vez a request_run_start conservando introducción H6. No reparte hasta REPARTIR. Cancelar selección no crea run.

Transición: atenuar0,14s, ejecutar comando, reaparecer0,14s. Bloquea entradas duplicadas y cancelación por teclado. El nodo controla el Tween: salir antes del comando no crea run; después reanuda el estado guardado una vez. El Tween no liquida. Cámara: enfoque0,28s, zoom0,94; respeta reducir movimiento. Cifras visuales PROPOSED para revisión de entrega, no balance.

Fuera de sesión activa se muestra mapa. INTRO/PLAYING/DECISION reanudan la existente; no se añade abandono implícito. LEGACY conserva mano/consulta y confirmación APP-018 antes de descartar fichas antiguas. Resultado terminal permanece hasta VOLVER AL MAPA; reabrir terminal muestra mapa sin recompensa adicional. Siguiente run exige casino/confirmación. Demos H6 conservan navegación histórica.

## Datos y desbloqueos

WorldLocation define ID/nombre/descripción, tipo WORKSHOP/CASINO/FUTURE, posición, acento, disponibilidad inicial, coste y destino autorizado. El tipo determina icono/edificio; el destino es ID validado, no ruta desde el JSON. WorldCatalog valida duplicados, destinos y ubicaciones iniciales. Sin requisitos experimentales vacíos ni nuevos casinos.

WorldUnlocks valida destino, precio configurado, propiedad y saldo. Descuenta créditos y añade ID juntos; controlador guarda perfil completo. Repetir confirmación no cobra; fallar escritura bloquea hasta guardar el resultado ya calculado. Recibo exige volver/seleccionar para entrar, evitando que doble clic compre y entre. No usa fichas temporales.

Taller/Casino01 gratis. Sectores02/03 bloqueados informativos: D-059 prohíbe vender contenido inexistente. Demo1/2 sustituye un sector por ACCESO DEV al taller existente, coste100 PROVISIONAL, para verificar pago permanente. Precio, cantidad, nombres y edificios definitivos futuros siguen PROPOSED/OPEN; contenido en H11. No se presenta el destino DEV como casino nuevo.

## Persistencia y recuperación

F5 usa SaveStore.DEFAULT_PATH (`user://organ_profile.json`), no perfil DEV. SaveCodec v4 añade ubicaciones; GameController habilita extensión al componer WorldHub. Copias `.v1-<sha256>.bak`, `.v2-<sha256>.bak` o `.v3-<sha256>.bak` antes de migrar. Versiones anteriores reciben accesos iniciales conservando run/mazo/órganos/consulta/créditos/recibos. Fixtures anteriores aún pueden codificar v2/v3.

No se persiste una animación: fase real determina reanudación. IDs desconocidos válidos conservados sin tratarlos como rutas. Archivo inválido: recuperación explícita; perfil vacío solo tras confirmar, copia preservada y sin regalos. Todas las pruebas usan .godot; perfil normal del propietario no abierto.

## Render y entrada

Geometría local low-poly: edificios, calle, conducciones, cajas y fondo; materiales/texturas industriales existentes, ambiente y una luz direccional. Vista elevada ortográfica(5,24,26), ancho21,5 vertical/36 horizontal; SubViewport a mitad de tamaño con nearest. No fondo raster ni navegación libre. Selección ilumina perímetro físico.

Iconos grandes y rayos contra límites geométricos admiten ratón/tacto sin hover. Panel inferior vertical conserva visible edificio; centrado horizontal. safe_bounds consulta área segura móvil y permite simulación. Cámara procesa solo durante enfoque; viewport oculto no dibuja. No atribuir rendimiento en teléfono a una RTX4050.

## Verificación y límites

V-048: matriz final393 comprobaciones renderizadas; recuperación47, legado21 y continuidad52 entre siete procesos headless, más ejecuciones incrementales diferenciadas. Cinco ventanas/28 PNG reales. V-045 conserva3658 comprobaciones de fuentes intactas. Importación/auditoría final en V-049.

No hay bugs técnicos bloqueantes conocidos ni pendientes del cierre H7. Entrega funcional/artística aceptada APP-021/D-065; móvil físico permanece futuro. Geometría/materiales y movimientos aceptados para este alcance, no como arte definitivo de ubicaciones futuras. Sin Encounter Engine, El Collar, presión, nuevos órganos/recompensas/casinos H8–H11.
