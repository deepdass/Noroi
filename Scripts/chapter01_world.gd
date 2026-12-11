extends Node3D
## Chapter 01 environment blockout.
## Keeps the existing Player scene and builds only the world around it.

const CATHEDRAL_SCENE: PackedScene = preload("res://assets/env/silent_hill_3_cathedral/scene.gltf")

@onready var player: CharacterBody3D = $Player
@onready var world_root: Node3D = $World

var _materials: Dictionary = {}

func _ready() -> void:
	_create_materials()
	_setup_atmosphere()
	_build_ground_and_road()
	_build_street_blocks()
	_build_cemetery()
	_build_lamps()
	_place_cathedral()
	player.global_position = Vector3(0.0, 0.0, 10.0)
	player.rotation.y = 0.0


func _create_materials() -> void:
	_materials["asphalt"] = _material(Color(0.075, 0.083, 0.082), 0.98)
	_materials["sidewalk"] = _material(Color(0.19, 0.19, 0.17), 0.95)
	_materials["concrete"] = _material(Color(0.20, 0.205, 0.19), 0.96)
	_materials["plaster"] = _material(Color(0.23, 0.22, 0.19), 0.96)
	_materials["dark_plaster"] = _material(Color(0.105, 0.115, 0.11), 0.98)
	_materials["roof"] = _material(Color(0.075, 0.078, 0.073), 0.95)
	_materials["wood"] = _material(Color(0.16, 0.105, 0.075), 0.9)
	_materials["glass"] = _material(Color(0.16, 0.19, 0.18), 0.25)
	_materials["warm_window"] = _material(Color(0.42, 0.29, 0.16), 0.35, Color(0.8, 0.34, 0.10), 0.55)
	_materials["lamp"] = _material(Color(0.24, 0.22, 0.17), 0.7)
	_materials["stone"] = _material(Color(0.25, 0.25, 0.23), 0.95)
	_materials["grave"] = _material(Color(0.29, 0.29, 0.27), 0.92)
	_materials["paint"] = _material(Color(0.38, 0.35, 0.29), 0.9)


func _material(color: Color, roughness: float, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = roughness
	if emission_energy > 0.0:
		result.emission_enabled = true
		result.emission = emission
		result.emission_energy_multiplier = emission_energy
	return result


func _setup_atmosphere() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.055, 0.065, 0.067)
	environment.ambient_light_color = Color(0.25, 0.27, 0.27)
	environment.ambient_light_energy = 0.42
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.20, 0.225, 0.22)
	environment.fog_density = 0.022
	environment.fog_sky_affect = 0.0
	environment.glow_enabled = true
	environment.glow_intensity = 0.28

	var world_environment := WorldEnvironment.new()
	world_environment.name = "WorldEnvironment"
	world_environment.environment = environment
	world_root.add_child(world_environment)

	var moonlight := DirectionalLight3D.new()
	moonlight.name = "ColdMoonlight"
	moonlight.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	moonlight.light_color = Color(0.48, 0.54, 0.55)
	moonlight.light_energy = 0.28
	moonlight.shadow_enabled = true
	world_root.add_child(moonlight)


func _build_ground_and_road() -> void:
	_add_box("Ground", Vector3(0.0, -0.38, -48.0), Vector3(66.0, 0.7, 132.0), _materials["concrete"], true)
	_add_box("MainRoad", Vector3(0.0, 0.015, -48.0), Vector3(8.5, 0.08, 132.0), _materials["asphalt"], true)
	_add_box("LeftSidewalk", Vector3(-5.4, 0.035, -48.0), Vector3(2.2, 0.15, 132.0), _materials["sidewalk"], true)
	_add_box("RightSidewalk", Vector3(5.4, 0.035, -48.0), Vector3(2.2, 0.15, 132.0), _materials["sidewalk"], true)
	_add_box("TownSquare", Vector3(0.0, 0.02, -91.0), Vector3(34.0, 0.1, 25.0), _materials["sidewalk"], true)
	_add_box("RoadMarkingLeft", Vector3(-3.65, 0.067, -48.0), Vector3(0.07, 0.012, 132.0), _materials["paint"], false)
	_add_box("RoadMarkingRight", Vector3(3.65, 0.067, -48.0), Vector3(0.07, 0.012, 132.0), _materials["paint"], false)


