class_name Player extends CharacterBody3D

# Existing Noroi movement/weapon systems are retained; only the control model changes.
const SPEED: float = 1.3
const SPRINTSPEED: float = 2.7
const JUMP_VELOCITY: float = 3.0
const QUICK_TURN_TIME: float = 0.4

@export var third_person_camera_enabled: bool = true
@export_range(0.0005, 0.01, 0.0001) var mouse_sensitivity: float = 0.0025
@export_range(1.5, 6.0, 0.1) var camera_distance: float = 3.2
@export_range(0.0, 1.0, 0.05) var camera_shoulder_offset: float = 0.45
@export_range(0.0, 1.0, 0.05) var camera_height: float = 1.45

@onready var animation_tree: AnimationTree = $heather/AnimationTree
@onready var pistol: Node3D = $heather/Armature/Skeleton3D/BoneAttachment3D/pistol
@onready var ray_cast_3d: RayCast3D = $heather/Armature/Skeleton3D/BoneAttachment3D/pistol/Cylinder_Material_0/RayCast3D
@onready var bullet_timer: Timer = $bullet_timer
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var allmons: Node3D = get_node_or_null("../allmons")
@onready var marker_3d: Marker3D = $heather/Armature/Skeleton3D/BoneAttachment3D/pistol/Marker3D
@onready var camera_pivot: Node3D = get_node_or_null("CameraPivot")
@onready var spring_arm: SpringArm3D = get_node_or_null("CameraPivot/SpringArm3D")
@onready var player_camera: Camera3D = get_node_or_null("CameraPivot/SpringArm3D/Camera3D")

var animation_state_machine_playback: AnimationNodeStateMachinePlayback
var running: bool = false
var is_dont_move: bool = false
var knockback: Vector3 = Vector3.ZERO
var is_aiming: bool = false
var fired: bool = false
var can_fire: bool = true
var is_quick_turning: bool = false
var camera_yaw: float = 0.0
var camera_pitch: float = deg_to_rad(-8.0)
var nearestEnemy: CharacterBody3D
var nearestEnemy_distance: float = INF
var allreadyfix: bool = false
var health: int = 3

const BLOOD_EFFECT: PackedScene = preload("res://Maps/scenes/blood.tscn")
const DEATH_SCREEN: PackedScene = preload("res://Maps/death_screen.tscn")
const MUZZLE: PackedScene = preload("uid://dp5triedcn6i5")

enum State {
	IDLE,
	WALKING,
	WALK_BACKWARD,
	RUNNING,
	AIMING
}
var current_state: State = State.IDLE


func _ready() -> void:
	animation_state_machine_playback = animation_tree.get("parameters/playback")
	animation_tree.active = true

	if camera_pivot != null:
		camera_yaw = rotation.y
		camera_pivot.position = Vector3(camera_shoulder_offset, camera_height, 0.0)
		_apply_camera_rotation()
	if spring_arm != null:
		spring_arm.spring_length = camera_distance
	if player_camera != null:
		player_camera.current = true

	ray_cast_3d.enabled = false
	pistol.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		return

	if event is InputEventMouseMotion and third_person_camera_enabled and camera_pivot != null:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			camera_yaw -= event.relative.x * mouse_sensitivity
			camera_pitch -= event.relative.y * mouse_sensitivity
			camera_pitch = clamp(camera_pitch, deg_to_rad(-45.0), deg_to_rad(30.0))
			_apply_camera_rotation()

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		elif event.keycode == KEY_Q and not is_quick_turning and not is_dont_move:
			_start_quick_turn()


func start_shake() -> void:
	if camera_pivot == null:
		return
	var original_position: Vector3 = camera_pivot.position
	var tween: Tween = create_tween()
	for index in range(5):
		tween.tween_property(camera_pivot, "position", original_position + Vector3(randf_range(-0.035, 0.035), randf_range(-0.025, 0.025), 0.0), 0.045)
	tween.tween_property(camera_pivot, "position", original_position, 0.08)


func _apply_camera_rotation() -> void:
	if camera_pivot != null:
		camera_pivot.global_rotation = Vector3(camera_pitch, camera_yaw, 0.0)


func _start_quick_turn() -> void:
	is_quick_turning = true
	var target_y_rotation: float = rotation.y + PI
	var tween: Tween = create_tween()
	tween.tween_property(self, "rotation:y", target_y_rotation, QUICK_TURN_TIME)
	tween.finished.connect(func() -> void:
		is_quick_turning = false
		camera_yaw = rotation.y
		_apply_camera_rotation()
	)


func _get_camera_relative_direction(input_vector: Vector2) -> Vector3:
	var forward_direction := Vector3(-sin(camera_yaw), 0.0, -cos(camera_yaw))
	var right_direction := Vector3(cos(camera_yaw), 0.0, -sin(camera_yaw))
	var direction: Vector3 = right_direction * input_vector.x + forward_direction * -input_vector.y
	return direction.normalized() if direction.length_squared() > 0.001 else Vector3.ZERO


