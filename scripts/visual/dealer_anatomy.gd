class_name DealerAnatomy
extends RefCounted

# Sculpted geometry and joint locations belong to presentation only.
static var _materials: Dictionary={}

static func material(color: String) -> StandardMaterial3D:
	if _materials.has(color):return _materials[color]
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.roughness=.92
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	_materials[color]=mat
	return mat

static func skin() -> StandardMaterial3D:
	return material("a58a70")

static func build_face(parent: Node3D) -> MeshInstance3D:
	# Ring profiles define jaw, cheekbones, temples and brow. The nose is an
	# extrusion of these same vertices, not a photo or a floating ellipsoid.
	var rings: Array[Vector4]=[
		Vector4(-.28,.06,.08,.01),Vector4(-.23,.13,.14,.01),
		Vector4(-.16,.17,.155,.012),Vector4(-.08,.205,.17,0),
		Vector4(-.035,.224,.183,-.008),Vector4(.015,.238,.192,-.015),
		Vector4(.072,.235,.192,-.018),Vector4(.115,.233,.19,-.018),
		Vector4(.166,.238,.20,-.025),Vector4(.225,.232,.195,-.032),
		Vector4(.30,.205,.176,-.035),Vector4(.37,.145,.13,-.035),
		Vector4(.415,.055,.055,-.035),Vector4(.425,.002,.002,-.035)]
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments: int=32
	for row: int in range(rings.size()-1):
		for col: int in range(segments):
			var points: Array[Vector3]=[]
			for corner: Vector2i in [Vector2i(col,row),Vector2i(col,row+1),Vector2i(col+1,row+1),Vector2i(col+1,row)]:
				points.append(_face_point(rings[corner.y],corner.x*TAU/segments))
			_quad(surface,points)
	var skull:=SurgicalMesh.mesh(parent,surface.commit(),Vector3.ZERO,skin(),"SculptedFace")
	# Eye socket, lids and eyebrow have depth and cast their own small shadows.
	_ellipsoid(parent,Vector3(-.104,.105,.174),Vector3(.129,.067,.036),material("4d4439"),12)
	_ellipsoid(parent,Vector3(-.104,.105,.193),Vector3(.087,.037,.029),material("c6bf9e"),12)
	_ellipsoid(parent,Vector3(-.098,.105,.207),Vector3(.025,.027,.009),material("567568"),10)
	_ellipsoid(parent,Vector3(-.098,.105,.212),Vector3(.010,.018,.005),material("151c19"),8)
	for side: float in [-1,1]:
		var previous:=Vector3(-.154,.105,.186)
		for i: int in range(1,7):
			var t: float=i/6.0
			var next:=Vector3(-.154+t*.101,.105+sin(t*PI)*.023*side,.190+sin(t*PI)*.012)
			SurgicalMesh.link(parent,previous,next,.007,skin(),6)
			previous=next
	SurgicalMesh.link(parent,Vector3(-.172,.150,.155),Vector3(-.10,.156,.197),.018,skin(),6)
	SurgicalMesh.link(parent,Vector3(-.10,.156,.197),Vector3(-.044,.139,.208),.015,skin(),6)
	# Small recessed nostrils; the bridge/tip are part of the face mesh above.
	for x: float in [-.031,.010]:
		_ellipsoid(parent,Vector3(x,-.040,.245),Vector3(.017,.009,.012),material("55463c"),8)
	for side: float in [-1,1]:
		var ear:=_ellipsoid(parent,Vector3(side*.238,.035,-.014),Vector3(.068,.137,.075),skin(),10)
		ear.rotation.z=side*.15
		_ellipsoid(parent,Vector3(side*.262,.037,.018),Vector3(.022,.075,.017),material("806751"),8)
	# Localized scar/staples leave the scalp readable; no facial atlas dependency.
	var scar:=material("77584d")
	for i: int in range(4):
		var y: float=.20+i*.035
		SurgicalMesh.link(parent,Vector3(-.16,y,.113),Vector3(-.145,y+.034,.139),.0025,scar,6)
		SurgicalMesh.link(parent,Vector3(-.166,y+.016,.125),Vector3(-.143,y+.008,.144),.002,SurgicalMesh.material(1),6)
	return skull

