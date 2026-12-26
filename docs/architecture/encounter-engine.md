# Encounter Engine — ampliación D-067

Estado: contratos H8-T13 implementados por T14–18; tabla inferior conserva la auditoría inicial, no el estado actual. Arquitectura/esquema vigentes en [H8_PLAN](../H8_PLAN.md) y [encounter-config-schema](encounter-config-schema.md). Se conserva el motor y la economía H6, órgano/consulta H2–H4 y presentación H5. Auditoría inicial: entrega V-056 íntegra,392 fuentes previas de inicio H8 y baseline ampliado `.godot/h8-expansion-before.json`; H0–H7 cerrados. Sin migraciones sobre el perfil personal durante pruebas.

## Diferencias comprobadas

| Superficie real | Estado anterior | Trabajo necesario |
| --- | --- | --- |
| PressureProfile/System | Manual DEV, fuentes por evento y umbrales consumidos al cruzar | Fórmula universal por HAND_RESOLVED, racha, cola de efectos y descubrimiento solo al presentar |
| EncounterDefinition | Una habilidad/oferta; máximo8 fases y16umbrales | Colecciones finitas declarativas sin máximo de gameplay; IDs/referencias validados |
| PhaseController | next_id hacia adelante; visited impide retorno | Transiciones explícitas, condiciones AND/OR, prioridades/retornos y token por resolución |
| EncounterAbility/Offer | Prototipo singular; coste/duración y marcadores aislados | Conjuntos, validez/repetición/expiración/conflictos y arbitraje, mantener adaptadores existentes |
| EncounterController | Observa pago/órgano; después de recogida vuelve a jugar | Pipeline entre manos, decisiones suspendidas/reanudables, eventos puntuales con vida de una resolución |
| RunSession / GameController | Recogida→next_hand y checkpoint | Bloquear reparto hasta cierre de pipeline; decisiones y reanudación usan mismo checkpoint, sin otro pago |
| SaveCodec / EncounterSaveCodec | v5, modelos singulares | v7 final, componentes/cola/tokens/descubrimiento persistidos; migración silenciosa de v5, copia hash |
| EncounterHUD / PressureDial | Dial DEV en cabecera, revela todos los umbrales | Barra0–100 junto al crupier, delta durante resultado, marcas descubiertas, avisos y movimiento reducido |

## Fronteras y orden

BlackjackEngine y RunEconomy confirman/aplican pago síncronamente. OrganWagerSystem liquida órgano una vez. EncounterController observa recibo confirmado: HAND_RESOLVED determina racha/presión exactamente una vez, sin escuchar WIN+NATURAL como dos ganancias. Evalúa final antes de efectos; terminal cancela pendientes. La UI recibe hechos y presenta resultado; jamás paga ni modifica mazo.

Entre manos, el coordinador procesa eventos de presión por umbral ascendente y prioridad descendente, orden de configuración como desempate. Cada efecto tiene identidad/estado, se revalida antes de aplicar; cancelación no consume ni descubre. Efectos que generan presión añaden trabajo a la cola, sin llamadas recursivas; presupuesto derivado de los efectos configurados y guardas por resolución impiden bucles sin imponer número fijo de fases/habilidades.

Ofertas pendientes bloquean el reparto, se anuncian y esperan decisión. Consecuencias atómicas validan recursos/condiciones de nuevo; después se evalúa final y candidatos de transición. Una transición por resolución, prioridad mayor y orden estable, revalidación y siguiente válida si la principal falla. Eventos puntuales se descartan al cerrar; condiciones persistentes se evalúan de nuevo en otra mano. Los retornos explícitos no restauran estado anterior.

```mermaid
sequenceDiagram
    participant BJ as BlackjackEngine / RunEconomy
    participant EC as EncounterController
    participant Q as Cola entre manos
    participant UI as Presentación
    BJ->>EC: Recibo confirmado + órgano liquidado
    EC->>EC: Racha y presión una vez; evaluar final
    EC->>UI: Resultado y delta
    EC->>Q: Cruces ordenados si encuentro sigue
    Q->>Q: Revalidar y aplicar efectos
    Q->>UI: Avisos/oferta opcional
    UI->>EC: Decisión explícita
    EC->>EC: Consecuencias; final; una transición válida
    EC->>UI: Cambio anunciado; habilitar apuestas
```

El reloj real futuro de El Collar no depende de Tweens, avisos o pausas de escena; H8 no implementa dicho reloj ni su abandono. La ampliación aclara60segundos incluyendo animaciones; D-067 sustituye esa precisión del plan anterior.

## Datos y compatibilidad

Condiciones declarativas leen una vista pública: presión/racha, manos, fase, créditos, unidades/equipo, fichas/reserva y hechos de la resolución. AND/OR/NOT combinan condiciones; no ejecutan scripts ni conocen cartas ocultas. Efectos declarativos referencian acciones soportadas de presión/habilidad/oferta/transición/presentación y adaptadores económicos existentes; no otro inventario, cartera o baraja.

Cada componente conserva IDs y tokens en el snapshot. Cargar valida todo en objetos aislados antes de sustituir el modelo; no ejecuta ni vuelve a liquidar. Guardados v5 conservan sus recursos/estado y recibos; la nueva racha empieza en el límite de migración cuando no hay historia suficiente, sin reconstruir presión económica ficticia de manos antiguas. Se preserva copia antes del primer v7; v5/v6 anteriores siguen migrándose. Transacciones anteriores siguen siendo intocables. Las pruebas de migración activa, corrupción y reanudación están en run_h8_integrity_tests y V-062 en adelante; cada registro distingue modelo, render y dispositivo físico.

## Unidades y dependencias

T13 auditoría/contratos → T14 fórmula/racha → T15 condiciones/cola → T16 transiciones/habilidades → T17 ofertas/pipeline → T18 UI/guardado/regresión → T12 revisión. Reutilizar H8_PLAN como índice de hito, ROADMAP y CHANGELOG raíz como fuentes únicas; crear documentos de diseño/esquema/pruebas solo donde no existía equivalente. No H9/H10, ningún órgano nuevo, ningún crupier definitivo ni recompensas inventadas.
