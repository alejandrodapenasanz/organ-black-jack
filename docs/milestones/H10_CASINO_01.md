# H10 — Casino 01: The Operating Room

2026-10-30. D-074 autoriza etapas A–H. H9 aceptado APP-027/D-073; H10 COMPLETED por APP-031/D-078; H11 autorizado posteriormente D-079, H12 NOT_STARTED. Este documento separa propuestas, implementación y evidencia.

## Alcance y auditoría inicial

Reutilizar `world_hub.tscn`, `casino_table.tscn`, `RunSession`, `RunEconomy`, `EncounterController`, familias H9, perfil/SaveCodec8 y Workshop. La configuración actual `resources/runs/casino_01.tres` contiene cuatro Bankruptcy H6, reservas40/60/100/150, jugador100, apuesta10–40/paso2, extracción de beneficio neto2:1, riesgo×2 al25%. El contenido H10 será configuración propia; conservar fixture H6 explícito para verificar compatibilidad y restaurar runs anteriores con sus datos congelados.

No motor nuevo. Dinero/órgano se confirman antes de presentación. Un resultado terminal prevalece sobre efectos; al continuar no se entrega la reserva restante del rival. La persistencia restaura sin volver a pagar. No se cambia mazo, S17, naturales3:2, manualidad del ojo ni cooldown. PUSH ordinario50/50; Last Organ decisivo conserva excepción APP-026. «Créditos» del prompt no sustituye fichas de run por créditos permanentes.

Git: master/ab6689274ce94fdee742afd769fba91e12f262f4; diff acumulado desde H1, no remoto. Baseline `.godot/h10-before.json`; conservar AGENTS, prompt, assets/UID previos y perfil real. Evidencia H9 previa13343 headless+648 renderizadas; no nuevas ejecuciones acreditadas por leerla.

## Configuración implementada — BALANCE PROVISIONAL

Los nombres/familias proceden del encargo. Los importes y condiciones siguientes son contenido provisional, no reglas universales. Internamente medias fichas; esta tabla usa fichas físicas.

| Rival | Familia | Datos iniciales y mecánicas |
| --- | --- | --- |
| El Celador | Bankruptcy | Reserva40. Procedimiento→Emergencia a presión30. Observación clínica narrativa por racha2. Última reserva: oferta opcional de apuesta10, bonus ordinario×2 anunciado si financiable, una aceptación; naturales/cap conservados. |
| El Recaudador | Forced Wager | Reserva100. Escalones10/20/30; meta160 fichas. Ejecución a presión30; Recargo único+2 en escalones futuros, nunca comprometidos. Garantía orgánica voluntaria con reglas normales, sin imponer un ID de ojo inicial a todos los perfiles. |
| El Carnicero | Dismantlement | Reserva150. Dos componentes obligatorios: sistema auxiliar y regulador. Decisivas10, sin depósito adicional; primera tras1 mano normal y segunda tras extraer primera. WIN extrae, LOSS reintento, PUSH conserva. Extraer auxiliar desactiva habilidad; fases Integridad/Desestabilización/Supervivencia. Sin entrega implícita de componentes al inventario. |
| El Cirujano | Last Organ | Reserva200. Ojo especial equipado real según APP-028/D-075. Diagnóstico→Intervención tras2 manos→Extracción tras4; presión produce reacciones adicionales sin bloquear la ruta legal por falta de rachas. Decisiva10, WIN conserva/victoria, LOSS pérdida/derrota, PUSH conserva/reintento. |

Se conservan capital100, apuestas10–40/paso2 y extracción2:1. Las ofertas no obligan a apostar órganos ni consultan cartas futuras. Los valores deben probarse mediante runs legales y casos de insolvencia; ninguna duración ni probabilidad favorable se fabrica.

## APP-028 — Órgano crítico del jefe

**APPROVED**, D-075, H10-T01/T03. Política aceptada: el ojo especial equipado al pulsar CONTINUAR hacia el jefe se enlaza por su ID real, se anuncia antes de confirmar y queda congelado al entrar. Cooldown anterior se libera como H3. Si no hay ojo especial equipado, CONTINUAR explica el requisito y EXTRAER sigue disponible; no se concede ni restaura ningún órgano. Se puede preparar/comprar/equipar en las ventanas de Workshop ya permitidas antes de esa transición.

Verificar diseño: perder ojo inicial→comprar/equipar otra unidad antes de cerrar el tercer encuentro→continuar al jefe usa nueva unidad; sin ninguna, extracción válida. Alternativa: elegir cualquier especial equipado con selector explícito; hoy solo hay un tipo especial. Esperado: nunca ID fijo `organ_000001`, básico apostable ni préstamo gratuito. Respuesta recibida: «Ojo especial equipado (recomendado)». No volver a preguntar.

## APP-029 — Recompensas del casino

**APPROVED**, D-076, H10-T01/T03. Política aceptada: extracción neta existente para victorias/salidas; bonus permanente75 créditos exclusivamente en la primera victoria del jefe, configurable y marcado BALANCE PROVISIONAL. Rivales1–3 sin bonus adicional ni órgano automático; jefe repetido conserva extracción normal; marca Casino01 completado permanente. Sin desbloqueos futuros. Alternativa: extracción existente y marca de completado, sin bonus adicional.

