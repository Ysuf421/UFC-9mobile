extends Node3D

const FighterScript = preload("res://scripts/fighter.gd")
const TouchUIScript = preload("res://scripts/touch_ui.gd")

var player: CharacterBody3D
var opponent: CharacterBody3D
var camera: Camera3D
var hud: CanvasLayer
var status_label: Label
var arena_root: Node3D
var menu_layer: CanvasLayer
var touch_ui: CanvasLayer
var menu_root: Control
var selection_root: Control
var intro_label: Label
var player_roster_index := 0
var opponent_roster_index := 1
var fight_started := false
var intro_active := false
var intro_clock := 0.0
const ROSTER := [
	{"name": "ALEX VOLKOV", "style": "WELL-ROUNDED", "striking": 84, "wrestling": 79, "stamina": 86},
	{"name": "MARCUS REED", "style": "POWER STRIKER", "striking": 91, "wrestling": 68, "stamina": 78},
	{"name": "DIEGO SANTOS", "style": "SUBMISSION", "striking": 75, "wrestling": 90, "stamina": 83},
	{"name": "KAI MORI", "style": "SPEED FIGHTER", "striking": 82, "wrestling": 77, "stamina": 92}
]

func _ready() -> void:
	_build_camera()
	arena_root = Node3D.new()
	arena_root.name = "OctagonArena"
	add_child(arena_root)
	_build_arena()
	_spawn_fighters()
	arena_root.visible = false
	_build_hud()
	hud.visible = false
	_build_main_menu()

func _process(_delta: float) -> void:
	if fight_started and is_instance_valid(player) and is_instance_valid(opponent):
		var focus := (player.global_position + opponent.global_position) * 0.5
		camera.global_position = focus + Vector3(0, 5.0, 8.2)
		camera.look_at(focus + Vector3(0, 0.9, 0), Vector3.UP)
		status_label.text = "BLUE  %03d HP     %03d STAMINA                         RED  %03d HP     %03d STAMINA" % [
			int(player.hp), int(player.stamina), int(opponent.hp), int(opponent.stamina)
		]

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 48.0
	camera.position = Vector3(0, 6.0, 10.0)
	add_child(camera)

func _spawn_fighters() -> void:
	player = _spawn_fighter("BLUE CORNER", Vector3(-1.35, 0.0, 0.0), Color(0.08, 0.32, 0.82), true)
	opponent = _spawn_fighter("RED CORNER", Vector3(1.35, 0.0, 0.0), Color(0.78, 0.09, 0.12), false)
	player.opponent = opponent
	opponent.opponent = player

func _spawn_fighter(label: String, pos: Vector3, tint: Color, is_player: bool) -> CharacterBody3D:
	var fighter := CharacterBody3D.new()
	fighter.set_script(FighterScript)
	fighter.fighter_name = label
	fighter.is_player = is_player
	fighter.position = pos
	arena_root.add_child(fighter)
	fighter.call("setup_visual", tint)
	return fighter

