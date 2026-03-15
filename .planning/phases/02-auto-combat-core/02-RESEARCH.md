# Phase 2: Auto-Combat Core - Research

**Researched:** 2026-03-16
**Domain:** Godot 4.6 GDScript — Auto-targeting AI, CharacterBody2D movement, Area2D weapon detection, Hitbox/Hurtbox, Projectiles, Skill timers, Hit juice (freeze frames, screen shake), Character class design
**Confidence:** HIGH (core patterns derived from Brotato source reference + Godot 4.x verified APIs; no external dependencies beyond built-ins)

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| CMBT-01 | Fully automatic combat — character moves, attacks, and uses skills without player input | NavigationAgent2D + target tracking via group query; player _physics_process drives auto-movement toward current_target |
| CMBT-02 | Weapons auto-detect and attack nearest enemies (Area2D range detection, Brotato-style) | Area2D detection zone on weapon; body_entered/body_exited signals maintain _targets_in_range list; closest target by distance_squared_to |
| CMBT-03 | Support melee (sweep/thrust) and ranged weapon types | Melee: Area2D hitbox sweep enabled for 0.2s; Ranged: CharacterBody2D projectile with linear velocity toward target |
| CMBT-04 | Skill hotbar with 4-6 auto-cast skills (Diablo 3 style design) | Array of Skill Resources; each with cooldown Timer; _physics_process auto-fires skill when Timer expired + target in range |
| CMBT-05 | Hit feedback "juice" (freeze frames, screen shake, flash, sound effects) | Engine.time_scale=0 freeze frame (0.05s); Camera2D.offset tween for shake; existing hit_flash shader; AudioStreamPlayer for SFX |
| PROG-04 | 1 fully playable class in v1 | Necromancer/Warrior class Resource with base stats dict, skill array, and class-identifying sprite |
</phase_requirements>

---

## Summary

Phase 2 builds on the rendering foundation established in Phase 1: CharacterBody2D Player and Enemy nodes exist, the hit flash shader works, Events autoload is wired, and GUT 9.6 tests pass. What is missing is all gameplay logic: the player does not move autonomously, weapons do not exist, enemies do not have health or AI, and there is no skill system.

The central architecture decision for this phase is **whether to use Godot's NavigationAgent2D or a direct vector-chase approach** for auto-movement. For a Brotato-style game with open arenas and no complex navigation meshes, direct vector-chase (`(target.global_position - global_position).normalized() * speed`) is correct and simpler. NavigationAgent2D is needed only when pathfinding around obstacles is required — that is a Phase 3+ concern. Direct chase will be used here.

The **Brotato reference codebase at F:/Brotato** provides the exact patterns this project should replicate at a simpler scale. Key patterns to port: Area2D detection with `_targets_in_range` list, `distance_squared_to` for nearest-enemy selection (avoids sqrt), cooldown-driven auto-attack loop via countdown float in `_physics_process`, and the Hitbox/Hurtbox pattern using two separate Area2D nodes for clean separation of damage dealing from damage receiving.

**The hit "juice" system** (CMBT-05) is partially built: the hit flash shader exists from Phase 1. What needs adding is: freeze frames via `Engine.time__scale = 0.0` for 2-3 frames then restore, screen shake via `Camera2D.offset` tween, and audio. The Engine.time_scale approach is the standard Godot technique for freeze frames — it pauses the entire scene uniformly including physics, which is exactly correct behavior.

**Primary recommendation:** Build in wave order — (1) Enemy health/death system + Hitbox/Hurtbox; (2) Player auto-movement + nearest enemy targeting; (3) Melee weapon with sweep hitbox; (4) Ranged weapon with projectile; (5) Skill hotbar auto-cast; (6) Hit juice polish; (7) Class definition Resource. This ordering ensures each wave has a testable state.

---

## Standard Stack

### Core

| Feature | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| CharacterBody2D | Godot 4.6 built-in | Player and Enemy movement bodies | Already used in Phase 1; provides move_and_slide with collision |
| Area2D | Godot 4.6 built-in | Weapon detection range + Hitbox + Hurtbox | Native overlap detection, signal-based, no polling required |
| CollisionShape2D | Godot 4.6 built-in | Shape for Area2D and CharacterBody2D | CapsuleShape2D already on Player/Enemy from Phase 1 |
| Timer node | Godot 4.6 built-in | Weapon cooldowns, skill cooldowns, freeze frame restore | Declarative, autostart-capable, signal-based |
| Engine.time_scale | Godot 4.6 built-in | Freeze frame effect | Pauses all physics/process uniformly; standard Godot juice technique |
| Camera2D.offset | Godot 4.6 built-in | Screen shake | Tween offset back to zero after shake magnitude applied |
| Tween | Godot 4.6 built-in | Screen shake, flash restore | create_tween() + tween_method() already used in Phase 1 |
| Resource (custom class) | Godot 4.6 built-in | CharacterClass, WeaponData, SkillData definitions | Data-driven design; Resources serialize cleanly, can be @exported |
| AudioStreamPlayer2D | Godot 4.6 built-in | Hit sounds, attack sounds | Positional audio with attenuation; simpler AudioStreamPlayer for screen-level sounds |

