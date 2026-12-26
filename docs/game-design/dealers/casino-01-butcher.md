# El Carnicero / The Butcher

H10-T01/T02/T04. ID `butcher`, posición3, Dismantlement. Cirujano corpulento, impaciente, delantal y herramientas; módulo auxiliar y regulador visibles. [Configuración](../../../resources/casino_01/casino_01.tres).

Reserva150. Componentes obligatorios: `auxiliary` y `regulator`. Una mano normal desbloquea la oferta de extracción auxiliar. Cada decisiva exige10 fichas: WIN extrae, LOSS permite reintentar, PUSH mantiene la oportunidad. No hay depósito adicional ni entrega de órganos al inventario. Los órganos del jugador siguen siendo voluntarios con sus consecuencias habituales.

Integridad→Desestabilización cuando se extrae el auxiliar. Su extracción desactiva `auxiliary_system`, registra `auxiliary_removed` y oculta el módulo físico. Respuesta traumática añade10 presión una vez en Desestabilización. Tras al menos3 manos, Supervivencia habilita la oferta de regulador, dependiente del auxiliar. Extraerlo oculta su pieza y gana el encuentro aunque quede reserva.

Sistema auxiliar es un estado narrativo persistente vinculado al componente, no una fuente de cartas ni dinero. El bloqueo inicial se implementa mediante condiciones de oferta/componente. Las extracciones consumen resultados confirmados; reabrir reconstruye la anatomía desde el objetivo guardado. [Diálogos](../../../resources/casino_01/dialogues.json).
