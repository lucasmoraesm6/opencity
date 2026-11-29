extends CharacterBody3D
## Lightweight enemy bot for the offline Battle Royale prototype.

@export var max_health := 100.0
@export var move_speed := 3.2
@export var attack_range := 24.0
@export var damage_per_shot := 7.0
var health := 100.0
var _attack_timer := 0.0
var _player: Node3D

func _ready() -> void:
	add_to_group("br_enemy")
	health = max_health
	collision_layer = 2
	collision_mask = 1
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	var mesh := MeshInstance3D.new()
	var body := CapsuleMesh.new()
	body.radius = 0.38
	body.height = 1.8
	mesh.mesh = body
	mesh.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.48, 0.12, 0.10)
	material.roughness = 0.78
	mesh.material_override = material
	add_child(mesh)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.44
	head.mesh = head_mesh
	head.position.y = 1.92
	head.material_override = material
	add_child(head)
	_player = get_tree().get_first_node_in_group("player") as CharacterBody3D

func _physics_process(delta: float) -> void:
	if _player == null or float(_player.get("health")) <= 0.0:
		return
	_attack_timer = maxf(_attack_timer - delta, 0.0)
	var offset := _player.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance > 2.8:
		var direction := offset.normalized()
		velocity.x = move_toward(velocity.x, direction.x * move_speed, 9.0 * delta)
		velocity.z = move_toward(velocity.z, direction.z * move_speed, 9.0 * delta)
		rotation.y = atan2(direction.x, direction.z)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
	if distance <= attack_range and _attack_timer <= 0.0:
		_attack_timer = 1.35
		_player.call("take_damage", damage_per_shot)
	if not is_on_floor():
		velocity.y -= 14.0 * delta
	move_and_slide()

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		queue_free()