static func _face_point(ring: Vector4, angle: float) -> Vector3:
	var x: float=cos(angle)*ring.y
	var y: float=ring.x
	var z: float=sin(angle)*ring.z+ring.w
	if sin(angle)>0:
		var front: float=pow(sin(angle),5)
		# A continuous nasal ridge tapering into the forehead and cheek planes.
		var nasal_width: float=exp(-pow((x+.010)/.042,2))
		var tip: float=.087*exp(-pow((y+.023)/.052,2))
		var bridge: float=.045*exp(-pow((y-.058)/.095,2))
		z+=front*nasal_width*(tip+bridge)
		z+=front*.024*exp(-pow((y-.155)/.035,2))
		z-=front*.018*exp(-pow((x+.10)/.045,2)-pow((y-.105)/.031,2))
		z+=front*.013*exp(-pow((absf(x)-.16)/.045,2)-pow((y-.010)/.06,2))
	return Vector3(x,y,z)

static func _ellipsoid(parent: Node3D, at: Vector3, dimensions: Vector3, mat: Material, segments: int=12) -> MeshInstance3D:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row: int in range(8):
		for col: int in range(segments):
			var points: Array[Vector3]=[]
			for corner: Vector2i in [Vector2i(col,row),Vector2i(col,row+1),Vector2i(col+1,row+1),Vector2i(col+1,row)]:
				var latitude: float=corner.y*PI/8.0
				var angle: float=corner.x*TAU/segments
				points.append(Vector3(cos(angle)*sin(latitude)*dimensions.x,-cos(latitude)*dimensions.y,sin(angle)*sin(latitude)*dimensions.z)*.5)
			_quad(surface,points)
	return SurgicalMesh.mesh(parent,surface.commit(),at,mat,"AnatomicalContour")

static func _quad(surface: SurfaceTool, points: Array[Vector3]) -> void:
	for tri: Vector3i in [Vector3i(0,1,2),Vector3i(0,2,3)]:
		var normal: Vector3=(points[tri.y]-points[tri.x]).cross(points[tri.z]-points[tri.x]).normalized()
		# Godot uses clockwise front faces; retain the outward normal while
		# emitting that winding (otherwise the face reads as its hollow back).
		for index: int in [tri.x,tri.z,tri.y]:
			surface.set_normal(normal)
			surface.add_vertex(points[index])

