extends Node3D
## Chapter 01: a connected, explorable abandoned hospital built from the supplied PSX hospital kit.
## The existing Heather/player scene is instanced by Chapter01.tscn and is deliberately untouched.

const PATIENT_ROOM: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Assembled/Rooms/Room_Patient.gltf")
const PRIVATE_ROOM: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Assembled/Rooms/Room_Private.gltf")

const BEAM_SEATING: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Props/Furniture/FUR_BeamSeating_3.gltf")
const WHEELCHAIR: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Props/Medical/MED_Wheelchair.gltf")
const STRETCHER: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Props/Medical/MED_Stretcher_A.gltf")
const IV_POLE: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Props/Medical/MED_IVPole_A.gltf")
const BIN: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Props/Misc/PRP_Bin_A.gltf")
const EXIT_SIGN: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Props/Fixtures/FIX_ExitSign.gltf")
const POSTER: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Props/Misc/PRP_Poster_A.gltf")
const PIPE_RUN: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Props/Architecture/ARC_PipeRun_2m.gltf")
const CEILING_DEBRIS: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Props/Architecture/ARC_CeilingDebris.gltf")
const DIRT_DECAL: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Decals/DEC_Dirt_Floor.gltf")
const PAPER_DECAL: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Decals/DEC_Paper_Scatter.gltf")
const GRAFFITI_DECAL: PackedScene = preload("res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/glTF/Decals/DEC_Graffiti_DontLeave.gltf")

const TEXTURE_ROOT := "res://assets/env/PSXAbandonedHospital/3/PSX_Abandoned_Hospital_Free/Textures/"

@onready var world_root: Node3D = $World

var _hospital: Node3D
var _floor_material: StandardMaterial3D
var _wall_material: StandardMaterial3D
var _ward_wall_material: StandardMaterial3D
var _ceiling_material: StandardMaterial3D
var _wood_material: StandardMaterial3D
var _dark_material: StandardMaterial3D
var _sign_material: StandardMaterial3D


func _ready() -> void:
	_create_materials()
	_setup_atmosphere()

	_hospital = Node3D.new()
	_hospital.name = "Hospital"
	world_root.add_child(_hospital)

	_build_main_ward()
	_build_east_treatment_wing()
	_build_west_service_wing()
	_build_reception_and_entrance()
	_build_diagnostics_wing()
	_add_hospital_dressing()
	_add_lighting()


func _create_materials() -> void:
	_floor_material = _textured_material("T_F_VCT.png", Color(0.82, 0.84, 0.80), Vector3(1.7, 1.7, 1.7))
	_wall_material = _textured_material("T_W_Hall.png", Color(0.78, 0.80, 0.75), Vector3(1.6, 1.6, 1.6))
	_ward_wall_material = _textured_material("T_W_Ward.png", Color(0.78, 0.80, 0.76), Vector3(1.6, 1.6, 1.6))
	_ceiling_material = _textured_material("T_C_Concrete.png", Color(0.68, 0.70, 0.66), Vector3(1.5, 1.5, 1.5))
	_wood_material = _textured_material("T_wood_dark.png", Color(0.72, 0.72, 0.68), Vector3(1.2, 1.2, 1.2))
	_dark_material = _textured_material("T_metal_graydark.png", Color(0.70, 0.73, 0.70), Vector3.ONE)
	_sign_material = _textured_material("T_G_ExitSign.png", Color(0.82, 0.86, 0.78), Vector3.ONE)


func _textured_material(texture_name: String, tint: Color, uv_scale: Vector3) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	var texture := load(TEXTURE_ROOT + texture_name) as Texture2D
	if texture != null:
		material.albedo_texture = texture
	material.albedo_color = tint
	material.roughness = 0.96
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.uv1_triplanar = true
	material.uv1_scale = uv_scale
	return material


