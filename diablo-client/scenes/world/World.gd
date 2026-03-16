extends Node2D

func _ready() -> void:
	add_to_group("world")
	Events.damage_dealt.connect(_on_damage_dealt)


func _on_damage_dealt(_entity: Node, _amount: int) -> void:
	# Fire-and-forget coroutine — freeze_frame uses await internally, runs independently
	Game.freeze_frame(0.05)
	var cam := Game.get_camera()
	if cam != null:
		Game.screen_shake(cam, 6.0, 0.12)
