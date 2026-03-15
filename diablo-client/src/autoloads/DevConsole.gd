## DevConsole.gd — registers in-game debug commands for LimboConsole.
## Only active in debug builds (stripped in export releases).
extends Node

const ItemDropScene := preload("res://scenes/items/ItemDrop.tscn")
const _ITEM_PLACEHOLDER := preload("res://assets/sprites/player/potato.png")

func _ready() -> void:
	if not OS.is_debug_build():
		return

	LimboConsole.register_command(_cmd_player_damage, "player_damage",
		"Trigger hit flash on Player. Usage: player_damage <amount:int>")
	LimboConsole.register_command(_cmd_enemy_damage, "enemy_damage",
		"Trigger hit flash on first Enemy in scene. Usage: enemy_damage <amount:int>")
	LimboConsole.register_command(_cmd_spawn_item, "spawn_item",
		"Spawn ItemDrop with rarity outline. Usage: spawn_item <rarity:String>  (normal|magic|rare|unique)")

func _cmd_player_damage(amount: int = 10) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		LimboConsole.error("No node in group 'player' found.")
		return
	player.take_damage(amount)
	LimboConsole.info("player_damage(%d) called." % amount)

func _cmd_enemy_damage(amount: int = 10) -> void:
	var enemy := get_tree().get_first_node_in_group("enemies")
	if enemy == null:
		LimboConsole.error("No node in group 'enemies' found.")
		return
	enemy.take_damage(amount)
	LimboConsole.info("enemy_damage(%d) called." % amount)

func _cmd_spawn_item(rarity: String = "rare") -> void:
	var world := get_tree().get_first_node_in_group("world")
	if world == null:
		LimboConsole.error("No node in group 'world' found.")
		return
	var item: ItemDrop = ItemDropScene.instantiate()
	world.add_child(item)
	item.global_position = Vector2(200, 200)
	item.get_node("Sprite2D").texture = _ITEM_PLACEHOLDER
	item.apply_rarity_outline(rarity)
	LimboConsole.info("Spawned ItemDrop with rarity '%s'." % rarity)
