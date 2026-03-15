extends GutTest
## Tests for item drop rarity outline material assignment (REND-05).
## Verifies correct ShaderMaterial applied per rarity, none for Normal/Magic.

var item_drop_scene := preload("res://scenes/items/ItemDrop.tscn")

func _make_drop() -> ItemDrop:
	var drop: ItemDrop = item_drop_scene.instantiate()
	add_child(drop)
	return drop

func test_rare_has_shader_material() -> void:
	var drop := _make_drop()
	drop.apply_rarity_outline("rare")
	assert_is(drop.get_node("Sprite2D").material, ShaderMaterial)
	drop.queue_free()

func test_unique_has_shader_material() -> void:
	var drop := _make_drop()
	drop.apply_rarity_outline("unique")
	assert_is(drop.get_node("Sprite2D").material, ShaderMaterial)
	drop.queue_free()

func test_normal_has_no_material() -> void:
	var drop := _make_drop()
	drop.apply_rarity_outline("normal")
	assert_null(drop.get_node("Sprite2D").material)
	drop.queue_free()

func test_magic_has_no_material() -> void:
	var drop := _make_drop()
	drop.apply_rarity_outline("magic")
	assert_null(drop.get_node("Sprite2D").material)
	drop.queue_free()

func test_rare_outline_color() -> void:
	var drop := _make_drop()
	drop.apply_rarity_outline("rare")
	var mat: ShaderMaterial = drop.get_node("Sprite2D").material
	var color: Color = mat.get_shader_parameter("outline_color")
	assert_almost_eq(color.r, 1.0, 0.01)
	assert_almost_eq(color.g, 0.9, 0.01)
	assert_almost_eq(color.b, 0.0, 0.01)
	drop.queue_free()

func test_unique_outline_width() -> void:
	var drop := _make_drop()
	drop.apply_rarity_outline("unique")
	var mat: ShaderMaterial = drop.get_node("Sprite2D").material
	assert_eq(mat.get_shader_parameter("outline_width"), 3.0)
	drop.queue_free()
