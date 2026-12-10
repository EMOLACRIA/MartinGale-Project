extends CharacterBody3D

@export var health = 3
@export var speed = 10.0
@export var attack_range = 1.5
@export var attack_damage = 1
@export var attack_interval = 1.0
var attack_cooldown = 0.0
var player: Node3D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node3D

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	
	var target = player.global_position - global_position
	var distance = target.length()
	target.y = 0.0
	var direction = target.normalized()
	
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	
	
	_attack(delta,distance)
	move_and_slide()

func _take_damage(amount):
	health -= amount
	
	if health <= 0:
		queue_free()

func _attack(delta: float, distance: float) -> void:
	attack_cooldown -= delta
	
	if distance >= attack_range or attack_cooldown > 0.0:
		return
	
	if player.has_method("_take_damage"):
		player.call("_take_damage", attack_damage)
		attack_cooldown = attack_interval
	
