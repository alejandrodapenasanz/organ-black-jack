class_name DealerVisual
extends Node3D

var head: Node3D
var prosthesis: Node3D
var human_hand: Node3D
var facial_mask: Node3D
var cyber_lens: MeshInstance3D
var sculpted_face: MeshInstance3D
var _clock: float = 0.0
var _gesture: Tween
var _variant_details: Node3D
var current_variant: int = -1
var reduced_motion: bool = false:
	set(value):
		reduced_motion = value
		if value and is_instance_valid(head):
			if _gesture != null and _gesture.is_valid(): _gesture.kill()
			head.rotation = Vector3.ZERO
			head.position.y = 1.36
			prosthesis.rotation.x = 0
			human_hand.rotation.x = 0

func _ready() -> void:
	var cloth := SurgicalMesh.surgeon_material(1)
	var apron := SurgicalMesh.surgeon_material(2)
	var skin := DealerAnatomy.skin()
	var metal := SurgicalMesh.material(3, Color("9fa79b"))
	var trim := SurgicalMesh.material(1)
	# Tailored torso: neck, broad shoulders, sloping sleeves and apron silhouette.
	SurgicalMesh.profile(self, [Vector4(0.12, .35, .19, 0), Vector4(.45, .43, .21, 0),
		Vector4(.83, .55, .23, -.03), Vector4(1.02, .45, .20, -.02),
		Vector4(1.13, .20, .14, 0)], 12, Vector3.ZERO, cloth,Vector4(-.55,.12,1.1,1.01))
	SurgicalMesh.profile(self, [Vector4(.18, .34, .025, .20), Vector4(.72, .41, .03, .23),
		Vector4(.91, .29, .025, .22)], 12, Vector3.ZERO, apron,Vector4(-.41,.18,.82,.73))
	for side: float in [-1.0, 1.0]:
		SurgicalMesh.link(self, Vector3(side * .29, .91, .24), Vector3(side * .34, 1.05, .10), .038, metal)
		var buckle := SurgicalMesh.box(self, Vector3(side*.3, .87, .266), Vector3(.10,.12,.026), trim)
		SurgicalMesh.box(buckle, Vector3(0,0,.02), Vector3(.052,.07,.015), metal)
		var sleeve := SurgicalMesh.profile(self, [Vector4(-.25,.18,.18,0),Vector4(.15,.22,.20,0),Vector4(.29,.17,.16,0)], 8, Vector3(side*.54,.75,.02), cloth)
		sleeve.rotation.z = side * .42
		SurgicalMesh.cylinder(self, Vector3(side*.62,.56,.1), .175,.09, apron,10)
	SurgicalMesh.label(self, "OR / 01", Vector3(-.14,.69,.265), .0011, Color("c8c1a4"))
	SurgicalMesh.link(self, Vector3(0,1.04,0), Vector3(0,1.23,0), .13, skin)

	head = Node3D.new()
	head.name = "AsymmetricSurgeonHead"
	head.position = Vector3(-.015,1.36,.015)
	add_child(head)
	sculpted_face=DealerAnatomy.build_face(head)
	_build_facial_mask(cloth)
	# Grafted metal housing on one side of the scalp, with fasteners and cables.
	SurgicalMesh.profile(head,[Vector4(.05,.11,.10,0),Vector4(.23,.13,.115,0),Vector4(.34,.10,.09,0)],
		8,Vector3(.14,.025,.055),metal)
	for j: int in range(5):
		var bolt := SurgicalMesh.cylinder(head,Vector3(.12,.08+j*.055,.18),.018,.018,trim,6)
		bolt.rotation.x = PI*.5
	var socket := SurgicalMesh.cylinder(head,Vector3(.135,.12,.195),.105,.09,metal,12)
	socket.rotation.x=PI*.5
	var rim := SurgicalMesh.cylinder(head,Vector3(.135,.12,.248),.08,.022,trim,12)
	rim.rotation.x=PI*.5
	var lens := SurgicalMesh.cylinder(head,Vector3(.135,.12,.264),.056,.018,SurgicalMesh.material(10,Color("ff382e"),1.5),12)
	lens.name="CyberneticLens"
	cyber_lens=lens
	lens.rotation.x=PI*.5
	var glow := SurgicalMesh.cylinder(head,Vector3(.135,.12,.277),.014,.008,SurgicalMesh.material(15,Color("ff8475"),1),8)
	glow.rotation.x=PI*.5
	for j: int in range(3):
		var a := Vector3(.22,.22-j*.06,.06)
		var b := Vector3(.34,.10-j*.08,-.02)
		SurgicalMesh.link(head,a,b,.013,metal)
		SurgicalMesh.link(head,b,Vector3(.27,-.25-j*.02,-.08),.013,metal)

	human_hand=Node3D.new()
	human_hand.name="HumanArm"
	add_child(human_hand)
	DealerAnatomy.build_arm(human_hand,false)
	prosthesis=Node3D.new()
	prosthesis.name="MechanicalArm"
	add_child(prosthesis)
	DealerAnatomy.build_arm(prosthesis,true)
	SurgicalMesh.bake_static(head,[facial_mask,cyber_lens,sculpted_face])
	SurgicalMesh.bake_static(self,[head,prosthesis,human_hand])