func _setup_atmosphere() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.035, 0.043, 0.042)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.43, 0.47, 0.43)
	environment.ambient_light_energy = 0.34
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.13, 0.16, 0.145)
	environment.fog_density = 0.006
	environment.fog_sky_affect = 0.0
	environment.glow_enabled = true
	environment.glow_intensity = 0.22

	var world_environment := WorldEnvironment.new()
	world_environment.name = "HospitalWorldEnvironment"
	world_environment.environment = environment
	world_root.add_child(world_environment)

	var ambient_fill := DirectionalLight3D.new()
	ambient_fill.name = "WindowAmbientFill"
	ambient_fill.rotation_degrees = Vector3(-62.0, 26.0, 0.0)
	ambient_fill.light_color = Color(0.48, 0.55, 0.50)
	ambient_fill.light_energy = 0.12
	ambient_fill.shadow_enabled = false
	world_root.add_child(ambient_fill)


func _build_main_ward() -> void:
	# The first room is the player's starting room. The door opens directly into this corridor.
	_place_room(PATIENT_ROOM, "Ward_Room_101_PlayerStart", Vector3(0.0, 0.0, 0.0), 0.0)

	# Main patient corridor: room prefabs form the walls wherever there is a room entrance.
	_add_box("MainWard_CorridorFloor", Vector3(2.0, -0.07, 18.0), Vector3(4.0, 0.14, 36.0), _floor_material, true)
	_add_box("MainWard_CorridorCeiling", Vector3(2.0, 3.02, 18.0), Vector3(4.0, 0.16, 36.0), _ceiling_material, false)

	# Left-hand rooms face the corridor. The prefab's open door wall is aligned to x = 0.
	_place_room(PATIENT_ROOM, "Ward_Room_102", Vector3(0.0, 0.0, 8.0), PI * 0.5)
	_place_room(PRIVATE_ROOM, "Private_Room_103", Vector3(0.0, 0.0, 16.0), PI * 0.5)
	_place_room(PATIENT_ROOM, "Ward_Room_104", Vector3(0.0, 0.0, 24.0), PI * 0.5)
	_place_room(PRIVATE_ROOM, "Private_Room_105", Vector3(0.0, 0.0, 34.0), PI * 0.5)

	# Right-hand rooms face the same corridor from x = 4.
	_place_room(PATIENT_ROOM, "Ward_Room_106", Vector3(4.0, 0.0, 4.0), -PI * 0.5)
	_place_room(PRIVATE_ROOM, "Private_Room_107", Vector3(4.0, 0.0, 10.0), -PI * 0.5)
	_place_room(PATIENT_ROOM, "Ward_Room_108", Vector3(4.0, 0.0, 28.0), -PI * 0.5)

	# Openings at z=16..20 and z=24..28 form the two connected cross-wings.
	_add_wall_along_z("MainWard_LeftWall", 0.0, 0.0, 36.0, [
		Vector2(4.0, 8.0), Vector2(12.0, 16.0), Vector2(20.0, 24.0),
		Vector2(24.0, 28.0), Vector2(30.0, 34.0)
	], _wall_material)
	_add_wall_along_z("MainWard_RightWall", 4.0, 0.0, 36.0, [
		Vector2(4.0, 8.0), Vector2(10.0, 14.0), Vector2(16.0, 20.0),
		Vector2(28.0, 32.0)
	], _wall_material)

	_add_label("PATIENT WARD  /  101—108", Vector3(2.0, 2.45, 2.2), 0.0, 26)
	_add_label("NURSES STATION  →", Vector3(2.0, 2.45, 15.0), 0.0, 22)
	_add_label("TREATMENT  →", Vector3(2.0, 2.45, 18.5), 0.0, 22)
	_add_label("RECEPTION  ↑", Vector3(2.0, 2.45, 33.5), 0.0, 22)


