# Diálogos y reacciones

[dialogues.json](../../resources/casino_01/dialogues.json) contiene texto original ES/EN por `orderly`, `collector`, `butcher`, `surgeon`.16 categorías: intro, hand, win, lose, push, blackjack, pressure, phase, ability, offer, organ, decisive, defeated, player_defeat, extraction, final. Mano/WIN/LOSS/PUSH alternan dos variantes; las restantes una. CAT usa fallback ES: preparada la estructura, no se afirma traducción catalana ni localización completa de toda la UI.

Celador: procedimiento frío. Recaudador: deuda y sarcasmo. Carnicero: impaciencia/componentes. Cirujano: paciente/protocolo/amenaza calmada. Los textos de condiciones y consecuencias proceden del recurso del encuentro; no dependen del diálogo ambiental.

[CasinoPerformance](../../scripts/ui/casino_performance.gd) consume eventos nuevos del journal por contexto y secuencia. Alterna líneas por categoría, prioriza el último evento observado en un refresco y muestra una frase breve sin modal. Al restaurar no reproduce todo el historial. Las ofertas y avisos H8 conservan su panel y confirmación; no se confunde una frase con consentimiento.

La banda de diálogo no captura pulsaciones, no retrasa resultados ni altera cartas. No hay doblaje ni reconocimiento de voz. Textos editables sin cambiar reglas. Las pruebas verifican catálogo ES/EN y ausencia de mutación del gameplay por presentación.
