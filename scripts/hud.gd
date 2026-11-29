extends CanvasLayer
## Compact, adaptive PROJECT HORIZON driving HUD.

@onready var _legacy_speed: Label = $Speed
@onready var _legacy_prompt: Label = $Prompt
@onready var _legacy_controls: Label = $Controls

var _game: Node
var _speed_value: Label
var _mode_value: Label
var _prompt_value: Label
var _speed_bar: ProgressBar

func _ready() -> void:
	_game = get_tree().get_first_node_in_group("game")
	_legacy_speed.hide()
	_legacy_prompt.hide()
	_legacy_controls.hide()
	_build_hud()

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var brand := _make_panel(root, Vector2(0.025, 0.035), Vector2(270, 72), Vector2.ZERO)
	var brand_box := VBoxContainer.new()
	brand_box.add_theme_constant_override("separation", 0)
	brand.add_child(brand_box)
	var title := _make_label("PROJECT HORIZON", 19, Color(0.92, 0.96, 1.0), true)
	brand_box.add_child(title)
	brand_box.add_child(_make_label("OPEN WORLD  /  FREE ROAM", 10, Color(0.50, 0.72, 0.96)))

	var speed_panel := _make_panel(root, Vector2(0.79, 0.035), Vector2(238, 112), Vector2.ZERO)
	var speed_box := VBoxContainer.new()
	speed_box.add_theme_constant_override("separation", 1)
	speed_panel.add_child(speed_box)
	speed_box.add_child(_make_label("VELOCIDADE", 10, Color(0.56, 0.72, 0.90), true))
	_speed_value = _make_label("000", 36, Color.WHITE, true)
	speed_box.add_child(_speed_value)
	_mode_value = _make_label("EXPLORAÇÃO", 10, Color(0.55, 0.82, 1.0))
	speed_box.add_child(_mode_value)
	_speed_bar = ProgressBar.new()
	_speed_bar.custom_minimum_size = Vector2(0, 7)
	_speed_bar.max_value = 265.0
	_speed_bar.show_percentage = false
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.12, 0.16, 0.22, 0.95)
	bar_bg.set_corner_radius_all(5)
	_speed_bar.add_theme_stylebox_override("background", bar_bg)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.22, 0.66, 1.0, 1.0)
	bar_fill.set_corner_radius_all(5)
	_speed_bar.add_theme_stylebox_override("fill", bar_fill)
	speed_box.add_child(_speed_bar)

	var prompt_panel := _make_panel(root, Vector2(0.5, 0.91), Vector2(420, 46), Vector2(-210, 0))
	_prompt_value = _make_label("EXPLORE A CIDADE", 12, Color(0.88, 0.94, 1.0), true)
	_prompt_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_panel.add_child(_prompt_value)

func _make_panel(parent: Control, anchor: Vector2, panel_size: Vector2, offset: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.anchor_left = anchor.x
	panel.anchor_top = anchor.y
	panel.anchor_right = anchor.x
	panel.anchor_bottom = anchor.y
	panel.offset_left = offset.x
	panel.offset_top = offset.y
	panel.offset_right = offset.x + panel_size.x
	panel.offset_bottom = offset.y + panel_size.y
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.045, 0.075, 0.82)
	style.border_color = Color(0.20, 0.48, 0.72, 0.82)
	style.set_border_width_all(1)
	style.set_corner_radius_all(11)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

func _make_label(value: String, font_size: int, colour: Color, bold := false) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	if bold:
		label.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.9))
		label.add_theme_constant_override("outline_size", 2)
	return label

func _process(_delta: float) -> void:
	if _game == null:
		_game = get_tree().get_first_node_in_group("game")
		return
	var active: Node = _game.get_active()
	if active == null:
		return
	var speed := active.get_speed_kmh()
	_speed_bar.value = clampf(speed, 0.0, 265.0)
	if _game.driving != null:
		_speed_value.text = "%03d" % roundi(speed)
		_mode_value.text = "NITRO ATIVO" if active.boosting else "DIREÇÃO  /  KM/H"
		_prompt_value.text = "E  •  SAIR DO VEÍCULO"
	else:
		_speed_value.text = "A PÉ"
		_mode_value.text = "EXPLORAÇÃO"
		_prompt_value.text = "APROXIME-SE DE UM VEÍCULO PARA DIRIGIR" if _game.nearest_vehicle() != null else "EXPLORE A CIDADE"
