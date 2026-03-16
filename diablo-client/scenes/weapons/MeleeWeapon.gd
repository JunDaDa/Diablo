class_name MeleeWeapon
extends Node2D
## Auto-attacking melee weapon. Sweeps a Hitbox for attack_duration seconds
## on each swing, then waits attack_cooldown before attacking again.
## Attach as a child of the Player node. Set _owner_entity after add_child().

@export var damage: int = 12
@export var attack_cooldown: float = 0.75
@export var attack_duration: float = 0.18

@onready var hitbox: Hitbox = $Hitbox

var _cooldown_remaining: float = 0.0
var _active_remaining: float = 0.0
var _owner_entity: Node2D = null

func _ready() -> void:
	hitbox.disable()
	hitbox.source = _owner_entity

func _physics_process(delta: float) -> void:
	_cooldown_remaining = max(0.0, _cooldown_remaining - delta)

	if _active_remaining > 0.0:
		_active_remaining -= delta
		if _active_remaining <= 0.0:
			hitbox.disable()

	if _cooldown_remaining <= 0.0 and _active_remaining <= 0.0 and _owner_entity != null:
		var target = _owner_entity.get("current_target")
		if target != null:
			_attack()

func _attack() -> void:
	hitbox.damage = damage
	hitbox.source = _owner_entity
	hitbox.enable()
	_active_remaining = attack_duration
	_cooldown_remaining = attack_cooldown
	Events.skill_cast.emit(_owner_entity, null)
