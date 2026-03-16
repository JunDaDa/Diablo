class_name WeaponData
extends Resource
## WeaponData resource defines a weapon's stats and type.
## Referenced by CMBT-03. Each weapon instance is a .tres file in assets/weapons/.

enum WeaponType { MELEE, RANGED }

@export var weapon_name: String = ""
@export var damage: int = 10
@export var attack_cooldown: float = 0.8
@export var attack_duration: float = 0.18
@export var attack_range: float = 80.0
@export var weapon_type: WeaponType = WeaponType.MELEE
@export var projectile_scene: PackedScene
