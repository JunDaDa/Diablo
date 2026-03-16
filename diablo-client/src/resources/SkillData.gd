class_name SkillData
extends Resource
## SkillData resource defines a skill's behavior parameters.
## Referenced by CMBT-04. Each skill instance is a .tres file in assets/skills/.

enum EffectType { DAMAGE_AOE, SELF_BUFF, SUMMON, DEBUFF }

@export var skill_name: String = ""
@export var cooldown: float = 5.0
@export var damage: int = 0
@export var effect_type: EffectType = EffectType.DAMAGE_AOE
@export var radius: float = 100.0
@export var duration: float = 0.0
@export var icon: Texture2D
