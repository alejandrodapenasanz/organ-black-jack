class_name PlayerGuide
extends RefCounted

# Public rules only. Never derive text from undiscovered threshold definitions.
const TOPICS: Dictionary = {
	"world": ["EL DISTRITO", "Selecciona un edificio y confirma para entrar. El Taller y Casino 01 están disponibles desde el inicio. Los accesos comprados son permanentes. Los créditos del mapa son distintos de las fichas de una run."],
	"blackjack": ["ACÉRCATE A 21", "Gana al crupier sin pasar de 21. Las cartas 2–10 valen su número; J, Q y K valen 10. El as vale 1 u 11, según convenga. El crupier pide hasta 16 y se planta en 17, también con as blando."],
	"actions": ["PEDIR O PLANTARSE", "PEDIR añade una carta. PLANTARSE termina tu turno. Pasarte de 21 pierde la mano; alcanzar 21 termina tu turno automáticamente. Mira tu total y la carta visible del crupier antes de decidir."],
	"wager": ["FICHAS EN RIESGO", "Elige la apuesta con − / + y pulsa REPARTIR. El importe mostrado queda comprometido una sola vez. Puedes perderlo entero. La reserva del rival limita el beneficio máximo; el aviso de cobertura indica el límite antes de jugar."],
	"result": ["WIN · LOSS · PUSH", "Una victoria normal devuelve la apuesta y gana otro tanto; una derrota pierde lo apostado. PUSH devuelve las fichas, sin beneficio. Los pagos están limitados por la reserva del rival. Los órganos tienen consecuencias separadas."],
	"natural": ["BLACKJACK NATURAL", "As y carta de valor 10 en las dos primeras cartas es blackjack: beneficio 3:2, limitado por reserva. Un 21 de tres o más cartas no es natural. Ambos naturales producen PUSH. Las medias fichas se muestran sin redondeo oculto."],
	"organs": ["UN ÓRGANO POR MANO", "Apostar un órgano es opcional salvo contrato explícito del encuentro. Puedes seleccionarlo antes del reparto o comprometerlo durante tu turno libre. Una vez comprometido no puedes retirarlo ni añadir otro. Apostar y activar la habilidad son acciones distintas."],
	"loss": ["LA PÉRDIDA ES PERMANENTE", "WIN conserva el órgano y lo deja en cooldown hasta otro crupier. LOSS elimina esa unidad y su equipo. PUSH normal sortea conservarlo o perderlo al 50 %. Last Organ decisivo conserva el órgano en PUSH. Cancelar una mano sin resolver libera el compromiso sin sorteo. Cerrar o cambiar de crupier no restaura órganos perdidos."],
	"implant": ["X-RAY", "Con el ojo apostado y durante tu turno libre, CONSULTAR revela una vez la próxima carta real del mazo. No la roba ni modifica. PEDIR recibe esa carta si ninguna acción legítima la consumió antes. Comprometer el ojo ya lo pone en riesgo aunque no lo consultes."],
	"pressure": ["PRESIÓN", "La presión empieza en 0 con cada rival y llega hasta 100. WIN +10; natural ganador +20. La segunda victoria seguida suma +5 extra, la tercera y siguientes +10. LOSS −10 y reinicia racha; PUSH no cambia presión ni racha. Llegar a 100 no concede una victoria universal. Las marcas se descubren al ocurrir."],
	"phases": ["LEE EL CONTRATO", "El objetivo visible del encuentro decide cómo ganar. Fases, habilidades y ofertas anuncian sus efectos. Las ofertas indican coste y consecuencias de WIN / LOSS / PUSH antes de aceptar. La presión y las fichas son sistemas distintos. No todas las familias se ganan agotando la reserva."],
	"extract": ["CONTINUAR O EXTRAER", "Tras vencer a los rivales 1–3, CONTINUAR conserva tus fichas y avanza un rival; EXTRAER termina la run y convierte solo el beneficio neto según la estimación mostrada. El jefe 4 finaliza y extrae automáticamente. La derrota no da extracción. El bonus inicial del casino solo se cobra una vez."],
	"workshop": ["PREPARA TU CUERPO", "El Taller gestiona tus unidades reales. Comprar un especial lo almacena; debes equiparlo. Un básico del mismo tipo es gratuito, no se apuesta ni recupera la habilidad del especial perdido. Para recuperar X-RAY necesitas comprar y equipar otro ojo especial. Revisa los requisitos del próximo rival."],
	"collar": ["EL COLLAR · 60 SEGUNDOS", "El reloj empieza con el primer compromiso: 60 segundos reales, 5 por decisión y reparto automático tras 2 segundos. PAUSAR o enviar la app al fondo congela el duelo; debes REANUDAR. Cerrar el proceso después de empezar supone derrota al reabrir, incluso estando pausado. Una mano sin resolver se cancela sin pérdida de órgano; un resultado confirmado se conserva."]
}

static func context(controller: GameController, map_visible: bool = false) -> PackedStringArray:
	if map_visible: return PackedStringArray(["world", "workshop", "blackjack"])
	if controller == null or controller.engine == null: return PackedStringArray(["world"])
	if controller._table.inventory_panel.visible or controller._table.shop_panel.visible: return PackedStringArray(["workshop", "loss", "implant"])
	if controller.run != null:
		if controller.run.clock() != null: return PackedStringArray(["collar", "phases", "organs"])
		if controller.run.phase in [RunSession.Phase.DECISION, RunSession.Phase.COMPLETED, RunSession.Phase.LOST, RunSession.Phase.EXTRACTED]: return PackedStringArray(["extract", "loss", "workshop"])
	if controller.engine.state == BlackjackEngine.State.PLAYER_TURN: return PackedStringArray(["actions", "organs", "implant", "loss"])
	if controller.engine.state == BlackjackEngine.State.RESOLUTION: return PackedStringArray(["result", "natural", "pressure"])
	return PackedStringArray(["blackjack", "wager", "natural", "organs", "loss", "pressure", "phases"])

static func next_topic(preferences: PresentationPreferences, topics: PackedStringArray) -> String:
	for topic: String in topics:
		if not preferences.completed_topics.has(topic): return topic
	return ""