### Supporting

| Feature | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| CharacterBody2D.velocity | Godot 4.6 built-in | Direct vector movement | Set velocity = direction * speed, then move_and_slide() |
| @export vars on Resource | Godot 4.6 built-in | Inspector-editable class/skill/weapon stats | Enables editing stats in Godot editor without code changes |
| get_tree().get_nodes_in_group() | Godot 4.6 built-in | Find all enemies from player script | Groups already established: Player adds to "player", Enemy adds to "enemies" |
| distance_squared_to() | Godot 4.6 built-in | Find nearest enemy without sqrt | Use instead of distance_to() for all proximity comparisons — avoids sqrt overhead |
| PackedScene.instantiate() | Godot 4.6 built-in | Spawn projectiles at runtime | Standard scene instantiation pattern |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Direct vector-chase movement | NavigationAgent2D | NavAgent requires NavMesh baking; direct chase is sufficient for open arena; Phase 3 adds obstacles |
| Area2D Hitbox/Hurtbox pattern | Direct collision in move_and_slide | Hitbox/Hurtbox separates attack detection from body physics; Brotato uses it; much cleaner for multi-weapon |
| Engine.time_scale freeze frame | SceneTreeTimer with zero-duration | time_scale pauses all nodes uniformly; timer approach only pauses game logic, not visual frame hold |
| Float countdown for cooldowns | Timer node | Float countdown in _physics_process is lower overhead; Timer node is cleaner for skills with signals; use Timer for skills, float for per-frame weapon cooldowns |
| Resource for class/weapon data | Dictionary | Resource gives typed @export fields, editor UI, .tres file persistence; Dictionary is stringly typed |

**Installation:** No new packages needed. All systems use Godot 4.6 built-ins.

---

## Architecture Patterns

### Recommended Project Structure (additions to Phase 1 scaffold)

```
diablo-client/
├── scenes/
│   ├── entities/
│   │   ├── player/
│   │   │   ├── Player.gd          # REWRITE: auto-movement, targeting, class integration
│   │   │   └── Player.tscn        # ADD: DetectionArea (Area2D), SkillManager (Node)
│   │   └── enemy/
│   │       ├── Enemy.gd           # REWRITE: health, death, groups
│   │       └── Enemy.tscn         # ADD: Hurtbox (Area2D), HealthBar label
│   ├── weapons/
│   │   ├── MeleeWeapon.tscn       # NEW: Area2D hitbox, sweep logic
│   │   ├── MeleeWeapon.gd
│   │   ├── RangedWeapon.tscn      # NEW: fires Projectile scenes
│   │   └── RangedWeapon.gd
│   └── projectiles/
│       ├── Projectile.tscn        # NEW: CharacterBody2D, Hitbox
│       └── Projectile.gd
├── src/
│   ├── autoloads/
│   │   ├── Events.gd              # EXTEND: add enemy_died, skill_cast signals
│   │   └── Game.gd                # EXTEND: current_class, freeze_frame()
│   ├── resources/
│   │   ├── CharacterClass.gd      # NEW: Resource subclass — stats, skills, sprite
│   │   ├── WeaponData.gd          # NEW: Resource subclass — damage, range, cooldown, type
│   │   └── SkillData.gd           # NEW: Resource subclass — cooldown, effect, name, icon
│   └── shaders/                   # Unchanged from Phase 1
├── assets/
│   ├── classes/                   # NEW: class .tres resource files
│   │   └── warrior.tres           # or necromancer.tres
│   └── audio/
│       └── sfx/                   # NEW: hit.wav, attack.wav
└── tests/
    └── unit/
        ├── test_auto_movement.gd  # NEW: CMBT-01
        ├── test_targeting.gd      # NEW: CMBT-02
        ├── test_weapon_hitbox.gd  # NEW: CMBT-03
        ├── test_skill_autocast.gd # NEW: CMBT-04
        └── test_hit_juice.gd      # NEW: CMBT-05
```

### Pattern 1: Auto-Movement Toward Nearest Enemy (CMBT-01)

**What:** In `_physics_process`, find the nearest enemy via group query, cache it as `current_target`, move toward it. Stop when within attack range.

**When to use:** Every frame while combat is active and a live target exists.