func _build_street_blocks() -> void:
	# The buildings are deliberately solid exterior shells for this first playable blockout.
	# Their narrow gaps create alleys and sightlines without expensive interior geometry.
	_add_building("NorthwestHouse", -14.0, -12.0, 12.0, 13.0, 7.5, -1)
	_add_building("NortheastShop", 14.0, -13.0, 12.0, 14.0, 8.0, 1)
	_build_old_bar()
	_add_building("EastHouse", 14.0, -36.0, 12.0, 15.0, 7.0, 1)
	_add_building("WestWorkshop", -15.0, -61.0, 14.0, 17.0, 8.5, -1)
	_add_building("EastTenement", 15.0, -61.0, 14.0, 17.0, 9.0, 1)
	_add_building("FarWestHouse", -15.0, -83.0, 13.0, 12.0, 7.0, -1)

	# Small service alley branching toward the cemetery.
	_add_box("AlleyGround", Vector3(19.0, 0.0, -78.0), Vector3(12.0, 0.12, 20.0), _materials["asphalt"], true)
	_add_box("AlleyWallA", Vector3(12.8, 2.2, -78.0), Vector3(0.35, 4.4, 20.0), _materials["dark_plaster"], true)
	_add_box("AlleyWallB", Vector3(25.2, 2.2, -78.0), Vector3(0.35, 4.4, 20.0), _materials["dark_plaster"], true)



func _build_old_bar() -> void:
	# Original, lightweight bar interior. The NC-licensed imported bar asset is intentionally not used.
	_add_box("BarFloor", Vector3(-15.0, -0.02, -35.0), Vector3(12.0, 0.14, 16.0), _materials["wood"], true)
	_add_box("BarBackWall", Vector3(-21.0, 2.0, -35.0), Vector3(0.45, 4.0, 16.0), _materials["dark_plaster"], true)
	_add_box("BarSideWallNorth", Vector3(-15.0, 2.0, -43.0), Vector3(12.0, 4.0, 0.45), _materials["dark_plaster"], true)
	_add_box("BarSideWallSouth", Vector3(-15.0, 2.0, -27.0), Vector3(12.0, 4.0, 0.45), _materials["dark_plaster"], true)
	# Entrance faces the main street; the middle remains open.
	_add_box("BarFrontWallA", Vector3(-9.0, 2.0, -40.0), Vector3(0.45, 4.0, 6.0), _materials["plaster"], true)
	_add_box("BarFrontWallB", Vector3(-9.0, 2.0, -30.0), Vector3(0.45, 4.0, 6.0), _materials["plaster"], true)
	_add_box("BarEntranceHeader", Vector3(-9.0, 3.65, -35.0), Vector3(0.45, 0.7, 4.0), _materials["roof"], true)
	_add_box("BarRoof", Vector3(-15.0, 4.15, -35.0), Vector3(12.4, 0.3, 16.4), _materials["roof"], true)
	_add_box("BarApproach", Vector3(-7.4, 0.02, -35.0), Vector3(3.2, 0.12, 4.0), _materials["sidewalk"], true)
	_add_box("BarCounter", Vector3(-16.7, 0.85, -35.0), Vector3(2.1, 1.45, 6.0), _materials["wood"], true)
	_add_box("BarBackShelf", Vector3(-20.1, 2.1, -35.0), Vector3(0.3, 2.3, 7.0), _materials["wood"], false)
	_add_box("BarSign", Vector3(-8.68, 4.65, -35.0), Vector3(0.18, 0.75, 4.2), _materials["warm_window"], false)
	var interior_light := OmniLight3D.new()
	interior_light.name = "BarWarmLight"
	interior_light.position = Vector3(-15.0, 3.15, -35.0)
	interior_light.light_color = Color(1.0, 0.58, 0.32)
	interior_light.light_energy = 0.8
	interior_light.omni_range = 8.0
	interior_light.shadow_enabled = false
	world_root.add_child(interior_light)

func _add_building(building_name: String, center_x: float, center_z: float, width: float, depth: float, height: float, side: int) -> void:
	var center := Vector3(center_x, height * 0.5, center_z)
	_add_box(building_name + "_Body", center, Vector3(width, height, depth), _materials["plaster"], true)
	_add_box(building_name + "_Roof", Vector3(center_x, height + 0.12, center_z), Vector3(width + 0.55, 0.28, depth + 0.55), _materials["roof"], true)

	var street_face_x := center_x + float(side) * (width * 0.5 + 0.07)
	for offset in [-depth * 0.27, depth * 0.27]:
		_add_box(building_name + "_Window", Vector3(street_face_x, height * 0.62, center_z + offset), Vector3(0.10, 1.45, 1.25), _materials["glass"], false)
		_add_box(building_name + "_WindowGlow", Vector3(street_face_x + float(side) * 0.055, height * 0.62, center_z + offset), Vector3(0.025, 0.95, 0.78), _materials["warm_window"], false)
	_add_box(building_name + "_Door", Vector3(street_face_x, 1.12, center_z), Vector3(0.12, 2.2, 1.15), _materials["wood"], false)
	_add_box(building_name + "_Lintel", Vector3(street_face_x, 2.28, center_z), Vector3(0.28, 0.18, 1.45), _materials["roof"], false)