func _build_facial_mask(strap_material: Material) -> void:
	facial_mask=Node3D.new()
	facial_mask.name="FittedSurgicalMask"
	head.add_child(facial_mask)
	# A front-only cloth surface follows cheek/jaw depth. The previous full
	# elliptical rings intersected the face and looked like a dark metal muzzle.
	var rows: Array[Vector4]=[
		Vector4(-.070,.193,.230,.103), Vector4(-.108,.185,.238,.106),
		Vector4(-.140,.170,.234,.113), Vector4(-.178,.148,.219,.122),
		Vector4(-.218,.115,.190,.133)]
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row: int in range(rows.size()-1):
		for col: int in range(6):
			var points: Array[Vector3]=[]
			var uvs: Array[Vector2]=[]
			for corner: Vector2i in [Vector2i(col,row),Vector2i(col,row+1),Vector2i(col+1,row+1),Vector2i(col+1,row)]:
				var data: Vector4=rows[corner.y]
				var t: float=corner.x/3.0-1.0
				points.append(Vector3(t*data.y,data.x+(1.0-absf(t))*.025 if corner.y==0 else data.x,lerpf(data.z,data.w,t*t)))
				uvs.append(Vector2(corner.x/6.0,corner.y/4.0))
			for triangle: Vector3i in [Vector3i(0,1,2),Vector3i(0,2,3)]:
				var normal: Vector3=(points[triangle.y]-points[triangle.x]).cross(points[triangle.z]-points[triangle.x]).normalized()
				for index: int in [triangle.x,triangle.y,triangle.z]:
					surface.set_normal(normal)
					surface.set_uv(uvs[index])
					surface.add_vertex(points[index])
	var fabric:=SurgicalMesh.material(4,Color("6c9f8c"))
	SurgicalMesh.mesh(facial_mask,surface.commit(),Vector3.ZERO,fabric,"PleatedCloth")
	var seam:=SurgicalMesh.material(4,Color("496f62"))
	for row: int in [1,2,3]:
		var data: Vector4=rows[row]
		for col: int in range(6):
			var a: float=col/3.0-1.0
			var b: float=(col+1)/3.0-1.0
			SurgicalMesh.link(facial_mask,Vector3(a*data.y,data.x,lerpf(data.z,data.w,a*a)+.003),Vector3(b*data.y,data.x,lerpf(data.z,data.w,b*b)+.003),.0015,seam,6)
	for side: float in [-1,1]:
		SurgicalMesh.link(facial_mask,Vector3(side*.192,-.070,.107),Vector3(side*.247,.015,.015),.004,strap_material,6)
		SurgicalMesh.link(facial_mask,Vector3(side*.115,-.218,.136),Vector3(side*.247,-.045,.015),.004,strap_material,6)
	SurgicalMesh.bake_static(facial_mask)

