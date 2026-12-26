class_name WorldExpansionDealerStyle
extends RefCounted

const IDS:Array[StringName]=[&"timekeeper",&"notary",&"foreman",&"auditor",&"cold_keeper",&"appraiser",&"broker",&"curator",&"sexton",&"confessor",&"reliquary",&"pontiff"]

static func apply(dealer:DealerVisual,definition:RunDealerDefinition)->void:
	var root:=dealer._variant_details;root.name="WorldExpansionCharacter"
	var metal:=SurgicalMesh.material(3,Color("999e98"))
	var dark:=SurgicalMesh.material(1,Color("393d3c"))
	var leather:=SurgicalMesh.material(8,Color("705645"))
	var cloth:=SurgicalMesh.material(4,Color("96917d"))
	var glow:=SurgicalMesh.material(10,definition.accent,.8)
	var red:=SurgicalMesh.material(3,Color("6e3438"))
	dealer.head.scale=Vector3.ONE;dealer.facial_mask.show();dealer.scale=Vector3.ONE*1.4
	var index:=IDS.find(definition.appearance_id)
	var widths:Array[float]=[.88,.91,1.22,1.05,1.16,.86,1.03,1.10,.91,.86,1.20,1.12]
	dealer.scale*=Vector3(widths[index],1.0+float(index%3)*.025,1)
	var cloak:=index>=8
	SurgicalMesh.profile(root,[Vector4(.10,.42 if cloak else .34,.045,.25),Vector4(.68,.42,.045,.27),Vector4(1.08,.29,.04,.17)],10,Vector3.ZERO,dark if cloak else (cloth if index>=4 else leather))
	match definition.appearance_id:
		&"timekeeper":
			SurgicalMesh.box(root,Vector3(0,1.55,.31),Vector3(.50,.12,.08),dark)
			SurgicalMesh.box(root,Vector3(0,1.55,.36),Vector3(.4,.045,.02),glow)
			_clock(root,Vector3(0,.77,.35),.16,metal,dark)
			for i:int in range(4):SurgicalMesh.box(root,Vector3(-.24+i*.07,.42,.32),Vector3(.035,.18,.02),metal)
		&"notary":
			for side:float in [-1,1]:
				var collar:=SurgicalMesh.box(root,Vector3(side*.26,1.11,.16),Vector3(.13,.43,.24),cloth);collar.rotation.z=side*.25
			SurgicalMesh.box(root,Vector3(.43,.68,.38),Vector3(.32,.48,.08),dark)
			SurgicalMesh.label(root,"TERMS",Vector3(.43,.73,.43),.0018,Color("d3c9aa"))
			SurgicalMesh.link(root,Vector3(-.25,1.57,.25),Vector3(-.52,1.9,.15),.018,metal)
			SurgicalMesh.cylinder(root,Vector3(-.52,1.9,.15),.07,.05,glow,8)
		&"foreman":
			SurgicalMesh.box(root,Vector3(0,1.55,.30),Vector3(.48,.44,.14),metal)
			SurgicalMesh.box(root,Vector3(0,1.60,.38),Vector3(.35,.09,.025),dark)
			for side:float in [-1,1]:SurgicalMesh.box(root,Vector3(side*.49,1.02,.12),Vector3(.34,.21,.35),leather)
			SurgicalMesh.link(root,Vector3(-.25,1,.36),Vector3(.27,.42,.36),.045,dark)
		&"auditor":
			for side:float in [-1,1]:
				SurgicalMesh.box(root,Vector3(side*.48,1.22,.05),Vector3(.27,.5,.20),dark)
				_clock(root,Vector3(side*.48,1.26,.17),.12,metal,glow)
				for i:int in range(3):SurgicalMesh.box(root,Vector3(side*(.22+i*.06),1.10+i*.12,-.05),Vector3(.08,.48,.06),cloth)
			SurgicalMesh.box(root,Vector3(0,.70,.35),Vector3(.33,.30,.04),metal)
			SurgicalMesh.label(root,"FINAL",Vector3(0,.70,.38),.002,Color("2a302e"))
		&"cold_keeper":
			for side:float in [-1,1]:
				SurgicalMesh.cylinder(root,Vector3(side*.48,.88,-.08),.12,.75,metal,8)
				SurgicalMesh.link(root,Vector3(side*.48,1.23,-.08),Vector3(side*.23,1.38,.27),.04,dark)
			SurgicalMesh.box(root,Vector3(0,1.68,.10),Vector3(.65,.13,.50),cloth)
			SurgicalMesh.box(root,Vector3(0,1.38,.32),Vector3(.4,.18,.16),metal)
		&"appraiser":
			for i:int in range(3):
				var lens:=SurgicalMesh.cylinder(root,Vector3(-.17+i*.1,1.57,.38+i*.04),.07-i*.01,.07,glow,10);lens.rotation.x=PI/2
			SurgicalMesh.link(root,Vector3(-.26,1.58,.29),Vector3(-.30,1.86,.1),.018,metal)
			SurgicalMesh.box(root,Vector3(.22,.8,.32),Vector3(.23,.28,.06),red)
			SurgicalMesh.label(root,"GRADE",Vector3(.22,.83,.36),.0014,Color("d8cbb5"))
		&"broker":
			for side:float in [-1,1]:
				SurgicalMesh.link(root,Vector3(side*.45,1.06,.25),Vector3(side*.35,.32,.34),.04,metal)
				SurgicalMesh.box(root,Vector3(side*.3,.42,.37),Vector3(.22,.28,.13),leather)
			SurgicalMesh.box(root,Vector3(0,1.74,.1),Vector3(.55,.15,.42),dark)
			SurgicalMesh.label(root,"LOT 09",Vector3(0,.82,.34),.002,definition.accent)
		&"curator":
			for side:float in [-1,1]:
				SurgicalMesh.link(root,Vector3(side*.29,1.25,.30),Vector3(side*.32,1.84,.12),.035,metal)
			SurgicalMesh.link(root,Vector3(-.32,1.84,.12),Vector3(.32,1.84,.12),.035,metal)
			for i:int in range(5):SurgicalMesh.cylinder(root,Vector3(-.22+i*.11,.83,.36),.035,.25,glow,8)
			SurgicalMesh.box(root,Vector3(0,1.38,.32),Vector3(.43,.2,.1),red)
		&"sexton":
			SurgicalMesh.profile(root,[Vector4(1.25,.33,.23,.03),Vector4(1.65,.36,.24,.03),Vector4(1.93,.03,.04,0)],8,Vector3.ZERO,dark)
			_clock(root,Vector3(0,.82,.36),.16,metal,glow)
			for i:int in range(6):SurgicalMesh.cylinder(root,Vector3(-.22+i*.085,.46,.33),.025,.10,cloth,6)
		&"confessor":
			for side:float in [-1,1]:
				var veil:=SurgicalMesh.box(root,Vector3(side*.30,1.43,.04),Vector3(.13,.85,.35),cloth);veil.rotation.z=side*.16
			SurgicalMesh.box(root,Vector3(0,1.83,.04),Vector3(.65,.1,.4),cloth)
			SurgicalMesh.box(root,Vector3(0,1.42,.34),Vector3(.35,.20,.05),dark)
			SurgicalMesh.link(root,Vector3(-.23,1.05,.27),Vector3(.18,.55,.36),.02,metal)
		&"reliquary":
			for side:float in [-1,1]:SurgicalMesh.box(root,Vector3(side*.50,1.02,.13),Vector3(.34,.3,.4),metal)
			SurgicalMesh.box(root,Vector3(0,1.57,.31),Vector3(.43,.36,.12),dark)
			for x:float in [-.14,0,.14]:SurgicalMesh.link(root,Vector3(x,1.43,.39),Vector3(x,1.73,.39),.018,metal)
		&"pontiff":
			SurgicalMesh.profile(root,[Vector4(1.65,.31,.18,0),Vector4(1.95,.25,.13,0),Vector4(2.20,.03,.03,0)],6,Vector3.ZERO,cloth)
			for side:float in [-1,1]:
				var mantle:=SurgicalMesh.box(root,Vector3(side*.46,1,.1),Vector3(.35,.26,.40),red);mantle.rotation.z=side*.2
				SurgicalMesh.link(root,Vector3(side*.52,1.12,.20),Vector3(side*.54,1.7,-.1),.025,metal)
			SurgicalMesh.label(root,"IV",Vector3(0,1.95,.16),.0025,Color("6c322c"))
	# Each removable component has its own root and remains independently visible.
	var excluded:Array[Node]=[]
	if definition.encounter_definition.objective is DismantlementObjective:
		var objective:=definition.encounter_definition.objective as DismantlementObjective
		for i:int in range(objective.components.size()):
			var part:=Node3D.new();part.name=String(objective.components[i].component_id);root.add_child(part);excluded.append(part)
			part.position=Vector3(-.28+i*.28,.7,.38)
			SurgicalMesh.box(part,Vector3.ZERO,Vector3(.23,.30,.12),metal)
			SurgicalMesh.cylinder(part,Vector3(0,.06,.09),.065,.035,glow,8).rotation.x=PI/2
			SurgicalMesh.bake_static(part)
	SurgicalMesh.bake_static(root,excluded)
	var lens:=dealer.cyber_lens.material_override.duplicate() as StandardMaterial3D
	lens.albedo_color=definition.accent;lens.emission=definition.accent;dealer.cyber_lens.material_override=lens

static func _clock(root:Node3D,at:Vector3,radius:float,case_mat:Material,face:Material)->void:
	SurgicalMesh.cylinder(root,at,radius,.05,case_mat,12).rotation.x=PI/2
	SurgicalMesh.cylinder(root,at+Vector3(0,0,.03),radius*.82,.02,face,12).rotation.x=PI/2
	SurgicalMesh.link(root,at+Vector3(0,0,.05),at+Vector3(radius*.5,radius*.4,.05),.009,case_mat)

static func sync_components(dealer:DealerVisual,objective:EncounterObjective)->void:
	if not objective is DismantlementObjective:return
	for part:DismantlementComponent in objective.components:
		var node:=dealer._variant_details.get_node_or_null(NodePath(part.component_id)) as Node3D
		if node!=null:node.visible=int(objective.states.get(String(part.component_id),0))!=DismantlementObjective.PartState.EXTRACTED
