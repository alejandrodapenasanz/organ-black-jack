extends SceneTree

var checks:int=0
var failures:int=0

func expect(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)

func leaf(mode:WorldRequirement.Mode,id:StringName=&"")->WorldRequirement:
	var result:=WorldRequirement.new();result.mode=mode;result.target=id;return result

func _initialize()->void:
	_run.call_deferred()

func _run()->void:
	var catalog:=WorldCatalog.production()
	expect(catalog.validation_errors().is_empty(),"Production catalog validates")
	var missing_catalog:=catalog.duplicate(true) as WorldCatalog;missing_catalog.locations[0]=null
	expect(not missing_catalog.validation_errors().is_empty(),"Missing location reports validation errors without throwing")
	var broken_location:=catalog.find(&"casino_02").duplicate(true) as WorldLocation
	broken_location.destination_scene=load("res://scenes/visual/dealer.tscn")
	expect(not broken_location.validation_errors().is_empty(),"Unrelated scene is not a casino destination")
	var broken_config:=catalog.casino(&"casino_02").copy_configuration()
	broken_config.dialogue_path="res://missing_dialogues.json"
	expect(not broken_config.validation_errors().is_empty(),"Missing presentation catalog rejected")
	broken_config=catalog.casino(&"casino_02").copy_configuration();broken_config.completion_flag=&""
	expect(not broken_config.validation_errors().is_empty(),"Completion identity is required")
	var profile:=PlayerProfile.new()
	var completed:=leaf(WorldRequirement.Mode.CASINO_COMPLETED,&"casino_01")
	var unlocked:=leaf(WorldRequirement.Mode.LOCATION_UNLOCKED,&"workshop")
	var flag:=leaf(WorldRequirement.Mode.NARRATIVE_FLAG,&"ledger_closed")
	var count:=leaf(WorldRequirement.Mode.COMPLETED_COUNT);count.amount=2
	var both:=WorldRequirement.new();both.children=[completed,unlocked]
	var either:=WorldRequirement.new();either.mode=WorldRequirement.Mode.ANY;either.children=[both,flag]
	expect(not either.matches(profile) and not count.matches(profile),"No implicit completion or flags")
	profile.casino_progress["casino_01"]={}
	expect(both.matches(profile) and either.matches(profile),"AND nested in OR")
	profile.world_unlocked.clear()
	expect(not both.matches(profile) and not either.matches(profile),"AND requires every term")
	profile.world_flags.append(&"ledger_closed")
	expect(either.matches(profile),"OR alternative narrative gate")
	profile.casino_progress["casino_02"]={}
	expect(count.matches(profile),"Count of completed casinos")
	count.amount=0
	expect(not count.validation_errors().is_empty(),"Reject invalid count")
	var cycle:=WorldRequirement.new();cycle.children.append(cycle)
	expect(not cycle.validation_errors().is_empty(),"Reject recursive resource")
	cycle.children.clear() # Test deliberately constructed a reference cycle.
	expect(not cycle.validation_errors().is_empty(),"Reject empty group")
	var access:=WorldLocation.new();access.location_id=&"conditional_workshop";access.display_name="Test"
	access.kind=WorldLocation.Kind.WORKSHOP;access.destination=&"workshop";access.content_available=true;access.unlock_cost=75;access.requirement=completed
	profile=PlayerProfile.new();profile.credits=100
	expect(not WorldUnlocks.purchase(profile,access).is_empty() and profile.credits==100,"Funds do not replace prerequisite")
	profile.casino_progress["casino_01"]={}
	expect(WorldUnlocks.purchase(profile,access).is_empty() and profile.credits==25,"One atomic unlock debit")
	expect(not WorldUnlocks.purchase(profile,access).is_empty() and profile.credits==25,"Double purchase cannot debit")
	var invalid:=catalog.duplicate(true) as WorldCatalog
	access.requirement=leaf(WorldRequirement.Mode.LOCATION_UNLOCKED,&"missing_location")
	invalid.locations.append(access)
	expect(not invalid.validation_errors().is_empty(),"Reject nonexistent dependency")
	access.requirement=leaf(WorldRequirement.Mode.LOCATION_UNLOCKED,access.location_id)
	expect(not invalid.validation_errors().is_empty(),"Reject self dependency")
	access.requirement=null;access.kind=WorldLocation.Kind.HUB_SERVICE
	expect(not access.validation_errors().is_empty(),"Unimplemented service is never an executable destination")
	access.content_available=false
	expect(access.validation_errors().is_empty(),"Typed future service metadata is valid")
	var run:=RunFixtures.lobby();run.profile.world_enabled=true;run.profile.world_progress_enabled=true
	var payload:=SaveCodec.encode(run.profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
	var decoded:=SaveCodec.decode(JSON.parse_string(JSON.stringify(payload)))
	expect(payload.version==10 and not decoded.has("error"),"Version10 lobby roundtrip: "+str(decoded.get("error","OK")))
	var corrupt:=payload.duplicate(true);corrupt.profile.world.flags=["ledger_closed"]
	expect(SaveCodec.decode(corrupt).has("error"),"Unbacked narrative completion rejected")
	corrupt=payload.duplicate(true);corrupt.version=4
	expect(SaveCodec.decode(corrupt).has("error"),"Old schema cannot smuggle new flags")
	print("H11 WORLD RESULT: %d checks, %d failures"%[checks,failures])
	quit(0 if failures==0 else 1)
