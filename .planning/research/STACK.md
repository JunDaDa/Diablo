# Technology Stack

**Project:** Diablo-like ARPG
**Researched:** 2026-03-15

## Recommended Stack

### Engine

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| Godot Engine | 4.6.1 (stable) | Game engine | Latest stable, includes Jolt physics by default, new default theme, chunked TileMap physics from 4.5. Committed project constraint. | HIGH |
| GDScript | (bundled) | Primary scripting language | 84% of Godot devs use GDScript. Faster iteration than C#, tighter engine integration, better addon ecosystem compatibility. C# marshalling overhead negates raw speed gains for most game logic. Only consider C# for isolated computation-heavy systems (e.g., proc-gen algorithms) if profiling shows need. | HIGH |

### Isometric Rendering

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| TileMapLayer (built-in) | Godot 4.6 | Isometric ground/wall tiles | Native isometric tile shape support. Godot 4.5+ chunked physics improves large map performance significantly. Use multiple TileMapLayers for floor, walls, objects, and decoration. | HIGH |
| Camera2D (built-in) | Godot 4.6 | Isometric viewport | 2D approach with isometric TileMap is simpler than 3D orthographic camera. Avoids 3D pipeline complexity while achieving classic ARPG look. | HIGH |
| Y-Sort via CanvasItem | Godot 4.6 | Depth sorting | Built-in Y-sort on TileMapLayer and CanvasGroup handles isometric depth ordering. No addon needed. | HIGH |

**Approach Decision: 2D Isometric over 3D Orthographic.**
Use Godot's native 2D isometric TileMap system rather than a 3D scene with orthographic camera. Rationale: simpler rendering pipeline, better tooling support, avoids 3D lighting/shadow complexity that isn't needed for 2.5D sprite-based art. The 3D approach only makes sense if you want true 3D models with rotation, which is out of scope for a classic Diablo-style look.

### Pathfinding & Navigation

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| NavigationServer2D (built-in) | Godot 4.6 | Click-to-move pathfinding | Robust built-in navigation with NavigationRegion2D and NavigationAgent2D. Handles dynamic obstacles, avoidance. More flexible than grid-based AStar for free-movement ARPG. | HIGH |
| AStarGrid2D (built-in) | Godot 4.6 | Dungeon generation graph | Use for procedural generation room connectivity, NOT for player movement. Known isometric quirks make it suboptimal for runtime pathfinding in isometric games. | MEDIUM |

**Do NOT use AStarGrid2D for player movement in isometric mode.** Forum reports confirm issues with isometric coordinate mapping. NavigationServer2D with baked NavigationPolygon is the correct approach for click-to-move ARPG movement.

### AI & Behavior

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| LimboAI | 1.x (Godot 4.4+) | Monster AI behavior trees + state machines | C++ GDExtension for performance, but fully scriptable from GDScript. Combines behavior trees AND state machines in one addon. Has Blackboard system for data sharing, visual debugger, extensive documentation. Superior to Beehave for complex ARPG enemy AI. | HIGH |

**Why LimboAI over Beehave:** LimboAI is implemented in C++ (faster for AI-heavy scenes with many monsters), includes an integrated state machine (Beehave is behavior-tree-only), has a Blackboard system for sharing data between AI nodes, and ships with a tutorial demo project. For an ARPG with dozens of enemies on screen, the performance advantage matters.

**Why NOT Beehave:** Pure GDScript implementation will struggle with 30+ simultaneous AI agents. Beehave is better suited for simpler games with fewer AI actors.

### Procedural Generation

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| Custom GDScript (BSP/Room-based) | N/A | Dungeon layout generation | No mature Godot addon exists for ARPG dungeon generation. BSP (Binary Space Partitioning) is the proven algorithm for Diablo-style dungeons. Implement custom using TileMapLayer.set_cell() API. Multiple tutorials and reference implementations exist. | HIGH |
| FastNoiseLite (built-in) | Godot 4.6 | Noise-based variation | Built-in noise generator for cave-like areas, terrain variation, and organic shapes within rooms. No addon needed. | HIGH |

**No addon recommended for proc-gen.** The existing Godot proc-gen addons are either abandoned, Godot 3 only, or too generic. Dungeon generation for a Diablo-like is specific enough that custom implementation gives you the control you need. BSP + room templates is the standard approach.

### Item System

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| Custom Resource-based system | N/A | Item definitions, affixes, loot tables | Godot's Resource system is purpose-built for this. Define ItemBase, AffixPool, LootTable as custom Resources. Diablo 2-depth itemization (random affixes, set bonuses, rarity tiers) is too specific for any generic inventory addon. | HIGH |
| Wyvernbox (reference only) | 2.x | Architecture reference | Study Wyvernbox's affix system and ItemGenerator pattern for inspiration, but do NOT use as dependency. It's designed for simpler ARPGs and will constrain Diablo 2-depth itemization. | LOW |

**Why custom over Wyvernbox/GLoot:** The item system IS the core value proposition. Random affixes, affix pools, rarity tiers, set items, unique items, and socket systems require deep customization. Generic inventory addons handle grid display and drag-drop but not the affix generation engine. Build the generation engine custom; use Godot's built-in Control nodes for inventory UI.

