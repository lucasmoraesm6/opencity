extends CanvasLayer
## Touch interface for PROJECT HORIZON. Desktop controls remain available.

const ACTIONS := {
	"UP": "mobile_forward",
	"DOWN": "mobile_reverse",
	"LEFT": "mobile_left",
	"RIGHT": "mobile_right",
	"BOOST": "mobile_boost",
	"BRAKE": "mobile_brake",
	"ENTER": "mobile_interact",
	"JUMP": "mobile_jump"
}

var _touch_enabled := false

func _ready() -> void:
	_touch_enabled = OS.has_feature("mobile") or "--mobile-ui" in OS.get_cmdline_user_args()
	if not _touch_enabled:
		return
	layer = 20
	_build_button("▲", "UP", Vector2(0.045, 0.70), Vector2(66, 66))
	_build_button("▼", "DOWN", Vector2(0.045, 0.86), Vector2(66, 66))
	_build_button("◀", "LEFT", Vector2(0.005, 0.86), Vector2(66, 66))
	_build_button("▶", "RIGHT", Vector2(0.085, 0.86), Vector2(66, 66))
	_build_button("NITRO", "BOOST", Vector2(0.86, 0.72), Vector2(104, 58))
	_build_button("FREIO", "BRAKE", Vector2(0.86, 0.86), Vector2(104, 58))
	_build_button("ENTRAR", "ENTER", Vector2(0.72, 0.86), Vector2(100, 58))
	_build_button("PULAR", "JUMP", Vector2(0.72, 0.72), Vector2(100, 58))

func _build_button(caption: String, key: String, anchor: Vector2, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.anchor_left = anchor.x
	button.anchor_top = anchor.y
	button.anchor_right = anchor.x
	button.anchor_bottom = anchor.y
	button.offset_left = 0
	button.offset_top = 0
	button.offset_right = button_size.x
	button.offset_bottom = button_size.y
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.055, 0.075, 0.12, 0.78)
	normal.border_color = Color(0.42, 0.68, 1.0, 0.95)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(14)
	normal.content_margin_left = 5
	normal.content_margin_right = 5
	button.add_theme_stylebox_override("normal", normal)
	var pressed := normal.duplicate()
	pressed.bg_color = Color(0.12, 0.35, 0.62, 0.95)
	button.add_theme_stylebox_override("pressed", pressed)
	var action: String = ACTIONS[key]
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	button.tree_exiting.connect(func(): Input.action_release(action))
	add_child(button)

func _input(event: InputEvent) -> void:
	if not _touch_enabled:
		return
	if event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.48:
		var viewport_size := get_viewport().get_visible_rect().size
		var camera := get_viewport().get_camera_3d()
		if camera != null and "yaw" in camera:
			camera.yaw -= event.relative.x * 0.004
			camera._pitch = clampf(camera._pitch - event.relative.y * 0.004, camera.min_pitch, camera.max_pitch)