func _build_cemetery() -> void:
	_add_box("CemeteryGround", Vector3(20.0, 0.0, -91.0), Vector3(14.0, 0.14, 18.0), _materials["concrete"], true)
	for i in range(3):
		for j in range(3):
			var x := 15.5 + float(i) * 4.0
			var z := -85.0 - float(j) * 4.2
			_add_box("Grave_" + str(i) + "_" + str(j), Vector3(x, 0.65, z), Vector3(0.9, 1.25, 0.22), _materials["grave"], true)
			_add_box("Cross_" + str(i) + "_" + str(j), Vector3(x, 1.55, z), Vector3(0.16, 0.95, 0.18), _materials["stone"], false)
			_add_box("CrossArm_" + str(i) + "_" + str(j), Vector3(x, 1.68, z), Vector3(0.65, 0.16, 0.18), _materials["stone"], false)


func _build_lamps() -> void:
	for z in [-4.0, -24.0, -45.0, -66.0, -86.0]:
		_add_lamp(Vector3(-5.9, 0.0, z))
		_add_lamp(Vector3(5.9, 0.0, z - 7.0))


func _add_lamp(origin: Vector3) -> void:
	var pole := MeshInstance3D.new()
	pole.name = "StreetLampPole"
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.055
	pole_mesh.bottom_radius = 0.095
	pole_mesh.height = 5.2
	pole.mesh = pole_mesh
	pole.position = origin + Vector3(0.0, 2.6, 0.0)
	pole.material_override = _materials["lamp"]
	world_root.add_child(pole)

	var arm := MeshInstance3D.new()
	arm.name = "StreetLampArm"
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(0.85, 0.09, 0.09)
	arm.mesh = arm_mesh
	arm.position = origin + Vector3(0.38, 5.05, 0.0)
	arm.material_override = _materials["lamp"]
	world_root.add_child(arm)

	var bulb := MeshInstance3D.new()
	bulb.name = "LampBulb"
	var bulb_mesh := SphereMesh.new()
	bulb_mesh.radius = 0.16
	bulb_mesh.height = 0.32
	bulb.mesh = bulb_mesh
	bulb.position = origin + Vector3(0.72, 4.92, 0.0)
	bulb.material_override = _materials["warm_window"]
	world_root.add_child(bulb)

	var light := OmniLight3D.new()
	light.name = "SodiumStreetLight"
	light.position = origin + Vector3(0.72, 4.65, 0.0)
	light.light_color = Color(1.0, 0.63, 0.34)
	light.light_energy = 1.15
	light.omni_range = 9.0
	light.omni_attenuation = 1.7
	light.shadow_enabled = false
	world_root.add_child(light)


func _place_cathedral() -> void:
	var cathedral := CATHEDRAL_SCENE.instantiate()
	cathedral.name = "SilentHill3Cathedral_Landmark"
	cathedral.position = Vector3(0.0, 0.0, -101.0)
	cathedral.scale = Vector3.ONE * 1.1
	world_root.add_child(cathedral)
	_add_mesh_collisions(cathedral)


func _add_mesh_collisions(root: Node) -> void:
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		for child in current.get_children():
			pending.append(child)
		if current is MeshInstance3D and current.mesh != null and current.mesh.get_surface_count() > 0:
			var shape: ConcavePolygonShape3D = current.mesh.create_trimesh_shape()
			if shape != null:
				var body := StaticBody3D.new()
				body.name = "GeneratedStaticCollision"
				current.add_child(body)
				var collision := CollisionShape3D.new()
				collision.shape = shape
				body.add_child(collision)


func _add_box(box_name: String, box_position: Vector3, box_size: Vector3, material: Material, with_collision: bool = true) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = box_name
	var box_mesh := BoxMesh.new()
	box_mesh.size = box_size
	mesh_instance.mesh = box_mesh
	mesh_instance.position = box_position
	mesh_instance.material_override = material
	world_root.add_child(mesh_instance)

	if with_collision:
		var body := StaticBody3D.new()
		body.name = box_name + "_Collision"
		body.position = box_position
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box_size
		collision.shape = shape
		body.add_child(collision)
		world_root.add_child(body)
