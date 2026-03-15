# Phase 1: Foundation & Rendering - Context

**Gathered:** 2026-03-15
**Status:** Ready for planning

<domain>
## Phase Boundary

Establish the isometric game world with shader-animated sprites. Validate the rendering approach (2D isometric TileMap with Y-sorting), implement GPU shaders (wobble, hit flash, outline), and scaffold the Godot 4.x project structure. No gameplay systems — just a visible, correctly-rendered world with animated sprites.

</domain>

<decisions>
## Implementation Decisions

### Wobble/Bounce Animation
- Brotato-level amplitude: ~5px vertical bounce + visible squash/stretch
- Direction: primarily vertical bounce + slight horizontal sway
- Squash/stretch ratio: X scales to ~115%, Y scales to ~85% at peak compression (Brotato-level)
- Each unit gets a randomized wobble speed (like Brotato's randf_range approach) for natural variation
- Must be implemented entirely in GPU shader — no AnimationPlayer or CPU tween
- Shader uniforms should expose: amplitude, frequency, squash_amount for per-instance tuning

### Art Style & Placeholders
- Final target style: Brotato visual style + dark dungeon/underground atmosphere
- Character/monster sprites: 128x128+ pixels
- Development placeholder: borrow sprites from F:\Brotato codebase (Godot 3.x) — user will replace with final art later
- Ground tiles: simple solid colors for v1 (no complex textures needed)

### Camera & Isometric View
- Classic 2:1 isometric ratio (26.57° angle)
- Fixed camera zoom — no player zoom control
- Close-up perspective: characters occupy significant screen space (Brotato-like proximity, not zoomed-out RTS feel)
- Tile size: 128x64 pixels (isometric diamond)
- Camera follows player character smoothly

### Rarity Color Scheme
- Diablo classic colors: White (Normal) → Blue (Magic) → Yellow (Rare) → Gold/Brown (Unique)
- Outline style: solid color, not glowing/luminous
- Outline thickness varies by rarity: Normal=1px, Magic=1px, Rare=2px, Unique=3px
- Ground drops: only Rare and Unique show outline glow on the ground; Normal and Magic drops have no outline

### Claude's Discretion
- Exact shader implementation approach (vertex vs fragment, sine wave parameters)
- Project folder structure and autoload organization
- Camera smoothing algorithm and parameters
- TileMap layer configuration and Y-sort setup
- How to extract/convert Brotato 3.x sprites for use in Godot 4.x

</decisions>

<specifics>
## Specific Ideas

- "参考土豆兄弟" — Brotato is THE primary visual reference for character rendering, wobble feel, and sprite style
- Wobble should feel alive and bouncy like Brotato, not stiff or mechanical
- The dark/dungeon atmosphere should come from tile colors and lighting, not from the sprite style itself
- Brotato reference codebase: F:\Brotato (Godot 3.x) — sprites can be borrowed for development, code is reference only (must be rewritten for Godot 4.x)

</specifics>

<code_context>
## Existing Code Insights

### Reusable Assets
- F:\Brotato sprite assets (PNG textures) can be used as placeholder art
- Brotato's flash.gdshader, hue_shift.gdshader, outline.gdshader can inform shader design (but must be rewritten for Godot 4.x shader language)

### Established Patterns
- Brotato wobble: AnimationPlayer with Bezier curves (position Y: -24→-19→-24, scale X: 1→1.15→1, scale Y: 1→0.85→1) — our version must replicate this feel in a GPU shader
- Brotato enemy speed randomization: randf_range(1, 3) for idle playback — we need equivalent uniform randomization per shader instance

### Integration Points
- Greenfield project — no existing code to integrate with
- This phase establishes the foundation all other phases build on

</code_context>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 01-foundation-rendering*
*Context gathered: 2026-03-15*