```gdscript
# Player.gd — auto-movement pattern
var current_target: Node2D = null
const ATTACK_RANGE := 80.0
const MOVE_SPEED := 200.0

func _physics_process(_delta: float) -> void:
    _update_target()
    if current_target != null and is_instance_valid(current_target):
        var dist := global_position.distance_to(current_target.global_position)
        if dist > ATTACK_RANGE:
            velocity = (current_target.global_position - global_position).normalized() * MOVE_SPEED
        else:
            velocity = Vector2.ZERO
    else:
        velocity = Vector2.ZERO
    move_and_slide()

func _update_target() -> void:
    # Validate current target still alive
    if current_target != null and (not is_instance_valid(current_target) or current_target.is_dead):
        current_target = null
    if current_target != null:
        return
    # Find nearest enemy by distance_squared (avoids sqrt)
    var enemies := get_tree().get_nodes_in_group("enemies")
    var min_dist_sq := INF
    for e in enemies:
        if not is_instance_valid(e) or e.is_dead:
            continue
        var d := global_position.distance_squared_to(e.global_position)
        if d < min_dist_sq:
            min_dist_sq = d
            current_target = e
```

Source: Brotato `closest_enemy_target_behavior.gd` pattern adapted for Godot 4 direct group query.

### Pattern 2: Area2D Hitbox / Hurtbox (CMBT-02, CMBT-03)

**What:** Separate Area2D nodes for dealing damage (Hitbox) and receiving damage (Hurtbox). The Hitbox's `area_entered` signal fires when it overlaps a Hurtbox. Hurtbox belongs to the entity that can be hurt; Hitbox belongs to weapons and projectiles.

**When to use:** All damage dealing. Never use CharacterBody2D body collision for damage.

```gdscript
# Hurtbox.gd — child of Enemy/Player
class_name Hurtbox
extends Area2D

# CollisionLayer: 2 (hurtboxes)
# CollisionMask: none (hurtboxes do not query anything)

func enable() -> void:
    set_deferred("monitoring", true)
    set_deferred("monitorable", true)

func disable() -> void:
    set_deferred("monitoring", false)
    set_deferred("monitorable", false)
```

```gdscript
# Hitbox.gd — child of weapons/projectiles
class_name Hitbox
extends Area2D

var damage: int = 1
var from: Node2D  # who owns this hitbox

# CollisionLayer: none
# CollisionMask: 2 (detects hurtboxes)

func _ready() -> void:
    area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
    if area is Hurtbox and area.get_parent().has_method("take_damage"):
        area.get_parent().take_damage(damage, from)
```

Source: Godot 4 official pattern — "Using Areas for Hitboxes and Hurtboxes" (godotengine.org tutorials); Brotato `hitbox.gd` / `hurtbox.gd` in `F:/Brotato/overlap/`.

### Pattern 3: Melee Sweep Attack (CMBT-03)

**What:** Melee weapon has a Hitbox Area2D that is disabled by default. On attack, enable the Hitbox for a brief window (0.15-0.2s), then disable. The attack fires on a cooldown timer.

**When to use:** All melee weapons.

```gdscript
# MeleeWeapon.gd
class_name MeleeWeapon
extends Node2D

@export var damage: int = 10
@export var attack_cooldown: float = 0.8
@export var attack_duration: float = 0.18  # hitbox active window

@onready var hitbox: Hitbox = $Hitbox

var _cooldown_remaining: float = 0.0
var _active_remaining: float = 0.0

func _physics_process(delta: float) -> void:
    _cooldown_remaining = max(0.0, _cooldown_remaining - delta)
    if _active_remaining > 0.0:
        _active_remaining -= delta
        if _active_remaining <= 0.0:
            hitbox.disable()
    if _cooldown_remaining <= 0.0 and _active_remaining <= 0.0:
        _attack()

func _attack() -> void:
    hitbox.damage = damage
    hitbox.enable()
    _active_remaining = attack_duration
    _cooldown_remaining = attack_cooldown
    Events.skill_cast.emit(self)  # triggers visual feedback
```

### Pattern 4: Ranged Weapon and Projectile (CMBT-03)

**What:** Ranged weapon instantiates a Projectile scene on cooldown. Projectile is a CharacterBody2D that moves at constant velocity and has a Hitbox child that fires on enemy Hurtbox overlap.

**When to use:** All ranged weapons.

```gdscript
# RangedWeapon.gd
class_name RangedWeapon
extends Node2D

@export var damage: int = 8
@export var attack_cooldown: float = 1.2
@export var projectile_scene: PackedScene

var _cooldown_remaining: float = 0.0
var _owner_entity: Node2D  # set by player when weapon is added

func _physics_process(delta: float) -> void:
    _cooldown_remaining = max(0.0, _cooldown_remaining - delta)
    if _cooldown_remaining <= 0.0 and _owner_entity != null:
        var target := _owner_entity.current_target
        if target != null and is_instance_valid(target):
            _fire(target)

func _fire(target: Node2D) -> void:
    var proj: Projectile = projectile_scene.instantiate()
    get_tree().current_scene.add_child(proj)
    proj.global_position = global_position
    proj.direction = (target.global_position - global_position).normalized()
    proj.damage = damage
    _cooldown_remaining = attack_cooldown
```

