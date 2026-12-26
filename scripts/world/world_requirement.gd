class_name WorldRequirement
extends Resource

enum Mode { ALL, ANY, LOCATION_UNLOCKED, CASINO_COMPLETED, COMPLETED_COUNT, NARRATIVE_FLAG }
@export var mode: Mode = Mode.ALL
@export var target: StringName
@export var amount: int = 1
@export var children: Array[Resource] = []

func validation_errors(ancestors: Array = []) -> PackedStringArray:
	if self in ancestors or ancestors.size()>=16: return PackedStringArray(["Requisito circular o demasiado profundo."])
	var errors:=PackedStringArray()
	var path:=ancestors.duplicate();path.append(self)
	if mode<Mode.ALL or mode>Mode.NARRATIVE_FLAG:errors.append("Tipo de requisito desconocido.")
	if mode in [Mode.ALL,Mode.ANY]:
		if children.is_empty() or children.size()>32:errors.append("Grupo de requisitos vacío o excesivo.")
		for child:Resource in children:
			if not child is WorldRequirement:errors.append("Requisito ausente o incompatible.")
			else:errors.append_array((child as WorldRequirement).validation_errors(path))
	else:
		if not children.is_empty():errors.append("Requisito simple con hijos.")
		if mode==Mode.COMPLETED_COUNT:
			if amount<1 or amount>256:errors.append("Hito de progreso inválido.")
		elif not WorldLocation.valid_id(String(target)):errors.append("Referencia de requisito inválida.")
	return errors

func matches(profile:PlayerProfile,depth:int=0) -> bool:
	if profile==null or depth>=16:return false
	match mode:
		Mode.ALL:
			if children.is_empty():return false
			for child:WorldRequirement in children:
				if child==null or not child.matches(profile,depth+1):return false
			return true
		Mode.ANY:
			for child:WorldRequirement in children:
				if child!=null and child.matches(profile,depth+1):return true
		Mode.LOCATION_UNLOCKED:return target in profile.world_unlocked
		Mode.CASINO_COMPLETED:return profile.casino_progress.has(String(target))
		Mode.COMPLETED_COUNT:return profile.casino_progress.size()>=amount
		Mode.NARRATIVE_FLAG:return target in profile.world_flags
	return false

func leaves() -> Array[WorldRequirement]:
	var result:Array[WorldRequirement]=[]
	if mode in [Mode.ALL,Mode.ANY]:
		for child:WorldRequirement in children:result.append_array(child.leaves())
	else:result.append(self)
	return result

func describe(catalog:WorldCatalog) -> String:
	if mode in [Mode.ALL,Mode.ANY]:
		var lines:PackedStringArray=[]
		for child:WorldRequirement in children:lines.append(child.describe(catalog))
		return (" Y " if mode==Mode.ALL else " O ").join(lines)
	var location:=catalog.find(target)
	var title:=location.display_name if location!=null else String(target).replace("_"," ")
	match mode:
		Mode.LOCATION_UNLOCKED:return "Desbloquear "+title
		Mode.CASINO_COMPLETED:return "Completar "+title
		Mode.COMPLETED_COUNT:return "Completar %d casinos"%amount
		Mode.NARRATIVE_FLAG:return "Progreso: "+title
	return "Requisito no válido"
