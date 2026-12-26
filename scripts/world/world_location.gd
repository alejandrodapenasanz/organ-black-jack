class_name WorldLocation
extends Resource

enum Kind { WORKSHOP, CASINO, FUTURE, HUB_SERVICE, SPECIAL_LOCATION }

@export var location_id: StringName
@export var display_name: String
@export_multiline var description: String
@export var kind: Kind = Kind.FUTURE
@export var map_position: Vector3
@export var accent: Color = Color("c29b58")
@export var initially_unlocked: bool = false
@export var unlock_cost: int = -1 # No configured price; never a free purchase.
@export var destination: StringName
@export var content_available: bool = false
@export var destination_scene: PackedScene
@export var casino_config: RunCasinoConfig
@export var requirement: WorldRequirement
@export var visual_id: StringName = &""
@export var narrative: String = ""

func has_destination() -> bool:
	if not content_available:return false
	if kind==Kind.WORKSHOP and destination==&"workshop":return true
	if kind!=Kind.CASINO:return false
	if casino_config!=null:return destination_scene!=null and destination_scene.resource_path=="res://casino_table.tscn" and casino_config.casino_id==destination
	return destination==&"casino_01" # Existing H7 fixtures/saves retain their route.

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if not valid_id(String(location_id)) or display_name.is_empty(): errors.append("Identidad de ubicación inválida.")
	if unlock_cost < -1 or unlock_cost > 1000000000: errors.append("Precio de ubicación inválido.")
	if not map_position.is_finite(): errors.append("Posición de ubicación inválida.")
	if kind<Kind.WORKSHOP or kind>Kind.SPECIAL_LOCATION:errors.append("Tipo de ubicación inválido.")
	if requirement!=null:errors.append_array(requirement.validation_errors())
	if casino_config!=null:errors.append_array(casino_config.validation_errors())
	if content_available and not has_destination():errors.append("Contenido sin escena/destino ejecutable.")
	if initially_unlocked and not has_destination(): errors.append("Ubicación inicial sin destino.")
	return errors

static func valid_id(value: String) -> bool:
	if value.is_empty() or value.length() > 64: return false
	for character: String in value:
		if not character in "abcdefghijklmnopqrstuvwxyz0123456789_": return false
	return true
