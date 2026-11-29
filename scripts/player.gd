extends CharacterBody3D
## Mobile-first third-person Battle Royale player controller.

@export var walk_speed := 5.2
@export var run_speed := 8.0
@export var jump_velocity := 5.2
@export var acceleration := 18.0
@export var turn_speed := 14.0
@export var max_health := 100.0
@export var fire_rate := 0.22
@export var weapon_damage := 28.0
@export var weapon_range := 125.0

var health := 100.0
var ammo := 30
var reserve_ammo := 120
var running := false
var _fire_timer := 0.0
var _punch_cooldown := 0.0
@onready var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 14.0)
@onready var _anim: AnimationPlayer = $Model/AnimationPlayer
const LOOPED_ANIMS := ["Idle", "Walk", "Jog_Fwd", "Sprint"]

func _ready() -> void:
	add_to_group("player")
	health = max_health
	for name in LOOPED_ANIMS:
		var anim := _anim.get_animation(name)
		if anim:
			anim.loop_mode = Animation.LOOP_LINEAR
	_anim.playback_default_blend_time = 0.2
	_anim.play("Idle")
	_dress()

func _dress() -> void:
	var mesh: MeshInstance3D = $Model.find_child("Mannequin", true, false)
	if mesh == null:
		return
	var main: StandardMaterial3D = mesh.mesh.surface_get_material(0).duplicate()
	main.albedo_color = Color(0.16, 0.22, 0.30)
	main.roughness = 0.82
	mesh.set_surface_override_material(0, main)
	var joints: StandardMaterial3D = mesh.mesh.surface_get_material(1).duplicate()
	joints.albedo_color = Color(0.07, 0.08, 0.10)
	joints.roughness = 0.9
	mesh.set_surface_override_material(1, joints)

func _physics_process(delta: float) -> void:
	_fire_timer = maxf(_fire_timer - delta, 0.0)
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_key_pressed(KEY_SPACE) or Input.is_action_just_pressed("mobile_jump"):
		velocity.y = jump_velocity
	var input := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or Input.is_action_pressed("mobile_forward"):
		input.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or Input.is_action_pressed("mobile_reverse"):
		input.y -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or Input.is_action_pressed("mobile_right"):
		input.x += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or Input.is_action_pressed("mobile_left"):
		input.x -= 1.0
	input = input.limit_length(1.0)
	running = Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("mobile_boost")
	var direction := _camera_relative(input)
	var speed := run_speed if running else walk_speed
	var target := direction * speed
	velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
	if direction.length_squared() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), turn_speed * delta)
	if Input.is_action_pressed("mobile_fire") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_F):
		_fire()
	_punch_cooldown = maxf(_punch_cooldown - delta, 0.0)
	move_and_slide()
	_update_animation()

func _fire() -> void:
	if _fire_timer > 0.0 or ammo <= 0 or health <= 0.0:
		return
	_fire_timer = fire_rate
	ammo -= 1
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var origin := camera.global_position
	var direction := -camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * weapon_range)
	query.exclude = [get_rid()]
	query.collision_mask = 2
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var target: Object = hit.get("collider")
		if target != null and target.has_method("take_damage"):
			target.take_damage(weapon_damage)

func take_damage(amount: float) -> void:
	health = maxf(health - amount, 0.0)
	if health <= 0.0:
		set_physics_process(false)
		visible = false

func add_ammo(amount: int) -> void:
	reserve_ammo += amount

func _update_animation() -> void:
	if not is_on_floor():
		if _anim.current_animation != "Jump":
			_anim.play("Jump", 0.15)
		return
	var target := "Idle"
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed > 0.35:
		target = "Sprint" if running else "Jog_Fwd"
	if _anim.current_animation != target:
		_anim.play(target, 0.18)

func _camera_relative(input: Vector2) -> Vector3:
	if input.is_zero_approx():
		return Vector3.ZERO
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return Vector3(input.x, 0.0, -input.y)
	var basis := Basis(Vector3.UP, cam.yaw) if "yaw" in cam else cam.global_transform.basis
	var forward := -basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := basis.x
	right.y = 0.0
	right = right.normalized()
	return (forward * input.y + right * input.x).normalized()

func get_speed_kmh() -> float:
	return Vector3(velocity.x, 0.0, velocity.z).length() * 3.6
