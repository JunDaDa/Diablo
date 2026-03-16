class_name Projectile
extends CharacterBody2D
## Projectile spawned by RangedWeapon. Moves in direction at speed.
## Added to SortableLayer/Entities in World — never as child of weapon.
## Frees after lifetime_timer fires (3s) or on wall collision.

@export var speed: float = 600.0
var direction: Vector2 = Vector2.RIGHT
var damage: int = 1
var source: Node2D = null

@onready var hitbox: Hitbox = $Hitbox
@onready var lifetime_timer: Timer = $LifetimeTimer

func _ready() -> void:
	hitbox.damage = damage
	hitbox.source = source
	hitbox.enable()
	lifetime_timer.start(3.0)
	lifetime_timer.timeout.connect(queue_free)

func _physics_process(_delta: float) -> void:
	velocity = direction * speed
	move_and_slide()
	if get_slide_collision_count() > 0:
		queue_free()