```gdscript
# Projectile.gd
class_name Projectile
extends CharacterBody2D

@export var speed: float = 600.0
var direction: Vector2 = Vector2.RIGHT
var damage: int = 1

@onready var hitbox: Hitbox = $Hitbox
@onready var lifetime_timer: Timer = $LifetimeTimer

func _ready() -> void:
    hitbox.damage = damage
    lifetime_timer.start(3.0)
    lifetime_timer.timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
    velocity = direction * speed
    var collision := move_and_slide()
    # Queue free on wall collision
    if get_slide_collision_count() > 0:
        queue_free()
```

### Pattern 5: Skill Auto-Cast on Cooldown (CMBT-04)

**What:** Player holds an array of SkillData Resources. Each skill tracks its own remaining cooldown as a float. In `_physics_process`, decrement all cooldowns; when a skill's cooldown reaches 0 and a target exists, cast it and reset.

**When to use:** All player skills. Keeps skill logic in the player script for Phase 2; refactor to a SkillManager node in Phase 6 if complexity grows.

```gdscript
# In Player.gd — skill system
var skills: Array[SkillData] = []
var _skill_cooldowns: Array[float] = []

func _ready() -> void:
    # Load class skills from CharacterClass resource
    if character_class != null:
        skills = character_class.skills.duplicate()
        _skill_cooldowns.resize(skills.size())
        _skill_cooldowns.fill(0.0)

func _physics_process(delta: float) -> void:
    _update_target()
    _update_movement()
    _process_skills(delta)

func _process_skills(delta: float) -> void:
    if current_target == null or not is_instance_valid(current_target):
        return
    for i in skills.size():
        _skill_cooldowns[i] = max(0.0, _skill_cooldowns[i] - delta)
        if _skill_cooldowns[i] <= 0.0:
            _cast_skill(i)
            _skill_cooldowns[i] = skills[i].cooldown

func _cast_skill(index: int) -> void:
    var skill: SkillData = skills[index]
    # Skill effect dispatch — each SkillData has an effect_type enum
    Events.skill_cast.emit(self, skill)
    # Apply immediate effect (Phase 2: simple damage aoe or self-buff)
    match skill.effect_type:
        SkillData.EffectType.DAMAGE_AOE:
            _apply_aoe_damage(skill)
        SkillData.EffectType.SELF_BUFF:
            _apply_self_buff(skill)
```

### Pattern 6: Freeze Frame + Screen Shake (CMBT-05)

**What:** On significant hit, pause all processing momentarily via `Engine.time_scale = 0.0`, then restore after a fixed real-time delay using `SceneTreeTimer` with `process_always = true`. Screen shake applies a random offset to Camera2D and tweens back to zero.

**When to use:** On every hit; scale duration with hit significance (normal = 0.04s, crit/kill = 0.08s).

```gdscript
# Game.gd autoload — centralized juice
func freeze_frame(duration: float = 0.05) -> void:
    Engine.time_scale = 0.0
    # SceneTreeTimer with process_always=true runs even when time_scale=0
    await get_tree().create_timer(duration, true).timeout
    Engine.time_scale = 1.0

func screen_shake(camera: Camera2D, magnitude: float = 8.0, duration: float = 0.15) -> void:
    var tween := create_tween()
    var steps := 6
    for i in steps:
        var offset := Vector2(
            randf_range(-magnitude, magnitude),
            randf_range(-magnitude, magnitude)
        )
        tween.tween_property(camera, "offset", offset, duration / steps)
    tween.tween_property(camera, "offset", Vector2.ZERO, duration / steps)
```

Source: Godot official docs — `Engine.time_scale`; `SceneTreeTimer` `process_always` parameter (Godot 4.0+). The `process_always = true` flag is the critical detail that makes the timer run during time_scale=0.

### Pattern 7: CharacterClass Resource (PROG-04)

**What:** A Resource subclass that defines a playable class. Stored as a `.tres` file, exported on the Player node. The player reads stats and skills from this resource.

**When to use:** Phase 2 defines exactly one class. The Resource pattern enables adding more classes in Phase 6 without code changes.

```gdscript
# src/resources/CharacterClass.gd
class_name CharacterClass
extends Resource

@export var class_name_display: String = "Warrior"
@export var class_description: String = ""
@export var sprite_texture: Texture2D
@export var base_health: int = 100
@export var base_speed: float = 200.0
@export var base_damage_multiplier: float = 1.0
@export var starting_weapon: WeaponData
@export var skills: Array[SkillData] = []
```

