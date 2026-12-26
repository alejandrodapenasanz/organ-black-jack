class_name CasinoProgress
extends RefCounted

# First-clear ownership lives in the existing persistent profile. A run receipt
# records the grant; loading only validates it and never calls this command.
static func award_first_clear(profile: PlayerProfile, settings: RunCasinoConfig, serial: int) -> int:
	var key:=String(settings.casino_id)
	if settings.content_id == &"" or profile.casino_progress.has(key):
		return 0
	var amount := settings.first_clear_credits
	profile.casino_progress[key] = {"run": serial, "bonus": amount, "content": String(settings.content_id)}
	if settings.completion_flag!=&"" and settings.completion_flag not in profile.world_flags:
		profile.world_flags.append(settings.completion_flag)
	profile.credits += amount
	return amount

static func restore(profile: PlayerProfile, data: Variant) -> bool:
	if not data is Dictionary or data.size() > 256: return false
	var restored:Dictionary={}
	for key:Variant in data:
		if not key is String or not WorldLocation.valid_id(key) or not data[key] is Dictionary:return false
		var receipt:Dictionary=data[key]
		var expected:="casino01_h10"
		if key!="casino_01":
			var config:=WorldCatalog.production().casino(StringName(key))
			if config==null:return false
			expected=String(config.content_id)
		if receipt.size()!=3 or receipt.get("content")!=expected or not SaveCodec._integer(receipt.get("run"),1,RunSaveCodec.LIMIT) \
			or not SaveCodec._integer(receipt.get("bonus"),0,RunCasinoConfig.MAX_AMOUNT):return false
		restored[key]={"run":int(receipt.run),"bonus":int(receipt.bonus),"content":receipt.content}
	profile.casino_progress=restored
	return true