func _build_east_treatment_wing() -> void:
	# A true T-junction off the main ward corridor.
	_add_box("TreatmentWing_Floor", Vector3(16.0, -0.07, 18.0), Vector3(24.0, 0.14, 4.0), _floor_material, true)
	_add_box("TreatmentWing_Ceiling", Vector3(16.0, 3.02, 18.0), Vector3(24.0, 0.16, 4.0), _ceiling_material, false)

	_place_room(PATIENT_ROOM, "Recovery_Room_201", Vector3(8.0, 0.0, 16.0), 0.0)
	_place_room(PRIVATE_ROOM, "Procedure_Room_202", Vector3(16.0, 0.0, 16.0), 0.0)
	_place_room(PRIVATE_ROOM, "Treatment_Room_203", Vector3(12.0, 0.0, 20.0), PI)
	_place_room(PATIENT_ROOM, "Recovery_Room_204", Vector3(20.0, 0.0, 20.0), PI)

	_add_wall_along_x("TreatmentWing_LowerWall", 16.0, 4.0, 28.0, [
		Vector2(8.0, 12.0), Vector2(16.0, 20.0)
	], _wall_material)
	_add_wall_along_x("TreatmentWing_UpperWall", 20.0, 4.0, 28.0, [
		Vector2(8.0, 12.0), Vector2(16.0, 20.0)
	], _wall_material)

	# Treatment / resuscitation suite, open to the end of the east corridor.
	_build_department_room("ResuscitationSuite", Vector3(28.0, 0.0, 12.0), Vector2(12.0, 12.0), Vector2(16.0, 20.0))
	_place_prop(STRETCHER, "Resus_Stretcher_A", Vector3(31.5, 0.0, 15.0), PI * 0.5)
	_place_prop(STRETCHER, "Resus_Stretcher_B", Vector3(37.0, 0.0, 18.0), -PI * 0.5)
	_place_prop(WHEELCHAIR, "Resus_Wheelchair", Vector3(39.2, 0.0, 14.0), PI * 0.4)
	_place_prop(IV_POLE, "Resus_IVStand", Vector3(33.0, 0.0, 19.0), 0.4)
	_place_prop(BIN, "Resus_BioBin", Vector3(42.4, 0.0, 21.8), 0.0)
	_add_label("RESUSCITATION  /  STAFF ONLY", Vector3(39.5, 2.35, 12.35), 0.0, 20)


func _build_west_service_wing() -> void:
	# A second connected branch for records, staff rooms and supplies.
	_add_box("ServiceWing_Floor", Vector3(-12.0, -0.07, 26.0), Vector3(24.0, 0.14, 4.0), _floor_material, true)
	_add_box("ServiceWing_Ceiling", Vector3(-12.0, 3.02, 26.0), Vector3(24.0, 0.16, 4.0), _ceiling_material, false)

	_place_room(PATIENT_ROOM, "Staff_Room_301", Vector3(-20.0, 0.0, 24.0), 0.0)
	_place_room(PRIVATE_ROOM, "Records_Room_302", Vector3(-12.0, 0.0, 24.0), 0.0)
	_place_room(PATIENT_ROOM, "Staff_Room_303", Vector3(-12.0, 0.0, 28.0), PI)
	_place_room(PRIVATE_ROOM, "Storage_Room_304", Vector3(-4.0, 0.0, 28.0), PI)

	_add_wall_along_x("ServiceWing_LowerWall", 24.0, -24.0, 0.0, [
		Vector2(-20.0, -16.0), Vector2(-12.0, -8.0)
	], _wall_material)
	_add_wall_along_x("ServiceWing_UpperWall", 28.0, -24.0, 0.0, [
		Vector2(-16.0, -12.0), Vector2(-8.0, -4.0)
	], _wall_material)

	# The west end opens into a maintenance store through the east wall.
	_add_box("MaintenanceStore_Floor", Vector3(-30.0, -0.07, 26.0), Vector3(12.0, 0.14, 8.0), _floor_material, true)
	_add_box("MaintenanceStore_Ceiling", Vector3(-30.0, 3.05, 26.0), Vector3(12.0, 0.16, 8.0), _ceiling_material, false)
	_add_wall_along_z("MaintenanceStore_WestWall", -36.0, 22.0, 30.0, [], _wall_material)
	_add_wall_along_z("MaintenanceStore_EastWall", -24.0, 22.0, 30.0, [Vector2(24.0, 28.0)], _wall_material)
	_add_wall_along_x("MaintenanceStore_SouthWall", 22.0, -36.0, -24.0, [], _wall_material)
	_add_wall_along_x("MaintenanceStore_NorthWall", 30.0, -36.0, -24.0, [], _wall_material)
	_place_prop(BIN, "Maintenance_Bin", Vector3(-34.2, 0.0, 25.8), 0.0)
	_place_prop(CEILING_DEBRIS, "Maintenance_CeilingDamage", Vector3(-31.0, 2.7, 24.0), 0.6)
	_add_label("MAINTENANCE  /  AUTHORIZED STAFF", Vector3(-30.0, 2.35, 22.25), 0.0, 18)


