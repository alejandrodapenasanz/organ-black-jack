class_name WorldCatalog
extends Resource

@export var locations: Array[WorldLocation] = []
@export var content_version: int = 0

static func production() -> WorldCatalog:
	return load("res://resources/world/world_map.tres") as WorldCatalog

func casino(id:StringName) -> RunCasinoConfig:
	for location:WorldLocation in locations:
		if location!=null and location.casino_config!=null and location.casino_config.casino_id==id:return location.casino_config
	return null

func find(id: StringName) -> WorldLocation:
	for location: WorldLocation in locations:
		if location!=null and location.location_id == id: return location
	return null

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	var seen: Array[StringName] = []
	for location: WorldLocation in locations:
		if location == null:
			errors.append("Falta una ubicación.")
			continue
		errors.append_array(location.validation_errors())
		if location.location_id in seen: errors.append("Ubicación duplicada.")
		seen.append(location.location_id)
	for id: StringName in [&"workshop", &"casino_01"]:
		var initial := find(id)
		if initial == null or not initial.initially_unlocked or not initial.has_destination():
			errors.append("Falta destino inicial: " + String(id))
	if not errors.is_empty():return errors
	var graph:Dictionary={}
	var casino_locations:Dictionary={}
	var flag_locations:Dictionary={}
	for location:WorldLocation in locations:
		graph[location.location_id]=[]
		if location.casino_config!=null:
			var config:=location.casino_config
			if casino_locations.has(config.casino_id):errors.append("Casino asociado a dos ubicaciones.")
			casino_locations[config.casino_id]=location.location_id
			if config.completion_flag!=&"":
				if flag_locations.has(config.completion_flag):errors.append("Hito narrativo duplicado.")
				flag_locations[config.completion_flag]=location.location_id
	for location:WorldLocation in locations:
		if location.requirement==null:continue
		if location.initially_unlocked:errors.append("Un destino inicial no puede exigir desbloqueos.")
		for condition:WorldRequirement in location.requirement.leaves():
			var dependency:StringName
			match condition.mode:
				WorldRequirement.Mode.LOCATION_UNLOCKED:dependency=condition.target
				WorldRequirement.Mode.CASINO_COMPLETED:dependency=casino_locations.get(condition.target,&"")
				WorldRequirement.Mode.NARRATIVE_FLAG:dependency=flag_locations.get(condition.target,&"")
				WorldRequirement.Mode.COMPLETED_COUNT:
					if condition.amount>=casino_locations.size():errors.append("Hito de progreso inaccesible antes del propio casino.")
					continue
			if dependency==&"" or find(dependency)==null or not find(dependency).has_destination():errors.append("Requisito apunta a contenido inexistente.")
			else:graph[location.location_id].append(dependency)
	var resolved:Array[StringName]=[]
	for attempt:int in range(locations.size()):
		for id:StringName in graph:
			if id in resolved:continue
			var ready:=true
			for dependency:StringName in graph[id]:
				if dependency not in resolved:ready=false
			if ready:resolved.append(id)
	if resolved.size()!=locations.size():errors.append("Dependencia circular de localizaciones.")
	if not errors.is_empty():return errors
	# Reachability also catches count/AND/OR gates that cannot bootstrap even
	# though their explicit location references are acyclic. No wins fabricated.
	var possible:=PlayerProfile.new()
	for location:WorldLocation in locations:
		if location.initially_unlocked and location.location_id not in possible.world_unlocked:possible.world_unlocked.append(location.location_id)
	for attempt:int in range(locations.size()+1):
		for location:WorldLocation in locations:
			if not location.has_destination():continue
			if location.requirement==null or location.requirement.matches(possible):
				if location.location_id not in possible.world_unlocked:possible.world_unlocked.append(location.location_id)
				if location.casino_config!=null:
					possible.casino_progress[String(location.casino_config.casino_id)]={}
					if location.casino_config.completion_flag!=&"" and location.casino_config.completion_flag not in possible.world_flags:possible.world_flags.append(location.casino_config.completion_flag)
	for location:WorldLocation in locations:
		if location.has_destination() and location.location_id not in possible.world_unlocked:errors.append("Ruta de desbloqueo inaccesible: "+String(location.location_id))
	return errors