func deal() -> void:
	if reduced_motion: return
	if _gesture != null and _gesture.is_valid():
		_gesture.kill()
	head.rotation.x=0
	prosthesis.rotation.x=0
	_gesture=create_tween()
	_gesture.tween_property(prosthesis,"rotation:x",-.025,.12).set_trans(Tween.TRANS_SINE)
	_gesture.tween_property(prosthesis,"rotation:x",0.0,.18).set_trans(Tween.TRANS_SINE)

func apply_variant(definition: RunDealerDefinition) -> void:
	# Add distinct rank hardware to the accepted H5 anatomy. Face, fingers,
	# shoulder joints and their existing animation pivots remain intact.
	current_variant=definition.visual_variant
	if is_instance_valid(_variant_details):
		remove_child(_variant_details)
		_variant_details.queue_free()
	_variant_details=Node3D.new()
	_variant_details.name="EncounterHardware"
	add_child(_variant_details)
	if definition.dealer_id in CasinoDealerStyle.IDS:
		CasinoDealerStyle.apply(self,definition)
		return
	if definition.appearance_id in WorldExpansionDealerStyle.IDS:
		WorldExpansionDealerStyle.apply(self,definition)
		return
	scale=Vector3.ONE*1.4
	head.scale=Vector3.ONE
	var colored:=SurgicalMesh.material(3,definition.accent)
	var glow:=SurgicalMesh.material(10,definition.accent,1.1)
	var dark:=SurgicalMesh.material(1)
	for i: int in range(definition.position):
		SurgicalMesh.box(_variant_details,Vector3(-.25+i*.075,.78,.282),Vector3(.045,.09,.028),colored)
	SurgicalMesh.label(_variant_details,"0%d" % definition.position,Vector3(.17,.67,.275),.0018,definition.accent)
	if current_variant>=1:
		SurgicalMesh.box(_variant_details,Vector3(-.46,1.01,.10),Vector3(.20,.10,.30),dark)
		for i: int in range(current_variant+1):
			SurgicalMesh.cylinder(_variant_details,Vector3(-.52+i*.055,1.11,.16),.018,.13,colored,6)
	if current_variant>=2:
		SurgicalMesh.link(_variant_details,Vector3(.28,1.06,.20),Vector3(.49,.75,.25),.036,colored)
		SurgicalMesh.link(_variant_details,Vector3(.49,.75,.25),Vector3(.30,.39,.25),.032,dark)
	if current_variant==3:
		for side: float in [-1.0,1.0]:
			var plate:=SurgicalMesh.box(_variant_details,Vector3(side*.48,.95,.19),Vector3(.22,.21,.12),colored)
			plate.rotation.z=side*.25
			SurgicalMesh.cylinder(_variant_details,Vector3(side*.49,1.08,.21),.028,.09,glow,8)
	SurgicalMesh.bake_static(_variant_details)
	var lens_material: StandardMaterial3D=cyber_lens.material_override.duplicate()
	lens_material.albedo_color=definition.accent
	lens_material.emission=definition.accent
	cyber_lens.material_override=lens_material

func react(net: int) -> void:
	if reduced_motion: return
	if _gesture != null and _gesture.is_valid():
		_gesture.kill()
	prosthesis.rotation.x=0
	_gesture=create_tween()
	_gesture.tween_property(head,"rotation:x",-.07 if net < 0 else .06,.20)
	_gesture.tween_property(head,"rotation:x",0.0,.42)

func _process(delta: float) -> void:
	if reduced_motion:
		head.rotation=Vector3.ZERO
		return
	_clock += delta
	head.rotation.y=sin(_clock*.47)*.025
	head.position.y=1.36+sin(_clock*1.3)*.004
	human_hand.rotation.x=sin(_clock*.8)*.002

