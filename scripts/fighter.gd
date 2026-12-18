extends CharacterBody3D

@export var fighter_name := "FIGHTER"
@export var is_player := false
@export var max_hp := 100.0
@export var max_stamina := 100.0
@export var move_speed := 3.2

var hp := 100.0
var stamina := 100.0
var opponent: CharacterBody3D
var attack_cooldown := 0.0
var attack_time := 0.0
var attack_kind := ""
var block_active := false
var visual_root: Node3D
var body_mesh: MeshInstance3D
var head_mesh: MeshInstance3D
var left_arm: MeshInstance3D
var right_arm: MeshInstance3D
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D
var base_body_position := Vector3.ZERO
var hit_flash := 0.0

func _ready() -> void:
	hp = max_hp
	stamina = max_stamina
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

func setup_visual(tint: Color) -> void:
	visual_root = Node3D.new()
	add_child(visual_root)
	body_mesh = _capsule(0.34, 1.12, Vector3(0, 0.98, 0), tint)
	head_mesh = _sphere(0.22, Vector3(0, 1.72, 0), Color(0.72, 0.52, 0.4))
	left_arm = _capsule(0.105, 0.62, Vector3(-0.43, 1.2, 0), tint.lightened(0.08))
	right_arm = _capsule(0.105, 0.62, Vector3(0.43, 1.2, 0), tint.lightened(0.08))
	left_leg = _capsule(0.13, 0.72, Vector3(-0.18, 0.38, 0), tint.darkened(0.18))
	right_leg = _capsule(0.13, 0.72, Vector3(0.18, 0.38, 0), tint.darkened(0.18))
	_sphere(0.14, Vector3(-0.43, 0.9, -0.02), tint.lightened(0.25))
	_sphere(0.14, Vector3(0.43, 0.9, -0.02), tint.lightened(0.25))
	base_body_position = body_mesh.position

func _capsule(radius: float, height: float, pos: Vector3, tint: Color) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.material_override = _make_mat(tint)
	visual_root.add_child(node)
	return node

func _sphere(radius: float, pos: Vector3, tint: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.material_override = _make_mat(tint)
	visual_root.add_child(node)
	return node

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_time = maxf(0.0, attack_time - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	stamina = minf(max_stamina, stamina + delta * (4.0 if block_active else 8.0))
	if hp <= 0.0:
		velocity = Vector3.ZERO
		return
	if is_player:
		_player_control()
	else:
		_cpu_control(delta)
	_update_visuals()
	move_and_slide()

func _player_control() -> void:
	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var direction := Vector3(input_dir.x, 0.0, input_dir.y).normalized()
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	block_active = Input.is_action_pressed("block")
	if Input.is_action_just_pressed("jab"): _attack("jab", 7.0, 1.55, 0.38, 10.0)
	if Input.is_action_just_pressed("cross"): _attack("cross", 11.0, 1.62, 0.52, 15.0)
	if Input.is_action_just_pressed("hook"): _attack("hook", 13.0, 1.38, 0.62, 18.0)
	if Input.is_action_just_pressed("low_kick"): _attack("low_kick", 14.0, 1.72, 0.72, 20.0)

func _cpu_control(delta: float) -> void:
	if not is_instance_valid(opponent): return
	var offset := opponent.global_position - global_position
	offset.y = 0.0
	if offset.length() > 1.45:
		var dir := offset.normalized()
		velocity.x = dir.x * move_speed * 0.7
		velocity.z = dir.z * move_speed * 0.7
	else:
		velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		block_active = randf() < 0.12
		if attack_cooldown <= 0.0 and randf() < delta * 0.65:
			_attack("cpu_jab", 6.0, 1.45, 0.45, 10.0)

func _attack(kind: String, damage: float, reach: float, duration: float, cost: float) -> void:
	if attack_cooldown > 0.0 or stamina < cost or not is_instance_valid(opponent): return
	attack_kind = kind
	attack_time = duration
	attack_cooldown = duration + 0.16
	stamina -= cost
	var offset := opponent.global_position - global_position
	offset.y = 0.0
	if offset.length() <= reach:
		var facing := -global_transform.basis.z
		if facing.dot(offset.normalized()) > 0.05:
			opponent.take_damage(damage, kind)

func take_damage(amount: float, attack_type: String = "") -> void:
	if hp <= 0.0: return
	var actual := amount * (0.28 if block_active else 1.0)
	hp = maxf(0.0, hp - actual)
	hit_flash = 0.14
	if is_instance_valid(opponent):
		var knock := (global_position - opponent.global_position).normalized()
		velocity += Vector3(knock.x, 0.0, knock.z) * minf(actual * 0.045, 0.8)
	if hp <= 0.0:
		block_active = false
		velocity = Vector3.ZERO

func _update_visuals() -> void:
	if not is_instance_valid(visual_root): return
	left_arm.rotation = Vector3.ZERO
	right_arm.rotation = Vector3.ZERO
	left_leg.rotation = Vector3.ZERO
	right_leg.rotation = Vector3.ZERO
	if is_instance_valid(opponent):
		var look := opponent.global_position - global_position
		look.y = 0.0
		if look.length() > 0.05:
			look_at(global_position + look, Vector3.UP)
	var moving := Vector2(velocity.x, velocity.z).length() > 0.15
	var t := Time.get_ticks_msec() / 1000.0
	var swing := sin(t * 10.0) * (0.12 if moving else 0.025)
	left_leg.rotation.x = swing
	right_leg.rotation.x = -swing
	left_arm.rotation.x = -swing * 0.65
	right_arm.rotation.x = swing * 0.65
	if attack_time > 0.0:
		var progress := 1.0 - attack_time / maxf(0.01, _attack_duration())
		var punch := sin(progress * PI)
		if attack_kind == "jab" or attack_kind == "cpu_jab":
			left_arm.rotation.x = -1.25 * punch
			left_arm.position.z = -0.36 * punch
		elif attack_kind == "cross":
			right_arm.rotation.x = -1.4 * punch
			right_arm.position.z = -0.4 * punch
		elif attack_kind == "hook":
			right_arm.rotation.y = 0.9 * punch
			right_arm.rotation.x = -0.8 * punch
		elif attack_kind == "low_kick":
			right_leg.rotation.x = -1.15 * punch
	if block_active:
		left_arm.position = Vector3(-0.28, 1.42, -0.28)
		right_arm.position = Vector3(0.28, 1.42, -0.28)
	else:
		left_arm.position.x = -0.43
		right_arm.position.x = 0.43
		left_arm.position.z = 0.0
		right_arm.position.z = 0.0
	if hit_flash > 0.0:
		body_mesh.scale = Vector3(1.0, 0.96, 1.0)
	else:
		body_mesh.scale = Vector3.ONE

func _attack_duration() -> float:
	match attack_kind:
		"cross": return 0.52
		"hook": return 0.62
		"low_kick": return 0.72
		_: return 0.45

func _make_mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.65
	return mat
