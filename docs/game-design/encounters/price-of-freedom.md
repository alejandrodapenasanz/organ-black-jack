# Price of Freedom

H9-T04, D-069. Reunir fondos habilita **PAGAR Y SALIR**, pero no produce victoria automática. Seguir jugando es voluntario y puede hacer perder la capacidad de pagar.

Configuración: `id=price_of_freedom`, `price>0`, moneda obligatoria `RUN_CHIPS` o `PERSISTENT_CREDITS`; `UNSET` se rechaza. Fichas internas son medias fichas; créditos son enteros permanentes. Antes de entrar se rechaza un precio demostrablemente inalcanzable: más que jugador+reserva en fichas, o créditos sin fuente declarada. Reducciones de precio y recompensas explícitas pueden abrir una vía; esto no garantiza que cualquier grafo condicional sea ganable. El error se muestra y no muta recursos.

WIN/LOSS/PUSH siguen blackjack y órgano normales; no cambian el precio. `OBJECTIVE_MODIFIER/price` cambia solo el precio pendiente, mínimo1, con aviso/token. Pagar requiere estar entre manos, sin compromiso/selección ni decisión pendiente: primero se registra/debita una sola vez en RunEconomy/perfil, después se confirma victoria. No autoequipar, vender órganos ni convertir monedas.

Insolvencia pierde solo si tampoco hay salida financiada. Tener0 fichas y créditos suficientes sigue permitiendo pagar. Cancelar una mano indeterminada devuelve sus compromisos sin regalar el precio; el pago confirmado no puede cancelarse ni repetirse al cargar.

UI: precio, moneda, disponible, cantidad restante y botón habilitado únicamente al poder pagar. Ejemplo:100 fichas→dos naturales de10→130; pagar120 deja10 y permite extracción según el beneficio neto H6 (aquí0 créditos), sin regalar la reserva ajena.

Pruebas: `run_h9_freedom_tests`, `run_h9_integrity_tests`, escenario2 de `check_h9_families`: exacto/exceso/insuficiente, seguir y perder capacidad, precio modificado, pago duplicado, salida con crédito y cero fichas, continuidad/recibos. [Resultados](../../VALIDATION.md).
