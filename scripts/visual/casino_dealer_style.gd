class_name CasinoDealerStyle
extends RefCounted

const IDS: Array[StringName] = [&"orderly", &"collector", &"butcher", &"surgeon"]

static func apply(dealer: DealerVisual, definition: RunDealerDefinition) -> void:
	var root := dealer._variant_details
	root.name = "Casino01Character"
	var steel := SurgicalMesh.material(3, Color("848c88"))
	var black := SurgicalMesh.material(1, Color("363531"))
	var leather := SurgicalMesh.material(8, Color("705844"))
	var cloth := SurgicalMesh.material(4, Color("a29e83"))
	var red := SurgicalMesh.material(3, Color("7a3836"))
	var cyan := SurgicalMesh.material(10, Color("7eb6b5"), .8)
	dealer.head.scale = Vector3.ONE
	dealer.facial_mask.visible = true
	dealer.scale = Vector3.ONE * 1.4
	match definition.dealer_id:
		&"orderly":
			dealer.scale *= Vector3(.84, .97, .96)
			SurgicalMesh.profile(root,[Vector4(.14,.34,.035,.245),Vector4(.70,.37,.04,.27),Vector4(.94,.25,.03,.245)],10,Vector3.ZERO,leather)
			for side: float in [-1,1]:
				SurgicalMesh.link(root,Vector3(side*.23,.94,.29),Vector3(side*.32,1.06,.1),.022,leather)
			SurgicalMesh.box(root,Vector3(-.18,.82,.31),Vector3(.18,.13,.015),cloth)
			SurgicalMesh.label(root,"01",Vector3(-.18,.82,.326),.0016,Color("252b29"))
			SurgicalMesh.box(root,Vector3(.17,.50,.31),Vector3(.20,.23,.03),leather)
			for i:int in range(3): SurgicalMesh.link(root,Vector3(.12+i*.045,.58,.335),Vector3(.12+i*.045,.73,.335),.008,steel)
		&"collector":
			dealer.scale *= Vector3(1.17,.94,1.05)
			SurgicalMesh.profile(root,[Vector4(.12,.38,.07,.23),Vector4(.60,.44,.06,.27),Vector4(.92,.47,.05,.25),Vector4(1.10,.25,.04,.12)],12,Vector3.ZERO,black)
			for side:float in [-1,1]:
				var lapel:=SurgicalMesh.box(root,Vector3(side*.17,.91,.33),Vector3(.19,.38,.035),cloth);lapel.rotation.z=side*.42
			SurgicalMesh.box(root,Vector3(0,.78,.36),Vector3(.085,.46,.025),red)
			SurgicalMesh.box(root,Vector3(.25,.67,.35),Vector3(.20,.16,.04),black)
			SurgicalMesh.label(root,"DEBT",Vector3(.25,.67,.38),.0012,Color("b9b786"))
			var visor:=Node3D.new();visor.name="AccountingVisor";root.add_child(visor);visor.position=Vector3(0,1.49,.29)
			SurgicalMesh.box(visor,Vector3.ZERO,Vector3(.48,.12,.06),black)
			for i:int in range(5): SurgicalMesh.box(visor,Vector3(-.15+i*.075,0,.036),Vector3(.046,.045,.008),cyan)
			for i:int in range(4): SurgicalMesh.box(root,Vector3(.53+i*.045,.40,.70),Vector3(.03,.07,.13),steel)
		&"butcher":
			dealer.scale *= Vector3(1.23,1.02,1.06)
			SurgicalMesh.profile(root,[Vector4(.12,.37,.055,.25),Vector4(.70,.44,.06,.27),Vector4(.95,.32,.05,.23)],10,Vector3.ZERO,leather)
			var auxiliary:=Node3D.new();auxiliary.name="auxiliary";root.add_child(auxiliary)
			SurgicalMesh.box(auxiliary,Vector3(-.48,.88,.20),Vector3(.24,.31,.25),steel)
			for i:int in range(3): SurgicalMesh.cylinder(auxiliary,Vector3(-.54+i*.055,1.08,.23),.022,.18,cyan,8)
			SurgicalMesh.link(auxiliary,Vector3(-.54,.90,.35),Vector3(-.26,.66,.35),.033,black)
			var regulator:=Node3D.new();regulator.name="regulator";root.add_child(regulator)
			SurgicalMesh.box(regulator,Vector3(.22,.69,.34),Vector3(.27,.24,.06),black)
			var dial:=SurgicalMesh.cylinder(regulator,Vector3(.22,.69,.39),.09,.025,red,12);dial.rotation.x=PI*.5
			for side:float in [-1,1]: SurgicalMesh.link(regulator,Vector3(.22+side*.13,.68,.38),Vector3(.30+side*.22,.45,.27),.021,steel)
			SurgicalMesh.box(root,Vector3(-.34,.42,.36),Vector3(.18,.24,.035),steel)
			SurgicalMesh.link(root,Vector3(-.34,.54,.36),Vector3(-.34,.73,.36),.025,black)
		&"surgeon":
			dealer.scale *= Vector3(.92,1.06,1.0)
			# The body already has its mechanical left arm; mirror only the head
			# so the red implant is on the character's right, as approved in H10.
			dealer.head.scale.x = -1
			SurgicalMesh.profile(root,[Vector4(.13,.34,.035,.25),Vector4(.72,.36,.04,.28),Vector4(.96,.25,.035,.25)],12,Vector3.ZERO,leather)
			for side:float in [-1,1]:
				SurgicalMesh.link(root,Vector3(side*.20,1.08,.15),Vector3(side*.16,.77,.35),.014,black)
			SurgicalMesh.cylinder(root,Vector3(.16,.75,.36),.04,.025,steel,10).rotation.x=PI*.5
			for i:int in range(4):
				SurgicalMesh.link(root,Vector3(-.15+i*.075,.48,.34),Vector3(-.15+i*.075,.70,.34),.009,steel)
				SurgicalMesh.cylinder(root,Vector3(-.15+i*.075,.71,.34),.022,.008,black,8)
			SurgicalMesh.label(root,"DIRECTOR",Vector3(0,.87,.33),.0011,Color("c8bea3"))
	SurgicalMesh.bake_static(root, [root.get_node_or_null("auxiliary"),root.get_node_or_null("regulator")])
	var lens:StandardMaterial3D=dealer.cyber_lens.material_override.duplicate()
	lens.albedo_color=Color("e53934") if definition.dealer_id==&"surgeon" else definition.accent
	lens.emission=lens.albedo_color;dealer.cyber_lens.material_override=lens

static func sync_components(dealer: DealerVisual, objective: EncounterObjective) -> void:
	if not objective is DismantlementObjective or dealer._variant_details == null: return
	for id:String in ["auxiliary","regulator"]:
		var node:=dealer._variant_details.get_node_or_null(NodePath(id)) as Node3D
		if node!=null: node.visible=int(objective.states.get(id,0))!=DismantlementObjective.PartState.EXTRACTED
