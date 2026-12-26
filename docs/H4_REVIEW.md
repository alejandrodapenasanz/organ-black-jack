# Revisión manual de H4 — APP-013

H4 COMPLETED, aceptado y cerrado el 2026-10-22 por APP-013/D-043. Esta guía conserva los pasos reproducibles presentados; no requiere repetir la aceptación. No hace falta editar código, borrar tu perfil ni jugar con azar para llegar a los casos. Reglas APP-010/011/012 ya aceptadas; no se vuelven a preguntar.

## Preparación en Godot 4.7.2

1. Abrir project.godot y la escena **tests/shop_review.tscn**.
2. Seleccionar el nodo raíz **ShopReview**. En Inspector, elegir **Scenario**.
3. Dejar **Resume Saved** desmarcado para comenzar el caso desde su estado inicial y pulsar **F6**. F5 abre la partida normal, que empieza sin créditos de prueba.
4. Para detener, **F8**. Para comprobar persistencia, marcar **Resume Saved** y volver a **F6** sin cambiar Scenario: conserva ese caso exactamente, incluso a mitad de mano. Desmarcarlo reinicia deliberadamente solo ese caso.
5. Los perfiles de revisión están en .godot/h4-review/case-N.json. Nunca usan user://organ_profile.json. La barra de título y la tienda indican que es un perfil de prueba.

**Créditos de prueba:** entrar en **Taller · Órganos → Catálogo y tienda → DEV · Añadir 300 créditos**. Es una acción explícita: la escena arranca con 0. Los controles DEV de descubrir/desbloquear también están ahí. Solo se habilitan en debug y perfil aislado; la partida normal no los muestra.

**Taller durante partida:** disponible entre manos y en GAME OVER, sin animaciones ni órgano seleccionado. Retirar una selección previa permite entrar. Durante tu turno puedes consultar Inventario, sin cambiar equipo ni abrir la tienda.

## Recorrido completo — Scenario 0

Caso **Compra y recompra tras pérdida**. Apuesta de 20 fichas; no cambiarla durante esta revisión.

1. Iniciar con F6. Comprobar **100 fichas**; el taller tiene el ojo inicial **#000001**.
2. Entrar en **Taller · Órganos**.
3. Abrir **Catálogo y tienda**.
4. Verificar 0 créditos y la compra deshabilitada por falta de fondos.
5. Pulsar **DEV · Añadir 300 créditos**: saldo 300, fichas todavía 100.
6. Leer ojo COMMON: base 100, descuento 25%, precio final **75 créditos**.
7. Pulsar **Elegir · 75 créditos** y **Confirmar compra · 75 créditos**. Una pulsación repetida no compra dos unidades.
8. Comprobar recibo, saldo **225 créditos** y dos unidades poseídas. La compra no equipa automáticamente.
9. **Volver al taller**, bajar a Tus órganos y seleccionar el ojo **#000002**; pulsar **Equipar en ojo**. El inicial #000001 queda almacenado.
10. **Volver a la mesa → Repartir**, sin seleccionar antes el órgano. Recibes 10 + 7 = 17.
11. Pulsar **Apostar ojo** durante tu turno: se compromete el #000002.
12. Pulsar **Consultar**: muestra **2 ♣**, sin extraerlo; segunda consulta deshabilitada.
13. Pulsar **Plantarse** para provocar la derrota controlada frente a 19. Esperar resultado y retirada.
14. Comprobar **80 fichas**, **225 créditos**, cartas retiradas y hueco del ojo vacío. El #000002 desapareció; el #000001 sigue almacenado porque no se apostó.
15. Abrir taller y **Solicitar reemplazo · Gratis** en ojo. Se equipa el básico **#000003**, sin habilidad y no apostable; saldo sigue 225. Repetir no crea otro básico.
16. En tienda, comprobar que el ojo sigue descubierto/desbloqueado y registra una pérdida.
17. Elegir y confirmar otra compra a 75: quedan **150 créditos**. Esta es una unidad nueva **#000004**.
18. Volver al taller, seleccionar #000004 y equiparlo. El básico #000003 se almacena; no se convierte en especial.
19. Volver a mesa, Repartir → Apostar ojo → Consultar. Ahora la consulta muestra **6 ♣**, demostrando que otra unidad recupera la habilidad.
20. **F8 → Resume Saved activado → F6**: conserva 150 créditos, tres unidades (inicial, básico y nueva), #000004 equipado/comprometido, consulta usada, cartas y mazo. No se repite compra ni consulta ni se regala otro ojo.