func _build_arena() -> void:
	var floor_mesh := CylinderMesh.new()
	floor_mesh.top_radius = 5.65
	floor_mesh.bottom_radius = 5.65
	floor_mesh.height = 0.22
	floor_mesh.radial_segments = 8
	var floor := MeshInstance3D.new()
	floor.mesh = floor_mesh
	floor.position.y = -0.12
	floor.material_override = _mat(Color(0.12, 0.14, 0.18), 0.92)
	arena_root.add_child(floor)

	var canvas_mesh := CylinderMesh.new()
	canvas_mesh.top_radius = 5.48
	canvas_mesh.bottom_radius = 5.48
	canvas_mesh.height = 0.025
	canvas_mesh.radial_segments = 8
	var canvas := MeshInstance3D.new()
	canvas.mesh = canvas_mesh
	canvas.position.y = 0.005
	canvas.material_override = _mat(Color(0.82, 0.83, 0.84), 0.98)
	arena_root.add_child(canvas)

	var center_mark := MeshInstance3D.new()
	var mark_mesh := CylinderMesh.new()
	mark_mesh.top_radius = 1.28
	mark_mesh.bottom_radius = 1.28
	mark_mesh.height = 0.012
	mark_mesh.radial_segments = 8
	center_mark.mesh = mark_mesh
	center_mark.position.y = 0.025
	center_mark.material_override = _mat(Color(0.08, 0.1, 0.14))
	arena_root.add_child(center_mark)

	var outer_base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 5.9
	base_mesh.bottom_radius = 5.9
	base_mesh.height = 0.35
	base_mesh.radial_segments = 8
	outer_base.mesh = base_mesh
	outer_base.position.y = -0.32
	outer_base.material_override = _mat(Color(0.025, 0.03, 0.045))
	arena_root.add_child(outer_base)

	_build_fence()
	_build_crowd()
	_build_stadium_lights()

	var logo := Label3D.new()
	logo.text = "UFC  •  FIGHT NIGHT"
	logo.font_size = 52
	logo.pixel_size = 0.006
	logo.modulate = Color(0.72, 0.08, 0.1, 0.8)
	logo.position = Vector3(0, 0.045, -2.35)
	logo.rotation_degrees.x = -90
	arena_root.add_child(logo)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-58, -28, 0)
	light.light_energy = 1.15
	light.shadow_enabled = true
	arena_root.add_child(light)

	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.012, 0.016, 0.028)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.42, 0.46, 0.58)
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = environment
	arena_root.add_child(env)

func _build_fence() -> void:
	var radius := 5.72
	for i in range(8):
		var a1 := TAU * float(i) / 8.0
		var a2 := TAU * float(i + 1) / 8.0
		var p1 := Vector3(cos(a1) * radius, 0.0, sin(a1) * radius)
		var p2 := Vector3(cos(a2) * radius, 0.0, sin(a2) * radius)
		var edge := p2 - p1
		var length := edge.length()
		var angle := atan2(edge.z, edge.x)
		var panel := MeshInstance3D.new()
		var panel_mesh := BoxMesh.new()
		panel_mesh.size = Vector3(length, 1.95, 0.055)
		panel.mesh = panel_mesh
		panel.position = (p1 + p2) * 0.5 + Vector3(0, 1.05, 0)
		panel.rotation.y = angle
		panel.material_override = _fence_mat()
		arena_root.add_child(panel)
		for y in [0.42, 1.85, 2.08]:
			var rail := MeshInstance3D.new()
			var rail_mesh := BoxMesh.new()
			rail_mesh.size = Vector3(length + 0.06, 0.055, 0.12)
			rail.mesh = rail_mesh
			rail.position = (p1 + p2) * 0.5 + Vector3(0, y, 0)
			rail.rotation.y = angle
			rail.material_override = _mat(Color(0.035, 0.045, 0.06))
			arena_root.add_child(rail)
		for j in range(1, 8):
			var t := float(j) / 8.0
			var bar := MeshInstance3D.new()
			var bar_mesh := BoxMesh.new()
			bar_mesh.size = Vector3(0.035, 2.0, 0.075)
			bar.mesh = bar_mesh
			bar.position = p1.lerp(p2, t) + Vector3(0, 1.05, 0)
			bar.rotation.y = angle
			bar.material_override = _mat(Color(0.08, 0.095, 0.12))
			arena_root.add_child(bar)
		var post := MeshInstance3D.new()
		var post_mesh := BoxMesh.new()
		post_mesh.size = Vector3(0.19, 2.25, 0.19)
		post.mesh = post_mesh
		post.position = p1 + Vector3(0, 1.1, 0)
		post.material_override = _mat(Color(0.78, 0.8, 0.84))
		arena_root.add_child(post)