```gdscript
# src/resources/SkillData.gd
class_name SkillData
extends Resource

enum EffectType { DAMAGE_AOE, SELF_BUFF, SUMMON, DEBUFF }

@export var skill_name: String = ""
@export var cooldown: float = 5.0
@export var damage: int = 0
@export var effect_type: EffectType = EffectType.DAMAGE_AOE
@export var radius: float = 100.0
@export var duration: float = 0.0
@export var icon: Texture2D
```

### Anti-Patterns to Avoid

- **Using CharacterBody2D body collision for damage:** Physics collisions are for movement; Area2D Hitbox/Hurtbox is for damage. Mixing them causes jitter, missed hits, and invincibility window bugs.
- **Calling distance_to() in a tight loop:** `distance_squared_to()` avoids the sqrt. For nearest-enemy selection called every physics frame with many enemies, this matters.
- **Modifying Engine.time_scale without `process_always=true` on the restore timer:** The restore timer will never fire if it runs in the frozen timescale. Always pass `true` as the second argument to `create_timer()`.
- **Instantiating projectiles as children of the weapon/player node:** Projectiles must be children of the main scene (or a dedicated projectiles container) so they persist after the weapon's owner moves or is freed.
- **Polling for targets every physics frame with no cache:** Cache `current_target`. Re-evaluate only when the target becomes invalid (dead/freed). Brotato's `ClosestEnemyTargetBehavior` re-evaluates on `body_entered`/`body_exited` signals, not every frame.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Freeze frame | Custom time-stopping node | `Engine.time_scale = 0.0` + `SceneTreeTimer(process_always=true)` | Engine-level; affects all nodes uniformly; 3 lines |
| Projectile movement | RigidBody2D with physics | CharacterBody2D + constant velocity in `_physics_process` | Predictable, no physics solver overhead, easy to control lifetime |
| Hit registration | Body collision in move_and_slide | Area2D Hitbox/Hurtbox overlap | Decoupled from physics; supports multiple simultaneous hits; standard ARPG pattern |
| Nearest enemy | Spatial hash / quadtree | `get_nodes_in_group()` + `distance_squared_to` loop | Sufficient for Phase 2 enemy counts (<20); optimize in Phase 3 if needed |
| Skill cooldown tracking | AnimationPlayer state machine | Float array decremented in `_physics_process` | Simpler; directly inspectable; no AnimationPlayer complexity |
| Screen shake | Custom camera script with noise | Tween on `Camera2D.offset` | Built-in; 10 lines; no extra nodes |
| Class data | Hard-coded stat constants in Player.gd | `CharacterClass` Resource `.tres` file | Data-driven; editable in inspector; reusable for future classes |

**Key insight:** Godot 4's built-in `Engine.time_scale`, `Area2D` overlap detection, and `Tween` cover all hit-juice and targeting requirements without custom systems. The Hitbox/Hurtbox pattern replaces the entire collision-based damage model cleanly.

---

## Common Pitfalls

### Pitfall 1: SceneTreeTimer Freezes During time_scale=0

**What goes wrong:** `await get_tree().create_timer(0.05).timeout` never fires when `Engine.time_scale = 0.0` — the freeze frame lasts forever.
**Why it happens:** `create_timer()` defaults to `process_always = false`, meaning the timer obeys `time_scale`. At 0.0, it never ticks.
**How to avoid:** Pass `true` as the second argument: `create_timer(0.05, true)`. The `process_always` parameter was added in Godot 4.0 specifically for this use case.
**Warning signs:** Game freezes permanently after the first hit.

### Pitfall 2: Area2D Overlap Detection on Disabled Nodes

**What goes wrong:** Hitbox fires `area_entered` even when the weapon is disabled or the target is dead, dealing damage to corpses or triggering on freed nodes.
**Why it happens:** Area2D continues monitoring while the node is in the scene tree, even if the owning entity's `visible = false` or `is_dead = true`.
**How to avoid:** In `Hurtbox.disable()` and `Hitbox.disable()`, use `set_deferred("monitorable", false)` and `set_deferred("monitoring", false)` — not just disabling the parent node. Check `is_instance_valid()` and `is_dead` guard in all damage handlers.
**Warning signs:** Dead enemies take damage and their health goes negative; error "Invalid get: instance base is null" in area callbacks.

### Pitfall 3: Projectile Parented to Player/Weapon

