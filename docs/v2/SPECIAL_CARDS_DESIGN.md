# Cartas especiales v2

2026-11-11. V2-T02/05. Catálogo PROPOSED, no implementado; APP-038 APPROVED, D-088. Secreto incluso tras uso ACCEPTED por D-085/§10, no se vuelve a consultar.

## APP-038 — Catálogo y ventanas propuestos

El prompt nombra ocho cartas sin concretar sustitución, restricción, prioridad ni costes. Propuesta configurable: preparación30 aparte (APP-036), tres cartas por duelo, máximo dos copias/tipo; una ofensiva/utilitaria por participante/ronda. Defensa adicional limitada a una reacción/incidente, consumiendo el mismo stock de tres. Sin compra durante duelo ni stock persistente; no gastar moneda de campaña. Confirmar preparación cobra selección una vez; cancelar preparación devuelve presupuesto sin órganos perdidos.

| Carta | Coste | Efecto propuesto |
| --- | --- | --- |
| PEEK | 5 | Turno propio: siguiente carta real, sin extraer; limpiar información al cambiar cursor. |
| SWITCH | 10 | Antes del primer HIT/STAND, sin natural: sustituir una carta propia elegida por siguiente real; original a descarte, no vuelve al mazo. 21 tras cambio no es natural. |
| SECOND CHANCE | 8 | Cancelar HIT/STAND preparado antes de confirmarlo; no deshace carta vista/pago. Requiere UI de intención y confirmación. |
| SABOTAGE | 8 | Antes del turno rival: su próximo PEEK de carta falla; no afecta ojo. Expira esa ronda o tras intento. Defensa mediante aviso genérico. |
| SHIELD | 6 | Reacción genérica: bloquea SABOTAGE/LOCK/FALSE SIGNAL sin mostrar identidad. |
| FALSE SIGNAL | 4 | Antes del turno rival: señal ambiental etiquetada no fiable elegida por emisor; nunca toca cartas, saldos, resultados ni acciones legales. |
| LOCK | 8 | Antes del turno rival: impide su primer HIT; conserva STAND/defensa. Expira al finalizar turno o eliminarse. |
| CLEANUP | 6 | Inicio de turno: elimina efecto negativo más antiguo aún activo; no revierte efectos resueltos ni devuelve cartas consumidas. |

PEEK bajo SABOTAGE consume ambos por resolución válida, sin revelación; rival recibe fallo genérico. Ataque bloqueado por SHIELD consume ataque y defensa. CLEANUP sin efecto o cualquier acción inválida no consume. Revalidar objetivo antes de cobrar.

Prioridad: validar ataque→ventana defensiva genérica→SHIELD/pasar→efecto→recibo→continuar. Sin reacciones a reacciones ni ataques durante defensa. Orden por secuencia de autoridad, no reloj cliente. CLEANUP sobre efecto instalado, antes de primera acción. Nombres/stock/logs privados; consecuencias legales observables no equivalen a revelar identidad.

**Alternativa:** habilitar primero PEEK/SWITCH/SHIELD y concretar las demás después; reduce UX inicial, difiere parte del catálogo solicitado y requiere elección del propietario.

**Revisar:** comprar30/equipar3/máximo2copias; SWITCH válido conserva todas las identidades entre manos/mazo/descarte; SECOND CHANCE no deshace HIT conocido; LOCK deja STAND; SHIELD consume ambos sin nombre rival; CLEANUP vacío no gasta; repetir acción no duplica consumo; FALSE SIGNAL nunca falsifica saldo/carta pública. Casos de diseño, no pruebas ejecutadas.

**Responder:** «Apruebo APP-038: catálogo propuesto» o «Rechazo APP-038: [ajustes]». V2-T02/05/07/11; AGENTS exige decisión sobre balance/UX y §9.2/9.3 deja estos contratos abiertos.


Aprobaci?n expl?cita recibida2026-11-11; las alternativas anteriores se conservan como historial. No implica entrega ni pruebas ejecutadas.
