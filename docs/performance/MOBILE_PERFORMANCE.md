# Rendimiento móvil — H12

**No hay medidas en móvil físico.** Baseline2026-11-01, muestras posteriores2026-11-01/04/06 (tabla última): Windows, Godot4.7.2 Mobile/D3D12, NVIDIA RTX4050 Laptop GPU, ventana450×800 y área lógica1080×1920. Benchmark sin vsync/sin límite,1s calentamiento y3s/mínimo180eventos por escenario en reposo (mapa/mesa inicial/ajustes, no peor caso durante reparto). Siete comprobaciones/0fallos antes y después. No extrapolar los FPS de escritorio a Android/iOS.

## Mediciones reales

Frame es intervalo de pared entre eventos RenderingServer.frame_post_draw (trabajo del motor, sin fenceGPU ni medición de presentación física en pantalla); CPU es Performance.TIME_PROCESS, no tiempo GPU. Memoria son asignaciones estáticas/video de Godot, no RSS total de proceso. GPU duration, energía, temperatura y batería no disponibles. Carga significa desde entrada al escenario hasta primera imagen, sin simular arranque frío del SO.

| Escenario | Draw calls antes→después | Frame mediana/p95 ms después | CPU mediana ms | Memoria estática/video MiB | Primera imagen ms |
| --- | ---: | --- | ---: | --- | ---: |
| map | 81→37 | 0.373/0.608 | 2.028 | 130.15/134.95 | 572.4 |
| casino_01 | 204→206 | 0.541/1.201 | 2.662 | 132.22/185.51 | 486.7 |
| settings | 50→76 | 0.363/0.587 | 1.678 | 132.55/186.15 | 0.0 |
| casino_02 | 192→194 | 0.542/0.985 | 2.201 | 133.23/187.09 | 519.1 |
| casino_03 | 198→200 | 0.562/1.037 | 1.689 | 133.33/188.21 | 461.7 |
| casino_04 | 188→190 | 0.549/1.026 | 2.279 | 133.24/187.34 | 516.2 |

Mapa:81→37 llamadas (−54.3%) al invalidar el SubViewport estático solo cuando cambia disposición/visibilidad/cámara. La muestra de FPS del mapa varía con la planificación de ventanas; no se presenta como mejora de FPS. Las mesas añaden dos llamadas para ayuda contextual; ajustes añade controles. Se conservan iluminación, materiales, personajes y renderer.

Taller25ciclos tras primer calentamiento: 1085nodos antes/después, 136026886→136402776bytes estáticos (+375890bytes). No crecimiento de nodos en esta muestra; no certifica ausencia de fugas en sesiones de horas. Primer intento contó inicialización perezosa de2nodos; conservado en log `before-initial`, fixture calentado antes del resultado final.

`tests/measure_h12_performance.gd` genera `.godot/h12-performance-before.json`/`after.json`; no volver a ejecutar `--before` sobre el código optimizado para llamarlo baseline. Preferencias30/60FPS sí se aplican en producción; las pruebas headless no cambian la cadencia. Benchmark fuerza sin límite para diagnóstico.

## Matriz propuesta, pendiente de equipos y medición

| Clase | Requisito de ensayo | Objetivo, no resultado |
| --- | --- | --- |
| Android modesto | arm64, Vulkan compatible, mínimo del motor contrastado, notch/barra real |30FPS estables; medir p95 y temperatura30min |
| Android objetivo | Equipo medio actual, API36 para target de build; mínimo de instalación por decidir |60FPS si sostenible; prueba de16KB cuando corresponda |
| iPhone mínimo | A12 o superior como candidato, versión compatible con renderer; confirmar equipo/OS |30FPS; evaluar memoria/suspensión |
| iPhone objetivo | Equipo reciente con notch/Dynamic Island |60FPS; audio/foco/home indicator |
| Tablet | Solo si soporte aprobado; aspect ratios distintos |UI/tacto y memoria; no anunciar aún |

No fija mínimos comerciales: la documentación del motor describe una base técnica, no rendimiento garantizado del juego. [Godot4.7 requisitos](https://docs.godotengine.org/en/4.7/about/system_requirements.html). Elegir equipos reales disponibles y registrar modelo, RAM, GPU, OS, hash de build, renderer,30/60, brillo y modo batería. Ver [plan de pruebas](../testing/H12_TEST_PLAN.md).

Objetivos de ingeniería del encargo:60FPS en capaces,30estable en modestos, sin acumulación sostenida, cargas breves y sin bloqueo al repartir. No se define un mínimo comercial sin resultados; perf móvil y tamaño APK/AAB/IPA siguen bloqueados por toolchain/hardware.

## Variabilidad y control posterior, 2026-11-06

La muestraNov4 tras iconos/licencias presentó cargas9.8–15.6s y medianas6.3–13.5ms de mesas. Se conserva íntegra en `.godot/h12-performance-after-20261104.json`/log. No se oculta como fallo de prueba: sus7checks pasan, pero no acredita cargas breves. La repeticiónNov6 sin otros procesos Godot/tests activos da cargas462–572ms y medianas0.54–0.56ms de mesas;7checks/0. También se conserva la muestraNov1 (~8.33ms) como `after-20261101`.

No hubo cambio de producción entreNov4 yNov6. La causa exacta de la variación de cadencia/carga no está aislada; planificación de ventanas, cachés y carga del host no están controladas. El muestreoCPU de Performance se actualiza a su propia frecuencia y no equivale al mismo frame. No usar estas cadencias como FPS visibles, GPUtime, estabilidad térmica o mejora causal. El recuento de mapa81→37 es estable en las tres muestras; settings68/70/76 depende del estado visible/layout. Medir con profiler de plataforma y build instalable antes de declarar rendimiento de release.
