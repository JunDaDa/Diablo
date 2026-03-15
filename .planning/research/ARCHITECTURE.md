# Architecture Research

**Domain:** Diablo-like ARPG in Godot 4.x
**Researched:** 2026-03-15
**Confidence:** MEDIUM-HIGH

## Standard Architecture

### System Overview

```
+------------------------------------------------------------------+
|                        GAME LOOP (Main Scene)                     |
|  Manages scene transitions, pause, global tick                    |
+---+-----------------------------+--------------------------------+
    |                             |
    v                             v
+-------------------+   +---------------------+
|   WORLD LAYER     |   |   UI LAYER          |
|                   |   |                     |
| +---------------+ |   | +-----------------+ |
| | DungeonGen    | |   | | HUD             | |
| | (TileMapLayer)| |   | | (Health, Mana,  | |
| +-------+-------+ |   | |  Skill Bar)     | |
| | EntityManager | |   | +-----------------+ |
| | (Spawning,    | |   | | Inventory UI    | |
| |  Pooling)     | |   | | (Paper Doll,    | |
| +-------+-------+ |   | |  Grid, Tooltip) | |
|         |         |   | +-----------------+ |
| +-------v-------+ |   | | Character Sheet | |
| | Entities      | |   | | (Stats, Skills) | |
| | - Player      | |   | +-----------------+ |
| | - Monsters    | |   | | Menus           | |
| | - Projectiles | |   | | (Pause, Death,  | |
| | - Loot Drops  | |   | |  Main Menu)     | |
| +---------------+ |   | +-----------------+ |
+-------------------+   +---------------------+
    |         |                   ^
    v         v                   |
+-------------------+   +---------------------+
| SYSTEMS LAYER     |   | EVENT BUS           |
| (Autoloads)       |   | (GameEvents         |
|                   |   |  Autoload)          |
| +---------------+ |   | Decouples all       |
| | CombatSystem  | |   | cross-system        |
| +---------------+ |   | communication       |
| | LootSystem    | |   +---------------------+
| +---------------+ |
| | StatSystem    | |
| +---------------+ |
+-------------------+
         |
         v
+------------------------------------------------------------------+
|                        DATA LAYER (Resources)                     |
|  +--------------+ +---------------+ +-------------+ +---------+  |
|  | ItemDatabase | | ClassDatabase | | EnemyDatabase| | Config |  |
|  | (.tres files)| | (.tres files) | | (.tres files)| | (.tres)|  |
|  +--------------+ +---------------+ +-------------+ +---------+  |
+------------------------------------------------------------------+
         |
         v
+------------------------------------------------------------------+
|                     PERSISTENCE LAYER                             |
|  +-------------------+  +-------------------+                     |
|  | SaveGame Resource |  | Settings Resource |                     |
|  | (Character, Items,|  | (Audio, Video,    |                     |
|  |  Progress, World) |  |  Controls)        |                     |
|  +-------------------+  +-------------------+                     |
+------------------------------------------------------------------+
```

### Component Responsibilities

| Component | Responsibility | Typical Implementation |
|-----------|----------------|------------------------|
| **Main Scene** | Scene transitions, game state (menu/playing/paused), global tick coordination | Single root scene with SceneTree management |
| **DungeonGenerator** | Procedural level creation, room/corridor layout, tile placement | BSP tree algorithm writing to TileMapLayer nodes |
| **EntityManager** | Spawning, despawning, object pooling for entities | Node that parents all world entities, handles spawn queues |
| **Player** | Input handling, movement, skill execution, equipment state | CharacterBody2D with FSM, child nodes for hitbox/hurtbox |
| **Monster** | AI behavior, patrol/chase/attack, death/loot drop trigger | CharacterBody2D with AI state machine, NavigationAgent2D |
| **CombatSystem** | Damage calculation, affix effects, resistances, on-hit procs | Autoload that processes hit events into damage results |
| **LootSystem** | Item generation, affix rolling, rarity determination, drop tables | Autoload that generates ItemResource instances from templates |
| **StatSystem** | Base stats, modifiers from gear/buffs, derived stat calculation | Autoload or component that aggregates all stat sources |
| **InventoryManager** | Inventory slots, equip/unequip, stacking, capacity | Autoload holding array of ItemResource references |
| **GameEvents** | Cross-system signal bus for decoupled communication | Autoload script with signal declarations only |
| **ItemDatabase** | Static item definitions, base types, affix pools | Folder of .tres Resource files loaded at startup |
| **SaveManager** | Serialize/deserialize game state to disk | Autoload using Resource serialization or store_var() |
| **UI Layer** | All HUD, menus, inventory screens, tooltips | CanvasLayer with Control nodes, reads state via signals |