func _build_reception_and_entrance() -> void:
	# Main public lobby joins the main corridor and the diagnostics wing.
	_add_box("Reception_LobbyFloor", Vector3(2.0, -0.07, 43.0), Vector3(16.0, 0.14, 14.0), _floor_material, true)
	_add_box("Reception_LobbyCeiling", Vector3(2.0, 3.05, 43.0), Vector3(16.0, 0.16, 14.0), _ceiling_material, false)
	_add_wall_along_z("Reception_LeftWall", -6.0, 36.0, 50.0, [], _wall_material)
	_add_wall_along_z("Reception_RightWall", 10.0, 36.0, 50.0, [Vector2(40.0, 44.0)], _wall_material)
	_add_wall_along_x("Reception_FrontWall", 50.0, -6.0, 10.0, [Vector2(-1.0, 5.0)], _wall_material)

	# Entrance vestibule and open main doors.
	_add_box("EntranceVestibule_Floor", Vector3(2.0, -0.07, 53.0), Vector3(6.0, 0.14, 6.0), _floor_material, true)
	_add_box("EntranceVestibule_Ceiling", Vector3(2.0, 3.05, 53.0), Vector3(6.0, 0.16, 6.0), _ceiling_material, false)
	_add_wall_along_z("EntranceVestibule_LeftWall", -1.0, 50.0, 56.0, [], _wall_material)
	_add_wall_along_z("EntranceVestibule_RightWall", 5.0, 50.0, 56.0, [], _wall_material)
	_add_wall_along_x("EntranceVestibule_OuterWall", 56.0, -1.0, 5.0, [Vector2(0.5, 3.5)], _wall_material)

	# Reception desk and waiting area.
	_add_box("Reception_DeskBody", Vector3(2.0, 0.85, 46.3), Vector3(4.8, 1.7, 1.15), _wood_material, true)
	_add_box("Reception_DeskCounter", Vector3(2.0, 1.76, 46.3), Vector3(5.0, 0.14, 1.3), _dark_material, true)
	_add_box("Reception_DeskFrontPanel", Vector3(2.0, 1.05, 45.69), Vector3(4.1, 0.82, 0.05), _dark_material, false)
	_add_label("RECEPTION", Vector3(2.0, 2.3, 45.45), 0.0, 42)
	_add_label("ADMISSIONS   /   INFORMATION", Vector3(2.0, 2.65, 45.35), 0.0, 15)
	_place_prop(BEAM_SEATING, "Waiting_Bench_Left", Vector3(-3.3, 0.0, 40.2), PI * 0.5)
	_place_prop(BEAM_SEATING, "Waiting_Bench_Right", Vector3(7.2, 0.0, 40.2), -PI * 0.5)
	_place_prop(WHEELCHAIR, "Lobby_Wheelchair", Vector3(7.0, 0.0, 47.8), PI)
	_place_prop(BIN, "Lobby_Bin", Vector3(-4.6, 0.0, 47.0), 0.2)
	_place_prop(EXIT_SIGN, "Lobby_ExitSign", Vector3(2.0, 2.55, 49.72), 0.0)
	_place_prop(POSTER, "Lobby_HealthPoster", Vector3(-5.82, 1.8, 43.0), PI * 0.5)
	_add_label("MAIN ENTRANCE", Vector3(2.0, 2.45, 55.8), 0.0, 22)


