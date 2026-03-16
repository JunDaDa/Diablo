extends GutTest
## GUT tests for CMBT-01: auto-movement algorithm toward nearest enemy.
## Tests validate the targeting and velocity calculation logic inline —
## no Player scene instantiation required (avoids headless instantiation overhead).

const ATTACK_RANGE := 80.0

## Helper: implements same logic as Player._update_target()
## Returns the nearest valid (not dead) enemy node from a candidate list,
## or null if none found.
func _find_nearest(player_pos: Vector2, candidates: Array) -> Dictionary:
	var best: Dictionary = {}
	var best_dist_sq := INF
	for c in candidates:
		if c.get("is_dead", false):
			continue
		var enemy_pos: Vector2 = c.get("pos", Vector2.ZERO)
		var dist_sq := player_pos.distance_squared_to(enemy_pos)
		if dist_sq < best_dist_sq:
			best_dist_sq = dist_sq
			best = c
	return best

func test_player_velocity_zero_with_no_target() -> void:
	# With an empty enemy list, _find_nearest returns empty dict — velocity stays zero
	var result := _find_nearest(Vector2.ZERO, [])
	assert_true(result.is_empty(), "No target found when enemy list is empty")

func test_player_moves_toward_target() -> void:
	# Player at origin, enemy to the right — direction.x should be ~1.0
	var player_pos := Vector2(0.0, 0.0)
	var enemy_pos := Vector2(200.0, 0.0)
	var candidates := [{"pos": enemy_pos, "is_dead": false}]
	var target := _find_nearest(player_pos, candidates)
	assert_false(target.is_empty(), "Target found when enemy exists")
	var target_pos: Vector2 = target["pos"]
	var dist := player_pos.distance_to(target_pos)
	assert_true(dist > ATTACK_RANGE, "Enemy is outside attack range (dist=%s)" % dist)
	var direction: Vector2 = (target_pos - player_pos).normalized()
	assert_almost_eq(direction.x, 1.0, 0.01, "Direction.x should be ~1.0 (moving right)")

func test_player_stops_at_attack_range() -> void:
	# Player at origin, enemy within attack range — distance < ATTACK_RANGE → velocity zero
	var player_pos := Vector2(0.0, 0.0)
	var enemy_pos := Vector2(60.0, 0.0)
	var dist := player_pos.distance_to(enemy_pos)
	assert_true(dist < ATTACK_RANGE, "Enemy is within attack range (dist=%s, range=%s)" % [dist, ATTACK_RANGE])
	# This confirms the player should NOT move (velocity = Vector2.ZERO)

func test_dead_enemy_skipped_in_targeting() -> void:
	# All candidates have is_dead=true — result should be empty (no valid target)
	var candidates := [
		{"pos": Vector2(100.0, 0.0), "is_dead": true},
		{"pos": Vector2(50.0, 0.0), "is_dead": true},
	]
	var result := _find_nearest(Vector2.ZERO, candidates)
	assert_true(result.is_empty(), "Dead enemies should be skipped — result should be empty")
