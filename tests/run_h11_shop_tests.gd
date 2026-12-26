extends "res://tests/run_shop_tests.gd"

func _run()->void:
	# Inherited fixtures assert existing COMMON/RARE and UNIQUE/exclusive policy.
	_progress_and_categories()
	var run:=RunFixtures.lobby();run.profile.world_enabled=true;run.profile.world_progress_enabled=true;run.profile.credits=450
	var profile:=run.profile;var shop:=OrganShop.new(profile)
	var first:=profile.equipment.unit_at(&"eye").instance_id
	expect(profile.inventory.lose(first),"Actual loss before expansion")
	expect(profile.replacements.request(&"eye")!=null,"Free basic substitution remains available")
	expect(profile.equipment.unit_at(&"eye").definition.is_basic,"Basic is not an ability organ")
	var before:=profile.inventory.units().size()
	var quote:=shop.prepare(&"cybernetic_eye")
	expect(quote.price==75 and profile.inventory.units().size()==before,"Discovery offers discount, never ownership")
	var bought:=shop.confirm(quote.token)
	expect(bought.has("unit") and profile.credits==375,"Real75 credit repurchase")
	var id:StringName=bought.unit.instance_id
	expect(id!=first and profile.equipment.unit_at(&"eye").definition.is_basic,"New identity and explicit equipment")
	expect(profile.equipment.equip(id,&"eye"),"Player explicitly equips purchased unit")
	for tier:int in range(2,5):
		expect(run.start(WorldCatalog.production().casino(StringName("casino_%02d"%tier))) and run.enter_table(),"Purchased eye enters each casino")
		RunFixtures.acknowledge_encounter(run)
		var raw:=SaveCodec.encode(profile,run.engine,run.organs,OrganAbilitySystem.new(),run)
		var decoded:=SaveCodec.decode(JSON.parse_string(JSON.stringify(raw)))
		expect(not decoded.has("error"),"Commerce and expansion snapshot valid")
		if decoded.has("error"):continue
		expect(decoded.profile.equipment.unit_at(&"eye").instance_id==id and decoded.profile.progress.record(&"cybernetic_eye").losses==1 and decoded.profile.progress.record(&"cybernetic_eye").purchases==1,"Identity and commerce history survive casino change")
		# A separate lobby attaches that same restored profile for the next entry;
		# production navigation never offers abandoning this active run for free.
		profile=decoded.profile;run=RunSession.new();run.attach(profile,BlackjackEngine.new(),OrganWagerSystem.new(profile.inventory,EncounterContext.new(),null,profile.equipment),false)
	expect(profile.credits==375 and profile.inventory.units().size()==2,"Casino entry never grants credit or organ")
	print("H11 SHOP RESULT: %d checks, %d failures"%[checks,failures]);quit(1 if failures else 0)