static func build_arm(root: Node3D, mechanical: bool) -> void:
	var side: float=1 if mechanical else -1
	var shoulder:=Vector3(side*.61,.63,.08)
	root.position=shoulder
	var metal:=SurgicalMesh.material(3,Color("aeb7ab"))
	var trim:=SurgicalMesh.material(1)
	var base_mat: Material=metal if mechanical else skin()
	# The palm and wrist are continuous cross sections of the forearm mesh.
	var centers: Array[Vector3]=[
		Vector3(side*.61,.67,.08),Vector3(side*.68,.49,.16),
		Vector3(side*.78,.35,.31),Vector3(side*.72,.32,.42),
		Vector3(side*.57,.29,.58),Vector3(side*.48,.27,.68),
		Vector3(side*.46,.27,.76),Vector3(side*.45,.265,.84),Vector3(side*.45,.26,.87)]
	var widths: Array[Vector2]=[Vector2(.125,.115),Vector2(.128,.11),Vector2(.12,.105),Vector2(.111,.094),Vector2(.090,.078),Vector2(.092,.060),Vector2(.132,.060),Vector2(.133,.052),Vector2(.112,.042)]
	for i: int in range(centers.size()):centers[i]-=shoulder
	var arm:=_loft(root,centers,widths,base_mat,"ContinuousArmPalm")
	arm.set_meta("joint_centers",centers)
	var fingers:=Node3D.new()
	fingers.name="AttachedDigits"
	root.add_child(fingers)
	for i: int in range(4):
		var start:=Vector3(side*.45+(-.093+i*.062),.267,.837)-shoulder
		var length: float=[.160,.195,.178,.137][i]
		var points: Array[Vector3]=[start,start+Vector3(0,-.009,.040),start+Vector3(.006,-.025,length*.58),start+Vector3(.011,-.045,length),start+Vector3(.011,-.048,length+.015)]
		var sizes: Array[Vector2]=[Vector2(.034,.031),Vector2(.032,.031),Vector2(.029,.028),Vector2(.023,.022),Vector2(.005,.007)]
		var digit:=_loft(fingers,points,sizes,base_mat,"Finger_%d"%i)
		digit.set_meta("root_center",start)
		digit.set_meta("root_radius",.034)
		if mechanical:
			for point: Vector3 in [points[1],points[2]]:
				_ellipsoid(fingers,point,Vector3(.070,.064,.064),trim,8)
		else:
			var nail:=SurgicalMesh.box(fingers,points[3]+Vector3(0,.022,-.008),Vector3(.028,.004,.030),material("b4a68a"),"Nail")
			nail.rotation.x=.15
	var thumb_start:=Vector3(side*.45-side*.095,.26,.752)-shoulder
	var thumb_points: Array[Vector3]=[thumb_start,thumb_start+Vector3(-side*.055,-.009,.045),thumb_start+Vector3(-side*.088,-.028,.10),thumb_start+Vector3(-side*.09,-.037,.12)]
	var thumb:=_loft(fingers,thumb_points,[Vector2(.052,.044),Vector2(.041,.035),Vector2(.030,.028),Vector2(.009,.009)],base_mat,"Thumb")
	thumb.set_meta("root_center",thumb_start)
	thumb.set_meta("root_radius",.052)
	if mechanical:
		for t: float in [.2,.55,.85]:
			var at: Vector3=centers[2].lerp(centers[5],t)
			var ring:=SurgicalMesh.cylinder(root,at,.122- .027*t,.038,trim,10)
			ring.quaternion=Quaternion(Vector3.UP,(centers[5]-centers[2]).normalized())
		for i: int in range(3):
			SurgicalMesh.link(root,centers[3]+Vector3(-.055+i*.055,.065,0),centers[5]+Vector3(-.055+i*.055,.062,0),.013,trim,6)
		SurgicalMesh.box(root,Vector3(.45,.328,.781)-shoulder,Vector3(.213,.014,.11),trim,"DorsalPlate")
	else:
		# Knuckle pads overlap the continuous palm, not disconnected cylinders.
		for i: int in range(4):
			_ellipsoid(root,Vector3(-.543+i*.062,.31,.836)-shoulder,Vector3(.055,.025,.052),skin(),8)
	# Keep structural meshes inspectable; details are still batched by material.
	var digits: Array[Node]=[]
	for child: Node in fingers.get_children():
		if child.name.begins_with("Finger_") or child.name=="Thumb":digits.append(child)
	SurgicalMesh.bake_static(fingers,digits)
	SurgicalMesh.bake_static(root,[arm,fingers])

static func _loft(parent: Node3D, centers: Array[Vector3], widths: Array[Vector2], mat: Material, label: String) -> MeshInstance3D:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sections: Array[PackedVector3Array]=[]
	for i: int in range(centers.size()):
		var tangent: Vector3=(centers[mini(i+1,centers.size()-1)]-centers[maxi(i-1,0)]).normalized()
		var across: Vector3=tangent.cross(Vector3.UP).normalized()
		var up: Vector3=across.cross(tangent).normalized()
		var section:=PackedVector3Array()
		for j: int in range(12):
			var angle: float=j*TAU/12
			section.append(centers[i]+across*cos(angle)*widths[i].x+up*sin(angle)*widths[i].y)
		sections.append(section)
	for i: int in range(sections.size()-1):
		for j: int in range(12):_quad(surface,[sections[i][j],sections[i+1][j],sections[i+1][(j+1)%12],sections[i][(j+1)%12]])
	# End caps remove visible holes when fingers curl or the camera approaches.
	for endpoint: int in [0,sections.size()-1]:
		for j: int in range(12):
			var triangle: Array[Vector3]=[centers[endpoint],sections[endpoint][j],sections[endpoint][(j+1)%12]]
			if endpoint!=0:triangle.reverse()
			var normal: Vector3=(triangle[1]-triangle[0]).cross(triangle[2]-triangle[0]).normalized()
			triangle.reverse()
			for point: Vector3 in triangle:
				surface.set_normal(normal)
				surface.add_vertex(point)
	return SurgicalMesh.mesh(parent,surface.commit(),Vector3.ZERO,mat,label)