**What goes wrong:** Projectile moves with the player (is offset by player position), or is freed when player is freed.
**Why it happens:** `add_child(projectile)` on the weapon node makes projectile a child of that node. Player movement transforms propagate to children.
**How to avoid:** Add projectiles to the main scene's "Entities" container or `get_tree().current_scene`: `get_tree().current_scene.get_node("SortableLayer/Entities").add_child(proj)`. Set `proj.global_position` AFTER adding to scene.
**Warning signs:** All projectiles fly in arcs relative to the player's movement direction rather than toward the target.

### Pitfall 4: set_deferred Required for CollisionShape Changes

**What goes wrong:** Enabling/disabling a CollisionShape2D or changing monitoring on Area2D during physics processing causes Godot error: "Calling set_physics_process (or similar) during a physics callback is not allowed."
**Why it happens:** Godot 4's physics engine locks shape modifications during the physics frame.
**How to avoid:** Always use `set_deferred("disabled", false)` on CollisionShape2D and `set_deferred("monitoring", true)` on Area2D instead of direct assignment in `_physics_process`.
**Warning signs:** One-time errors in output: "Physics body can only be moved during _physics_process or _integrate_forces."

### Pitfall 5: Enemy `is_dead` Flag Missing

**What goes wrong:** Player continues chasing and targeting enemies that are playing their death animation or have been queued for freeing but not yet removed from the scene tree.
**Why it happens:** `queue_free()` defers the actual removal. `get_nodes_in_group("enemies")` still returns the node for the current frame after `queue_free()` is called.
**How to avoid:** All enemies must have `var is_dead: bool = false`. Set it to `true` before calling `queue_free()`. All targeting code guards with `if not is_instance_valid(e) or e.is_dead: continue`.
**Warning signs:** Player oscillates or "glitches" toward recently-killed enemies for 1-2 frames.

### Pitfall 6: Flash Shader State After Phase 1 Pattern

**What goes wrong:** The hit flash shader from Phase 1 swaps the entire ShaderMaterial, destroying the wobble material. When `take_damage` is called multiple times rapidly, the tween callbacks pile up and the wobble is never properly restored.
**Why it happens:** Phase 1 Player.gd creates a new `wobble_mat` in the tween callback. Rapid repeated calls create multiple overlapping tweens each trying to restore the material.
**How to avoid:** In Phase 2's rewrite of `take_damage`, check if a flash tween is already active and kill it before starting a new one. Use a dedicated `_flash_tween: Tween` variable that is `kill()`ed before reassignment.
**Warning signs:** After rapid hits, player sprite loses wobble permanently or wobble speed resets to default.

### Pitfall 7: Skills Cast Before First Target Acquired

**What goes wrong:** Skills fire immediately at game start when no enemies are in range, wasting cooldowns.
**Why it happens:** `_skill_cooldowns` initializes to 0.0, so all skills fire in the first physics frame.
**How to avoid:** Initialize `_skill_cooldowns` to each skill's full `cooldown` value, not 0.0. Skills become available only after the first full cooldown cycle.
**Warning signs:** All skill effects trigger in the first game frame on an empty target.

---

## Code Examples

### Verified: Engine.time_scale Freeze Frame with process_always

```gdscript
# Source: Godot 4 official docs — Engine.time_scale property
# Game.gd autoload
func freeze_frame(duration: float = 0.05) -> void:
    Engine.time_scale = 0.0
    # CRITICAL: second argument true = timer runs regardless of time_scale
    await get_tree().create_timer(duration, true).timeout
    Engine.time_scale = 1.0
```

### Verified: Area2D Overlap with Deferred Safety

```gdscript
# Source: Godot 4 official docs — Area2D, CollisionShape2D.disabled
# Pattern confirmed in F:/Brotato/overlap/hitbox.gd and hurtbox.gd

func enable() -> void:
    # set_deferred required when called from _physics_process
    $CollisionShape2D.set_deferred("disabled", false)
    set_deferred("monitoring", true)
    set_deferred("monitorable", true)

func disable() -> void:
    $CollisionShape2D.set_deferred("disabled", true)
    set_deferred("monitoring", false)
    set_deferred("monitorable", false)
```

### Verified: Nearest Enemy via Group Query (Brotato pattern in Godot 4)

```gdscript
# Source: adapted from F:/Brotato/entities/units/target_behavior/closest_enemy_target_behavior.gd
# Brotato uses a tracking list from Area2D signals; we use group query for Phase 2 simplicity

func _find_nearest_enemy() -> Node2D:
    var nearest: Node2D = null
    var min_dist_sq := INF
    for e in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(e) or e.get("is_dead"):
            continue
        var d := global_position.distance_squared_to(e.global_position)
        if d < min_dist_sq:
            min_dist_sq = d
            nearest = e
    return nearest
```

### Verified: Camera2D Screen Shake via Tween

