# Incidencias H12

Registro inicial2026-11-01, actualizado2026-11-06. Cero P0 abiertos conocidos tras la regresión de escritorio. Las carencias de producción no se presentan como bugs corregidos; dispositivo físico pendiente.

| ID | Severidad | Reproducción / causa | Solución prevista | Estado | Verificación |
| --- | --- | --- | --- | --- | --- |
| H12-B001 | P1 | Simular notch fuera del mapa: mesa/paneles usan márgenes fijos. | Área segura compartida y paneles desplazables. | FIXED escritorio | V-094/095, cinco ventanas y controles taller/tienda/mesa; H8-T02 físico pendiente. |
| H12-B002 | P2 | Inicio nuevo sin reglas consultables ni ayuda contextual. | Guía opcional14temas, progreso independiente. | FIXED | Preferencias18checks/UI41headless53render; capturas y reapertura. |
| H12-B003 | P2 | Ajustes solo sonido general; mapa sin acceso; ConfigFile reemplazado directamente. | Mezcla separada, acceso mapa, temporal+rename/error/reintento. | FIXED | Heredadas/incompletas/fallo escritura, audio oculto/mute, snapshot gameplay intacto. |
| H12-B004 | P2 | Familias ordinarias sin pausa explícita ni gesto volver. | Pausa/reanudar/foco/back conservando D-071. | FIXED escritorio | Acciones pausadas no roban ni pagan; Collar/regresión/procesos pasan; físico pendiente. |
| H12-B005 | P2 | README afirma un casino y save9 pese a cuatro/save10. | Actualización de instrucciones vigentes conservando historia. | FIXED | Contraste de recursos/codec, auditoría de enlaces y estado. |
| H12-B006 | P1 release | Templates/SDK/JDK y Mac/dispositivos ausentes. | Presets/preflight/comandos entregados; preparar herramientas/firma/hardware. | BLOCKED | Export APK ejecutado: salida1 por templates/JDK/SDK ausentes; packZIP sí probado. |
| H12-B007 | P2 release | ES único UI; arte/audio compartidos sin aceptación FINAL. | Inventario completo y APP-035, no anunciar EN/CAT completos. | EXCEPCIÓN ACEPTADA D-084 |82assets PROVISIONAL con aceptaciónv1.0; UI ES declarada, sin escucha física atribuida. |
| H12-B008 | P0 desarrollo | Ajustes con inset estrecho→1280×720 realimenta mínimo y causa crash11. | Centrado desde ancho útil, también inventario. | FIXED V-092/095 | Reproducción original corregida; cinco ventanas/regresión finales pasan. |
| H12-B009 | P2 release | Icono por defecto de Godot, sin variantes móviles. | Icono original SVG/PNG y capas adaptativas, presets conectados. | FIXED implementación | Imagen inspeccionada, importada/empaquetada; APP-035 aprobada; launcher físico pendiente. |
| H12-B010 | P2 balance | Mínima produce hasta2241manos y Casino04 pierde32/32 en esa política. | Informe reproducible, sin cambiar valores aprobados. | OPEN decisión |384runs, semillas/cause; valorar duración y dificultad antes de ajustar parámetros. |
