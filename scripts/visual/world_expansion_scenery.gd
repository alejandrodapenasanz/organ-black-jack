class_name WorldExpansionScenery
extends RefCounted

# Static local geometry shares the existing atlas and renderer. Never reads
# wallets or inventories; containers below are scenery, not rewards.
static func build(root:Node3D,id:StringName)->void:
	var metal:=SurgicalMesh.material(1,Color("777b76"))
	var dark:=SurgicalMesh.material(3,Color("373e3c"))
	var rust:=SurgicalMesh.material(8,Color("89573e"))
	var red:=SurgicalMesh.material(10,Color("b83c27"),1.2)
	var green:=SurgicalMesh.material(10,Color("71ab7d"),.7)
	var ivory:=SurgicalMesh.material(12,Color("aaa390"))
	SurgicalMesh.box(root,Vector3(0,-.18,-.5),Vector3(8,.2,9),dark)
	match id:
		&"debt_factory":
			for z:float in [-3.6,-5.8]:
				for x:float in [-2.8,2.8]:
					SurgicalMesh.box(root,Vector3(x,2,z),Vector3(.45,4.2,.48),rust)
				SurgicalMesh.box(root,Vector3(0,4,z),Vector3(6.1,.5,.5),metal)
				for x:float in [-2,-1,0,1,2]:SurgicalMesh.link(root,Vector3(x,3.75,z),Vector3(x+.7,3.4,z),.045,metal)
			SurgicalMesh.box(root,Vector3(0,2.7,-4.8),Vector3(3.2,1.4,.3),dark)
			SurgicalMesh.label(root,"DEBT / 02",Vector3(0,3.04,-4.62),.007,Color("e8aa73"))
			for i:int in range(4):SurgicalMesh.box(root,Vector3(-.2,2.75-i*.18,-4.61),Vector3(2.2-i*.3,.045,.02),red)
			for side:float in [-1,1]:
				var x:=side*2.1
				SurgicalMesh.box(root,Vector3(x,.65,-2.35),Vector3(1.2,1.3,1),rust)
				SurgicalMesh.cylinder(root,Vector3(x,1.6,-2.5),.44,.65,metal,8)
				SurgicalMesh.box(root,Vector3(x,2.15,-2.7),Vector3(.85,.25,.7),red)
				for i:int in range(12):
					var ring:=TorusMesh.new();ring.inner_radius=.038;ring.outer_radius=.065;ring.rings=6;ring.ring_segments=6
					var link:=SurgicalMesh.mesh(root,ring,Vector3(side*1.7,3.8-i*.11,-2.65),metal)
					link.rotation=Vector3(PI/2,0,(i%2)*PI/2)
		&"red_market":
			SurgicalMesh.box(root,Vector3(0,2,-4),Vector3(7,4.5,.25),metal)
			for x:float in [-2.6,-1.35,1.35,2.6]:
				SurgicalMesh.box(root,Vector3(x,1.5,-3.78),Vector3(1.05,2.65,.18),ivory)
				SurgicalMesh.box(root,Vector3(x+.3,1.65,-3.61),Vector3(.06,.5,.08),dark)
				SurgicalMesh.box(root,Vector3(x,2.6,-3.60),Vector3(.65,.13,.02),red)
			for side:float in [-1,1]:
				var x:=side*2.15
				SurgicalMesh.cylinder(root,Vector3(x,.5,-2.1),.54,1,metal,10)
				SurgicalMesh.cylinder(root,Vector3(x,1.65,-2.1),.45,1.25,green,10)
				for y:float in [1.05,2.3]:SurgicalMesh.cylinder(root,Vector3(x,y,-2.1),.54,.12,dark,10)
				for j:int in range(4):
					var angle:=j*TAU/4
					SurgicalMesh.link(root,Vector3(x+cos(angle)*.47,1,-2.1+sin(angle)*.47),Vector3(x+cos(angle)*.47,2.3,-2.1+sin(angle)*.47),.035,metal)
				SurgicalMesh.label(root,"LOT / %02d"%(12 if side<0 else 37),Vector3(x,.7,-1.54),.003,Color("d7c6b0"))
			SurgicalMesh.label(root,"THE RED MARKET",Vector3(0,3.25,-3.7),.005,Color("c96950"))
			for x:float in [-1.9,1.9]:SurgicalMesh.link(root,Vector3(x,3.8,-3),Vector3(x,2.4,-2.1),.035,dark)
		&"black_chapel":
			for z:float in [-2.8,-4.8,-6.8]:
				for side:float in [-1,1]:
					SurgicalMesh.box(root,Vector3(side*2.8,1.5,z),Vector3(.4,3,.45),dark)
					SurgicalMesh.link(root,Vector3(side*2.8,3,z),Vector3(side*1.4,4.3,z),.18,metal)
					SurgicalMesh.link(root,Vector3(side*1.4,4.3,z),Vector3(0,4.8,z),.18,metal)
			SurgicalMesh.box(root,Vector3(0,.7,-4.6),Vector3(3.2,1.4,1),dark)
			SurgicalMesh.box(root,Vector3(0,1.5,-4.6),Vector3(3.5,.2,1.3),ivory)
			var ring:=TorusMesh.new();ring.inner_radius=.85;ring.outer_radius=.94;ring.rings=24;ring.ring_segments=6
			var halo:=SurgicalMesh.mesh(root,ring,Vector3(0,3,-5.3),red);halo.rotation.x=PI/2
			SurgicalMesh.cylinder(root,Vector3(0,3.25,-4.7),.42,.5,metal,8)
			SurgicalMesh.link(root,Vector3(0,3.5,-4.7),Vector3(0,4.5,-4.7),.045,dark)
			for side:float in [-1,1]:
				for i:int in range(3):
					var x:=side*(1.35+i*.4)
					SurgicalMesh.cylinder(root,Vector3(x,1.5,-3.4),.045,.55,ivory,6)
					SurgicalMesh.cylinder(root,Vector3(x,1.83,-3.4),.025,.09,red,6)
					SurgicalMesh.link(root,Vector3(x,1.2,-3.4),Vector3(side*2.7,.15,-2),.028,dark)
			SurgicalMesh.label(root,"IV / THE BLACK CHAPEL",Vector3(0,.9,-4.07),.003,Color("afa58f"))
	SurgicalMesh.bake_static(root)