Verificar diseño: completar jefe una vez→extraer beneficio normal+75→reabrir mismo resultado no paga otra vez→otra victoria de run solo beneficio normal. Perder/extraer antes del jefe no concede75 ni marca completado. Respuesta recibida: «Bonus inicial de 75 créditos (recomendado)». Implementado; no repetir consulta.

## APP-030 — Dirección artística PS1/PS2

**APPROVED**, D-077, H10-T04. ART_DIRECTION/D-039/H5 aceptados fijan PS1 pixelado; prompt H10 pide PS2 y ordena consultar contradicciones. Política aceptada: evolución PS2 manteniendo escenario/materiales y cirujano aceptados como base, cuatro siluetas propias, mejor lectura y textura compacta; renderer Mobile/D3D12 sin cambio. Alternativa: mantener estrictamente PS1 y diferenciar personajes dentro del estilo actual.

Verificar dirección: comparar H5 aceptado y referencias textuales de los cuatro personajes del prompt; conservar quirófano, máscara, brazo izquierdo mecánico/ojo derecho rojo y cámara controlada. No equivale a aceptar el arte aún no producido. Respuesta recibida: «Evolución hacia PS2 (recomendado)». La entrega artística se aceptó posteriormente mediante APP-031/D-078.

## Plan de integración y validación

H10-T01: auditoría/configuración/decisiones. H10-T02: tres primeras estrategias por datos sobre H9. H10-T03: jefe, enlace crítico, progreso/recompensas y migración conservadora. H10-T04: cuatro apariencias, diálogo ES/EN preparado para CAT, UI/movimiento reducido y eventos de audio propios. H10-T05: run completa, extracción1/2/3, derrotas1/2/3/4, persistencia/procesos/errores, cinco tamaños y regresión H0–H9. Verificación técnica a cargo del agente; no exigir al propietario ejecutar suites.

Presentación/arte/audio se distinguen de gameplay y pruebas. No declarar arte final, audio final ni móvil físico por usar ventanas de escritorio. No hay importaciones Meshy localizadas aún; inventariar assets antes de sustituir modelos. Documentar recursos reales y pendientes. Aceptación expresa al finalizar; H11/H12 sin iniciar.

## Estado de ejecución

Gameplay y presentación implementados: configuración real de cuatro familias, entrada F5 desde mapa, continuación/extracción, crítico equipado, primera recompensa idempotente, guardado9 compatible con1–8, diálogo ES/EN, cuatro apariencias y seis clips originales. Reutiliza núcleo H8/H9; no H11/H12. Las referencias iniciales a SaveCodec8 y contenido H6 en la auditoría describen la base anterior, no la configuración actual.

H10-T01–05 DONE. APP-031 APPROVED/D-078, respuesta «CIERRA H10»,2026-10-30. Cierre documental V-083; no repite verificaciones de gameplay. Evidencia y contadores vigentes en [PROJECT_STATUS](../../PROJECT_STATUS.md); no interpretar implementación como cierre. La simulación mide ritmo real sin garantizar un número de manos. No hay modelos externos pendientes para ejecutar; entrega artística y carácter provisional de la mezcla aceptados dentro del hito, sin atribuir escucha crítica.

## Documentos de entrega

- [Casino y cuatro rivales](../game-design/casino-01.md), con fichas individuales enlazadas.
- [Flujo/guardado](../architecture/casino-01-run-flow.md) y [balance](../balance/casino-01-balance.md).
- [Arte](../art/casino-01-art-direction.md), [diálogos](../narrative/casino-01-dialogues.md), [audio](../audio/casino-01-audio.md), [UX](../ui/casino-01-ux.md).
- [Matriz, comandos y recorrido de revisión](../testing/H10_TEST_PLAN.md), [validación](../VALIDATION.md), [aprobaciones](../APPROVALS.md).

## Archivos principales

Nuevos: resources/casino_01/{casino_01.tres,dialogues.json,audio_events.json}, assets/audio/casino_01/, scripts/runs/casino_progress.gd, scripts/ui/{casino_dialogue,casino_performance}.gd, scripts/visual/casino_dealer_style.gd, tests/{run_h10_tests,run_h10_balance_tests,check_h10_casino,check_h10_process,casino_review}.gd, casino_review.tscn y tools/validate_h10.py. UID importados por Godot.

Adaptados: RunSession/RunCasinoConfig/RunDealerDefinition/RunSaveCodec, PlayerProfile/SaveCodec, WorldHub, RunPanel/TableUI, DealerVisual/TablePresentation y EncounterController (limpieza terminal de avisos). EncounterOfferDefinition/EncounterOfferPanel simplifican términos cuando no existe depósito adicional, sin cambiar consecuencias. Tests de compatibilidad H6/H8 usan versión8 explícita; tools/validate_h9.py admite etiqueta de log. Motor BlackjackEngine, RunEconomy, órganos, Workshop, escena principal/mesa, project.godot, assets previos, AGENTS y prompt conservados respecto al inicio H10. Git acumula cambios anteriores desde H1; no atribuir ese diff completo a H10.
