# Phase 1: Foundation & Rendering - Research

**Researched:** 2026-03-15
**Domain:** Godot 4.6 — Isometric TileMap, 2D GPU Shaders, Camera2D
**Confidence:** HIGH (core stack verified; shader patterns cross-referenced with official docs and community resources)

---

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**Wobble/Bounce Animation**
- Brotato-level amplitude: ~5px vertical bounce + visible squash/stretch
- Direction: primarily vertical bounce + slight horizontal sway
- Squash/stretch ratio: X scales to ~115%, Y scales to ~85% at peak compression (Brotato-level)
- Each unit gets a randomized wobble speed (like Brotato's randf_range approach) for natural variation
- Must be implemented entirely in GPU shader — no AnimationPlayer or CPU tween
- Shader uniforms should expose: amplitude, frequency, squash_amount for per-instance tuning

**Art Style & Placeholders**
- Final target style: Brotato visual style + dark dungeon/underground atmosphere
- Character/monster sprites: 128x128+ pixels
- Development placeholder: borrow sprites from F:\Brotato codebase (Godot 3.x) — user will replace with final art later
- Ground tiles: simple solid colors for v1 (no complex textures needed)

**Camera & Isometric View**
- Classic 2:1 isometric ratio (26.57° angle)
- Fixed camera zoom — no player zoom control
- Close-up perspective: characters occupy significant screen space (Brotato-like proximity)
- Tile size: 128x64 pixels (isometric diamond)
- Camera follows player character smoothly

**Rarity Color Scheme**
- Diablo classic colors: White (Normal) → Blue (Magic) → Yellow (Rare) → Gold/Brown (Unique)
- Outline style: solid color, not glowing/luminous
- Outline thickness varies by rarity: Normal=1px, Magic=1px, Rare=2px, Unique=3px
- Ground drops: only Rare and Unique show outline; Normal and Magic drops have no outline

### Claude's Discretion
- Exact shader implementation approach (vertex vs fragment, sine wave parameters)
- Project folder structure and autoload organization
- Camera smoothing algorithm and parameters
- TileMap layer configuration and Y-sort setup
- How to extract/convert Brotato 3.x sprites for use in Godot 4.x

### Deferred Ideas (OUT OF SCOPE)
None — discussion stayed within phase scope
</user_constraints>

---

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| REND-01 | 2.5D isometric game world with tile-based rendering | TileMapLayer with Isometric tile shape, 128x64 tile size, Y-sort enabled on entity layer |
| REND-02 | Characters and monsters rendered as simple sprite images | Sprite2D nodes as children of Y-sorted Node2D container; correct Y-sort origin placement |
| REND-03 | Idle wobble/bounce animation via GPU shader (position offset + squash/stretch, not CPU) | canvas_item vertex shader using TIME + sin(), instance uniforms for per-sprite speed variation |
| REND-04 | Hit flash shader for damage feedback (white flash on hit) | canvas_item fragment shader mixing texture color with flash_color via flash_modifier uniform |
| REND-05 | Outline/highlight shader for item rarity indication | canvas_item fragment shader sampling neighboring pixels via TEXTURE_PIXEL_SIZE; per-instance color + width uniforms |
</phase_requirements>

---

## Summary

This phase establishes the Godot 4.6 project's visual core: a rendered isometric world with GPU-animated sprites. The project already has a `diablo-client/` Godot 4.6 project configured with GL Compatibility renderer and D3D12 on Windows. No code or scenes exist yet — this is a greenfield build.

The primary technical risk is Y-sort correctness in isometric context. Godot 4.4+ resolved many earlier Y-sort issues, but isometric TileMapLayer still requires explicit per-tile `ysort_origin` configuration in the TileSet editor (set to the tile's bottom-center, approximately Y=32 for 64px tall tiles) and a careful scene hierarchy: ground layer outside the Y-sort container, wall/object layers and character nodes inside a shared Y-sort-enabled Node2D.

All three shaders (wobble, hit-flash, outline) are `shader_type canvas_item` and are straightforward in the GL Compatibility renderer. The key implementation decision for wobble is using `instance uniform float wobble_speed` so each sprite can have a randomized speed without requiring duplicated materials — Godot 4.0+ introduced per-instance uniforms that solve this problem cleanly.

The Brotato reference assets (PNG sprites, `.gdshader` files) are Godot 3.x resources. PNG sprites copy directly. Shader code must be rewritten for Godot 4 syntax but the logic maps 1:1.

**Primary recommendation:** Build in this order — project folder scaffold → TileMapLayer world → Sprite2D character with Y-sort → wobble shader → hit-flash shader → outline shader → Camera2D follow. Validate Y-sort visually at each step before proceeding.

---

## Standard Stack

### Core

| Library/Feature | Version | Purpose | Why Standard |
|-----------------|---------|---------|--------------|
| Godot 4.6 | 4.6 (config_features in project.godot) | Game engine + editor | Already established project |
| TileMapLayer | built-in | Isometric tile world | Native isometric tile shape, built-in Y-sort, replaces deprecated TileMap node |
| TileSet resource | built-in | Tile definitions, ysort_origin per tile | Single resource shared across TileMapLayer nodes |
| Sprite2D | built-in | Character/monster sprites | CanvasItem node with texture; supports ShaderMaterial |
| ShaderMaterial | built-in | Attaches .gdshader to Sprite2D | Standard way to apply custom GPU shaders |
| Camera2D | built-in | Smooth player follow | position_smoothing_enabled built-in, no external dep |
| GL Compatibility renderer | built-in | OpenGL-based rendering on Windows/D3D12 | Already configured in project.godot |

### Supporting

| Library/Feature | Version | Purpose | When to Use |
|-----------------|---------|---------|-------------|
| GUT (Godot Unit Test) | 9.x (Godot 4 branch) | Unit testing GDScript | Install via Asset Library for wave-gate tests |
| CharacterBody2D | built-in | Player/enemy physics node | Base node for entities requiring movement physics |
| AnimationPlayer | built-in | State-driven non-shader animation | NOT for wobble (locked to GPU shader); valid for future transitions |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| instance uniforms for wobble_speed | Duplicate ShaderMaterial per entity | Instance uniforms = 1 shader resource shared, duplicating wastes memory |
| TileMapLayer (new) | TileMap (deprecated) | TileMap is deprecated in Godot 4.4+; TileMapLayer is the modern replacement |
| Canvas_item vertex shader for wobble | AnimationPlayer + Bezier curves | AnimationPlayer = CPU-driven, breaks the locked requirement |
| Solid-color placeholder tiles | Procedural noise texture | Solid colors are faster, simpler, sufficient for v1 per locked decision |

**Installation (GUT for testing):**
```bash
# Via Godot editor: AssetLib → search "GUT" → install
# Or manually: copy addons/gut into diablo-client/addons/
```

---

## Architecture Patterns

### Recommended Project Structure

```
diablo-client/
├── project.godot               # existing — GL Compatibility, Godot 4.6
├── addons/
│   └── gut/                    # GUT testing framework (Wave 0 install)
├── src/
│   ├── autoloads/              # Globals — Game.gd, Events.gd
│   └── shaders/                # wobble.gdshader, hit_flash.gdshader, outline.gdshader
├── scenes/
│   ├── world/
│   │   └── World.tscn          # root scene: TileMapLayer layers + entity container
│   ├── entities/
│   │   ├── player/
│   │   │   └── Player.tscn     # CharacterBody2D + Sprite2D + Camera2D
│   │   └── enemy/
│   │       └── Enemy.tscn      # CharacterBody2D + Sprite2D
│   └── items/
│       └── ItemDrop.tscn       # Area2D + Sprite2D (outline shader applied at rarity)
├── assets/
│   ├── sprites/
│   │   ├── player/             # PNG sprites (from F:\Brotato placeholder)
│   │   └── enemies/
│   └── tiles/
│       └── tileset.tres        # TileSet resource with isometric 128x64 tiles
└── tests/
    └── unit/
        └── test_shader_utils.gd
```

### Pattern 1: Isometric TileMap Scene Hierarchy

**What:** Separate ground layer (no Y-sort) from object layers (Y-sort enabled) to prevent tiles from sorting against each other or against entities incorrectly.

**When to use:** Always in isometric Godot 4 games.

```gdscript
# World.tscn node hierarchy:
# World (Node2D) — Y Sort Enabled: OFF
#   GroundLayer (TileMapLayer) — Y Sort Enabled: OFF, isometric, 128x64
#   SortableLayer (Node2D) — Y Sort Enabled: ON
#     WallLayer (TileMapLayer) — Y Sort Enabled: ON (participates in sort)
#     Entities (Node2D) — Y Sort Enabled: ON
#       Player (CharacterBody2D)
#       Enemy_1 (CharacterBody2D)
```

Source: Godot Forum — correct Y-sort hierarchy for isometric TileMapLayer (verified 2025)

### Pattern 2: Per-Tile Y-Sort Origin in TileSet

**What:** For isometric tiles, the Y-sort origin must be set at the tile's visual "foot" (bottom-center of the diamond), not the default top-left.

**When to use:** Required for all non-flat isometric tiles that have height (walls, objects).

```
TileSet Editor steps:
1. Select tile → "Select" mode
2. In Properties panel → Y Sort Origin: set to 32 (half of tile height 64px)
   - This places sort origin at the diamond's bottom point
   - Sprites at the same screen Y will sort correctly relative to tiles
3. For wall tiles with visual height, set Y Sort Origin higher (e.g., Y=64 or Y=96)
   to push them behind entities standing "in front" of the wall
```

Note: For flat ground tiles with no visual height, Y-sort origin on the tile doesn't matter since the ground layer has Y-sort disabled.

### Pattern 3: Per-Instance Shader Speed via Instance Uniforms

**What:** Declare wobble_speed as an `instance uniform` so all sprites share one ShaderMaterial but each has its own randomized speed value.

**When to use:** Any per-entity variation that must not require duplicated material resources.

```glsl
# src/shaders/wobble.gdshader
shader_type canvas_item;

instance uniform float wobble_speed : hint_range(0.5, 3.0) = 1.0;
instance uniform float amplitude : hint_range(0.0, 10.0) = 5.0;
instance uniform float squash_amount : hint_range(0.0, 0.5) = 0.15;

void vertex() {
    // Vertical bounce: sine wave drives Y offset
    float t = sin(TIME * wobble_speed);
    VERTEX.y += t * amplitude;

    // Squash/stretch: inverse relationship between X and Y scale
    // Replicate Brotato: scale X to 1.15, scale Y to 0.85 at peak compression
    // VERTEX is in local sprite space; scale via UV pivot manipulation
    float abs_t = abs(t);
    // Apply squash as UV distortion around sprite center (0.5, 0.5)
    vec2 center = vec2(0.5, 0.5);
    vec2 uv_offset = UV - center;
    uv_offset.x *= 1.0 + squash_amount * abs_t;
    uv_offset.y *= 1.0 - squash_amount * abs_t;
    UV = uv_offset + center;
}
```

```gdscript
# In entity _ready():
func _ready() -> void:
    var mat := ShaderMaterial.new()
    mat.shader = preload("res://src/shaders/wobble.gdshader")
    $Sprite2D.material = mat
    # Randomize speed like Brotato's randf_range(1, 3)
    $Sprite2D.set_instance_shader_parameter("wobble_speed", randf_range(0.8, 2.5))
```

Note: `set_instance_shader_parameter()` is available on CanvasItem nodes in Godot 4.0+. Instance uniforms are limited to 16 per shader (scalar/vector only, no textures). Source: Godot Engine blog — "Godot 4.0 gets global and per-instance shader uniforms"

### Pattern 4: Hit Flash Shader (Fragment Only)

**What:** Fragment shader that mixes texture color toward a flash_color when flash_modifier > 0.

**When to use:** Triggered from GDScript by tweening flash_modifier from 1.0 to 0.0 over ~0.1s.

```glsl
# src/shaders/hit_flash.gdshader
# Rewritten for Godot 4 from F:\Brotato\resources\shaders\flash.gdshader
shader_type canvas_item;

uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float flash_modifier : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec4 color = texture(TEXTURE, UV);
    // Preserve alpha; only mix RGB toward white
    color.rgb = mix(color.rgb, flash_color.rgb, flash_modifier * color.a);
    COLOR = color;
}
```

```gdscript
# Trigger from entity script:
func take_damage(_amount: int) -> void:
    var tween := create_tween()
    $Sprite2D.material.set_shader_parameter("flash_modifier", 1.0)
    tween.tween_method(
        func(v): $Sprite2D.material.set_shader_parameter("flash_modifier", v),
        1.0, 0.0, 0.12
    )
```

Note: The Brotato original (F:\Brotato\resources\shaders\flash.gdshader) already uses Godot 4-compatible syntax (`source_color` hint). Minor change: add `* color.a` to avoid flashing transparent areas.

### Pattern 5: Outline Shader (Fragment, Neighbor Sampling)

**What:** Fragment shader that detects sprite edge pixels and draws a solid color outline at configurable width.

**When to use:** Applied to ItemDrop.tscn sprites for Rare (2px yellow) and Unique (3px gold) items only.

```glsl
# src/shaders/outline.gdshader
# Rewritten for Godot 4 (source_color hint, no uniform arrays limitation)
shader_type canvas_item;
render_mode unshaded;

uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 0.0, 1.0);
uniform float outline_width : hint_range(0.0, 5.0) = 1.0;

void fragment() {
    vec4 sprite_color = texture(TEXTURE, UV);
    COLOR = sprite_color;

    if (sprite_color.a > 0.0) {
        return; // Already opaque — draw sprite, no outline here
    }

    // Check if any neighbor within outline_width has alpha > 0
    vec2 pixel = TEXTURE_PIXEL_SIZE * outline_width;
    float neighbor_a = 0.0;
    neighbor_a += texture(TEXTURE, UV + vec2(pixel.x, 0.0)).a;
    neighbor_a += texture(TEXTURE, UV + vec2(-pixel.x, 0.0)).a;
    neighbor_a += texture(TEXTURE, UV + vec2(0.0, pixel.y)).a;
    neighbor_a += texture(TEXTURE, UV + vec2(0.0, -pixel.y)).a;
    neighbor_a += texture(TEXTURE, UV + vec2(pixel.x, pixel.y)).a;
    neighbor_a += texture(TEXTURE, UV + vec2(-pixel.x, pixel.y)).a;
    neighbor_a += texture(TEXTURE, UV + vec2(pixel.x, -pixel.y)).a;
    neighbor_a += texture(TEXTURE, UV + vec2(-pixel.x, -pixel.y)).a;

    if (neighbor_a > 0.0) {
        COLOR = outline_color;
    }
}
```

```gdscript
# Applied per rarity in ItemDrop._ready():
const RARITY_OUTLINE := {
    "normal":  null,   # no outline
    "magic":   null,   # no outline
    "rare":    { "color": Color(1, 0.9, 0, 1),    "width": 2.0 },  # yellow
    "unique":  { "color": Color(0.8, 0.6, 0.1, 1), "width": 3.0 }, # gold
}

func apply_rarity_outline(rarity: String) -> void:
    var config = RARITY_OUTLINE.get(rarity)
    if config == null:
        return
    var mat := ShaderMaterial.new()
    mat.shader = preload("res://src/shaders/outline.gdshader")
    mat.set_shader_parameter("outline_color", config.color)
    mat.set_shader_parameter("outline_width", config.width)
    $Sprite2D.material = mat
```

Note: The Brotato outline shader used Godot 3 multi-uniform approach (outline_color_0 through _3 for concentric outlines). For Godot 4 single-color outline, the simplified approach above is sufficient. `add_margins` vertex expansion (from the godotshaders.com 2D outline shader) is optional but prevents clipping when outline_width > 0.

### Pattern 6: Camera2D Smooth Follow

**What:** Camera2D child of Player node with position smoothing enabled.

**When to use:** Camera is always a direct child of the player CharacterBody2D.

```gdscript
# Player.tscn scene tree:
# Player (CharacterBody2D)
#   Sprite2D
#   Camera2D  ← child of Player; auto-follows parent position
#     position_smoothing_enabled: true
#     position_smoothing_speed: 5.0
#     process_callback: CAMERA2D_PROCESS_PHYSICS  ← sync with physics

# No code needed for basic follow; Camera2D inherits parent transform
# For decoupled smoothing (Claude's discretion recommendation):
# Use lerp in _physics_process if Camera2D is NOT a child
```

Source: Godot official docs — Camera2D properties (position_smoothing_enabled, position_smoothing_speed)

### Anti-Patterns to Avoid

- **Y-sort on the Ground Layer:** Enabling Y-sort on the ground TileMapLayer causes floor tiles to fight each other for draw order. Ground is flat — disable Y-sort on it.
- **AnimationPlayer for wobble:** Breaks the locked decision. All wobble must be GPU shader.
- **One ShaderMaterial per entity via duplication:** Creates N unique resources. Use `instance uniform` instead — one material, per-sprite parameter override.
- **Placing Camera2D outside player hierarchy without lerp code:** Camera2D tracks its own global position toward the target; without correct process_callback it jitters in physics games.
- **Shader with Godot 3 syntax in Godot 4:** The `hint_color` hint is `source_color` in Godot 4. `uniform arrays` are now supported in Godot 4 (Godot 3 limitation no longer applies).
- **Using the deprecated TileMap node:** TileMap is deprecated in Godot 4.4+. Use TileMapLayer exclusively.

---

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Sprite bounce animation | Custom _process loop writing position each frame | canvas_item vertex shader with TIME | CPU-per-entity every frame vs GPU batch; also locked requirement |
| Hit flash | Modulate color change in GDScript tween | canvas_item fragment shader + tween modifier | Shader approach is GPU-resident; modulate tinting affects children unexpectedly |
| Sprite outline | Drawing a border Sprite2D behind each entity | canvas_item outline shader | Border sprite approach requires extra draw calls, separate atlas management, manual positioning |
| Isometric depth sort | Manual Z-index setting in GDScript | TileMapLayer Y-sort + CanvasItem Y-sort hierarchy | Godot's built-in Y-sort handles dynamic repositioning automatically |
| Camera smoothing | Custom camera script lerping global_position | Camera2D.position_smoothing_enabled | Built-in handles edge cases (zoom, limits, process sync) |
| Per-sprite shader variation | Duplicate ShaderMaterial with different parameters | Godot 4 instance uniforms | Instance uniforms = O(1) material resources regardless of entity count |

**Key insight:** Godot 4's Y-sort, instance shader uniforms, and built-in Camera2D cover all five rendering requirements without custom solutions. The hard problems (depth ordering, per-entity animation variation) are solved engine features.

---

## Common Pitfalls

### Pitfall 1: Y-Sort Not Working for Sprites Against Tiles

**What goes wrong:** Sprites (player, enemy) draw behind wall tiles even when they should appear in front, or vice versa.
**Why it happens:** The sprite's Y-sort position is compared to the tile's Y-sort origin. If the tile's `ysort_origin` in the TileSet is still at the default (0, 0 = top-left of tile), the comparison is wrong for isometric tiles where the "ground anchor" is the bottom-center of the diamond.
**How to avoid:**
1. In TileSet editor, select each tile → Properties → set Y Sort Origin Y to half the tile height (32 for 64px tiles).
2. Sprites must be in the same Y-sort-enabled container as the wall TileMapLayer (the SortableLayer Node2D).
3. The ground TileMapLayer must be OUTSIDE and BELOW the SortableLayer in the scene tree.
**Warning signs:** Player always renders on top of everything, or always behind walls regardless of position.

### Pitfall 2: Wobble Shader UV Squash Clipping

**What goes wrong:** The squash/stretch UV distortion clips at the texture edges — the sprite appears to "cut off" at extremes of the squash cycle.
**Why it happens:** UV values outside [0,1] sample from outside the texture, showing the texture border color or transparent pixels.
**How to avoid:** Enable `add_margins` (expand vertex bounds by outline width equivalent) or use the Sprite2D's Region Rect with padding. For the wobble shader specifically: keep squash_amount ≤ 0.15 (matching Brotato's 15% squash) which stays safely within UV bounds at 128px sprites.
**Warning signs:** Sprite edges visually "crack" or show black/transparent lines during the squash frame.

### Pitfall 3: Instance Uniform Initialization Not Persisting in Exported Builds

**What goes wrong:** In the editor, set_instance_shader_parameter() works fine. In exported build, sprites revert to uniform default values.
**Why it happens:** Instance shader parameters must be set each time the node enters the scene tree. If the node is pooled or re-parented, `_ready()` re-runs but the material might be shared.
**How to avoid:** Always call `set_instance_shader_parameter()` in `_ready()` after confirming the material is set. Log the parameter to verify.
**Warning signs:** All enemies wobble at the same speed in builds but vary in editor.

### Pitfall 4: GL Compatibility Renderer and Shader Features

**What goes wrong:** A shader that works in Forward+ renderer fails silently or produces incorrect output in GL Compatibility.
**Why it happens:** GL Compatibility (OpenGL-based) doesn't support compute shaders, dynamic buffers, or some advanced shader features.
**How to avoid:** All three shaders in this phase (wobble, hit-flash, outline) are basic `canvas_item` shaders using only `TIME`, `VERTEX`, `UV`, `TEXTURE`, and `TEXTURE_PIXEL_SIZE` — all fully supported in GL Compatibility. Avoid compute shaders, screen-read uniforms (`SCREEN_TEXTURE`), and depth buffer access.
**Warning signs:** Shader compiles in editor but visual output is wrong or missing on first run.

### Pitfall 5: Camera2D Jitter with Physics-Based Player

**What goes wrong:** Camera appears to jitter or lag behind the player when the player uses physics-based movement (`move_and_slide()`).
**Why it happens:** Default Camera2D process_callback is `CAMERA2D_PROCESS_IDLE` (runs in `_process`), but the player moves in `_physics_process`. The mismatch causes one-frame positional offsets.
**How to avoid:** Set Camera2D `process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS` to sync with physics updates.
**Warning signs:** Slight jitter visible at player sprite edges during movement, especially at non-integer zoom levels.

### Pitfall 6: Brotato Sprite Import Settings

**What goes wrong:** Copied PNG sprites from F:\Brotato appear blurry or smoothed in Godot 4.
**Why it happens:** Godot 4 defaults to bilinear filtering for textures. Pixel art / hand-drawn sprites at 128px need Nearest filter.
**How to avoid:** After copying PNG to `diablo-client/assets/sprites/`, open Import panel → set Filter to "Nearest" (no mipmaps, no repeat) → Reimport. Or set a project-wide default in Project Settings → Rendering → Textures → Default Texture Filter = Nearest.
**Warning signs:** Sprites look blurry compared to original Brotato visual.

---

## Code Examples

### Verified: Per-Instance Shader Parameter from GDScript

```gdscript
# Source: Godot 4.0 per-instance uniforms blog post (godotengine.org)
# Sprite2D must have a ShaderMaterial with the instance uniform declared
func _ready() -> void:
    # Use set_instance_shader_parameter on the CanvasItem node (not the material)
    $Sprite2D.set_instance_shader_parameter("wobble_speed", randf_range(0.8, 2.5))
    $Sprite2D.set_instance_shader_parameter("amplitude", 5.0)
```

### Verified: Camera2D Smooth Follow Setup (GDScript)

```gdscript
# Source: Godot official docs — Camera2D
# In Player.tscn, Camera2D is a direct child
# No GDScript needed — configured via inspector:
#   position_smoothing_enabled = true
#   position_smoothing_speed = 5.0
#   process_callback = CAMERA2D_PROCESS_PHYSICS

# If Camera2D is NOT a child (decoupled follow), use lerp in _physics_process:
func _physics_process(delta: float) -> void:
    %Camera2D.global_position = %Camera2D.global_position.lerp(
        global_position, delta * 8.0
    )
```

### Verified: Triggering Hit Flash with Tween

```gdscript
# Source: Godot 4 Tween API (official docs)
func flash_hit() -> void:
    var mat: ShaderMaterial = $Sprite2D.material
    if mat == null:
        return
    mat.set_shader_parameter("flash_modifier", 1.0)
    var tween := create_tween()
    tween.tween_method(
        func(v: float) -> void: mat.set_shader_parameter("flash_modifier", v),
        1.0, 0.0, 0.12
    )
```

### Reference: Brotato Wobble Animation Values (from F:\Brotato\entities\units\player\player_idle.tres)

```
position.y: -24 → -19 → -24 over 0.5s (5px amplitude, Bezier)
scale.x:    1.0  → 1.15 → 1.0  (15% wider at compression)
scale.y:    1.0  → 0.85 → 1.0  (15% shorter at compression)
Step time:  0.5s per cycle = ~1.0s full loop at base speed
```
These values are the GPU shader's target behavior. The shader replicates them via `sin(TIME * wobble_speed)`.

---

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| TileMap node | TileMapLayer node | Godot 4.4 | TileMap deprecated; use TileMapLayer per tile layer |
| Godot 3 `hint_color` shader hint | `source_color` hint | Godot 4.0 | All Brotato shader files need this syntax update |
| Godot 3 `uniform arrays not supported` | Uniform arrays supported | Godot 4.0 | Outline shader can use array of colors if needed |
| Per-instance material duplication | `instance uniform` keyword | Godot 4.0 | Single material, per-node parameter values |
| YSort node | `y_sort_enabled` property on any Node2D | Godot 4.0 | No separate YSort node needed |

**Deprecated/outdated:**
- `TileMap` node: deprecated in Godot 4.4, replaced by `TileMapLayer`
- Godot 3 shader syntax `hint_color`: replaced by `source_color` in Godot 4

---

## Open Questions

1. **Squash/stretch via UV manipulation vs vertex position**
   - What we know: Modifying `VERTEX` in canvas_item shader moves individual vertices of the sprite quad. For squash/stretch centered on sprite center, UV manipulation in the vertex function achieves the scale effect.
   - What's unclear: Whether UV-pivot squash gives identical visual results to the AnimationPlayer scale tracks in Brotato, or if vertex scaling approach is more accurate.
   - Recommendation: Prototype both approaches in Wave 1. UV distortion is simpler; if clipping occurs, switch to vertex scale with a padded texture region.

2. **Sprite extraction from F:\Brotato**
   - What we know: PNG files at F:\Brotato are valid image files copyable directly. Import settings in Godot 3 are in `.import` files which do not transfer.
   - What's unclear: Which specific sprites (player potato, enemy types) are the best placeholder choices for this phase's visual tests.
   - Recommendation: Copy `F:\Brotato\entities\units\player\potato.png` for the player placeholder and any enemy PNG from `F:\Brotato\entities\units\enemies\` for enemy placeholder.

3. **Outline shader `add_margins` necessity**
   - What we know: Without expanding the sprite's vertex bounds, an outline drawn outside the texture UV range is invisible or clipped.
   - What's unclear: At outline_width=3px with 128px sprites, whether the default sprite quad naturally has enough pixel padding in the atlas.
   - Recommendation: Include `add_margins = true` in the outline shader (vertex expansion) from the start. This is the standard approach in the godotshaders.com 2D outline shader and avoids the clipping pitfall entirely.

---

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | GUT 9.x (Godot Unit Test for Godot 4) |
| Config file | `diablo-client/addons/gut/` — Wave 0 install |
| Quick run command | `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit` |
| Full suite command | `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit -glog=2` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| REND-01 | TileMapLayer renders isometric tiles with correct Y-sort hierarchy | smoke (visual) | manual-only — requires rendered output inspection | ❌ Wave 0 |
| REND-02 | Sprite2D characters appear on map with correct depth ordering | smoke (visual) | manual-only — requires rendered output inspection | ❌ Wave 0 |
| REND-03 | Wobble shader oscillates at correct amplitude, shader_parameter() works | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_shader_utils.gd -gexit` | ❌ Wave 0 |
| REND-04 | Hit flash modifier transitions from 1.0 to 0.0 when damage signal fires | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_entity_flash.gd -gexit` | ❌ Wave 0 |
| REND-05 | Outline shader applies to Rare/Unique items; None for Normal/Magic | unit | `godot --headless -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_item_drop.gd -gexit` | ❌ Wave 0 |

Note: REND-01 and REND-02 are fundamentally visual/rendering requirements. Their correctness must be verified by running the game and visually confirming Y-sort and sprite positioning. Unit tests can verify that node properties (y_sort_enabled, ysort_origin) are configured correctly, but actual visual correctness requires human review.

### Sampling Rate
- **Per task commit:** N/A — no existing tests; Wave 0 installs GUT
- **Per wave merge:** `godot --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests/ -gexit`
- **Phase gate:** Full suite green + visual inspection of rendered game before `/gsd:verify-work`

### Wave 0 Gaps

- [ ] `diablo-client/addons/gut/` — install GUT 9.x (Godot Asset Library or manual)
- [ ] `diablo-client/tests/` — create test directory
- [ ] `diablo-client/tests/unit/test_shader_utils.gd` — covers REND-03 (shader parameter sets/gets)
- [ ] `diablo-client/tests/unit/test_entity_flash.gd` — covers REND-04 (hit flash tween behavior)
- [ ] `diablo-client/tests/unit/test_item_drop.gd` — covers REND-05 (rarity → material assignment)

---

## Sources

### Primary (HIGH confidence)
- `F:\Brotato\resources\shaders\flash.gdshader` — Exact Brotato hit-flash shader; syntax already Godot 4 compatible
- `F:\Brotato\resources\shaders\outline.gdshader` — Brotato multi-outline shader; reference for Godot 4 rewrite
- `F:\Brotato\entities\units\player\player_idle.tres` — Brotato wobble animation: exact Y position, scale X, scale Y values
- `F:\Diablo\diablo-client\project.godot` — Confirmed Godot 4.6, GL Compatibility, D3D12
- [Godot Engine Blog — "Godot 4.0 gets global and per-instance shader uniforms"](https://godotengine.org/article/godot-40-gets-global-and-instance-shader-uniforms/) — Instance uniform syntax, limitations (16 max, no textures)
- [Godot Forum — "Is this the correct way to use YSort properties with isometric TileMapLayer in Godot 4.4?"](https://forum.godotengine.org/t/is-this-the-correct-way-to-use-ysort-properties-with-isometric-tilemaplayer-in-godot-4-4/120705) — Verified scene hierarchy pattern (2025)

### Secondary (MEDIUM confidence)
- [godotshaders.com — 2D outline/inline shader](https://godotshaders.com/shader/2d-outline-inline/) — Complete shader code, uniforms, Godot 4 compat notes
- [godotshaders.com — Bounce/Wave shader](https://godotshaders.com/shader/bounce-wave/) — Verified sine wave vertex shader pattern for Godot 4
- Godot Forum — Camera2D process_callback physics sync pattern (multiple verified threads, 2024)

### Tertiary (LOW confidence)
- WebSearch synthesis on GL Compatibility renderer canvas_item limitations — needs direct testing to confirm all wobble/outline shader features work without issues

---

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — project already has Godot 4.6 configured; all nodes are built-in
- Architecture: HIGH — Y-sort hierarchy verified in 2025 forum posts; instance uniform syntax verified from official blog
- Shader patterns: MEDIUM-HIGH — flash shader confirmed from Brotato source; wobble/outline patterns from verified community sources, exact UV squash math needs prototype validation
- Pitfalls: HIGH — Y-sort origin, camera jitter, import settings are well-documented recurring issues

**Research date:** 2026-03-15
**Valid until:** 2026-04-15 (Godot 4.x stable API; shader syntax is stable)