func _build_crowd() -> void:
	var colors := [Color(0.12, 0.15, 0.2), Color(0.22, 0.12, 0.14), Color(0.28, 0.29, 0.32), Color(0.1, 0.2, 0.24)]
	for side in range(8):
		var a1 := TAU * float(side) / 8.0
		var a2 := TAU * float(side + 1) / 8.0
		var p1 := Vector3(cos(a1) * 7.3, 0, sin(a1) * 7.3)
		var p2 := Vector3(cos(a2) * 7.3, 0, sin(a2) * 7.3)
		for row in range(2):
			for seat in range(7):
				var t := (float(seat) + 0.5) / 7.0
				var block := MeshInstance3D.new()
				var mesh := BoxMesh.new()
				mesh.size = Vector3(0.42, 0.48, 0.38)
				block.mesh = mesh
				block.position = p1.lerp(p2, t) + Vector3(0, 0.35 + row * 0.55, 0)
				block.look_at(block.position + Vector3(-block.position.x, 0, -block.position.z), Vector3.UP)
				block.material_override = _mat(colors[(seat + side + row) % colors.size()])
				arena_root.add_child(block)

func _build_stadium_lights() -> void:
	for i in range(4):
		var angle := TAU * float(i) / 4.0 + PI / 4.0
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(cos(angle) * 8.0, 6.2, sin(angle) * 8.0)
		lamp.light_color = Color(0.72, 0.82, 1.0)
		lamp.light_energy = 2.0
		lamp.omni_range = 10.0
		lamp.shadow_enabled = false
		arena_root.add_child(lamp)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var top_panel := Panel.new()
	top_panel.position = Vector2(18, 14)
	top_panel.size = Vector2(800, 54)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.035, 0.055, 0.88)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	top_panel.add_theme_stylebox_override("panel", style)
	hud.add_child(top_panel)
	status_label = Label.new()
	status_label.position = Vector2(16, 15)
	status_label.size = Vector2(770, 28)
	status_label.add_theme_font_size_override("font_size", 17)
	status_label.add_theme_color_override("font_color", Color(0.94, 0.96, 1.0))
	top_panel.add_child(status_label)
	var hint := Label.new()
	hint.text = "JAB  •  CROSS  •  HOOK  •  LOW KICK  •  BLOCK"
	hint.position = Vector2(22, 76)
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.78, 0.82, 0.9))
	hud.add_child(hint)

