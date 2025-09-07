extends Node2D

@export var lifetime := 1.


func _physics_process(delta):
	if lifetime <= 0:
		queue_free()

	lifetime -= 1./60.
