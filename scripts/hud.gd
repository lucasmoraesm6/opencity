extends CanvasLayer
## Compact Battle Royale HUD.

@onready var _legacy_speed: Label = $Speed
@onready var _legacy_prompt: Label = $Prompt
@onready var _legacy_controls: Label = $Controls
var _game: Node
var _battle: Node
var _health: Label
var _ammo: Label
var _remaining: Label
var _zone: Label

func _ready() -> void:
	_game = get_tree().get_first_node_in_group("game")
	_battle = get_tree().get_first_node_in_group("battle_royale")
	_legacy_speed.hide()
	_legacy_prompt.hide()
	_legacy_controls.hide()
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var left := _panel(root, Vector2(0.025, 0.035), Vector2(240, 104))
	var v := VBoxContainer.new()
	left.add_child(v)
	v.add_child(_label("PROJECT HORIZON  /  BR", 15, Color(0.55, 0.82, 1.0)))
	_health = _label("VIDA 100", 23, Color(0.38, 1.0, 0.58))
	v.add_child(_health)
	var right := _panel(root, Vector2(0.80, 0.035), Vector2(205, 100))
	var rv := VBoxContainer.new()
	right.add_child(rv)
	_ammo = _label("30 / 120", 26, Color.WHITE)
	rv.add_child(_ammo)
	_remaining = _label("15 RESTANTES", 13, Color(1.0, 0.72, 0.35))
	rv.add_child(_remaining)
	var bottom := _panel(root, Vector2(0.5, 0.91), Vector2(330, 44), Vector2(-165, 0))
	_zone = _label("ZONA SEGURA", 13, Color.WHITE)
	_zone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom.add_child(_zone)

func _panel(parent: Control, anchor: Vector2, size: Vector2, offset := Vector2.ZERO) -> PanelContainer:
	var p := PanelContainer.new()
	p.anchor_left = anchor.x
	p.anchor_top = anchor.y
	p.anchor_right = anchor.x
	p.anchor_bottom = anchor.y
	p.offset_left = offset.x
	p.offset_top = offset.y
	p.offset_right = offset.x + size.x
	p.offset_bottom = offset.y + size.y
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.02, 0.04, 0.065, 0.86)
	style.border_color = Color(0.18, 0.52, 0.78, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	p.add_theme_stylebox_override("panel", style)
	parent.add_child(p)
	return p

func _label(value: String, size: int, colour: Color) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.add_theme_color_override("font_outline_color", Color(0.01, 0.02, 0.04, 0.9))
	l.add_theme_constant_override("outline_size", 2)
	return l

func _process(_delta: float) -> void:
	if _game == null:
		_game = get_tree().get_first_node_in_group("game")
	if _battle == null:
		_battle = get_tree().get_first_node_in_group("battle_royale")
	if _game == null or _game.player == null:
		return
	var p: Node = _game.player
	_health.text = "VIDA  %03d" % roundi(float(p.get("health")))
	_ammo.text = "%02d  /  %03d" % [int(p.get("ammo")), int(p.get("reserve_ammo"))]
	if _battle != null:
		_remaining.text = "%02d RESTANTES" % _battle.get_alive_count()
		var t: int = _battle.get_zone_time()
		_zone.text = "ZONA SEGURA  •  %02d:%02d" % [t / 60, t % 60]
