# Localizaciones del mundo

`WorldCatalog` contiene `WorldLocation`: ID, nombre, descripción, tipo, posición/acento/visual_id, estado inicial, coste, destino, PackedScene, RunCasinoConfig, requisito y texto narrativo. La propiedad permanente pertenece a PlayerProfile, no al Resource compartido. `content_version=11` identifica el catálogo actual; el fixture `world_map_h7.tres` conserva el catálogo histórico para pruebas de H7.

Tipos: WORKSHOP, CASINO, FUTURE (valor histórico conservado), HUB_SERVICE y SPECIAL_LOCATION. Los dos últimos permiten describir contenido futuro, pero no se anuncian como destinos ejecutables sin una implementación acordada. H11 implementa únicamente taller y cuatro casinos. No hay sistemas vacíos de servicios.

WorldHub conserva una única mesa/controlador/inventario/cartera. La escena de casino validada es `casino_table.tscn`, seleccionada desde el catálogo inicial; los casinos comparten esa escena y cambian RunCasinoConfig y presentación. Un PackedScene arbitrario no constituye una ruta válida. Taller conserva sus paneles y servicios. Al volver a Casino01 se restaura su configuración/ambiente.

Validación rechaza IDs duplicados, destinos/escenas ausentes, tipos/precios/posiciones inválidos, referencias desconocidas, ciclos, flags duplicadas y rutas inaccesibles. No carga clases o rutas contenidas en JSON de perfil. [Requisitos y compra](world-unlock-system.md), [esquema](casino-content-schema.md).
