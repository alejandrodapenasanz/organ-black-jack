class_name OrganDefinition
extends Resource

enum Rarity { UNSPECIFIED, COMMON, RARE, UNIQUE }

@export var type_id: StringName
@export var display_name: String
@export_multiline var description: String
@export var body_part: StringName
@export var rarity: Rarity = Rarity.UNSPECIFIED
@export var ability_id: StringName
@export var is_basic: bool = false
@export var accent: Color = Color("8cbaa1")
@export var base_price: int = 0
@export var commercial_available: bool = false
@export var boss_exclusive: bool = false
@export_multiline var use_conditions: String = ""
@export var icon: Texture2D
