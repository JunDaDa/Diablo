class_name Player
extends CharacterBody2D

func _ready() -> void:
	# Randomize wobble speed — shader material assigned in Plan 03
	pass

func take_damage(amount: int) -> void:
	Events.damage_dealt.emit(self, amount)
	# Hit flash trigger — implemented in Plan 03
