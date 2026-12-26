# Preparación de release — Organ Blackjack H12

Estado2026-11-06: **H12 BLOCKED por plataformas; Gate A PLAYABLE en Windows. Gate B RELEASE CANDIDATE y Gate C STORE READY no alcanzados.** Código jugable y preparación de release entregados; no se declara candidato móvil sin builds y dispositivos verificados. No publicación, commit ni remoto nuevos.

## Gates y evidencia

| Gate | Resultado | Evidencia / impedimento |
| --- | --- | --- |
| A PLAYABLE | PASS, entorno Windows auditado | Arranque, blackjack, cuatro casinos/runs, economía y persistencia; suites H0–H12 sin fallo final conocido. |
| B RELEASE CANDIDATE | BLOCKED | Faltan QA/rendimiento móvil y builds de prueba; aceptación del candidato tras pruebas. Excepción audiovisual APP-035 ya aprobadaD-084. |
| C STORE READY | BLOCKED | Depende B; firma/identidades/cuentas, pruebas reales, soporte/privacidad, clasificación, ficha/capturas finales y aprobación de publicación. |

## Cambios entregados

Áreas seguras comunes; paneles desplazables y controles principales132unidades; ajustes compartidos desde mapa/mesa; guía opcional de14temas con progreso; audio ambiente/efectos separado, mute y límite30/60; pausa ordinaria y gesto atrás/foco conservando Collar. Preferencias atómicas con recuperación, sin cambiar gameplay/save10. Mapa3D estático redibujado al invalidarse. Créditos/licencias locales desde el motor. Icono original vectorial y variantes Android/iOS como propuesta visual. Presets, preflight, runner, simulación y paquete de contenido independiente.

Se preservan reglas, recursos de los cuatro casinos, catálogo de órganos, economía, probabilidad, slots, guardado, escena casino_table, nombre de aplicación/user data y renderer. No se han añadido casinos, familias, telemetría, servicios de red ni dependencias runtime.

## Bugs y riesgos

[Registro](../quality/BUG_REGISTER.md): corregidos insets/controles, onboarding ausente, ajustes limitados/no accesibles desde mapa, pausa/back ordinarios, README desactualizado y crash de desarrollo al redimensionar ajustes. Sin P0 conocido en código final de escritorio; ausencia de pruebas físicas impide afirmar cero P1 de plataforma.

Riesgos de producción: arte/audio provisionales con excepción aceptadaD-084, sin prueba física; balance con colas largas a apuestas mínimas (hasta2241manos en una run), derrota sistemática de la política mínima de Casino04; interfaz solo ES; memoria/temperatura/energía reales no medidas; identidad, firma y backup del SO pendientes. No se altera balance para ocultar estos resultados.

## Pruebas y rendimiento

Resultados exactos y comandos en [VALIDATION](../VALIDATION.md) y [plan](../testing/H12_TEST_PLAN.md); manifiestos `.godot/h12-final-headless.json`/`rendered.json`. **99651checks headless/104ejecuciones y1500D3D12/10,0fallos**, más12checks del pack. Regresión heredada, preferencias, guía/pausa/áreas seguras, continuidad multProceso y384runs adicionales con33663comprobaciones sin fallos. Revisión visual por el agente separada de pruebas automáticas y de aceptación del usuario.

[Medidas reales](../performance/MOBILE_PERFORMANCE.md):81→37draw calls de mapa (−54.3%), cadencias desktop variables en RTX4050D3D12 sin límite, con tres muestras conservadas; no se atribuye mejora de FPS físicos. Veinticinco ciclos de taller sin crecimiento de nodos. No hay medida de GPUduration, térmica/batería o FPS móvil. [Balance reproducible](../balance/H12_BALANCE_REPORT.md).

## Builds y materiales

| Entregable | Estado |
| --- | --- |
| Contenido ZIP | Exportado y cargado independientemente; no binario móvil |
| APK desarrollo / AAB distribución | No generado; sin SDK/JDK/templates/Gradle/firma final |
| Xcode / IPA | No generado; Windows sin Mac/Xcode/templates/identidades |
| Arte | [Inventario por recurso](../art/FINAL_ASSET_INVENTORY.md), PROVISIONAL con excepciónv1.0 APP-035/D-084 aceptada |
| Icono | SVG/PNG1024/adaptativos creados, inspección de fuente; aprobación APP-035 recibida; launcher físico pendiente |
| Tiendas | [Ficha ES y guion de capturas](STORE_LISTINGS.md) preparados; sin subida |
| Privacidad | [Auditoría y borrador](PRIVACY_AND_PERMISSIONS.md), falta URL/titular/validación de binario |

## Próximas acciones por prioridad

1. Concretar equipos Android/iPhone/Mac para Q-H8-01 (pregunta pendiente), matriz y mínimos tras medir. APP-035 ya aprobada: no volver a solicitarla.
2. Preparar toolchain [Android](ANDROID_RELEASE.md)/[iOS](IOS_RELEASE.md), confirmar identidad/firma local y producir builds QA; ejecutar H12-M01–10 y perf térmico. Corregir fallos encontrados antes de declarar B.
3. Revisar mezcla y duración humana de encuentros; cualquier cambio de balance requiere decisión identificada con valores antes/después y repetir suites afectadas.
4. Completar material de tienda, privacidad/soporte, cuestionarios y aceptación del candidato. Solicitar cierre/publicación solo con evidencia y entregables concretos completos.

El encargo permite documentar la ausencia de toolchain, pero eso no satisface los criterios heredados de paquetes instalados/pruebas físicas. No se cambia H12 a COMPLETED para ocultar ese trabajo pendiente. [Estado operativo y reanudación](../../PROJECT_STATUS.md).
