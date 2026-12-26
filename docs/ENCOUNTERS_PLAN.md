# H8–H12 — Planificación futura del master

**Estado vigente, 2026-11-01:** H0–H11 COMPLETED. H11 aceptado y cerrado APP-034/D-082; ocho tareas DONE. H12 NOT_STARTED. Los apartados de entregas anteriores conservan su contexto histórico; estado operativo en PROJECT_STATUS.


D-058–061, 2026-10-24. Estado histórico de conceptos sustituido por [H9 D-069](milestones/H9_ENCOUNTER_FAMILIES.md) en Forced Wager/Last Organ y alcance completo de las siete familias. **H8 autorizado por encargo posterior D-066; ampliación D-067 verificada en H8_PLAN. H9–H12 NOT_STARTED.** H7 World Hub debe aceptarse antes de implementar H8; H8 debe aceptarse antes de H9. Dependencia técnica vigente: presión/condiciones/cola/fases/ofertas/solvencia y esquema v7 en H8_PLAN; el contenido definitivo de Casino01 sigue en H10. Documentar reglas no acredita código ni pruebas. No sustituir los cuatro rivales actuales H6 por prototipos.

## H8: contratos aceptados y ampliación implementada

Reutilizar RunSession, BlackjackEngine, RunEconomy y contexto orgánico reales; los nombres conceptuales RunManager/EncounterController del master no prueban que existan clases. Objetivo inicializable, receptor de eventos, evaluable, serializable y finalizable una vez; progreso visible. Separar saldo económico/capacidad de apostar de victoria. Bancarrota H6 debe migrar sin cambios antes de objetivos alternativos.

Presión universal configurable con límites, fuentes, incrementos/pérdidas, umbrales, consumo y reacción por crupier. No HP adicional, no obligación universal de llenar barra ni conversión automática en créditos. Fórmula/rachas/contratos generales ACCEPTED D-067 e implementados en H8; valores/efectos concretos por crupier siguen OPEN. La presión normal ya está habilitada; demo2 concentra el contenido experimental.

Fases opcionales con habilidades/ofertas/restricciones anunciadas; sin cambios ocultos a blackjack, bucles o estados imposibles. Habilidad declara ID, descripción, activación, duración, coste, efecto, restricciones y estado; ninguna habilidad definitiva nueva está elegida. No acceso arbitrario a cartas futuras.

Manos decisivas son ofertas voluntarias, no acciones forzadas por un umbral. Cada una comunica apuesta, recompensa, pérdida, PUSH, rechazo y repetición. Reserva/aceptación/resolución/cancelación idempotentes con economía e inventario existentes. Costes/consecuencias específicos OPEN. Eventos de manos, fichas, órganos, presión, fase y objetivos no son otra fuente de contabilidad.

## Planificación histórica H9 anterior a D-069

| Familia | Estado de reglas | Implementación futura / pendientes |
| --- | --- | --- |
| A · Bancarrota | Condición principal ACCEPTED | Migrar H6 idéntico; escalada/ofertas/fases solo prototipo separado y aprobado. |
| B · Apuesta forzada | PROPOSED | Presionar para que rival apueste implante; falta umbral, coste, apuesta propia, pérdida/PUSH/repetición y recompensa/capacidad. No crear órganos permanentes. |
| C · Precio de la libertad | PROPOSED | Reunir fichas y comprar/activar acción genérica de neutralización; precio, solvencia del rival, financiación y consecuencia pendientes. Sin arsenal. |
| D · Cuenta atrás | PROPOSED | Objetivo antes de límite de manos, no segundos; 4 victorias/8 manos es ejemplo DEV. Naturales, PUSH, penalización, recuperación y presión pendientes. |
| E · Desmantelamiento | PROPOSED | Módulos activos/desactivados con oportunidades y cambios de fase; definir módulos/efectos/victoria antes del prototipo completo. Sin sistema paralelo de daño. |
| F · Último órgano | PROPOSED | Órganos/capacidades del rival y pérdidas condicionan objetivo; elegibilidad, vitales, sustitución, recompensa/PUSH y prevención de bloqueos pendientes. No muerte por órgano vital implícita. |
| G · El Collar | Principales ACCEPTED D-061 | Primer alternativo completo después de A. Balance de apuesta y efectos de presión OPEN; ver matriz siguiente. |

