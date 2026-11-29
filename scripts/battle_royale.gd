extends Node3D
## Offline Battle Royale match director: bots, shrinking safe zone and survival loop.

const Bot := preload("res://scripts/br_bot.gd")
const START_RADIUS := 145.0
const END_RADIUS := 18.0
const MATCH_DURATION := 300.0
var elapsed := 0.0
var zone_radius := START_RADIUS
var _player: Node3D
var _zone_damage_timer := 0.0

func _ready() -> void:
	add_to_group("battle_royale")
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_spawn_bots(14)

func _process(delta: float) -> void:
	elapsed = minf(elapsed + delta, MATCH_DURATION)
	var progress := clampf(elapsed / MATCH_DURATION, 0.0, 1.0)
	zone_radius = lerpf(START_RADIUS, END_RADIUS, progress)
	_zone_damage_timer -= delta
	if _player != null and float(_player.get("health")) > 0.0:
		var flat := Vector2(_player.global_position.x, _player.global_position.z)
		if flat.length() > zone_radius and _zone_damage_timer <= 0.0:
			_zone_damage_timer = 1.0
			_player.call("take_damage", 5.0)
		if _player.global_position.y < -10.0:
			_player.call("take_damage", 100.0)

func _spawn_bots(amount: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in amount:
		var bot := Bot.new()
		add_child(bot)
		var angle := TAU * float(i) / float(amount) + rng.randf_range(-0.35, 0.35)
		var radius := rng.randf_range(35.0, 112.0)
		bot.global_position = Vector3(cos(angle) * radius, 0.2, sin(angle) * radius)

func get_alive_count() -> int:
	return get_tree().get_nodes_in_group("br_enemy").size() + (1 if _player != null and float(_player.get("health")) > 0.0 else 0)

func get_zone_time() -> int:
	return maxi(0, int(MATCH_DURATION - elapsed))
