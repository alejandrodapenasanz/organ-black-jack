# Assets de Casino 01

Creación propia para Organ Blackjack, 2026-10-22. No se han incorporado archivos de Buckshot Roulette, Inscryption, Boltgun, Balatro ni de bibliotecas externas.

| Archivo/grupo | Procedencia y uso |
| --- | --- |
| textures/operating_room_atlas.png | Generado con imagegen para este proyecto: dieciséis materiales de metal, pintura, tela, piel, papel y vidrio. Atlas aplicado por UV a geometría 3D. |
| textures/surgeon_atlas.png | Generado con imagegen: rostro frontal, uniforme, delantal y piel. Conservado para uniforme/delantal/cuerpo; desde D-052 la cara usa geometría y color propios, sin proyectar la fotografía facial. |
| cards/card_00–51.png, card_52.png | Dibujados por tools/generate_art.py; orden suit*13+rank-1 y dorso 52, conforme a PlayingCard. |
| fonts/terminal.fnt y terminal.png | Glifos originales 5×7, generador local. Texto de ayuda usa la fuente integrada de Godot. |
| textures/monitor.png y marcos/botones de ui/ | Dibujados con el generador local. La ilustración anatomical_body_v1.png tiene procedencia separada, abajo. |
| audio/*.wav | Síntesis determinista original: papel, fichas, relé, servo y zumbido. No samples de terceros. |
| Modelos | Geometría creada en scripts/visual: perfiles y piezas ensambladas, agrupadas por material para reducir dibujo. No modelos descargados. |

Los dos atlas se generaron mediante la herramienta integrada imagegen y se copiaron conservando los originales fuera del repositorio. No se atribuye una licencia externa ni CC0 ficticia a esas imágenes; son salidas generadas para el proyecto, sujetas a las condiciones del servicio. El resto de assets se crea con código propio del proyecto y no añade dependencia de terceros. No se fija aquí una licencia de distribución del juego que el propietario no haya decidido.

Regenerar assets procedurales: `python tools/generate_art.py` (biblioteca estándar, sin paquetes). Este comando no modifica los atlas de imagegen. Los importadores `.import` mantienen configuración/UID; el contenido de caché `.godot` no se versiona. Los atlas originales no deben sustituirse silenciosamente por regeneraciones distintas.

Audio: PCM mono, 22050 Hz; ambiente en bucle y efectos cortos. Su integración puede verificarse automáticamente; el juicio auditivo final debe revisarse con sonido en la demo. No atribuir una escucha humana a un análisis de muestras.

## Asset integrado en H5-T27

`ui/anatomical_body_v1.png`: ilustración original RGBA 1024×1536, generada con la herramienta integrada imagegen el 2026-10-23 y copiada sin editar. Transparencia comprobada en Godot; [prompt completo](ui/anatomical_body_v1.prompt.md). Integrado en AnatomicalStation y verificado en V-033. Es el asset fuente, no una captura del juego; las capturas reales están en docs/H5_CORRECTIONS. No se declara una licencia externa; mismas condiciones de salida generada indicadas para los atlas. Los modelos/atlas del crupier no se han sustituido por esta imagen.

## Casino01 H10

Seis WAV originales sintetizados, PCM mono22050Hz en `audio/casino_01/`; sin samples ni licencias externas. [Mapa de eventos y límites](../docs/audio/casino-01-audio.md). Mezcla provisional, no escucha crítica/móvil atribuida. Personajes H10 se construyen con geometría/materiales propios en CasinoDealerStyle sobre anatomía H5; [inventario artístico](../docs/art/casino-01-art-direction.md). No hay modelos Meshy importados ni recursos centrales ausentes.

## H11 World Expansion

Tres loops originales sintetizados en audio/world_expansion (PCM mono22050Hz/16bit/3s); mezclas provisionales, sin samples externos. Los nuevos escenarios y doce apariencias usan geometría de scripts/visual/world_expansion_* y los atlas anteriores intactos. Cues de eventos reutilizan audio/casino_01. Procedencia, límites y capturas en docs/art/world-expansion-art-direction.md y docs/narrative/world-expansion.md.

## Branding H12

`branding/organ_blackjack.svg`: vector original creado para este proyecto el2026-11-04 (as, ojo cibernético y pulso, paleta industrial existente). `tools/generate_release_icons.gd` rasteriza PNG1024 opaco y capas adaptativas432/monocroma sin fuentes ni arte externo. Sustituye la referencia de icono por defecto en el proyecto/presets; `icon.svg` histórico se conserva. Estado PROVISIONAL con excepción v1.0 aceptada APP-035/D-084; inspección visual del PNG realizada, launcher físico pendiente. No modifica atlas ni cartas existentes.

## Fuente Home Video (V3)

`assets/fonts/home_video/HomeVideo-Regular.ttf`, de GGBotNet (https://www.ggbot.net), licencia CC0 1.0 (`LICENSE_CC0.txt`). Copiada del proyecto local ALABARDA_CYBERPUNK_H1 a petición del propietario. Se usa solo la variante Regular.

