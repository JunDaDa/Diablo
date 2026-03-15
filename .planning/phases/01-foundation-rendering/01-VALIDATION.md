---
phase: 1
slug: foundation-rendering
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-15
---

# Phase 1 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | GUT 9.x (Godot Unit Test for Godot 4) |
| **Config file** | `diablo-client/addons/gut/` — Wave 0 installs |
| **Quick run command** | `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit` |
| **Full suite command** | `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit -glog=2` |
| **Estimated runtime** | ~30 seconds |

---

## Sampling Rate

- **After every task commit:** Run `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit`
- **After every plan wave:** Run `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit -glog=2`
- **Before `/gsd:verify-work`:** Full suite must be green + visual inspection of rendered game
- **Max feedback latency:** ~30 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 1-W0-01 | W0 | 0 | REND-03 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_shader_utils.gd -gexit` | ❌ W0 | ⬜ pending |
| 1-W0-02 | W0 | 0 | REND-04 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_entity_flash.gd -gexit` | ❌ W0 | ⬜ pending |
| 1-W0-03 | W0 | 0 | REND-05 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_item_drop.gd -gexit` | ❌ W0 | ⬜ pending |
| 1-01-01 | 01 | 1 | REND-01 | manual | Visual inspection — isometric TileMapLayer renders with Y-sort | ❌ W0 | ⬜ pending |
| 1-01-02 | 01 | 1 | REND-02 | manual | Visual inspection — sprites depth-sort correctly against tiles | ❌ W0 | ⬜ pending |
| 1-02-01 | 02 | 1 | REND-03 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_shader_utils.gd -gexit` | ❌ W0 | ⬜ pending |
| 1-02-02 | 02 | 1 | REND-04 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_entity_flash.gd -gexit` | ❌ W0 | ⬜ pending |
| 1-02-03 | 02 | 1 | REND-05 | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_item_drop.gd -gexit` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `diablo-client/addons/gut/` — install GUT 9.x (Godot Asset Library or manual copy)
- [ ] `diablo-client/tests/` — create test directory structure
- [ ] `diablo-client/tests/unit/test_shader_utils.gd` — covers REND-03 (wobble shader parameter sets/gets, instance uniform behavior)
- [ ] `diablo-client/tests/unit/test_entity_flash.gd` — covers REND-04 (hit flash modifier tween from 1.0→0.0)
- [ ] `diablo-client/tests/unit/test_item_drop.gd` — covers REND-05 (rarity → ShaderMaterial assignment, no material for Normal/Magic)

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Isometric TileMapLayer renders with correct Y-sort | REND-01 | Rendering correctness requires visual inspection; unit tests can only check node property configuration | Run game → confirm tiles render with correct isometric perspective, Y-sort on entity container active, ground layer flat |
| Sprite characters depth-sort correctly against tiles | REND-02 | Actual depth ordering requires visual confirmation in running game | Run game → move player behind/in-front of wall tiles → confirm correct draw order at all positions |
| Idle wobble animation visible oscillation | REND-03 | Visual oscillation amplitude/timing requires human judgment | Run game → observe sprite: should bounce ~5px vertically with squash/stretch visible |
| Hit flash visible on damage signal | REND-04 | Flash visual effect requires running game observation | Run game → trigger damage signal → confirm white flash appears and fades over ~0.12s |
| Rarity outline colors distinguishable | REND-05 | Color accuracy and visibility requires human inspection | Run game → spawn Rare (yellow, 2px) and Unique (gold, 3px) item drops → confirm outline visible and colors distinct |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 30s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