func _build_diagnostics_wing() -> void:
	# A fully connected corridor from reception to examination / imaging rooms.
	_add_box("DiagnosticsWing_Floor", Vector3(22.0, -0.07, 42.0), Vector3(24.0, 0.14, 4.0), _floor_material, true)
	_add_box("DiagnosticsWing_Ceiling", Vector3(22.0, 3.02, 42.0), Vector3(24.0, 0.16, 4.0), _ceiling_material, false)

	_place_room(PATIENT_ROOM, "Examination_Room_401", Vector3(14.0, 0.0, 40.0), 0.0)
	_place_room(PRIVATE_ROOM, "Consultation_Room_402", Vector3(22.0, 0.0, 40.0), 0.0)
	_place_room(PRIVATE_ROOM, "Radiology_Control_403", Vector3(18.0, 0.0, 44.0), PI)
	_place_room(PATIENT_ROOM, "Imaging_Prep_404", Vector3(26.0, 0.0, 44.0), PI)

	_add_wall_along_x("Diagnostics_LowerWall", 40.0, 10.0, 34.0, [
		Vector2(14.0, 18.0), Vector2(22.0, 26.0)
	], _wall_material)
	_add_wall_along_x("Diagnostics_UpperWall", 44.0, 10.0, 34.0, [
		Vector2(14.0, 18.0), Vector2(22.0, 26.0)
	], _wall_material)

	# Imaging room at the far end, connected through a wide opening.
	_build_department_room("ImagingSuite", Vector3(34.0, 0.0, 36.0), Vector2(12.0, 12.0), Vector2(40.0, 44.0))
	_place_prop(STRETCHER, "Imaging_Stretcher", Vector3(38.0, 0.0, 41.0), PI * 0.5)
	_place_prop(WHEELCHAIR, "Imaging_Wheelchair", Vector3(42.0, 0.0, 38.0), -0.5)
	_place_prop(IV_POLE, "Imaging_IVStand", Vector3(40.5, 0.0, 45.0), 0.0)
	_add_label("DIAGNOSTICS  /  X-RAY", Vector3(40.0, 2.4, 36.35), 0.0, 22)


func _build_department_room(room_name: String, corner: Vector3, size: Vector2, west_opening: Vector2) -> void:
	# corner is the lower-left (x,z) corner; the west wall has a door-sized opening.
	var center := Vector3(corner.x + size.x * 0.5, 0.0, corner.z + size.y * 0.5)
	_add_box(room_name + "_Floor", Vector3(center.x, -0.07, center.z), Vector3(size.x, 0.14, size.y), _floor_material, true)
	_add_box(room_name + "_Ceiling", Vector3(center.x, 3.05, center.z), Vector3(size.x, 0.16, size.y), _ceiling_material, false)
	_add_wall_along_z(room_name + "_WestWall", corner.x, corner.z, corner.z + size.y, [west_opening], _wall_material)
	_add_wall_along_z(room_name + "_EastWall", corner.x + size.x, corner.z, corner.z + size.y, [], _wall_material)
	_add_wall_along_x(room_name + "_SouthWall", corner.z, corner.x, corner.x + size.x, [], _wall_material)
	_add_wall_along_x(room_name + "_NorthWall", corner.z + size.y, corner.x, corner.x + size.x, [], _wall_material)


func _place_room(scene: PackedScene, room_name: String, room_position: Vector3, yaw: float) -> void:
	var room := scene.instantiate() as Node3D
	room.name = room_name
	room.position = room_position
	room.rotation.y = yaw
	_hospital.add_child(room)
	_add_room_collisions(room)

	# Every prefab room gets its own low-output fluorescent spill; the original fixture
	# meshes remain visible while the light keeps the bed and doorway readable.
	var room_light_z := -3.0
	if scene == PRIVATE_ROOM:
		room_light_z = -2.0
	var room_light := OmniLight3D.new()
	room_light.name = "Room_FluorescentLight"
	room_light.position = Vector3(2.0, 2.45, room_light_z)
	room_light.light_color = Color(0.72, 0.82, 0.72)
	room_light.light_energy = 0.52
	room_light.omni_range = 6.0
	room_light.shadow_enabled = false
	room.add_child(room_light)


