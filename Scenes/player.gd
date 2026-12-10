extends CharacterBody3D


@export var SPEED = 12.0
@export var camera_rig: Node3D
@export var bullet_scene: PackedScene
@export var max_health = 5
@export var fire_interval = 0.1
@export var i_frame = 0.8
var remaining_i_frame = 0.0
var health
var fire_cooldown = 0.0

func _ready() -> void:
	health = max_health

func _physics_process(delta: float) -> void:
	remaining_i_frame = maxf(remaining_i_frame - delta, 0.0)
	var rem := int(remaining_i_frame/0.1)
	if rem % 2 == 0:
		$Visual.visible = true
	else:
		$Visual.visible = false
	_move(delta)
	_aim()
	_shoot(delta)

func _move(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := (camera_rig.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

func _aim() -> void:
	var camera = get_viewport().get_camera_3d()
	var mouse_position = get_viewport().get_mouse_position()

	var ray_origin = camera.project_ray_origin(mouse_position)
	var ray_normal = camera.project_ray_normal(mouse_position)

	var aim = Plane(Vector3.UP, $"Visual/Muzzle".global_position.y)
	var hit = aim.intersects_ray(ray_origin, ray_normal)
	if hit == null:
		return

	var visual_position = $"Visual".global_position
	var target: Vector3 = hit
	target.y = visual_position.y

	if visual_position.distance_squared_to(target) < 0.01:
		return

	$"Visual".look_at(target, Vector3.UP)

func _shoot(delta: float) -> void:
	fire_cooldown -= delta

	if not Input.is_action_pressed("shoot") or bullet_scene == null:
		fire_cooldown = maxf(fire_cooldown, 0.0)
		return

	if fire_cooldown > 0.0:
		return
	var bullet := bullet_scene.instantiate() as Node3D
	get_tree().current_scene.add_child(bullet)
	bullet.global_transform = $Visual/Muzzle.global_transform

	fire_cooldown += fire_interval

func _take_damage(amount):
	if remaining_i_frame > 0.0:
		return
	
	health -= amount
	print("left health: ", health)
	if health <= 0:
		print("dead")
	
	remaining_i_frame = i_frame
