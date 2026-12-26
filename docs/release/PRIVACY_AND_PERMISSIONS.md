# Privacidad, permisos y procedencia — H12

Auditoría de fuentes2026-11-04, no asesoramiento ni declaración legal definitiva. No se ha inspeccionado el perfil personal del propietario.

| Dato / capacidad | Implementación observada |
| --- | --- |
| Perfil local | `user://organ_profile.json`: progreso, fichas/créditos, órganos, mazo, RNG, encuentros y recibos. Checksum y validación; no cifrado ni servicio remoto. |
| Preferencias | `<perfil>.presentation.cfg`: sonido, volúmenes, movimiento, FPS y temas leídos. Local, separado de economía. |
| Red / cuentas / analítica | Sin API de red, SDK publicitario, analítica, cuenta o servicio cloud detectado en scripts/configuración. |
| Permisos Android | Internet, estado de red y almacenamiento externo desactivados en presets; manifest real aún no generado. |
| iOS | Sin capacidades de Game Center/red añadidas; revisar export y manifest de privacidad real cuando exista. |
| Diagnóstico | Tests/logs de desarrollo en `.godot`, excluidos del paquete. No telemetría del jugador. |
| Copias del SO | No se ha comprobado la política final de backup Android/iCloud. «Local» no certifica ausencia de copia gestionada por el sistema. |

## Texto base para política pública

«Organ Blackjack guarda la partida y los ajustes en el dispositivo. Esta versión no integra publicidad, cuentas de usuario ni analítica propia, y no transmite la partida a servidores del desarrollador. Las copias de seguridad del sistema pueden depender de la configuración del dispositivo. [Responsable y contacto por completar].»

Este texto es un borrador sujeto a inspección de las builds finales y confirmación del responsable. Pendiente publicar una URL real, facilitarla en la app/tiendas y explicar retención/eliminación/backup con el comportamiento comprobado. No añadir un botón con URL ficticia ni una acción irreversible de borrar partida sin decidir su UX.

Las declaraciones de tienda deben cubrir también componentes de terceros. [App Privacy Details](https://developer.apple.com/app-store/app-privacy-details/). Confirmar «no recopila datos» solo tras revisar binarios, dependencias, permisos y prácticas del responsable; hoy es una conclusión de auditoría de código, no una ficha enviada.

## Distribución y licencias

Assets propios/procedurales y tres imágenes generadas, con origen en [inventario](../art/FINAL_ASSET_INVENTORY.md) y [assets/README](../../assets/README.md). No se atribuye CC0 ni licencia externa ficticia. Licencias de Godot y componentes se muestran offline desde Engine en Ajustes→Créditos y licencias, sin copiar una versión desactualizada. Falta confirmar licencia/titular del juego y contrastar avisos del export real. [Requisitos de licencia Godot](https://docs.godotengine.org/en/4.7/about/complying_with_licenses.html).

No secretos en presets/Git; `.gitignore` excluye export_credentials, keystores, certificados y builds. Identificadores de publicación y firma no se inventan. No se ha añadido telemetría, DRM ni ofuscación como sustituto de integridad transaccional.