static func landmark(parent:Node3D,id:StringName,metal:Material,dark:Material,glow:Material)->void:
	if id==&"debt_factory":
		SurgicalMesh.box(parent,Vector3(0,1.1,0),Vector3(3.5,2,3),metal)
		for x:float in [-1,1]:SurgicalMesh.cylinder(parent,Vector3(x,2.8,-.7),.32,3, dark,8)
		SurgicalMesh.box(parent,Vector3(0,2.2,1.4),Vector3(2.8,.25,.15),glow)
	elif id==&"red_market":
		SurgicalMesh.box(parent,Vector3(0,.9,0),Vector3(3.6,1.6,3),dark)
		for x:float in [-1.1,0,1.1]:
			SurgicalMesh.cylinder(parent,Vector3(x,2.2,-.4),.42,1.6,glow,8)
			SurgicalMesh.cylinder(parent,Vector3(x,3,-.4),.48,.18,metal,8)
		SurgicalMesh.box(parent,Vector3(0,1.8,1.8),Vector3(3.8,.2,1),metal)
	else:
		SurgicalMesh.box(parent,Vector3(0,1.3,0),Vector3(2.9,2.4,3.4),dark)
		for side:float in [-1,1]:
			SurgicalMesh.link(parent,Vector3(side*1.6,2.5,1.5),Vector3(0,4,1.5),.18,metal)
			SurgicalMesh.box(parent,Vector3(side*1.5,2.3,-1),Vector3(.4,4.4,.5),metal)
		SurgicalMesh.cylinder(parent,Vector3(0,2.7,1.6),.38,.12,glow,8).rotation.x=PI/2
