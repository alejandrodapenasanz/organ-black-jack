# H6 — Revisión de runs, crupieres y economía

**Estado vigente, 2026-11-01:** H0–H11 COMPLETED. H11 aceptado y cerrado APP-034/D-082; ocho tareas DONE. H12 NOT_STARTED. Los apartados de entregas anteriores conservan su contexto histórico; estado operativo en PROJECT_STATUS.


Entrega implementada y verificada en Windows, 2026-10-23/24. Aceptación y cierre registrados APP-020/D-063. Esta demo mantiene el flujo original H6; F5 usa ahora el mapa H7, autorizado D-064. [Auditoría previa al cierre y dudas](H6_PRE_CLOSURE.md). [Arquitectura, decisiones y configuración](H6_PLAN.md), [evidencia V-040](VALIDATION.md#v-040--h6-integración-demo-y-regresión). Las comprobaciones automáticas y capturas del agente no se atribuyen a una revisión manual del propietario.

## Preparar la revisión

1. Abrir `C:\dev\organ-black-jack\project.godot` en Godot 4.7.2.
2. Abrir `tests/run_review.tscn`, seleccionar el nodo **RunReview** y elegir **Scenario** en el Inspector. **Starting Dealer = 1**, **Resume Saved desmarcado** inicialmente.
3. Pulsar **F6**, no F5. La ventana indica **PERFIL DE PRUEBA**. Se guarda exclusivamente en `.godot/h6-review/case-N-rival-N.json`.
4. Para otro caso: **F8 → cambiar Scenario → F6**. Para reanudar: **F8 → marcar Resume Saved → F6**, sin cambiar Scenario ni Starting Dealer. Desmarcarlo recrea deliberadamente ese caso.
5. **DEV → PREPARAR VICTORIA/DERROTA** prepara un mazo completo conocido entre manos y selecciona la máxima apuesta financiable. Después debes pulsar **REPARTIR**. No puede cambiar la mano en curso. Estos controles no existen en F5.

En el caso 0, la primera pantalla es el inicio. Los demás casos preparan una situación aislada ya dentro de run, excepto la mesa heredada. **Starting Dealer 2–4** simula victorias económicas anteriores válidas; úsalo con Scenario 0 para saltar a un rival. No añade controles de trucos al juego normal.

## Casos disponibles

| Scenario | Preparación y resultado verificable |
| --- | --- |
| 0 · Run completa | Balance provisional normal: jugador 100, rivales 40/60/100/150, apuestas 10–40 paso 2, conversión 2:1. Con victorias preparadas: saldos 140 → 200 → 300 → 450; extracción 20/50/100/175 créditos según dónde termines. |
| 1 · Residual de 3 fichas | Rival 3, mínimo normal 10, jugador 100. Apuesta obligatoria 3 y selector bloqueado. Repartir produce natural limitado: +3, jugador 103, rival 0; Extraer concede 1 crédito, no 1,5. |
| 2 · Natural 11 limitado a 12 | Mínimo 11/paso 1 solo en fixture, rival 12. Repartir: natural nominal +16,5 limitado a +12; jugador 112, rival 0; extracción 6. |
| 3 · Derrota y taller | Capital 10, créditos previos 81, natural del crupier preparado. Apostar ojo → Repartir: −10, run perdida, ojo eliminado y créditos 81. |
| 4 · Oferta ×2 y ojo | Probabilidad de oferta 100% solo en fixture. Reparto jugador 17/crupier 10 visible; siguiente carta real 2. Aceptar deja 19; Plantarse vence a 18 y paga +20 con apuesta 10. |
| 5 · PUSH conserva | Ambos terminan en 18. RNG sembrado para conservar; probabilidad real 50%. Apuesta 10 devuelve 10, neto 0; ojo disponible sin cooldown. |
| 6 · PUSH pierde | Mismo empate, semilla de pérdida con probabilidad real 50%. Neto 0; ojo eliminado una vez. |
| 7 · Mesa heredada con consulta | JSON v2 aislado con jugador 15 y ojo ya comprometido/consultado: próxima carta 2. Se reanuda sin inventar run/reserva. Plantarse pierde contra 18; nuevo inicio exige confirmar abandono de las fichas heredadas. |

## H6-RUN-01 — Inicio y primera mano

1. Scenario 0, Starting Dealer 1, sin Resume Saved → F6.
2. Comprobar **INICIAR RUN**, capital 100 y créditos 0; abrir/cerrar Taller no altera saldos.
3. Iniciar y esperar introducción. Aparecen Cirujano I, reserva 40, fichas 100 y apuesta 10. No se reparte automáticamente.
4. Cambiar apuesta antes de Repartir. Para resultado conocido: DEV → Preparar victoria → Repartir.
5. Esperar natural y retirada completa. Con apuesta preparada 40, nominal +60 limitado a +40: fichas 140/reserva 0. El aviso de pago limitado debe ser visible y el saldo animado llegar al real.

## H6-RUN-02 — Derrota del rival y mínimo residual

1. Scenario 1, sin Resume Saved → F6.
2. Ver reserva 3, apuesta 3 y −/+ bloqueados; no declara derrotado al rival por estar bajo 10.
3. Repartir. Ver resultado +3 y total jugador 103. No hay fondos negativos ni pago nominal +4,5 sin respaldo.
4. Solo después de retirar cartas aparece **CRUPIER DERROTADO** y Extraer/Continuar. No permite otra mano contra reserva 0.
5. Repetir con Scenario 2 para el cap de un natural impar: apuesta 11, beneficio 12, saldo 112.

## H6-RUN-03 — Continuar y órganos

1. Scenario 0: iniciar, DEV → Preparar victoria, **Apostar ojo → Repartir**. No hay consulta porque el natural termina inmediatamente, pero el órgano sí se arriesga.
2. Tras resolver, conservar la unidad y aplicar cooldown; rival agotado, jugador 140.
3. Pulsar **CONTINUAR AL SIGUIENTE CRUPIER**. Introducción del Cirujano II, reserva 60; jugador sigue en 140 y el ojo vuelve disponible. Su ID/propiedad no cambia.
4. El modelo conserva el orden del mazo al continuar; no se roba hasta Repartir. La política previa de renovar baraja con pocas cartas sigue aplicándose solo al comenzar mano.
5. Verificar variante del crupier y reserva física. Repetir hasta tercero/cuarto para comprobar distintivos y capital creciente.

## H6-RUN-04 — Extraer y gastar créditos reales

1. Scenario 0: vencer al primero con el procedimiento anterior y pulsar **EXTRAER**.
2. Recibo: iniciales 100, finales 140, neto 40, +20 créditos. No convierte las 140 fichas completas.
3. F8 → Resume Saved → F6: mismo recibo y 20 créditos, sin reclamar otra vez. Taller muestra la misma billetera.
4. Para probar una compra financiada por extracción, reiniciar Scenario 0 sin Resume Saved y continuar hasta vencer al tercero; pulsar Extraer: final 300, neto 200, +100 créditos.
5. Taller → Catálogo y tienda → elegir ojo → confirmar precio 75. Quedan 25 créditos y una unidad almacenada adicional; equiparla exige acción explícita. Repetir el clic no compra otra unidad.
6. Nueva run empieza con 100 fichas y conserva esos 25 créditos y las unidades. Tras vencer al segundo también puede extraerse: neto 100 → 50 créditos.

## H6-RUN-05 — Derrota y reposición

1. Scenario 3 → Apostar ojo → Repartir. Esperar resultado, retirada y **RUN PERDIDA**.
2. Saldo temporal final 0, créditos obtenidos 0 y permanentes 81. Pérdida del ojo en resumen e inventario; no aparece como recuperable.
3. Taller → seleccionar espacio ojo vacío → **Básico gratis**. Se instala el básico sin habilidad, sin gasto ni venta.
4. F8 → Resume Saved → F6: pérdida y básico persistentes, créditos 81. Nueva run inicia 10 fichas **en este fixture** (su capital configurado), conserva el básico y no regala especial. En Scenario 0/F5 el capital provisional es 100.
5. La falta de fondos se comprueba al finalizar la mano/recogida, no mientras está comprometida la apuesta.

## H6-RUN-06 — Jefe y extracción automática

1. Scenario 0 desde inicio; en cada mano libre DEV → Preparar victoria → Repartir. Vencer a cada rival y pulsar Continuar tras 1–3. Requiere siete manos preparadas en total.
2. Tras jefe 4, retirada completa → **QUIRÓFANO SUPERADO**, sin botón Continuar ni quinto rival.
3. Recibo: inicial 100, final 450, beneficio 350, +175 créditos, cuatro rivales derrotados.
4. Reabrir el mismo caso con Resume Saved: 175 créditos, mismo recibo. Taller → comprar ojo 75 deja 100; reabrir conserva unidad/100 créditos, no vuelve a conceder 175.
5. Nueva run: 100 fichas iniciales, inventario y créditos conservados. Alternativa rápida: Starting Dealer 4 simula rivales previos y empieza con 300 fichas/reserva 150.

## H6-RUN-07 — Regresión, riesgo y reanudación

1. Scenario 4: Apostar ojo → Repartir. Oferta muestra total público 17; no revela carta tapada. Aceptar obliga a robar el 2 real inmediatamente. Pulsaciones repetidas no añaden otro robo.
2. Con 19 y turno libre, Consultar reproduce X-RAY con la siguiente carta real sin consumirla. Plantarse: vence a 18, +20, reserva 20 y ojo en cooldown. Se vuelve a apuestas tras recoger, no a una decisión de rival porque aún tiene fichas.
3. Reiniciar Scenario 4 y Rechazar: ninguna carta robada ni segunda oferta. Ahora **Apostar ojo → Consultar → Pedir** confirma la apuesta tardía y el 2 consultado real; Plantarse gana +10 ordinario. Consultar exige acción separada de apostar.
4. Escenarios 5 y 6: Apostar ojo → Repartir → Plantarse. PUSH neto 0; respectivamente conservar disponible y perder una sola unidad. Reabrir no vuelve a sortear.
5. En taller: mover una unidad real al espacio compatible y confirmar si usas selección/ranura; desequipar a bandeja, probar ranura incompatible y básico gratis. Maniquí sigue siendo ilustración 2D. Durante mano no permite equipar/comprar.
6. Reanudar con F8/Resume Saved en apuestas, después de Consultar, con oferta pendiente, después de aceptar, en decisión de rival y en resumen: mismos saldos/cartas/equipo, ninguna recompensa extra. Si una secuencia visual estaba pendiente, puede representarse al reabrir sin ejecutar otra operación económica.
7. Scenario 7: carta consultada 2 conservada. Plantarse → terminar/recoger → INICIAR RUN… → Cancelar conserva mesa heredada. Repetir y Confirmar inicia 100 fichas, sin convertir las antiguas ni restaurar el ojo perdido. La copia v2 queda en el directorio aislado.
8. Revisar ventanas 360×640, 390×844, 450×800, 768×1024 y 1280×720. Ver cartas, totales, reserva, controles y menús; los paneles largos tienen desplazamiento vertical. Ninguna de estas ventanas sustituye prueba en teléfono físico.

## Evidencias reales disponibles

Capturas generadas por Godot D3D12, no imágenes conceptuales; locales y excluidas de Git. `check_run_review.gd` las regenera. El agente inspeccionó jefe, resumen, riesgo, reposición y layout horizontal; también inicio/decisión de `check_runs`.

| Vista | Archivo local |
| --- | --- |
| Inicio de run | `.godot/h6-run-lobby.png` |
| Cuatro variantes y reserva física | `.godot/h6-review-rival-1.png` a `h6-review-rival-4.png` |
| Elección tras rival | `.godot/h6-run-defeated-1.png` |
| Residual obligatorio | `.godot/h6-review-residual.png` |
| Oferta y total público | `.godot/h6-review-risk-total.png` |
| Jefe completado, 450 fichas / 175 créditos | `.godot/h6-review-boss-result.png` |
| Tienda con créditos extraídos | `.godot/h6-review-shop-earned-credits.png` |
| Derrota y maniquí con básico | `.godot/h6-review-lost.png`, `.godot/h6-review-replacement.png` |
| Confirmación de migración | `.godot/h6-review-legacy-confirmation.png` |
| Cinco resoluciones | `.godot/h6-review-layout-ANCHOxALTO.png` |

## Entrega, pruebas y límites

V-040 registra **11.071 comprobaciones headless y 314 renderizadas**, cero fallos finales, además de importación y auditoría. Incluye conservación, naturales/residual, cuatro rivales, extracción en cada punto, duplicados, ambos PUSH, guardado fallido, migración y cuatro procesos separados. Las pruebas automatizan los recorridos con tiempos acelerados; `check_organ_sequences` comprueba también secuencias renderizadas. No se afirma revisión táctil en móvil físico, escucha humana ni aprobación del propietario.

Fuentes nuevas: `scripts/runs/`, `resources/runs/`, `scripts/ui/run_panel.gd` y suites/demo H6 en `tests/`. Modificados: BlackjackEngine, GameController, SaveCodec, TableUI, TablePresentation, DealerVisual y `casino_table.tscn`; fixtures antiguos se fijan explícitamente a mesa heredada. No cambian reglas de órganos, tienda, Deck/Hand ni assets aceptados H5. Documentación actualizada: estado, roadmap, diseño, decisiones, changelog, README, dirección, plan, guía, validación y aprobaciones.

Sin fallos técnicos bloqueantes conocidos tras las pruebas. Quedan aceptación APP-020, balance definitivo y dispositivos físicos futuros. Las variantes son ampliaciones del cirujano H5, no cuatro personajes finales distintos. La oferta modal muestra el total público y cubre parte inferior de la mesa mientras se decide. H7 conserva casinos/desbloqueos/recompensas y nuevos contenidos por autorizar; no se implementa aquí.
