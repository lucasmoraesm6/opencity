extends CanvasLayer
## Mobile Battle Royale touch controls. Drag the right side to look; hold FIRE to shoot.

const ACTIONS := {
	"UP": "mobile_forward", "DOWN": "mobile_reverse",
	"LEFT": "mobile_left", "RIGHT": "mobile_right",
	"RUN": "mobile_boost", "JUMP": "mobile_jump",
	"FIRE": "mobile_fire", "AIM": "mobile_aim",
	"ENTER": "mobile_interact"
}
var _touch_enabled := false

func _ready() -> void:
	_touch_enabled = OS.has_feature("mobile") or "--mobile-ui" in OS.get_cmdline_user_args()
	if not _touch_enabled:
		return
	layer = 20
	_build_button("▲", "UP", Vector2(0.045, 0.69), Vector2(58, 58))
	_build_button("▼", "DOWN", Vector2(0.045, 0.85), Vector2(58, 58))
	_build_button("◀", "LEFT", Vector2(0.005, 0.85), Vector2(58, 58))
	_build_button("▶", "RIGHT", Vector2(0.085, 0.85), Vector2(58, 58))
	_build_button("CORRER", "RUN", Vector2(0.15, 0.87), Vector2(86, 48))
	_build_button("PULAR", "JUMP", Vector2(0.78, 0.83), Vector2(82, 52))
	_build_button("MIRAR", "AIM", Vector2(0.78, 0.69), Vector2(82, 52))
	_build_button("ATIRAR", "FIRE", Vector2(0.88, 0.80), Vector2(92, 64))
	_build_button("ENTRAR", "ENTER", Vector2(0.67, 0.88), Vector2(82, 48))

func _build_button(caption: String, key: String, anchor: Vector2, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.anchor_left = anchor.x
	button.anchor_top = anchor.y
	button.anchor_right = anchor.x
	button.anchor_bottom = anchor.y
	button.offset_right = button_size.x
	button.offset_bottom = button_size.y
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.035, 0.055, 0.085, 0.78)
	normal.border_color = Color(0.35, 0.68, 0.92, 0.9)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(16)
	button.add_theme_stylebox_override("normal", normal)
	var pressed := normal.duplicate()
	pressed.bg_color = Color(0.12, 0.38, 0.58, 0.96)
	button.add_theme_stylebox_override("pressed", pressed)
	var action: String = ACTIONS[key]
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	button.tree_exiting.connect(func(): Input.action_release(action))
	add_child(button)

func _input(event: InputEvent) -> void:
	if not _touch_enabled:
		return
	if event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.43:
		var camera := get_viewport().get_camera_3d()
		if camera != null and "yaw" in camera:
			camera.yaw -= event.relative.x * 0.0032
			camera._pitch = clampf(camera._pitch - event.relative.y * 0.0032, camera.min_pitch, camera.max_pitch)
