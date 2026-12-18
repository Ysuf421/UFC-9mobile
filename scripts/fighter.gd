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
var block_active := false
var visual_root: Node3D
var body_mesh: MeshInstance3D
var head_mesh: MeshInstance3D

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
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.34
	capsule.height = 1.25
	body.mesh = capsule
	body.position.y = 0.92
	body.material_override = _make_mat(tint)
	visual_root.add_child(body)
	body_mesh = body

	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.23
	sphere.height = 0.46
	head.mesh = sphere
	head.position.y = 1.72
	head.material_override = _make_mat(Color(0.72, 0.52, 0.4))
	visual_root.add_child(head)
	head_mesh = head

	var glove := MeshInstance3D.new()
	var glove_mesh := SphereMesh.new()
	glove_mesh.radius = 0.16
	glove_mesh.height = 0.3
	glove.mesh = glove_mesh
	glove.position = Vector3(0.42, 1.22, -0.28)
	glove.material_override = _make_mat(tint.lightened(0.25))
	visual_root.add_child(glove)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	stamina = minf(max_stamina, stamina + delta * 9.0)
	if is_player:
		_player_control()
	else:
		_cpu_control(delta)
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
	if Input.is_action_just_pressed("jab"):
		_attack(8.0, 0.34)
	if Input.is_action_just_pressed("cross"):
		_attack(12.0, 0.48)

func _cpu_control(delta: float) -> void:
	if not is_instance_valid(opponent):
		return
	var to_player := opponent.global_position - global_position
	to_player.y = 0.0
	if to_player.length() > 1.65:
		var dir := to_player.normalized()
		velocity.x = dir.x * move_speed * 0.72
		velocity.z = dir.z * move_speed * 0.72
	else:
		velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		if attack_cooldown <= 0.0 and randf() < delta * 0.8:
			_attack(6.0, 0.32)

func _attack(damage: float, range: float) -> void:
	if attack_cooldown > 0.0 or stamina < 12.0:
		return
	attack_cooldown = 0.48
	stamina -= 12.0
	if not is_instance_valid(opponent):
		return
	var offset := opponent.global_position - global_position
	offset.y = 0.0
	if offset.length() <= range + 1.25:
		opponent.take_damage(damage, block_active)

func take_damage(amount: float, attacker_blocking: bool = false) -> void:
	var actual := amount
	if block_active:
		actual *= 0.25
	hp = maxf(0.0, hp - actual)
	if visual_root:
		visual_root.position.x = randf_range(-0.06, 0.06)
	if hp <= 0.0:
		velocity = Vector3.ZERO
		set_physics_process(false)

func _make_mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.65
	return mat