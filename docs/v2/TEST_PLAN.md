# Pruebas v2

Cada unidad ejecuta suites Godot autónomas; sin plugins ni perfil personal. Evidencia exacta, comandos/versiones/salidas en [VALIDATION](../VALIDATION.md). V-097 cubre núcleo, no todo el producto.

| Superficie | Cobertura requerida |
| --- | --- |
| Núcleo | Dos participantes/banca, WIN/WIN, LOSS/LOSS, mixto/PUSH, naturales/S17, bust, agotamiento, orden/repetición, identidad52. |
| Duelo | Apuestas separadas, pagos completos/natural, libro de banca,10rondas, muerte súbita/límite/insolvencia, cancelación/abandono. |
| Cartas | Ocho efectos, compra/equipo/límites, ventanas, prioridad/defensa/limpieza, consume una vez, inválida no consume, SWITCH descarte/natural, SECONDCHANCE no retrocede HIT. |
| Privacidad/bots | Observación sin mazo/stock/log rival, copias sin alias, misma decisión con secretos distintos, tres políticas legales, seed sin privilegios. |
| Órganos | Unidad real/única/equipada, compromiso previo/tardío, WIN/LOSS/PUSH/cancelación/cooldown, sin sorteo en Duelo, persistencia/recompra/básicos. |
| Guardados | Migración v1–10, snapshot completo, replay, corrupción, acción/reinicio/fallo escritura entre fases, commit de pérdida una vez, procesos separados. |
| Integración | Mapa→preparación→duelo→resultado→mapa, tutoriales4/clásicos16, progreso sin premios nuevos, Workshop, configuración de dificultad. |
| Presentación |9:16 y ventanas360×640/390×844/450×800/768×1024/1280×720, controles táctiles/scroll/safearea, rival visible, capturas/render. |
| Plataformas | Preflight/build/instalación/QA y rendimiento Android/iOS; bloqueos físicos explícitos, sin simular resultado. |

Regresión: `python tools/validate_h12.py --godot <console> --mode headless`, luego rendered si corresponde. No ejecutar modos simultáneos: fixtures históricos compartidos. Añadir suites v2 a runner propio. No eliminar pruebas antiguas para ocultar fallos; conservar contratos clásicos y actualizar únicamente expectativas sustituidas con motivo.
