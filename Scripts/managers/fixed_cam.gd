extends Camera3D

@export var follow_player: bool = false
@export var look_speed: float = 4.0

var player: Player = null
var shake_strength: float = 0.13
var shake_time: float = 0.7
var shake_timer: float = 0.0
var original_camera_pos: Vector3


func _ready() -> void:
	original_camera_pos = position


func _physics_process(delta: float) -> void:
	if follow_player and player:
		var direction: Vector3 = (player.global_position + Vector3(0.0, 1.5, 0.0) - global_position).normalized()
		var target_basis: Basis = Basis.looking_at(direction, Vector3.UP)
		global_transform.basis = global_transform.basis.slerp(target_basis, look_speed * delta)

	if shake_timer > 0.0:
		shake_timer -= delta
		var strength: float = shake_strength * (shake_timer / shake_time)
		position = original_camera_pos + Vector3(
			randf_range(-shake_strength, strength),
			randf_range(-shake_strength, strength),
			0.0
		)
	else:
		position = original_camera_pos


func start_shake() -> void:
	shake_timer = shake_time


func _on_trigger_body_entered(body: Node3D) -> void:
	if body is Player:
		player = body
		# The new shoulder camera takes priority; fixed cameras remain in the project
		# and can be re-enabled by setting third_person_camera_enabled to false.
		if player.third_person_camera_enabled:
			return
		current = true
