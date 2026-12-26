class_name SurgicalMesh
extends RefCounted

static var _materials: Dictionary = {}

# Bake static geometry by shared material. Animated roots stay separate and retain
# their transforms; no gameplay nodes, cards or organ instances enter this batch.
static func bake_static(root: Node3D, excluded: Array[Node] = []) -> void:
	var groups: Dictionary={}
	var originals: Array[MeshInstance3D]=[]
	_gather(root,Transform3D.IDENTITY,excluded,groups,originals)
	for mat: Material in groups:
		var surface: SurfaceTool=groups[mat]
		surface.set_material(mat)
		mesh(root,surface.commit(),Vector3.ZERO,mat,"BakedScenery")
	for original: MeshInstance3D in originals:
		original.mesh=null

static func _gather(parent: Node3D, transform: Transform3D, excluded: Array[Node], groups: Dictionary, originals: Array[MeshInstance3D]) -> void:
	for child: Node in parent.get_children():
		if not child is Node3D or child in excluded:continue
		var local: Transform3D=transform*(child as Node3D).transform
		if child is MeshInstance3D and child.mesh!=null:
			var visual: MeshInstance3D=child
			for index: int in range(visual.mesh.get_surface_count()):
				var mat: Material=visual.material_override if visual.material_override!=null else visual.mesh.surface_get_material(index)
				if mat==null:continue
				if not groups.has(mat):
					var surface:=SurfaceTool.new()
					surface.begin(Mesh.PRIMITIVE_TRIANGLES)
					groups[mat]=surface
				_append_surface(groups[mat],visual.mesh,index,local)
			originals.append(visual)
		_gather(child,local,excluded,groups,originals)

static func _append_surface(target: SurfaceTool, source: Mesh, surface_index: int, transform: Transform3D) -> void:
	# PrimitiveMesh is indexed; sculpted profiles are not. Mixing both with
	# append_from can leave earlier unindexed vertices outside the final index
	# buffer (the apron vanished behind the sleeve cuffs). Emit one format.
	var arrays: Array=source.surface_get_arrays(surface_index)
	var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	# Sculpted skin uses solid materials and intentionally has no UV/photo.
	var uvs: PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV]!=null else PackedVector2Array()
	var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
	var count: int=vertices.size() if indices.is_empty() else indices.size()
	var basis: Basis=transform.basis.inverse().transposed()
	for element: int in range(count):
		var index: int=element if indices.is_empty() else indices[element]
		target.set_normal((basis*normals[index]).normalized())
		target.set_uv(uvs[index] if not uvs.is_empty() else Vector2.ZERO)
		target.add_vertex(transform*vertices[index])

