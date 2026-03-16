class_name Hitbox
extends Area2D
## Hitbox is attached to an attacking entity and detects Hurtbox collisions.
## CollisionLayer: none (mask only). CollisionMask: layer 2 (Hurtbox layer).
## Set layer/mask values in the scene editor, not in script.
##
## Usage: call enable() at the start of an attack swing, disable() at the end.

var damage: int = 1
var source: Node2D

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	# Start disabled — enable() is called explicitly during attack frames.
	_set_collision_disabled(true)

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

func _on_area_entered(area: Area2D) -> void:
	if not is_instance_valid(area):
		return
	if not area is Hurtbox:
		return
	var parent: Node = area.get_parent()
	if parent == null:
		return
	if parent.has_method("take_damage"):
		parent.take_damage(damage, source)