```gdscript
# Source: Godot 4 Tween API — tween_property on Camera2D
# Camera2D.offset is a Vector2 property that offsets the camera from its follow target

func screen_shake(camera: Camera2D, magnitude: float = 8.0) -> void:
    var tween := create_tween()
    for i in 5:
        tween.tween_property(camera, "offset",
            Vector2(randf_range(-magnitude, magnitude), randf_range(-magnitude, magnitude)),
            0.03)
    tween.tween_property(camera, "offset", Vector2.ZERO, 0.03)
```

### Reference: Brotato Enemy Nearest-Target Pattern (from F:/Brotato)

```
closest_enemy_target_behavior.gd pattern:
1. Maintain _targets_in_range Array — add on body_entered, remove on body_exited
2. On update_target(): iterate _targets_in_range, find min distance_squared_to()
3. Fallback: if _targets_in_range empty, call entity_spawner_ref.get_all_enemies()
4. Connect "died" signal on current_target → clear when dead
Key: distance_squared_to avoids sqrt; cache current_target; validate with is_instance_valid
```

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| YSort node for depth | `y_sort_enabled` on Node2D | Godot 4.0 | Already handled in Phase 1 |
| RigidBody2D for projectiles | CharacterBody2D + manual velocity | Godot 4.x best practice | Deterministic; no physics solver bouncing |
| AnimationPlayer for skill timers | Float countdown in _physics_process or Timer node | Godot 4 idiom | Simpler; no animation resource required for pure timing |
| `$Timer.start()` with one-shot | `get_tree().create_timer()` for transient timers | Godot 4.0 | `create_timer` doesn't require a Timer node in the scene; good for transient freeze-frame duration |
| Godot 3 signal connection `connect("sig", self, "method")` | `signal.connect(callable)` | Godot 4.0 | All signal connections must use Callable syntax |

**Deprecated/outdated:**
- Godot 3 `connect("signal_name", self, "_method_name")`: replaced by `signal_name.connect(_method_name)` in Godot 4
- `KinematicBody2D`: renamed to `CharacterBody2D` in Godot 4 (already handled)
- Passing `CONNECT_DEFERRED` flag to connect(): use `call_deferred` or `set_deferred` directly instead

---

## Open Questions

1. **Class Identity: Warrior vs Necromancer for Phase 2**
   - What we know: PROG-04 requires "1 recognizable character class with distinct visual identity and skill set." Phase 2 needs only one placeholder class. Brotato's potato sprite is in place for the player.
   - What's unclear: Whether the user wants a specific class archetype (melee/ranged/summoner) for Phase 2.
   - Recommendation: Default to a "Warrior" archetype (melee weapon primary + 2 skills: AOE slam, passive damage boost). This is the simplest to implement and most natural for testing auto-melee. If a different archetype is preferred, it only requires changing the CharacterClass .tres file contents — the code is the same.

2. **Sprite assets for Phase 2 combat feel**
   - What we know: Player uses `potato.png` (Brotato player sprite), Enemy uses `baby_alien.png`. Both are placeholder PNG assets already imported.
   - What's unclear: Whether to add directional sprite flipping (mirror X based on movement direction) for combat feel, or keep static sprites for Phase 2 simplicity.
   - Recommendation: Add sprite X-flip based on velocity.x sign in Phase 2 — it is a single line and significantly improves visual clarity of combat. `_sprite.flip_h = velocity.x < 0`

3. **Damage formula design**
   - What we know: STATE.md flags "Phase 2 (combat) may need deeper research into damage formula design."
   - What's unclear: Whether Phase 2 needs a full stats-scaling formula or simple flat damage values.
   - Recommendation: Phase 2 uses flat damage values defined on WeaponData and SkillData Resources. No formula scaling needed yet — that belongs in Phase 6 when stats allocation is built. Keep damage as a simple `int` property.

4. **Audio assets for hit sounds**
   - What we know: CMBT-05 requires "sound effects." No audio assets exist in the project.
   - What's unclear: Whether to use free placeholder audio from Godot Asset Library or create silent stubs.
   - Recommendation: Use Godot's built-in AudioStreamGenerator or a small free SFX pack (CC0). For Phase 2, 2-3 audio files are sufficient: hit_light.wav, hit_heavy.wav, skill_cast.wav. Source from freesound.org or kenney.nl (CC0).

