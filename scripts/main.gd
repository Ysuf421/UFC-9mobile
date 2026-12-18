extends Node3D

const FighterScript = preload("res://scripts/fighter.gd")
const TouchUIScript = preload("res://scripts/touch_ui.gd")

var player: CharacterBody3D
var opponent: CharacterBody3D
var camera: Camera3D
var hud: CanvasLayer
var status_label: Label

func _ready() -> void:
	_build_arena()
	_build_camera()
	player = _spawn_fighter("PLAYER", Vector3(-1.5, 0.0, 0.0), Color(0.12, 0.42, 0.95), true)
	opponent = _spawn_fighter("CPU", Vector3(1.5, 0.0, 0.0), Color(0.85, 0.16, 0.18), false)
	player.opponent = opponent
	opponent.opponent = player
	_build_hud()
	var touch_ui := TouchUIScript.new()
	touch_ui.fighter = player
	add_child(touch_ui)

func _process(_delta: float) -> void:
	if is_instance_valid(player) and is_instance_valid(opponent):
		var focus := (player.global_position + opponent.global_position) * 0.5
		camera.global_position = focus + Vector3(0, 5.2, 8.5)
		camera.look_at(focus + Vector3(0, 1.0, 0), Vector3.UP)
		status_label.text = "PLAYER  HP %d  STA %d     CPU  HP %d  STA %d" % [
			int(player.hp), int(player.stamina), int(opponent.hp), int(opponent.stamina)
		]

func _build_arena() -> void:
	var floor_mesh := CylinderMesh.new()
	floor_mesh.top_radius = 5.8
	floor_mesh.bottom_radius = 5.8
	floor_mesh.height = 0.25
	floor_mesh.radial_segments = 8
	var floor := MeshInstance3D.new()
	floor.mesh = floor_mesh
	floor.position.y = -0.15
	floor.material_override = _mat(Color(0.12, 0.13, 0.16))
	add_child(floor)
	var ring_mesh := CylinderMesh.new()
	ring_mesh.top_radius = 6.05
	ring_mesh.bottom_radius = 6.05
	ring_mesh.height = 0.18
	ring_mesh.radial_segments = 8
	var ring := MeshInstance3D.new()
	ring.mesh = ring_mesh
	ring.position.y = -0.27
	ring.material_override = _mat(Color(0.035, 0.04, 0.055))
	add_child(ring)
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var post := MeshInstance3D.new()
		var post_mesh := CylinderMesh.new()
		post_mesh.top_radius = 0.09
		post_mesh.bottom_radius = 0.09
		post_mesh.height = 2.2
		post.mesh = post_mesh
		post.position = Vector3(cos(angle) * 5.9, 1.0, sin(angle) * 5.9)
		post.material_override = _mat(Color(0.8, 0.8, 0.84))
		add_child(post)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -25, 0)
	light.light_energy = 1.4
	add_child(light)
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.5, 0.58)
	environment.ambient_light_energy = 0.65
	env.environment = environment
	add_child(env)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 52.0
	add_child(camera)

func _spawn_fighter(label: String, pos: Vector3, tint: Color, is_player: bool) -> CharacterBody3D:
	var fighter := CharacterBody3D.new()
	fighter.set_script(FighterScript)
	fighter.fighter_name = label
	fighter.is_player = is_player
	fighter.position = pos
	add_child(fighter)
	fighter.call("setup_visual", tint)
	return fighter

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	status_label = Label.new()
	status_label.position = Vector2(24, 20)
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.add_theme_color_override("font_color", Color.WHITE)
	hud.add_child(status_label)
	var hint := Label.new()
	hint.text = "ДЖЕБ  |  КРОСС  |  ХУК  |  ЛОУ-КИК  |  БЛОК"
	hint.position = Vector2(24, 52)
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color(0.85, 0.88, 0.95))
	hud.add_child(hint)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material