func _add_room_collisions(root: Node) -> void:
	var pending: Array[Node] = [root]
	while not pending.is_empty():
		var current: Node = pending.pop_back()
		for child in current.get_children():
			pending.append(child)

		if not current is MeshInstance3D:
			continue
		var mesh_instance := current as MeshInstance3D
		if mesh_instance.mesh == null or mesh_instance.mesh.get_surface_count() == 0:
			continue

		var object_name := mesh_instance.name.to_lower()
		var should_collide := (
			object_name.contains("floor")
			or object_name.contains("wall_ward")
			or object_name.contains("wall_hall")
			or object_name.contains("bed_")
			or object_name.contains("bedsidecabinet")
			or object_name.contains("chairguest")
			or object_name.contains("stretcher")
			or object_name.contains("wheelchair")
		)
		# Door leaves remain walk-through; the Wall_Ward_Door frame itself keeps its
		# concave collision shape, so the opening stays passable but the surrounding wall does not.
		if not should_collide or object_name.begins_with("door_"):
			continue

		var shape: ConcavePolygonShape3D = mesh_instance.mesh.create_trimesh_shape()
		if shape == null:
			continue
		var body := StaticBody3D.new()
		body.name = "GeneratedCollision"
		body.collision_layer = 1
		body.collision_mask = 0
		mesh_instance.add_child(body)
		var collision := CollisionShape3D.new()
		collision.shape = shape
		body.add_child(collision)


func _add_hospital_dressing() -> void:
	# Small details are deliberately sparse: readable silhouettes, uncluttered navigation,
	# and the original PSX texture scale remain the focus.
	_place_prop(PIPE_RUN, "MainWard_CeilingPipe_A", Vector3(2.0, 2.78, 8.0), 0.0)
	_place_prop(PIPE_RUN, "MainWard_CeilingPipe_B", Vector3(2.0, 2.78, 24.0), 0.0)
	_place_prop(CEILING_DEBRIS, "MainWard_CeilingDamage", Vector3(3.35, 2.75, 12.0), 0.7)
	_place_prop(DIRT_DECAL, "MainWard_DirtPatch", Vector3(1.5, 0.025, 13.0), 0.3, 0.8)
	_place_prop(PAPER_DECAL, "MainWard_PaperScatter_A", Vector3(2.8, 0.025, 22.5), -0.2, 0.9)
	_place_prop(GRAFFITI_DECAL, "ServiceWing_Graffiti", Vector3(-23.88, 1.55, 26.0), PI * 0.5)
	_place_prop(EXIT_SIGN, "ServiceWing_ExitSign", Vector3(-1.85, 2.5, 26.0), PI * 0.5)
	_place_prop(POSTER, "Diagnostics_Poster", Vector3(10.08, 1.7, 42.0), -PI * 0.5)
	_place_prop(BIN, "Ward_BioBin_01", Vector3(3.2, 0.0, 30.5), 0.0)
	_place_prop(WHEELCHAIR, "Ward_Wheelchair_01", Vector3(1.0, 0.0, 31.0), PI * 0.5)
	_place_prop(IV_POLE, "Ward_IV_Stand_01", Vector3(2.8, 0.0, 31.5), 0.8)


func _add_lighting() -> void:
	# Fluorescent spill with a few warmer pools makes the long corridors readable without
	# washing out the deliberately low-resolution surfaces.
	for z in [2.0, 8.0, 14.0, 22.0, 30.0]:
		_add_omni_light("MainWard_Fluorescent", Vector3(2.0, 2.55, z), Color(0.72, 0.84, 0.78), 0.68, 6.5)
	for x in [8.0, 16.0, 24.0]:
		_add_omni_light("Treatment_Fluorescent", Vector3(x, 2.55, 18.0), Color(0.72, 0.83, 0.77), 0.58, 6.0)
	for x in [-20.0, -12.0, -4.0]:
		_add_omni_light("Service_Fluorescent", Vector3(x, 2.55, 26.0), Color(0.70, 0.79, 0.72), 0.54, 6.0)
	for x in [14.0, 22.0, 30.0]:
		_add_omni_light("Diagnostics_Fluorescent", Vector3(x, 2.55, 42.0), Color(0.76, 0.84, 0.79), 0.62, 6.0)

	_add_omni_light("Reception_WarmPool", Vector3(2.0, 2.7, 46.0), Color(0.93, 0.70, 0.47), 0.7, 8.0)
	_add_omni_light("Emergency_RedSpill", Vector3(28.5, 2.55, 18.0), Color(0.62, 0.12, 0.08), 0.38, 6.0)


