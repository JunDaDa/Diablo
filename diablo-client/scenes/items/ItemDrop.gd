class_name ItemDrop
extends Area2D

const OUTLINE_SHADER := preload("res://src/shaders/outline.gdshader")

## Rarity outline config (LOCKED per CONTEXT.md):
## Normal/Magic: no outline. Rare: yellow 2px. Unique: gold 3px.
const RARITY_OUTLINE := {
	"normal": null,
	"magic":  null,
	"rare":   { "color": Color(1.0, 0.9, 0.0, 1.0),  "width": 2.0 },
	"unique": { "color": Color(0.8, 0.6, 0.1, 1.0),  "width": 3.0 },
}

@onready var _sprite: Sprite2D = $Sprite2D

func apply_rarity_outline(rarity: String) -> void:
	var config = RARITY_OUTLINE.get(rarity)
	if config == null:
		_sprite.material = null
		return
	var mat := ShaderMaterial.new()
	mat.shader = OUTLINE_SHADER
	mat.set_shader_parameter("outline_color", config.color)
	mat.set_shader_parameter("outline_width", config.width)
	_sprite.material = mat