func _update_movement(delta: float) -> void:
	var input_vector := Vector2(
		Input.get_axis("turn_left", "turn_right"),
		Input.get_axis("forward", "backward")
	)
	var direction: Vector3 = _get_camera_relative_direction(input_vector)

	fired = false
	is_aiming = Input.is_action_pressed("aim")

	if is_aiming:
		current_state = State.AIMING
		if not allreadyfix:
			calnearst_enemy()
			camera_yaw = rotation.y
			_apply_camera_rotation()
			allreadyfix = true
	elif direction == Vector3.ZERO or is_dont_move:
		current_state = State.IDLE
	elif input_vector.y > 0.1:
		current_state = State.WALK_BACKWARD
	elif Input.is_action_pressed("Sprint"):
		current_state = State.RUNNING
	else:
		current_state = State.WALKING

	if Input.is_action_just_pressed("fire") and current_state == State.AIMING and can_fire:
		can_fire = false
		fired = true
		var muzzle: Node3D = MUZZLE.instantiate() as Node3D
		marker_3d.get_parent().add_child(muzzle)
		muzzle.global_position = marker_3d.global_position
		audio_stream_player.play()
		bullet_timer.start()

	match current_state:
		State.IDLE:
			check_correct_anim("idle")
			velocity.x = move_toward(velocity.x, 0.0, SPEED * 8.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, SPEED * 8.0 * delta)
		State.WALKING, State.WALK_BACKWARD:
			check_correct_anim("walk")
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
			_face_direction(direction, delta)
		State.RUNNING:
			check_correct_anim("run")
			velocity.x = direction.x * SPRINTSPEED
			velocity.z = direction.z * SPRINTSPEED
			_face_direction(direction, delta)
		State.AIMING:
			pistol.visible = true
			check_correct_anim("aim")
			velocity.x = 0.0
			velocity.z = 0.0
			ray_cast_3d.enabled = true
			_face_yaw(camera_yaw, delta)
			if allmons != null and not allmons.get_children().is_empty():
				aim_assist(delta)
				camera_yaw = rotation.y
				_apply_camera_rotation()

	if not is_aiming:
		pistol.visible = false
		ray_cast_3d.enabled = false
		allreadyfix = false

	if ray_cast_3d.enabled and fired:
		ray_cast_3d.force_raycast_update()
	if ray_cast_3d.enabled and ray_cast_3d.is_colliding() and fired:
		var collider: Object = ray_cast_3d.get_collider()
		if collider != null and collider.has_method("do_damage"):
			collider.do_damage(35)
			if not collider.get("died_after_crawl"):
				var blood: Node3D = BLOOD_EFFECT.instantiate() as Node3D
				get_tree().current_scene.add_child(blood)
				blood.global_position = ray_cast_3d.get_collision_point()
				blood.rotation = rotation
				blood.get_node("GPUParticles3D").emitting = true


func _face_direction(direction: Vector3, delta: float) -> void:
	if direction == Vector3.ZERO:
		return
	var target_yaw: float = atan2(-direction.x, -direction.z)
	_face_yaw(target_yaw, delta)


func _face_yaw(target_yaw: float, delta: float) -> void:
	rotation.y = lerp_angle(rotation.y, target_yaw, minf(12.0 * delta, 1.0))


func check_correct_anim(anim: String) -> void:
	if animation_state_machine_playback.get_current_node() != anim:
		animation_state_machine_playback.travel(anim)


func _physics_process(delta: float) -> void:
	if is_dont_move:
		pistol.visible = false
		ray_cast_3d.enabled = false
		current_state = State.IDLE
		if animation_state_machine_playback.get_current_node() != "push":
			check_correct_anim("idle")
		velocity = Vector3.ZERO
		move_and_slide()
		return

	if is_quick_turning:
		velocity.x = 0.0
		velocity.z = 0.0
	else:
		_update_movement(delta)

	velocity += knockback
	knockback *= 0.91
	if knockback.length() < 0.05:
		knockback = Vector3.ZERO

	if not is_on_floor():
		velocity += get_gravity() * delta

	move_and_slide()


func _on_bullet_timer_timeout() -> void:
	can_fire = true


func calnearst_enemy() -> void:
	nearestEnemy_distance = INF
	nearestEnemy = null
	if allmons == null:
		return
	for enemy: CharacterBody3D in allmons.get_children():
		var new_distance: float = global_position.distance_to(enemy.global_position)
		if new_distance < nearestEnemy_distance:
			nearestEnemy_distance = new_distance
			nearestEnemy = enemy
	if nearestEnemy != null:
		look_at(Vector3(nearestEnemy.global_position.x, global_position.y, nearestEnemy.global_position.z), Vector3.UP)


func aim_assist(delta: float) -> void:
	var horizontal_input: float = Input.get_axis("turn_left", "turn_right")
	if absf(horizontal_input) > 0.05:
		return

	var best_enemy: CharacterBody3D
	var best_score: float = INF
	for enemy: CharacterBody3D in allmons.get_children():
		var target_pos: Vector3 = enemy.global_position
		target_pos.y = global_position.y
		var direction: Vector3 = (target_pos - global_position).normalized()
		var target_angle: float = atan2(-direction.x, -direction.z)
		var angle_difference: float = wrapf(target_angle - rotation.y, -PI, PI)
		var distance: float = global_position.distance_to(enemy.global_position)
		var score: float = absf(angle_difference) + distance * 0.02
		if score < best_score:
			best_score = score
			best_enemy = enemy

	if best_enemy != null:
		var target_pos: Vector3 = best_enemy.global_position
		target_pos.y = global_position.y
		var direction: Vector3 = (target_pos - global_position).normalized()
		var target_angle: float = atan2(-direction.x, -direction.z)
		var angle_difference: float = wrapf(target_angle - rotation.y, -PI, PI)
		if absf(angle_difference) < deg_to_rad(60.0):
			rotation.y += angle_difference * 5.0 * delta


func take_damage() -> void:
	health -= 1
	if health <= 0:
		Engine.time_scale = 0.3
		await get_tree().create_timer(0.7, true).timeout
		Engine.time_scale = 1.0
		get_tree().change_scene_to_packed(DEATH_SCREEN)
	else:
		await get_tree().create_timer(0.8, true).timeout
		check_correct_anim("push")