static func surgeon_material(tile: int, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var key := "surgeon/%d/%s" % [tile,tint]
	if _materials.has(key): return _materials[key]
	var result := StandardMaterial3D.new()
	result.albedo_texture=load("res://assets/textures/surgeon_atlas.png")
	result.uv1_scale=Vector3(.496,.496,1)
	result.uv1_offset=Vector3((tile%2)*.5+.002,(tile/2)*.5+.002,0)
	result.albedo_color=tint
	result.texture_filter=RetroSettings.ATLAS_FILTER
	result.roughness=.95
	result.cull_mode=BaseMaterial3D.CULL_DISABLED
	_materials[key]=result
	return result

static func material(tile: int, tint: Color = Color.WHITE, emission: float = 0.0) -> StandardMaterial3D:
	var key := "%d/%s/%s" % [tile, tint, emission]
	if _materials.has(key):
		return _materials[key]
	var result := StandardMaterial3D.new()
	result.albedo_texture = load("res://assets/textures/operating_room_atlas.png")
	result.uv1_scale = Vector3(0.246, 0.246, 1.0)
	result.uv1_offset = Vector3(float(tile % 4) * 0.25 + 0.002, float(tile / 4) * 0.25 + 0.002, 0.0)
	result.albedo_color = tint
	result.texture_filter = RetroSettings.ATLAS_FILTER
	result.roughness = 0.88
	result.cull_mode = BaseMaterial3D.CULL_DISABLED
	if emission > 0.0:
		result.emission_enabled = true
		result.emission = tint
		result.emission_energy_multiplier = emission
	_materials[key] = result
	return result

static func mesh(parent: Node3D, shape: Mesh, at: Vector3, mat: Material, label: String = "Surface") -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = shape
	node.material_override = mat
	node.position = at
	parent.add_child(node)
	return node

static func box(parent: Node3D, at: Vector3, dimensions: Vector3, mat: Material, label: String = "Panel") -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = dimensions
	return mesh(parent, shape, at, mat, label)

static func cylinder(parent: Node3D, at: Vector3, radius: float, height: float, mat: Material, segments: int = 12) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = height
	shape.radial_segments = segments
	shape.rings = 1
	return mesh(parent, shape, at, mat, "MachinedPart")

static func link(parent: Node3D, a: Vector3, b: Vector3, radius: float, mat: Material, segments: int = 8) -> MeshInstance3D:
	var piece := cylinder(parent, (a + b) * 0.5, radius, a.distance_to(b), mat, segments)
	piece.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	return piece

static func sphere(parent: Node3D, at: Vector3, dimensions: Vector3, mat: Material, segments: int = 12) -> MeshInstance3D:
	var rings: Array[Vector4] = []
	for j: int in range(9):
		var t: float = float(j) / 8.0 * PI
		rings.append(Vector4(cos(t) * dimensions.y * 0.5, maxf(0.003, sin(t) * dimensions.x * 0.5), maxf(0.003, sin(t) * dimensions.z * 0.5), 0))
	rings.reverse()
	return profile(parent, rings, segments, at, mat)

# Hand-shaped cross sections provide controlled low-poly silhouettes and UVs.
static func profile(parent: Node3D, rings: Array[Vector4], sides: int, at: Vector3, mat: Material, projected: Vector4 = Vector4.ZERO) -> MeshInstance3D:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j: int in range(rings.size() - 1):
		for i: int in range(sides):
			var points: Array[Vector3] = []
			for data: Vector2i in [Vector2i(j, i), Vector2i(j + 1, i), Vector2i(j + 1, i + 1), Vector2i(j, i + 1)]:
				var ring: Vector4 = rings[data.x]
				var angle: float = float(data.y) / sides * TAU
				points.append(Vector3(cos(angle) * ring.y, ring.x, sin(angle) * ring.z + ring.w))
			for tri: Vector3i in [Vector3i(0, 1, 2), Vector3i(0, 2, 3)]:
				var normal: Vector3 = (points[tri.y] - points[tri.x]).cross(points[tri.z] - points[tri.x]).normalized()
				for k: int in [tri.x, tri.y, tri.z]:
					surface.set_normal(normal)
					surface.set_uv(Vector2(float(i + (1 if k >= 2 else 0)) / sides, float(j + (1 if k in [1, 2] else 0)) / (rings.size() - 1)))
					if projected != Vector4.ZERO:
						surface.set_uv(Vector2((points[k].x-projected.x)/projected.z,1.0-(points[k].y-projected.y)/projected.w))
					surface.add_vertex(points[k])
	return mesh(parent, surface.commit(), at, mat, "SculptedSurface")

static func label(parent: Node3D, text: String, at: Vector3, size: float = 0.002, color: Color = Color("d6c9aa")) -> Label3D:
	var node := Label3D.new()
	node.text = text
	node.font = load("res://assets/fonts/terminal.fnt")
	node.font_size = 28
	node.pixel_size = size
	node.modulate = color
	node.outline_size = 0
	node.no_depth_test = false
	node.position = at
	parent.add_child(node)
	return node

static func tray(parent: Node3D, at: Vector3, dimensions: Vector2) -> Node3D:
	var root := Node3D.new()
	root.name = "SurgicalTray"
	root.position = at
	parent.add_child(root)
	var steel := material(1, Color("b7bbac"))
	box(root, Vector3.ZERO, Vector3(dimensions.x, 0.055, dimensions.y), steel)
	for side: float in [-1.0, 1.0]:
		box(root, Vector3(side * dimensions.x * 0.5, 0.07, 0), Vector3(0.035, 0.15, dimensions.y), steel)
		box(root, Vector3(0, 0.07, side * dimensions.y * 0.5), Vector3(dimensions.x, 0.15, 0.035), steel)
		link(root, Vector3(-0.12, 0.13, side * dimensions.y * 0.5), Vector3(-0.12, 0.23, side * dimensions.y * 0.5), 0.014, steel)
		link(root, Vector3(0.12, 0.13, side * dimensions.y * 0.5), Vector3(0.12, 0.23, side * dimensions.y * 0.5), 0.014, steel)
		link(root, Vector3(-0.12, 0.23, side * dimensions.y * 0.5), Vector3(0.12, 0.23, side * dimensions.y * 0.5), 0.014, steel)
	return root

