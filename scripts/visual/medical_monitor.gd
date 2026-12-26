class_name MedicalMonitor
extends Node3D

var implant_terminal: bool = false
var viewport: SubViewport
var face: MonitorFace
var _elapsed: float = 0.0
var _clock: float = 0.0
var refresh_count: int = 0

func _ready() -> void:
	viewport=SubViewport.new()
	viewport.name="MedicalScreen"
	viewport.size=RetroSettings.MONITOR_SIZE
	viewport.disable_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(viewport)
	face=MonitorFace.new()
	face.implant_terminal=implant_terminal
	face.size=Vector2(RetroSettings.MONITOR_SIZE)
	viewport.add_child(face)
	var casing:=SurgicalMesh.material(12,Color("a6aa94"))
	SurgicalMesh.box(self,Vector3.ZERO,Vector3(1.04,.76,.34),casing)
	SurgicalMesh.box(self,Vector3(0,.02,.181),Vector3(.94,.61,.02),SurgicalMesh.material(3))
	var mat:=StandardMaterial3D.new()
	mat.albedo_texture=viewport.get_texture()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
	var screen:=QuadMesh.new()
	screen.size=Vector2(.85,.50)
	SurgicalMesh.mesh(self,screen,Vector3(0,.035,.202),mat,"LiveCRT")
	for j: int in range(3):
		var knob:=SurgicalMesh.cylinder(self,Vector3(.30-j*.14,-.30,.21),.025,.025,SurgicalMesh.material(3),8)
		knob.rotation.x=PI*.5
	SurgicalMesh.box(self,Vector3(0,-.50,0),Vector3(.65,.22,.29),casing)
	SurgicalMesh.label(self,"DIAGNOSTIC" if implant_terminal else "VITAL / MON",Vector3(0,-.50,.155),.00075)
	SurgicalMesh.link(self,Vector3(0,-.6,-.05),Vector3(0,-1.2,-.05),.07,SurgicalMesh.material(1))

func _process(delta: float) -> void:
	# The table viewport is suspended behind workshop/settings. Do not keep
	# refreshing unseen CRTs, and never use gameplay RNG for decorative anomalies.
	var parent_view: Viewport=get_viewport()
	if parent_view is SubViewport and parent_view.render_target_update_mode==SubViewport.UPDATE_DISABLED:return
	_elapsed+=delta
	_clock+=delta
	if _elapsed<1.0/RetroSettings.MONITOR_HZ:return
	_elapsed=fmod(_elapsed,1.0/RetroSettings.MONITOR_HZ)
	face.time=_clock
	face.queue_redraw()
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	refresh_count+=1

class MonitorFace extends Control:
	const TERMINAL: Font=preload("res://assets/fonts/terminal.fnt")
	var implant_terminal: bool=false
	var time: float=0.0
	var green:=Color("a1efbb")
	var dim:=Color("17372b")
	var amber:=Color("f2ca82")

	func _text(at: Vector2, value: String, font_size: int, color: Color) -> void:
		draw_string(TERMINAL,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO,size),Color("04110c"))
		# Large primary signal first; secondary diagnostics remain ambient, never scores.
		for x: int in range(16,384,48):draw_line(Vector2(x,50),Vector2(x,214),dim)
		for y: int in range(54,224,40):draw_line(Vector2(8,y),Vector2(376,y),dim)
		if implant_terminal:
			_text(Vector2(14,34),"IMPLANT STATUS",34,amber)
			draw_circle(Vector2(63,71),19,dim)
			draw_arc(Vector2(63,71),20,0,TAU,12,green,4)
			draw_rect(Rect2(41,100,44,59),dim)
			for side: float in [-1,1]:
				draw_line(Vector2(63+side*24,103),Vector2(63+side*38,151),green,6)
				draw_line(Vector2(63+side*10,158),Vector2(63+side*16,196),green,7)
			draw_line(Vector2(63,95),Vector2(63,156),green,5)
			_text(Vector2(149,65),"INTEGRITY",26,green)
			_text(Vector2(143,146),"67%",102,amber)
			var sweep: float=fmod(time*.4,1.0)
			draw_rect(Rect2(144,158,220,8),dim)
			draw_rect(Rect2(144,158,220*sweep,8),green)
			var alert: bool=int(time)%11==10
			_text(Vector2(141,202),"LINK ERROR" if alert else "LINK ACTIVE",29,amber if alert else green)
		else:
			_text(Vector2(14,34),"ECG / II",34,green)
			_text(Vector2(259,35),"BPM",30,green)
			_text(Vector2(252,125),str(72+int(sin(time*.7)*2)),110,green)
			var points:=PackedVector2Array()
			for x: int in range(12,234,2):
				var phase: float=fposmod(float(x)/122.0-time*.65,1.0)
				var pulse: float=-58*exp(-pow((phase-.55)/.025,2))+22*exp(-pow((phase-.60)/.04,2))-9*exp(-pow((phase-.35)/.09,2))
				points.append(Vector2(x,116+pulse+sin(x*.09+time)*1.5))
			draw_polyline(points,green,5)
			_text(Vector2(14,193),"SpO2",30,green)
			_text(Vector2(114,199),"98%",49,green)
			_text(Vector2(255,185),"SIGNAL",24,amber)
			_text(Vector2(255,213),"CHECK" if int(time)%17==16 else "DEMO",24,amber)
		for y: int in range(0,224,4):draw_line(Vector2(0,y),Vector2(384,y),Color(0,0,0,RetroSettings.CRT_SCANLINE_ALPHA))
