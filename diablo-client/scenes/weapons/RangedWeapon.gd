class_name RangedWeapon
extends Node2D
## Auto-attacking ranged weapon. Fires a Projectile toward current_target
## on each attack cycle. Projectile is added to SortableLayer/Entities in World,
## not as a child of this weapon or its owner.
## Attach as a child of the Player node. Set _owner_entity after add_child().

@export var damage: int = 8
@export var attack_cooldown: float = 1.2
@export var projectile_scene: PackedScene

var _cooldown_remaining: float = 0.0
var _owner_entity: Node2D = null

func _physics_process(delta: float) -> void:
	_cooldown_remaining = max(0.0, _cooldown_remaining - delta)

	if _cooldown_remaining <= 0.0 and _owner_entity != null:
		var target = _owner_entity.get("current_target")
		if target != null and is_instance_valid(target):
			_fire(target)

func _fire(target: Node2D) -> void:
	if projectile_scene == null:
		return
	var proj: Projectile = projectile_scene.instantiate()
	# Add to SortableLayer/Entities so projectile has correct scene-tree transform.
	# CRITICAL: add_child() first, then set global_position — transform is scene-relative.
	var entities_container: Node = get_tree().current_scene.get_node_or_null("SortableLayer/Entities")
	if entities_container == null:
		# Fallback for tests or unexpected scene structures.
		get_tree().current_scene.add_child(proj)
	else:
		entities_container.add_child(proj)
	proj.global_position = global_position
	proj.direction = (target.global_position - global_position).normalized()
	proj.damage = damage
	proj.source = _owner_entity
	_cooldown_remaining = attack_cooldown