func _build_main_menu() -> void:
	menu_layer = CanvasLayer.new()
	menu_layer.layer = 10
	add_child(menu_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(root)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.012, 0.018, 0.032, 0.97)
	root.add_child(backdrop)

	var glow := ColorRect.new()
	glow.position = Vector2(0, 0)
	glow.size = Vector2(1280, 720)
	glow.color = Color(0.08, 0.025, 0.045, 0.32)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(glow)

	var top := Label.new()
	top.text = "MOBILE FIGHTING CHAMPIONSHIP"
	top.position = Vector2(54, 42)
	top.add_theme_font_size_override("font_size", 18)
	top.add_theme_color_override("font_color", Color(0.72, 0.75, 0.82))
	root.add_child(top)

	var title := Label.new()
	title.text = "OCTA\nGON"
	title.position = Vector2(62, 112)
	title.size = Vector2(520, 250)
	title.add_theme_font_size_override("font_size", 104)
	title.add_theme_color_override("font_color", Color(0.96, 0.96, 0.98))
	title.add_theme_constant_override("line_spacing", -16)
	root.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "ENTER THE CAGE."
	subtitle.position = Vector2(70, 355)
	subtitle.add_theme_font_size_override("font_size", 21)
	subtitle.add_theme_color_override("font_color", Color(0.86, 0.13, 0.18))
	root.add_child(subtitle)

	var card := Panel.new()
	card.position = Vector2(700, 105)
	card.size = Vector2(500, 485)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color(0.045, 0.055, 0.075, 0.96)
	card_style.border_color = Color(0.2, 0.23, 0.29)
	card_style.set_border_width_all(1)
	card_style.corner_radius_top_left = 18
	card_style.corner_radius_top_right = 18
	card_style.corner_radius_bottom_left = 18
	card_style.corner_radius_bottom_right = 18
	card.add_theme_stylebox_override("panel", card_style)
	root.add_child(card)

	var matchup := Label.new()
	matchup.text = "MAIN EVENT     •     LIGHTWEIGHT"
	matchup.position = Vector2(32, 28)
	matchup.add_theme_font_size_override("font_size", 17)
	matchup.add_theme_color_override("font_color", Color(0.72, 0.76, 0.84))
	card.add_child(matchup)

	var blue := Label.new()
	blue.text = "BLUE CORNER"
	blue.position = Vector2(32, 104)
	blue.add_theme_font_size_override("font_size", 25)
	blue.add_theme_color_override("font_color", Color(0.28, 0.56, 1.0))
	card.add_child(blue)

	var red := Label.new()
	red.text = "RED CORNER"
	red.position = Vector2(270, 104)
	red.add_theme_font_size_override("font_size", 25)
	red.add_theme_color_override("font_color", Color(1.0, 0.28, 0.3))
	card.add_child(red)

	var versus := Label.new()
	versus.text = "VS"
	versus.position = Vector2(220, 178)
	versus.add_theme_font_size_override("font_size", 42)
	versus.add_theme_color_override("font_color", Color.WHITE)
	card.add_child(versus)

	var info := Label.new()
	info.text = "PLAYER 01                         CPU FIGHTER\n\nSTRIKING       82                    78\nSPEED             79                    75\nSTAMINA        85                    80"
	info.position = Vector2(34, 245)
	info.size = Vector2(430, 125)
	info.add_theme_font_size_override("font_size", 17)
	info.add_theme_color_override("font_color", Color(0.82, 0.85, 0.91))
	card.add_child(info)

	var fight_button := _menu_button("START FIGHT", Vector2(32, 380), Vector2(436, 54), Color(0.72, 0.08, 0.13))
	card.add_child(fight_button)
	fight_button.pressed.connect(_show_fighter_select)

	var training_button := _menu_button("TRAINING  •  COMING SOON", Vector2(32, 440), Vector2(436, 34), Color(0.12, 0.15, 0.2))
	card.add_child(training_button)
	training_button.disabled = true

	var footer := Label.new()
	footer.text = "UFC-9MOBILE  /  PRE-ALPHA"
	footer.position = Vector2(62, 660)
	footer.add_theme_font_size_override("font_size", 14)
	footer.add_theme_color_override("font_color", Color(0.48, 0.52, 0.6))
	root.add_child(footer)

func _menu_button(caption: String, pos: Vector2, button_size: Vector2, tint: Color) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.size = button_size
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", Color.WHITE)
	var normal := StyleBoxFlat.new()
	normal.bg_color = tint
	normal.corner_radius_top_left = 10
	normal.corner_radius_top_right = 10
	normal.corner_radius_bottom_left = 10
	normal.corner_radius_bottom_right = 10
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = tint.lightened(0.16)
	button.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate()
	pressed.bg_color = tint.darkened(0.15)
	button.add_theme_stylebox_override("pressed", pressed)
	return button

func _start_fight() -> void:
	if fight_started:
		return
	fight_started = true
	menu_layer.visible = false
	arena_root.visible = true
	hud.visible = true
	camera.global_position = Vector3(0, 5.0, 8.2)
	camera.look_at(Vector3(0, 0.9, 0), Vector3.UP)
	touch_ui = TouchUIScript.new()
	touch_ui.fighter = player
	add_child(touch_ui)

func _fence_mat() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.28, 0.34, 0.42, 0.24)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.roughness = 0.9
	return material

func _mat(color: Color, roughness := 0.82) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material
