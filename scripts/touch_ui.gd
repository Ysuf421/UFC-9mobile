extends CanvasLayer

var fighter: CharacterBody3D
var stick_center := Vector2.ZERO
var stick_touch := -1
var stick_vector := Vector2.ZERO
var stick_radius := 78.0
var stick_base: ColorRect
var stick_knob: ColorRect

func _ready() -> void:
	_build_stick()
	_build_action_buttons()
	set_process(true)

func _process(_delta: float) -> void:
	if is_instance_valid(fighter):
		Input.action_release("move_left")
		Input.action_release("move_right")
		Input.action_release("move_forward")
		Input.action_release("move_back")
		if stick_vector.x < -0.12: Input.action_press("move_left", -stick_vector.x)
		if stick_vector.x > 0.12: Input.action_press("move_right", stick_vector.x)
		if stick_vector.y < -0.12: Input.action_press("move_forward", -stick_vector.y)
		if stick_vector.y > 0.12: Input.action_press("move_back", stick_vector.y)

func _build_stick() -> void:
	stick_base = ColorRect.new()
	stick_base.color = Color(0.12, 0.13, 0.18, 0.62)
	stick_base.size = Vector2(156, 156)
	stick_base.position = Vector2(38, -194)
	stick_base.anchor_top = 1.0
	stick_base.anchor_bottom = 1.0
	stick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stick_base)
	stick_knob = ColorRect.new()
	stick_knob.color = Color(0.7, 0.72, 0.8, 0.8)
	stick_knob.size = Vector2(62, 62)
	stick_knob.position = Vector2(47, 47)
	stick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick_base.add_child(stick_knob)

func _build_action_buttons() -> void:
	_add_button("JAB", "jab", Vector2(-228, -178), Color(0.12, 0.42, 0.95))
	_add_button("CROSS", "cross", Vector2(-122, -238), Color(0.15, 0.32, 0.78))
	_add_button("HOOK", "hook", Vector2(-122, -118), Color(0.45, 0.2, 0.75))
	_add_button("KICK", "low_kick", Vector2(-18, -178), Color(0.75, 0.28, 0.12))
	_add_button("BLOCK", "block", Vector2(-18, -72), Color(0.18, 0.48, 0.32), true)

func _add_button(caption: String, action: String, offset: Vector2, tint: Color, hold := false) -> void:
	var button := Button.new()
	button.text = caption
	button.size = Vector2(94, 82)
	button.position = offset
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = tint.darkened(0.2)
	style.bg_color.a = 0.88
	style.corner_radius_top_left = 22
	style.corner_radius_top_right = 22
	style.corner_radius_bottom_left = 22
	style.corner_radius_bottom_right = 22
	button.add_theme_stylebox_override("normal", style)
	var pressed_style := style.duplicate()
	pressed_style.bg_color = tint.lightened(0.15)
	button.add_theme_stylebox_override("pressed", pressed_style)
	add_child(button)
	if hold:
		button.button_down.connect(func(): Input.action_press(action))
		button.button_up.connect(func(): Input.action_release(action))
	else:
		button.pressed.connect(func(): Input.action_press(action); Input.action_release(action))

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var screen_size := get_viewport().get_visible_rect().size
		if event.pressed and event.position.x < screen_size.x * 0.48 and stick_touch == -1:
			stick_touch = event.index
			_update_stick(event.position)
		elif not event.pressed and event.index == stick_touch:
			stick_touch = -1
			stick_vector = Vector2.ZERO
			stick_knob.position = Vector2(47, 47)
	elif event is InputEventScreenDrag and event.index == stick_touch:
		_update_stick(event.position)

func _update_stick(screen_pos: Vector2) -> void:
	var center := Vector2(116, get_viewport().get_visible_rect().size.y - 116)
	var delta := screen_pos - center
	stick_vector = delta.limit_length(stick_radius) / stick_radius
	stick_knob.position = Vector2(47, 47) + stick_vector * 46.0
