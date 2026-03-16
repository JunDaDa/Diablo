class_name CharacterClass
extends Resource
## CharacterClass resource defines a playable class's base stats and starting loadout.
## Referenced by PROG-04. Each class instance is a .tres file in assets/classes/.

@export var class_name_display: String = ""
@export var class_description: String = ""
@export var base_health: int = 100
@export var base_speed: float = 200.0
@export var base_damage_multiplier: float = 1.0
@export var starting_weapon: WeaponData
@export var skills: Array[SkillData] = []