### Inventory UI

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| Control nodes (built-in) | Godot 4.6 | All game UI | Godot's Control node system (GridContainer, ItemList, TextureRect, etc.) is comprehensive. Theme system handles consistent styling. No UI framework addon needed. | HIGH |
| Theme resource (built-in) | Godot 4.6 | UI styling | Godot 4.6 ships with improved default theme. Create a custom dark/gothic Theme resource for ARPG aesthetic. | HIGH |

### Audio

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| AudioStreamPlayer / AudioStreamPlayer2D (built-in) | Godot 4.6 | SFX and music | Built-in audio bus system with effects (reverb, chorus, EQ) handles ARPG needs. AudioStreamInteractive (added 4.3) enables adaptive music without middleware. | HIGH |
| OGG Vorbis format | N/A | Audio file format | Compressed, supports BPM/time signatures for adaptive music. WAV only for very short SFX. | HIGH |

**Do NOT use FMOD/Wwise** for v1. The licensing overhead and integration complexity isn't justified for a vertical slice. Godot's native audio with AudioStreamInteractive covers adaptive music needs.

### Supporting Tools

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| Phantom Camera | 2.x | Camera smoothing/follow | Clean camera follow with zoom, lerp, and screen shake. Thin wrapper over Camera2D that saves boilerplate. | MEDIUM |
| GodotSteam | 4.x | Steam integration (future) | GDExtension for Steam SDK. Not needed for v1 but architecture should not preclude it. | LOW |

### Development Tools

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| Git + Git LFS | latest | Version control | Standard. LFS for art assets (sprites, audio). | HIGH |
| Aseprite | latest | Sprite creation | Industry standard for pixel art / isometric sprites. Godot has Aseprite import addons. | MEDIUM |

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| Scripting | GDScript | C# | Marshalling overhead, smaller addon ecosystem, 16% adoption means fewer community resources |
| Rendering | 2D Isometric TileMap | 3D + Orthographic Camera | Unnecessary 3D pipeline complexity for sprite-based game |
| AI | LimboAI | Beehave | GDScript Beehave won't scale to 30+ simultaneous enemies |
| AI | LimboAI | Custom FSM | Behavior trees handle complex monster behaviors (patrol, chase, attack, flee, ability use) better than flat FSMs |
| Inventory | Custom Resources | GLoot / Wyvernbox | Generic addons can't handle Diablo 2-depth affix generation |
| Pathfinding | NavigationServer2D | AStarGrid2D | Known isometric coordinate issues with AStarGrid2D |
| Audio | Built-in AudioStream | FMOD / Wwise | Licensing overhead not justified for v1 vertical slice |
| Proc-gen | Custom BSP | Generic addon | No mature Godot dungeon gen addon; custom gives needed control |

## Project Setup

```bash
# Godot 4.6.1 stable — download from godotengine.org
# No package manager for Godot addons; install via Asset Library or git submodule

# Project structure
mkdir -p addons/
mkdir -p assets/{sprites,audio,fonts,themes}
mkdir -p scenes/{characters,enemies,items,ui,dungeons,effects}
mkdir -p scripts/{autoload,resources,generation,ai,systems}
mkdir -p data/{items,affixes,loot_tables,enemies,skills}

# Addons to install (via Godot Asset Library or GitHub clone into addons/):
# 1. LimboAI — https://github.com/limbonaut/limboai (GDExtension build)
# 2. Phantom Camera — via Asset Library (optional, can defer)

# Git LFS setup for binary assets
git lfs install
git lfs track "*.png" "*.ogg" "*.wav" "*.tres" "*.import"
```

## Version Pinning

| Dependency | Pin To | Update Policy |
|------------|--------|---------------|
| Godot Engine | 4.6.1 | Update on patch releases (4.6.x). Wait 2+ weeks after minor releases (4.7.0) for addon compatibility. |
| LimboAI | Latest for Godot 4.6 | Check compatibility before Godot updates |
| GDScript | Bundled with engine | N/A |

## Sources

- Godot 4.6 stable release: https://godotengine.org/download/archive/
- Godot 4.5 release notes (chunked TileMap physics): https://godotengine.org/releases/4.5/
- LimboAI repository: https://github.com/limbonaut/limboai
- LimboAI documentation: https://limboai.readthedocs.io/
- Beehave repository: https://github.com/bitbrain/beehave
- Wyvernbox repository: https://github.com/don-tnowe/godot-wyvernbox-inventory
- AStarGrid2D docs: https://docs.godotengine.org/en/stable/classes/class_astargrid2d.html
- Navigation 2D overview: https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_introduction_2d.html
- GDScript vs C# analysis: https://chickensoft.games/blog/gdscript-vs-csharp
- Godot audio features (4.3+): https://blog.blips.fm/articles/the-new-music-features-in-godot-43-explained
- BSP dungeon generation: https://jonoshields.com/post/bsp-dungeon/
- Isometric tiles guide: https://www.nightquestgames.com/introducing-isometric-tilemaps-in-godot/
