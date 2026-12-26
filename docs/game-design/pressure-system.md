# Presión P1–P6 — ACCEPTED D-067

Representa desesperación/vulnerabilidad del rival; no HP, moneda ni objetivo universal. Cada encuentro empieza en0, límites0–100 sin excedente oculto; clamp en cada cambio. No se hereda entre rivales/runs;100 no activa efecto universal.

| Mano liquidada | Base | Racha |
| --- | ---: | --- |
| Victoria ordinaria |+10|Incrementa; segunda+5, tercera y posteriores+10|
| Natural ganador del jugador |+20, sustituye+10|Mismo bonus de racha|
| Derrota, incluido natural del rival |−10|Reinicia a0, sin penalización creciente|
| PUSH, incluso ambos naturales |0|Conserva sin incrementar|

No contribuyen importe, órganos ni créditos. Una actualización lógica por ID de mano después de pagos/órgano; no por animación ni por eventos separados WIN/NATURAL. Delta mostrado es el cambio efectivo tras clamp; por ejemplo95+20 muestra+5. Cambio de fase/decisión de oferta no modifica presión salvo efecto específico declarado.

Umbrales específicos: cruce ascendente; únicos consumidos solo al ejecutar/presentar, repetibles rearmados al bajar de su valor. Reversibles pueden retirar su efecto al perder condición; hechos puntuales no se deshacen. Cruces múltiples: valor ascendente, prioridad configurada mayor, orden estable en empate. Cola entre manos con revalidación/identidad; cancelados no consumidos ni descubiertos. Final cancela pendientes. Cambios de presión por efectos se encolan secuencialmente y no pueden formar ciclos infinitos.

Empiezan ocultos. Presentar realmente un efecto descubre su valor; varios efectos del mismo valor comparten marca. Marcas sobreviven a reducción y desaparecen al terminar encuentro; no entre runs. UI obligatoria: barra y número0–100 junto al crupier, delta numérico durante resultado, reacción visual/textual y avisos especiales después. Movimiento reducido: actualización instantánea, delta estático, texto y sin flashes/sacudidas. Nunca ocultar información por color/animación ni tapar cartas/apuestas/controles.

Ejemplos: W,W,PUSH,W,Natural,LOSE →10,25,25,45,75,65; rachas1,2,2,3,4,0. Natural primero20; natural rival primero0; PUSH entre dos naturales20→20→45. Perder órgano en derrota reduce10 una sola vez, y en PUSH no reduce nada incluso perdiendo el órgano. Fórmula definitiva; valores/efectos de umbrales concretos por crupier siguen sin aprobar.

Implementación y pruebas en progreso T14–18; este documento registra regla aprobada, no ejecución completada.
