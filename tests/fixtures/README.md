# Fixtures de persistencia

## RunFixtures y revisión H6

`run_fixtures.gd` crea perfiles y barajas completos de 52 cartas únicos solo para pruebas. `prime` conserva las manos ya consumidas como prefijo coherente y coloca el orden solicitado a partir del cursor antes del nuevo reparto; el snapshot sigue siendo validable. No se llama desde producción ni cambia probabilidades del mazo normal.

`tests/run_review.gd` usa estos helpers en F6 con perfiles `.godot/h6-review`; casos y modificaciones explícitas en [H6_REVIEW](../../docs/H6_REVIEW.md). Los dos PUSH mantienen probabilidad 0.5 y eligen semilla. La prueba entre procesos usa conversión 100/1 exclusivamente para financiar una compra observable; el recurso de producción conserva 1/2. Nunca se escribe el perfil del jugador.

## h3_profile_v1.json

Copia exacta del perfil aislado que conservaba .godot/h3-process/profile.json, producido por la prueba H3 check_save_process.gd y preservado antes de ejecutar H4-T05. No procede del perfil del jugador. Archivo v1 con sobre/checksum válido, sin inventario tras perder el ojo en PUSH, 100 fichas y una resolución ya liquidada.

SHA-256 del archivo: 5c76269791468416efed8f8076e160726a63e6a49061cc2acca099a3665e2908.

La prueba histórica H3 fijaba probability = 0.0 para forzar la pérdida. Se conserva literalmente para comprobar migración fiel, sin jugar manos nuevas en este fixture. Los escenarios nuevos H4 mantienen probabilidad real 0.5 y controlan el resultado eligiendo una semilla; no alteran la probabilidad.

check_shop_process copia este archivo a .godot/h4-process/legacy.json, comprueba copia v1, conservación exacta del contenido anterior y que recargar v2 no repite pérdidas/pagos ni concede propiedad/créditos. Nunca escribe sobre el fixture original.