## El Collar: contrato y matriz de aceptación futura

| ID | Regla aceptada / comprobación requerida |
| --- | --- |
| COLLAR-01 | Entra jugador con saldo real de run; reserva inicial del rival igual. No reiniciar ni regalar fichas al jugador. |
| COLLAR-02 | 60 s desde primer reparto; duración configurable DEV. Tiempo absoluto activo incluye reparto, animaciones, decisiones, resolución visual, X-RAY, apuestas y transiciones. Solo pausa explícita detiene. |
| COLLAR-03 | Cada nueva decisión legal Pedir/Plantarse tiene 5 s; falta de respuesta planta, nunca pide ni activa órgano automáticamente. |
| COLLAR-04 | Botones rápidos configurables, apuestas legales. 2 s tras mano completa autorreparte última apuesta válida o mínima; jamás órgano automático, permite intervención manual cuando sea posible. |
| COLLAR-05 | Resultado lógico confirmado antes del límite cuenta aunque la animación siga; después de terminal no aceptar resolución ni doble pago. |
| COLLAR-06 | Al cero, mano indeterminada cancelada devuelve fichas comprometidas y órgano íntegro, sin cooldown/ganancia/pérdida/PUSH; no cancelar un resultado confirmado. Atomicidad económica/orgánica. |
| COLLAR-07 | Al cero gana mayor saldo; empate muerte súbita. Quiebra antes del límite termina anticipadamente, sin fondos infinitos. |
| COLLAR-08 | Muerte súbita sin reloj global, conserva 5 s; apuesta fija especial superior al mínimo cuando financiable, ajustada a fondos; cantidad configurable DEV pendiente de balance. Repetir PUSH hasta romper empate. |
| COLLAR-09 | Órgano voluntario, máximo uno; victoria conserva/cooldown, derrota pierde, PUSH 50/50; también en muerte súbita. Cancelación temporal devuelve sin cooldown. |
| COLLAR-10 | Ojo revela próxima carta real sin consumo ni reordenación; reloj sigue durante X-RAY. |
| COLLAR-11 | Abandono o cierre durante duelo implica derrota al regresar, sin créditos nuevos; previos/pérdidas confirmadas conservados. Pausa explícita no es abandono. No aplicar esta política a runs ordinarias H6/H7. |
| COLLAR-12 | Victoria integra extracción/siguiente rival; derrota termina run. Sin crupier definitivo asignado; habilitación por configuración/DEV. Presión compatible sin efectos inventados. |
| COLLAR-13 | Collar visible rival/jugador sugerido, temporizador físico grande, saldos/ventaja, pitidos/luces/alarma/destello/cámara/sonido sin gore ni secuencias largas que bloqueen injustamente. |

Los riesgos históricos de suspensión/cierre/compromisos se concretaron en APP-025/D-071; Q-H9-02 resuelta para H9. Pausa y segundo plano congelan hasta REANUDAR; cerrar después del primer reparto pierde al reabrir, devuelve indeterminada sin sorteo y conserva resultado confirmado. No recuperación gratuita, pérdidas adicionales ni pago desde callbacks visuales. [Contrato implementado de El Collar](game-design/encounters/el-collar.md).

## Telemetría y balance futuros

Solo desarrollo local, sin envío externo: duración, manos, WIN/LOSE/PUSH, fichas transferidas, órganos apostados/perdidos, presión, ofertas aceptadas/rechazadas, fases, objetivos, abandonos y Collar. Hipótesis 4–8 manos normales/8–12 jefe PROPOSED, no límite impuesto ni manipulación de mazo. Los 60 s del Collar sí son ACCEPTED. Medir riesgo, claridad, remontada, rejugabilidad e impacto económico.

La planificación original H8 reservaba H10 para cuatro crupieres, jefe/recompensas, presentación y curva. Ese contenido ya está implementado y aceptado APP-031/D-078: [Casino01](milestones/H10_CASINO_01.md). H11 expande casinos/desbloqueos/recompensas/implantes autorizados y economía permanente. H12 concentra pulido/audio/animaciones/accesibilidad/optimización/dispositivos/balance/publicación. H11/H12 siguen NOT_STARTED y requieren autorización separada.
