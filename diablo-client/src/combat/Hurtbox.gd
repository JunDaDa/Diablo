class_name Hurtbox
extends Area2D
## Hurtbox is attached to a damageable entity and detected by Hitbox collisions.
## CollisionLayer: layer 2 (Hurtbox layer). CollisionMask: none.
## Set layer/mask values in the scene editor, not in script.
##
## Usage: call disable() to make an entity temporarily invincible (e.g. i-frames).

func enable() -> void:
	set_deferred("monitoring", true)
	set_deferred("monitorable", true)
	_set_collision_disabled(false)

func disable() -> void:
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	_set_collision_disabled(true)

func _set_collision_disabled(value: bool) -> void:
	for child in get_children():
		if child is CollisionShape2D:
			child.set_deferred("disabled", value)