func _add_omni_light(light_name: String, light_position: Vector3, color: Color, energy: float, range_value: float) -> void:
	var light := OmniLight3D.new()
	light.name = light_name
	light.position = light_position
	light.light_color = color
	light.light_energy = energy
	light.omni_range = range_value
	light.shadow_enabled = false
	_hospital.add_child(light)


func _add_prop_instance(scene: PackedScene, prop_name: String, prop_position: Vector3, yaw: float, scale_factor: float) -> Node3D:
	var prop := scene.instantiate() as Node3D
	prop.name = prop_name
	prop.position = prop_position
	prop.rotation.y = yaw
	prop.scale = Vector3.ONE * scale_factor
	_hospital.add_child(prop)
	return prop


func _place_prop(scene: PackedScene, prop_name: String, prop_position: Vector3, yaw: float = 0.0, scale_factor: float = 1.0) -> void:
	_add_prop_instance(scene, prop_name, prop_position, yaw, scale_factor)


func _add_box(box_name: String, box_position: Vector3, box_size: Vector3, material: Material, with_collision: bool = true) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = box_name
	var box_mesh := BoxMesh.new()
	box_mesh.size = box_size
	mesh_instance.mesh = box_mesh
	mesh_instance.position = box_position
	mesh_instance.material_override = material
	_hospital.add_child(mesh_instance)

	if not with_collision:
		return
	var body := StaticBody3D.new()
	body.name = box_name + "_Collision"
	body.position = box_position
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box_size
	collision.shape = shape
	body.add_child(collision)
	_hospital.add_child(body)


func _add_wall_along_z(wall_name: String, x: float, z_start: float, z_end: float, openings: Array, material: Material) -> void:
	var cursor := z_start
	for opening: Vector2 in openings:
		var open_start := clampf(opening.x, z_start, z_end)
		var open_end := clampf(opening.y, z_start, z_end)
		if open_start > cursor + 0.01:
			var segment_length := open_start - cursor
			_add_box(wall_name + "_Segment", Vector3(x, 1.5, (cursor + open_start) * 0.5), Vector3(0.16, 3.0, segment_length), material, true)
		cursor = maxf(cursor, open_end)
	if cursor < z_end - 0.01:
		var segment_length := z_end - cursor
		_add_box(wall_name + "_Segment", Vector3(x, 1.5, (cursor + z_end) * 0.5), Vector3(0.16, 3.0, segment_length), material, true)


func _add_wall_along_x(wall_name: String, z: float, x_start: float, x_end: float, openings: Array, material: Material) -> void:
	var cursor := x_start
	for opening: Vector2 in openings:
		var open_start := clampf(opening.x, x_start, x_end)
		var open_end := clampf(opening.y, x_start, x_end)
		if open_start > cursor + 0.01:
			var segment_length := open_start - cursor
			_add_box(wall_name + "_Segment", Vector3((cursor + open_start) * 0.5, 1.5, z), Vector3(segment_length, 3.0, 0.16), material, true)
		cursor = maxf(cursor, open_end)
	if cursor < x_end - 0.01:
		var segment_length := x_end - cursor
		_add_box(wall_name + "_Segment", Vector3((cursor + x_end) * 0.5, 1.5, z), Vector3(segment_length, 3.0, 0.16), material, true)


func _add_label(label_text: String, label_position: Vector3, yaw: float, size: int) -> void:
	var label := Label3D.new()
	label.name = label_text.replace(" ", "_").replace("/", "_")
	label.text = label_text
	label.position = label_position
	label.rotation.y = yaw
	label.font_size = size
	label.pixel_size = 0.006
	label.modulate = Color(0.76, 0.82, 0.73)
	label.outline_size = 4
	label.outline_modulate = Color(0.025, 0.035, 0.03)
	_hospital.add_child(label)