## Recommended Project Structure

```
project/
+-- project.godot
+-- assets/
|   +-- sprites/              # Character, monster, item art
|   |   +-- characters/
|   |   +-- monsters/
|   |   +-- items/
|   |   +-- effects/
|   +-- tilesets/             # Dungeon tileset definitions
|   +-- audio/
|   |   +-- sfx/
|   |   +-- music/
|   +-- fonts/
|   +-- ui/                   # UI textures, icons
+-- scenes/
|   +-- main.tscn             # Root scene, scene manager
|   +-- world/
|   |   +-- dungeon.tscn      # Active dungeon level scene
|   |   +-- town.tscn         # Town hub (if applicable)
|   +-- entities/
|   |   +-- player/
|   |   |   +-- player.tscn
|   |   |   +-- player.gd
|   |   |   +-- states/       # Player FSM states
|   |   +-- monsters/
|   |   |   +-- base_monster.tscn
|   |   |   +-- variants/     # Specific monster types
|   |   +-- projectiles/
|   |   +-- loot_drop.tscn
|   +-- ui/
|   |   +-- hud.tscn
|   |   +-- inventory_ui.tscn
|   |   +-- character_sheet.tscn
|   |   +-- skill_tree.tscn
|   |   +-- tooltip.tscn
|   |   +-- main_menu.tscn
|   +-- effects/              # Visual effects scenes
+-- scripts/
|   +-- autoloads/            # Singleton systems
|   |   +-- game_events.gd
|   |   +-- game_manager.gd
|   |   +-- combat_system.gd
|   |   +-- loot_system.gd
|   |   +-- inventory_manager.gd
|   |   +-- stat_system.gd
|   |   +-- save_manager.gd
|   +-- components/           # Reusable node components
|   |   +-- health_component.gd
|   |   +-- hitbox_component.gd
|   |   +-- hurtbox_component.gd
|   |   +-- stats_component.gd
|   |   +-- loot_table_component.gd
|   +-- generation/           # Dungeon generation logic
|   |   +-- dungeon_generator.gd
|   |   +-- bsp_tree.gd
|   |   +-- room.gd
|   |   +-- corridor.gd
|   +-- state_machines/       # FSM base classes
|   |   +-- state_machine.gd
|   |   +-- state.gd
|   +-- ai/                   # Monster AI
|   |   +-- ai_controller.gd
|   |   +-- states/
+-- data/
|   +-- items/                # Item definition resources
|   |   +-- weapons/
|   |   +-- armor/
|   |   +-- consumables/
|   +-- affixes/              # Affix pool definitions
|   |   +-- prefixes.tres
|   |   +-- suffixes.tres
|   +-- enemies/              # Enemy stat definitions
|   +-- classes/              # Character class definitions
|   +-- loot_tables/          # Drop table definitions
|   +-- skills/               # Skill definitions
+-- addons/                   # Third-party plugins
```

### Structure Rationale

