# Decisiones de producción H12

2026-11-04. Las decisiones de gameplay/economía anteriores no se reabren. Estas cuestiones impiden completar criterios de producción heredados; no bloquean las correcciones y pruebas de código independientes.

## APP-035 — Alcance audiovisual de v1.0

Estado APPROVED/D-084, registrada2026-11-06; H7-T01–05 en H12. Respuesta literal: «Apruebo APP-035: recursos actuales e icono para v1.0». Se conserva debajo la propuesta aceptada, solicitada2026-11-04; no repetir la consulta. Se propone conservar las cuatro salas y dieciséis apariencias ya aceptadas en H10/H11, cartas/órganos/atlas/ilustración actuales, animaciones y audio sintetizado integrado; aceptar estos recursos como **excepción explícita para v1.0** a la sustitución de assets provisionales. Incluye el nuevo icono vectorial de as/ojo y sus variantes launcher, coherente con la paleta industrial. No añade personajes/casinos/familias ni declara escucha crítica o prueba móvil realizada.

Motivo de recomendación: permite mantener la dirección ya aprobada y dedicar el cierre técnico a estabilidad/plataformas; el estado PROVISIONAL y las limitaciones siguen visibles en el inventario hasta la respuesta. Alternativa: rechazar y señalar recursos concretos que deban sustituirse/pulirse antes del candidato. No se da por aprobada la excepción por silencio.

Documentos: [inventario completo](../art/FINAL_ASSET_INVENTORY.md), [UX](../ui/H12_UX_POLISH.md), [icono1024](../../assets/branding/app_icon_1024.png), [arte H11](../art/world-expansion-art-direction.md).

Pasos para revisar: abrir imagen de icono; en Godot abrir `tests/world_expansion_review.tscn`, seleccionar WorldExpansionReview, Resume Saved desmarcado, elegir Casino Number1–4 y F6 para cada sala; Ajustes permite sonido/mezcla/movimiento. Revisar escenarios/rivales con controles DEV aislados descritos en H11 y abrir Taller. Leer inventario y límites del audio. Las suites técnicas las ejecuta el agente; estos pasos sirven para elección artística, no trasladan al propietario la verificación automática.

Resultado esperado: as/ojo legibles, paleta coherente, cuatro ambientes diferenciados y estados/cartas/órganos comprensibles. La respuesta no certifica una escucha ni una visita que no se haya hecho. No aprueba balance final, mínimos móviles, publicación o cierre H12.

Respuesta: «Apruebo APP-035: acepto los recursos actuales y el icono con la excepción audiovisual v1.0» o «Rechazo APP-035: sustituir/pulir [recurso y cambio]».

## Disponibilidad de plataformas — Q-H8-01

Se necesita identificar Android/iPhone de prueba (modelo y OS) y acceso a Mac con Xcode. La [matriz de rendimiento](../performance/MOBILE_PERFORMANCE.md) define clases y objetivos ya autorizados30/60FPS, pero no establece un mínimo comercial sin medidas. Indicar equipos disponibles permite ejecutar la siguiente unidad H8-T01/02/03. Instalar SDK/JDK/templates en Windows permitiría APK de QA; no resuelve firma de distribución, iOS ni pruebas físicas.

También quedan por concretar identificadores definitivos, titular, soporte/privacidad y cuentas de distribución. Se dejan OPEN; no se solicitan contraseñas por chat ni se crean identidades ficticias. Firmar/enviar a una cuenta externa requerirá el alcance autorizado correspondiente cuando exista una build revisable.
