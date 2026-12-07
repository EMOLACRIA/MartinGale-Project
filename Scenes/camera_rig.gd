extends Node3D

@export var target: Node3D


func _physics_process(delta: float) -> void:
	global_position = target.global_position
	