- **scenes/ organized by game domain** (entities, world, ui) rather than by asset type. This is Godot best practice -- group by what it is in the game, not by file extension.
- **scripts/autoloads/** separated because these are registered in Project Settings and are architecturally distinct from scene-attached scripts.
- **scripts/components/** for reusable node scripts that get attached to entities (Godot's composition pattern). A HealthComponent can be added to both Player and Monster scenes.
- **data/** for pure data resources (.tres files). These are the "database" -- static definitions that systems read. Separating data from logic keeps things clean and designer-friendly (editable in Godot's Inspector).
- **assets/** for raw art/audio. Never mix logic with assets.

## Architectural Patterns

### Pattern 1: Component-Based Entity Design

**What:** Instead of deep inheritance trees, entities are composed of reusable node components. A Player scene contains a HealthComponent, HitboxComponent, StatsComponent, etc. as child nodes.
**When to use:** Every entity in the game. Monsters, players, destructibles -- anything with shared behaviors.
**Trade-offs:** More nodes in the scene tree (minor overhead), but dramatically better reusability and testability. Avoids the "God class" problem where a single script handles everything.

**Example:**
```gdscript
# health_component.gd
class_name HealthComponent
extends Node

signal health_changed(new_health: float, max_health: float)
signal died

@export var max_health: float = 100.0
var current_health: float

func _ready() -> void:
    current_health = max_health

func take_damage(amount: float) -> void:
    current_health = max(0, current_health - amount)
    health_changed.emit(current_health, max_health)
    if current_health <= 0:
        died.emit()

func heal(amount: float) -> void:
    current_health = min(max_health, current_health + amount)
    health_changed.emit(current_health, max_health)
```

### Pattern 2: Event Bus (GameEvents Autoload)

**What:** A single autoload script that declares signals for cross-system communication. Systems emit signals here; other systems connect to them. No direct references needed.
**When to use:** When two systems that don't share a scene tree branch need to communicate. Example: monster dies (World Layer) and UI needs to show XP gain (UI Layer).
**Trade-offs:** Powerful decoupling, but signals become harder to trace as the project grows. Keep the event bus lean -- only truly global events belong here. Local parent-child signals should stay local.

**Example:**
```gdscript
# game_events.gd (Autoload)
extends Node

# Combat events
signal entity_damaged(entity: Node, damage: float, source: Node)
signal entity_died(entity: Node)
signal combat_text_requested(position: Vector2, text: String, color: Color)

# Loot events
signal item_dropped(item_resource: Resource, position: Vector2)
signal item_picked_up(item_resource: Resource)
signal item_equipped(item_resource: Resource, slot: int)

# Progression events
signal xp_gained(amount: int)
signal level_up(new_level: int)
signal skill_unlocked(skill_resource: Resource)

# Dungeon events
signal floor_entered(floor_number: int)
signal boss_spawned(boss: Node)
signal dungeon_completed
```

### Pattern 3: Custom Resources as Data Objects

**What:** Use Godot's Resource system for all game data definitions. Items, affixes, enemy stats, skills, loot tables -- all defined as custom Resource classes with .tres files.
**When to use:** Any static or semi-static game data. This is the backbone of a Diablo-like item system.
**Trade-offs:** Resources are great for data, but mutable shared resources can cause bugs (one instance shared across multiple references). Use `resource.duplicate()` when creating item instances from templates.

**Example:**
```gdscript
# item_data.gd
class_name ItemData
extends Resource

enum Rarity { NORMAL, MAGIC, RARE, UNIQUE }
enum SlotType { HELMET, CHEST, GLOVES, BOOTS, WEAPON, SHIELD, RING, AMULET }

@export var item_name: String = ""
@export var base_type: SlotType = SlotType.WEAPON
@export var rarity: Rarity = Rarity.NORMAL
@export var icon: Texture2D
@export var base_stats: Dictionary = {}  # {"damage": 10, "armor": 5}
@export var affixes: Array[AffixData] = []
@export var required_level: int = 1
@export var flavor_text: String = ""
```

```gdscript
# affix_data.gd
class_name AffixData
extends Resource

enum AffixType { PREFIX, SUFFIX }

@export var affix_name: String = ""
@export var affix_type: AffixType = AffixType.PREFIX
@export var stat_modifiers: Dictionary = {}  # {"strength": 5, "fire_resist": 10}
@export var min_item_level: int = 1
@export var weight: int = 100  # For weighted random selection
```

### Pattern 4: Hierarchical State Machine

**What:** Each entity uses a state machine where states are individual Node children. States can contain sub-state machines for nested behavior (e.g., Combat state has Attack, Block, Dodge sub-states).
**When to use:** Player character control, monster AI, any entity with distinct behavioral modes.
**Trade-offs:** More files/nodes than a simple enum-based FSM, but much easier to debug (states visible in editor), extend, and maintain as complexity grows.

**Example:**
```gdscript
# state_machine.gd
class_name StateMachine
extends Node

@export var initial_state: State
var current_state: State

func _ready() -> void:
    for child in get_children():
        if child is State:
            child.state_machine = self
    if initial_state:
        initial_state.enter({})
        current_state = initial_state

func _process(delta: float) -> void:
    if current_state:
        current_state.update(delta)

func _physics_process(delta: float) -> void:
    if current_state:
        current_state.physics_update(delta)

func transition_to(target_state_name: String, data: Dictionary = {}) -> void:
    var target = get_node_or_null(target_state_name)
    if target == null or target == current_state:
        return
    current_state.exit()
    current_state = target
    current_state.enter(data)
```

### Pattern 5: BSP Dungeon Generation

**What:** Binary Space Partitioning recursively divides a rectangular space into rooms, then connects them with corridors. Output is written to TileMapLayer nodes.
**When to use:** The dungeon generation system. BSP produces connected, explorable layouts that feel like real dungeon floors.
**Trade-offs:** BSP generates structured, rectangular rooms. For more organic caves, use cellular automata as a secondary pass. BSP is the right starting point for a Diablo-like.

## Data Flow

### Combat Data Flow

```
[Player Input: Click/Skill]
    |
    v
[Player State Machine] --> transitions to Attack state
    |
    v
[Hitbox Component] --> detects collision with enemy Hurtbox
    |
    v
[CombatSystem Autoload]
    |  Calculates: base_damage * weapon_mods * skill_mods
    |  Applies: resistances, armor, affix on-hit effects
    |  Returns: final_damage, is_crit, procs_triggered
    |
    v
[Target HealthComponent.take_damage(final_damage)]
    |
    +---> GameEvents.entity_damaged.emit(...)  --> UI shows damage number
    |
    +---> if health <= 0: GameEvents.entity_died.emit(...)
              |
              v
          [LootSystem.generate_drops(enemy_data, player_level)]
              |
              v
          [Loot drop scenes spawned in world]
              |
              v
          [Player walks over] --> GameEvents.item_picked_up.emit(...)
              |
              v
          [InventoryManager.add_item(item)]
```

### Stat Calculation Flow

```
[Base Character Stats]  (from ClassData resource)
    +
[Level-up Stat Points] (from progression)
    +
[Equipment Modifiers]  (sum of all equipped item stats + affixes)
    +
[Buff/Debuff Effects]  (temporary modifiers)
    =
[Final Derived Stats]  (computed by StatSystem)
    |
    +---> CombatSystem reads for damage/defense calculations
    +---> UI reads for character sheet display
    +---> AI reads for threat assessment
```

### Item Generation Flow

```
[Monster Dies / Chest Opens]
    |
    v
[LootSystem reads LootTable resource]
    |  Rolls: number of drops, rarity per drop
    |
    v
[For each drop]:
    [Select base item type from weighted pool]
        |
        v
    [Roll rarity] (Normal 60%, Magic 25%, Rare 12%, Unique 3%)
        |
        v
    [If Magic+: Roll affixes from AffixPool]
        |  Select 1-2 prefixes, 1-2 suffixes
        |  Filter by item_level >= affix.min_item_level
        |  Weighted random selection
        |
        v
    [Create ItemData instance] (duplicate base + attach affixes)
        |
        v
    [Spawn LootDrop scene in world at position]
```

### State Management

```
[Game State]
    |
    +-- GameManager Autoload
    |   - current_scene (dungeon/town/menu)
    |   - game_difficulty
    |   - current_floor
    |
    +-- InventoryManager Autoload
    |   - inventory: Array[ItemData]
    |   - equipped: Dictionary (slot -> ItemData)
    |
    +-- Player data (on Player node)
    |   - level, xp, stat_points
    |   - skill_tree state
    |   - current FSM state
    |
    +-- World state (on dungeon scene)
        - generated rooms/corridors
        - monster positions/health
        - opened chests, cleared rooms
```

### Key Data Flows

1. **Input to Action:** Player click --> NavigationAgent2D pathfinding --> movement, OR Player skill key --> StateMachine transition --> animation --> hitbox activation --> combat resolution.
2. **Damage Resolution:** Hitbox/Hurtbox collision --> CombatSystem calculates --> HealthComponent applies --> GameEvents broadcasts --> UI reacts, LootSystem triggers.
3. **Item Lifecycle:** LootSystem generates --> LootDrop spawns in world --> Player picks up --> InventoryManager stores --> Player equips --> StatSystem recalculates --> CombatSystem uses new stats.
4. **Save/Load:** SaveManager traverses all autoloads and player node --> serializes to SaveGame Resource --> writes .tres/.res file. Load reverses: reads file --> populates autoloads --> reconstructs player --> regenerates dungeon from seed.

## Scaling Considerations

| Scale | Architecture Adjustments |
|-------|--------------------------|
| Vertical slice (v1) | Autoload singletons for all systems. Keep it simple. Monolithic is fine. |
| Full game (5+ classes, 20+ dungeon floors) | Extract CombatSystem into composable damage pipeline. Formalize affix effect system with callable resources. |
| Multiplayer (future) | Replace autoloads with instanced service nodes per player. Move CombatSystem to server authority. Networking layer wraps existing systems. |

### Scaling Priorities

1. **First bottleneck: Item/affix system complexity.** As you add hundreds of affixes with proc effects, a simple dictionary lookup won't cut it. Design the affix effect system to be data-driven from day one (effects as resources, not hardcoded if-else chains).
2. **Second bottleneck: Dungeon generation time.** BSP is fast, but populating tiles and spawning entities takes time. Use a loading screen or generate during scene transition. Consider generating the next floor while the player is on the current one.
3. **Third bottleneck: Entity count.** 50+ monsters on screen with pathfinding. Use NavigationAgent2D sparingly (not every frame), object pool projectiles, and cull off-screen AI processing.

## Anti-Patterns

### Anti-Pattern 1: God Player Script

**What people do:** Put all player logic (movement, combat, inventory, skills, UI interaction) in a single player.gd that grows to 1000+ lines.
**Why it's wrong:** Impossible to maintain, test, or extend. Adding a new skill means editing a massive file. Bugs cascade.
**Do this instead:** Compose the Player scene from components (HealthComponent, StatsComponent) and a state machine. Each state is its own script. Player.gd is a thin coordinator.

### Anti-Pattern 2: Direct Node References for Cross-System Communication

**What people do:** `get_node("/root/World/Entities/Player").health -= damage` from a monster script.
**Why it's wrong:** Brittle. Path changes break everything. Tight coupling makes systems impossible to test in isolation.
**Do this instead:** Use signals for parent-child communication, GameEvents bus for cross-system, and pass data through function parameters.

### Anti-Pattern 3: Hardcoded Item/Affix Effects

**What people do:** `if affix_name == "fire_damage": add_fire_damage(5)` with a giant match/if chain.
**Why it's wrong:** Adding new affixes requires modifying the combat system. Doesn't scale past 20 affixes.
**Do this instead:** Define affix effects as data in the AffixData resource (stat_modifiers dictionary, or even callable effect resources). The combat system reads and applies them generically.

### Anti-Pattern 4: Storing Game State in UI Nodes

**What people do:** The inventory grid Control node IS the inventory -- item data lives in the UI.
**Why it's wrong:** Can't save/load without the UI being active. Can't query inventory state from combat. UI and data are fused.
**Do this instead:** InventoryManager autoload holds the data. UI reads from it and updates via signals. Data and presentation are fully separated.

### Anti-Pattern 5: Shared Resource Mutation

**What people do:** Load an item Resource and modify it directly. All references to that resource now see the changes.
**Why it's wrong:** Enemy A's sword and Enemy B's sword are the same Resource instance -- modifying one modifies both.
**Do this instead:** Always `resource.duplicate()` when creating item instances from base definitions. Each dropped item is a unique Resource instance.

## Integration Points

### Internal Boundaries

| Boundary | Communication | Notes |
|----------|---------------|-------|
| Player <--> CombatSystem | Function calls (CombatSystem.calculate_damage()) | Player initiates, CombatSystem is stateless calculator |
| Monster <--> CombatSystem | Function calls + signals | Same as player but AI-initiated |
| CombatSystem --> GameEvents | Signal emission (entity_damaged, entity_died) | One-way: combat results broadcast globally |
| GameEvents --> UI | Signal connections | UI only listens, never modifies game state |
| LootSystem --> World | Scene instantiation (spawns LootDrop nodes) | LootSystem creates, World parents them |
| InventoryManager <--> StatSystem | Direct calls on equip/unequip | StatSystem recalculates when gear changes |
| SaveManager <--> All Autoloads | Each autoload exposes get_save_data() / load_save_data() | SaveManager orchestrates, doesn't know internal details |
| DungeonGenerator --> World | Writes to TileMapLayer, returns room/corridor data | Generator is pure logic, World scene owns the visual nodes |

## Build Order (Dependencies)

The build order is driven by what each system depends on. Build foundations first.

```
Phase 1: Core Foundation
  [Project Setup] --> [Basic Player Movement] --> [Isometric Camera]
  No dependencies. You need a character walking around to test everything else.

Phase 2: Combat Core
  Requires: Player from Phase 1
  [State Machine] --> [Hitbox/Hurtbox Components] --> [HealthComponent]
  --> [Basic CombatSystem] --> [Basic Enemy with AI]
  Combat is the core loop. Get it feeling good before itemization.

Phase 3: Dungeon Generation
  Requires: Player movement, basic enemies
  [BSP Generator] --> [TileMapLayer Integration] --> [Room Population]
  --> [Monster Spawning] --> [Navigation Mesh]
  Now you have generated dungeons with enemies to fight.

Phase 4: Item & Loot System
  Requires: Combat system, enemies that die
  [ItemData Resources] --> [AffixData Resources] --> [LootSystem]
  --> [LootDrop Scene] --> [InventoryManager] --> [Equipment System]
  --> [StatSystem integration] (equipping gear changes combat stats)
  The heart of the game. Depends on combat being functional.

Phase 5: UI
  Requires: All data systems (inventory, stats, combat)
  [HUD (health/mana bars)] --> [Inventory UI] --> [Character Sheet]
  --> [Skill Bar] --> [Tooltips] --> [Menus]
  UI is a read layer. Build it after the systems it displays.

Phase 6: Progression & Content
  Requires: All above
  [XP/Leveling] --> [Skill Tree] --> [Boss Encounter]
  --> [Multiple Dungeon Floors] --> [Town Hub]
  Content and depth. The "game" part built on solid systems.

Phase 7: Polish & Save/Load
  Requires: Stable systems
  [SaveManager] --> [Audio] --> [VFX Polish] --> [Balance Pass]
  Save/load is late because the data structures must be stable first.
```

## Sources

- [Godot Official: Autoloads versus regular nodes](https://docs.godotengine.org/en/stable/tutorials/best_practices/autoloads_versus_internal_nodes.html)
- [Godot Official: Singletons (Autoload)](https://docs.godotengine.org/en/stable/tutorials/scripting/singletons_autoload.html)
- [Godot Official: Saving Games](https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html)
- [Godot Official: Project Organization](https://docs.godotengine.org/en/stable/tutorials/best_practices/project_organization.html)
- [GDQuest: Event Bus Singleton Pattern](https://www.gdquest.com/tutorial/godot/design-patterns/event-bus-singleton/)
- [GDQuest: Finite State Machine in Godot 4](https://www.gdquest.com/tutorial/godot/design-patterns/finite-state-machine/)
- [GDQuest: Saving and Loading Games in Godot 4](https://www.gdquest.com/library/save_game_godot4/)
- [BSP Dungeon Generation in Godot](https://abitawake.com/news/articles/procedural-generation-with-godot-create-dungeons-using-a-bsp-tree)
- [Singletons to Services Architecture](https://www.manuelsanchezdev.com/blog/godot-singletons-to-service-architecture-the-runic-edda)
- [Godot Architecture Organization Advice](https://github.com/abmarnie/godot-architecture-organization-advice)
- [SuperMatrix: Inventory System for 2D RPG](https://supermatrix.studio/blog/creating-a-simple-inventory-system-for-a-2d-rpg-in-godot)

---
*Architecture research for: Diablo-like ARPG in Godot 4.x*
*Researched: 2026-03-15*
