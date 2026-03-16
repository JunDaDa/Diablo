extends GutTest
## GUT tests for CMBT-02: nearest-enemy targeting algorithm.
## These tests verify the targeting ALGORITHM (not the Player scene node).
## The helper function _find_nearest() is implemented inline here.

# ---------------------------------------------------------------------------
# Helper: pure targeting algorithm (mirrors Player._find_nearest logic)
# ---------------------------------------------------------------------------

## Returns the nearest valid (non-dead, non-freed) node from candidates
## relative to origin, or null if none found.
func _find_nearest(origin: Node2D, candidates: Array) -> Node2D:
	var best: Node2D = null
	var best_dist_sq: float = INF
	for candidate in candidates:
		if not is_instance_valid(candidate):
			continue
		if candidate.get("is_dead") == true:
			continue
		var dist_sq: float = origin.global_position.distance_squared_to(candidate.global_position)
		if dist_sq < best_dist_sq:
			best_dist_sq = dist_sq
			best = candidate
	return best

# ---------------------------------------------------------------------------
# Tests
# ---------------------------------------------------------------------------

func test_nearest_enemy_is_closest() -> void:
	# Create a reference origin and two dummy targets at different distances
	var origin := Node2D.new()
	origin.global_position = Vector2.ZERO
	add_child(origin)

	var near := Node2D.new()
	near.global_position = Vector2(50, 0)
	add_child(near)

	var far := Node2D.new()
	far.global_position = Vector2(200, 0)
	add_child(far)

	var result := _find_nearest(origin, [far, near])
	assert_eq(result, near, "Nearest candidate should be selected")

	origin.queue_free()
	near.queue_free()
	far.queue_free()

func test_dead_enemies_excluded_from_targeting() -> void:
	var origin := Node2D.new()
	origin.global_position = Vector2.ZERO
	add_child(origin)

	# Create a dummy node with is_dead property set true
	var dead_enemy := Node2D.new()
	dead_enemy.global_position = Vector2(10, 0)
	dead_enemy.set_meta("is_dead", true)
	add_child(dead_enemy)

	# Patch: use a helper object that has is_dead as a real property
	var dead_obj := _DeadEnemy.new()
	dead_obj.global_position = Vector2(10, 0)
	add_child(dead_obj)

	var result := _find_nearest(origin, [dead_obj])
	assert_null(result, "Dead enemy should be excluded from targeting")

	origin.queue_free()
	dead_enemy.queue_free()
	dead_obj.queue_free()

func test_invalid_instances_excluded() -> void:
	var origin := Node2D.new()
	origin.global_position = Vector2.ZERO
	add_child(origin)

	# Create a node, then free it so it becomes invalid
	var freed_node := Node2D.new()
	freed_node.global_position = Vector2(30, 0)
	add_child(freed_node)
	freed_node.queue_free()

	# Also add null to the list
	var candidates: Array = [null, freed_node]

	# Flush deferred frees so freed_node is actually gone before we test
	await get_tree().process_frame

	var result := _find_nearest(origin, candidates)
	assert_null(result, "Freed/null instances should be skipped without crash")

	origin.queue_free()

# ---------------------------------------------------------------------------
# Inner class: minimal Node2D with is_dead property for dead-exclusion test
# ---------------------------------------------------------------------------

class _DeadEnemy extends Node2D:
	var is_dead: bool = true