---

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | GUT 9.6.0 (installed at `diablo-client/addons/gut/`) |
| Config file | `diablo-client/.gut_editor_opts.json` (auto-created by GUT) |
| Quick run command | `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit` |
| Full suite command | `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit -glog=2` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| CMBT-01 | Player velocity points toward nearest enemy when target exists; velocity = 0 when no target | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_auto_movement.gd -gexit` | ❌ Wave 0 |
| CMBT-02 | Nearest enemy returned is truly closest by distance; dead/invalid enemies excluded | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_targeting.gd -gexit` | ❌ Wave 0 |
| CMBT-03 | Melee Hitbox enabled/disabled in correct timing window; Projectile moves toward target direction | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_weapon_hitbox.gd -gexit` | ❌ Wave 0 |
| CMBT-04 | Skills fire when cooldown reaches 0 and target exists; cooldown resets after cast; no cast with no target | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_skill_autocast.gd -gexit` | ❌ Wave 0 |
| CMBT-05 | Engine.time_scale set to 0 then restored; Camera2D offset applied then returns to zero | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_hit_juice.gd -gexit` | ❌ Wave 0 |
| PROG-04 | CharacterClass resource loads; Player reads class stats correctly; skills array populated | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_character_class.gd -gexit` | ❌ Wave 0 |

Note: Visual confirmation of melee sweep arc, projectile trajectory, and shake intensity requires running the game and observing. Unit tests validate the logic (timing windows, damage registration, cooldown state) but not the visual appearance.

### Sampling Rate

- **Per task commit:** `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit`
- **Per wave merge:** Full suite — same command with `-glog=2`
- **Phase gate:** Full suite green + visual combat inspection before `/gsd:verify-work`

### Wave 0 Gaps

- [ ] `diablo-client/tests/unit/test_auto_movement.gd` — covers CMBT-01
- [ ] `diablo-client/tests/unit/test_targeting.gd` — covers CMBT-02
- [ ] `diablo-client/tests/unit/test_weapon_hitbox.gd` — covers CMBT-03
- [ ] `diablo-client/tests/unit/test_skill_autocast.gd` — covers CMBT-04
- [ ] `diablo-client/tests/unit/test_hit_juice.gd` — covers CMBT-05
- [ ] `diablo-client/tests/unit/test_character_class.gd` — covers PROG-04
- [ ] `diablo-client/scenes/weapons/` directory — weapon scenes
- [ ] `diablo-client/scenes/projectiles/` directory — projectile scenes
- [ ] `diablo-client/src/resources/` directory — CharacterClass.gd, SkillData.gd, WeaponData.gd

---

## Sources

### Primary (HIGH confidence)

- `F:/Brotato/entities/units/target_behavior/closest_enemy_target_behavior.gd` — Area2D-based nearest-target tracking; _targets_in_range list pattern; distance_squared_to idiom
- `F:/Brotato/entities/units/movement_behaviors/player_movement_behavior.gd` — movement behavior abstraction reference
- `F:/Brotato/entities/units/enemies/attack_behaviors/shooting_attack_behavior.gd` — ranged attack cooldown float pattern; projectile spawn direction calculation
- `F:/Brotato/overlap/hitbox.gd` and `hurtbox.gd` — Hitbox/Hurtbox Area2D pattern (confirmed names match Godot 4 Area2D API)
- `F:/Diablo/diablo-client/scenes/entities/player/Player.gd` — confirmed existing take_damage/flash pattern from Phase 1
- `F:/Diablo/diablo-client/scenes/world/World.tscn` — confirmed SortableLayer/Entities node path for projectile spawning
- `F:/Diablo/diablo-client/project.godot` — confirmed Godot 4.6, GL Compatibility renderer, existing input actions
- Godot 4 official docs — `Engine.time_scale` property: "Set to 0 to pause the game" (HIGH confidence — stable built-in API)
- Godot 4 official docs — `SceneTreeTimer` `process_always` parameter: fires regardless of time_scale when true (HIGH confidence — documented in Godot 4.0 changelog)
- Godot 4 official docs — `Area2D` `monitoring` / `monitorable` properties with `set_deferred` requirement (HIGH confidence — documented physics constraint)

### Secondary (MEDIUM confidence)

- Godot 4 docs — Camera2D.offset for screen shake pattern (MEDIUM — widely used community pattern, not a specific official tutorial but Camera2D.offset is documented)
- Multiple Godot community resources on Hitbox/Hurtbox pattern for 2D games (MEDIUM — consistent across sources, matches Brotato implementation)

### Tertiary (LOW confidence)

- Freeze frame duration values (0.04-0.08s) from community game-feel resources — needs tuning by feel during implementation; values are starting points only

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — all Godot 4.6 built-ins, no external dependencies
- Architecture patterns: HIGH — derived directly from Brotato source reference + verified Godot 4 API
- Pitfalls: HIGH — Engine.time_scale/process_always and set_deferred requirements are documented Godot 4 constraints
- Hit juice (freeze frame / screen shake): HIGH — Engine.time_scale approach is confirmed Godot 4 built-in; duration values LOW (tune by feel)
- Class design: MEDIUM — structure is solid, specific class choice (Warrior vs other) is pending user decision

**Research date:** 2026-03-16
**Valid until:** 2026-04-16 (Godot 4.6 stable API; all patterns are engine built-ins with no version risk)
