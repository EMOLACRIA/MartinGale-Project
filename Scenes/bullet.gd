extends Node3D

@export var bullet_speed = 30
@export var life = 2.0
@export var damage = 1
@onready var remaining_life: float = life

func _physics_process(delta: float) -> void:
	var forward_way = (-global_basis.z) * bullet_speed * delta
	var start_pos = global_position
	var query = PhysicsRayQueryParameters3D.create(start_pos, start_pos + forward_way)
	query.collision_mask = 5
	var hit = get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider = hit["collider"]
		if collider.has_method("_take_damage"):
			collider._take_damage(damage)
		queue_free()
		return
	
	global_position += forward_way
	
	remaining_life -= delta
	if remaining_life <= 0.0:
		queue_free()
