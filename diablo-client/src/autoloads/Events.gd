extends Node
## Global signal bus for decoupled communication between systems.
signal damage_dealt(entity: Node, amount: int)
signal enemy_died(enemy: Node)
signal skill_cast(caster: Node, skill: Variant)
