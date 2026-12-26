class_name PlayerProfile
extends RefCounted

var inventory: OrganInventory = OrganInventory.new()
var equipment: OrganEquipment
var replacements: OrganReplacementSystem
var definitions: Dictionary[StringName, OrganDefinition] = {}
var catalog: OrganCatalog
var progress: CatalogProgress
var credits: int = 0
var world_enabled: bool = false
var world_unlocked: Array[StringName] = [&"workshop", &"casino_01"]
var casino_progress: Dictionary = {}
var world_flags: Array[StringName] = []
var world_progress_enabled: bool = false
var v2_enabled: bool = false
var competitive: Dictionary = {"session": {}, "tutorials": [], "next_id": 1,
	"statistics": {"completed": 0, "wins": 0, "losses": 0, "draws": 0}}


func _init(custom_catalog: Dictionary = {}) -> void:
	catalog = OrganCatalog.new(custom_catalog)
	definitions = catalog.definitions
	progress = CatalogProgress.new(catalog)
	bind_inventory()
	equipment = OrganEquipment.new(inventory)
	replacements = OrganReplacementSystem.new(inventory, equipment, definitions)


func bind_inventory() -> void:
	if not inventory.unit_lost.is_connected(progress.note_loss):
		inventory.unit_lost.connect(progress.note_loss)


static func create_initial() -> PlayerProfile:
	var profile := PlayerProfile.new()
	var eye := profile.inventory.add(profile.definitions[&"cybernetic_eye"])
	profile.equipment.equip(eye.instance_id, &"eye")
	profile.progress.discover(&"cybernetic_eye")
	profile.progress.unlock(&"cybernetic_eye")
	return profile