En el paso 20, **SALDO TOTAL muestra 80 fichas**: 60 disponibles y 20 comprometidas en la segunda mano, todavía sin resolver. La mesa conserva la presentación de H1, que incluye la apuesta comprometida en ese contador. No confundir fichas con los 150 créditos permanentes.

## Casos complementarios

Detener con F8, cambiar Scenario y desmarcar Resume Saved antes de cada caso nuevo. En los casos 2–5 y 7, primero repetir la preparación comercial: taller → tienda → DEV +300 → comprar ojo por 75 → equipar **#000002** → volver a mesa. Quedan 225 créditos. Apuesta siempre 20.

| Scenario | Pasos y resultado esperado |
| --- | --- |
| 1 · Descubrimiento y desbloqueo | Comienza sin unidades ni conocimiento del ojo. Ir a tienda, añadir 300: sigue bloqueado. DEV · Descubrir ojo: conocido, todavía bloqueado y sin unidad. DEV · Desbloquear ojo: habilita compra. Comprar: 225 créditos, una unidad almacenada; no autoequipada. Resume Saved conserva catálogo/compra. |
| 2 · Consulta y victoria | Tras preparación comercial: Repartir (15) → Apostar ojo → Consultar 4 ♣ → Pedir (19) → Plantarse. WIN, 120 fichas, 225 créditos; #000002 en cooldown. Desequipar, reabrir con Resume Saved y reequipar no lo libera. DEV · Siguiente crupier lo hace disponible, sin cambiar créditos ni recuperar pérdidas. |
| 3 · PUSH favorable | Tras preparación: Repartir → Apostar ojo → Plantarse. 18 contra 18: PUSH, 100 fichas, 225 créditos; conserva #000002 disponible inmediatamente en el mismo crupier. Se puede volver a seleccionar entre manos. Reabrir no sortea de nuevo. |
| 4 · PUSH desfavorable | Mismos pasos y empate; 100 fichas, 225 créditos, pero #000002 se pierde y el hueco queda vacío. Sigue descubierto/desbloqueado; reabrir no restaura la unidad ni repite el sorteo. |
| 5 · GAME OVER y taller | Empieza con 20 fichas. Tras preparación: Repartir → Apostar ojo → Plantarse. GAME OVER, 0 fichas y 225 créditos. Taller/tienda siguen accesibles; comprar otro ojo deja 150 créditos y no añade fichas. Volver a mesa → Nueva partida: 100 fichas, mismas unidades/créditos, sin regalo adicional. |
| 6 · Migración H3 con consulta usada | La escena prepara un v1 y lo abre mediante la migración real: turno con 15, SALDO TOTAL 100 (80 disponibles + 20 apostadas) y consulta 2 ♣ ya usada; 0 créditos, ojo comprometido, no permite consultar otra vez. Se conserva copia .v1-*.bak. Pedir entrega 2 ♣, después Plantarse: PUSH desfavorable controlado, 100 fichas, ojo perdido, 0 créditos. Resume Saved conserva ese resultado sin repetir pérdida. |
| 7 · Blackjack natural | Tras preparación: **Apostar ojo antes de Repartir**, luego Repartir. Natural del jugador: BLACKJACK, 130 fichas, 225 créditos y #000002 en cooldown; no hubo turno para consultar. Reabrir conserva el resultado. |
| 8 · Mano sin órgano | Sin compra ni selección de órgano: Repartir → Plantarse. WIN, 120 fichas, 0 créditos; ojo inicial equipado y disponible, sin riesgo ni sorteo. |

Los PUSH de esta demo mantienen **0.5**; se selecciona una semilla determinista para revisar cada rama. RARE/UNIQUE están comprobados con fixtures de pruebas y no aparecen como órganos jugables ficticios en esta demo. Solo ojo especial real y cinco básicos sin habilidades.

## Aceptación recibida

El usuario respondió el 2026-10-22: **«Apruebo APP-013: acepto y cierro H4; H5 sin iniciar»**. APP-013 APPROVED, D-043 ACCEPTED y H4 COMPLETED, cinco tareas DONE. No hay revisión ni cierre pendientes y no se vuelve a pedir esta aceptación.

La guía conserva los casos reproducibles sin atribuir al usuario ejecuciones específicas adicionales no relatadas. Si aparece una incidencia nueva, indicar Scenario, Resume Saved activado/desactivado, pasos, resultado observado y resolución de ventana para reproducirla.

[APP-013 aprobada](APPROVALS.md#app-013--revisión-manual-y-cierre-de-h4), [matriz y arquitectura](H4_PLAN.md), [evidencia reproducible y cierre V-024](VALIDATION.md). H5 sigue sin iniciar.
