# Pitfalls Research

**Domain:** Diablo-like ARPG (2.5D isometric, Godot 4.x, indie/solo scope)
**Researched:** 2026-03-15
**Confidence:** MEDIUM-HIGH (domain well-documented via postmortems, Godot issues are engine-version-sensitive)

## Critical Pitfalls

### Pitfall 1: Itemization That Feels Like a Spreadsheet, Not a Treasure Hunt

**What goes wrong:**
Items become stat sticks where players just compare numbers. Random affixes generate conflicting or useless combinations (e.g., "+fire damage, +cold resistance" on a melee weapon with no synergy). Rarity tiers feel meaningless because a well-rolled Magic item outperforms a poorly-rolled Rare. Progression flattens because loot tables do not ascend with area difficulty -- an item found on floor 3 can be as strong as one on floor 10.

**Why it happens:**
Developers implement the random affix system mechanically (random pick from pool) without designing affix weighting, item-level gating, or synergy rules. The "randomness" is treated as a feature rather than something that must be carefully constrained to feel good. Diablo 2's system looks simple on the surface but has deeply layered rules about which affixes can roll on which item types, at which item levels, with which weights.

**How to avoid:**
- Define item levels (ilvl) that gate which affixes can appear. Higher-area items must have access to strictly better affix tiers.
- Group affixes into families -- offensive, defensive, utility -- and weight rolls so items tend toward coherent themes rather than random soup.
- Create an affix budget system: higher rarity = more affixes, but each affix competes for the budget, so a Rare with 4 affixes has individually weaker rolls than a Magic with 2.
- Playtest the "identification moment" -- does revealing a Rare item feel exciting? If not, the system is broken.

**Warning signs:**
- Players (or you during testing) stop reading item stats and just compare a single number (DPS or item level).
- Unique/Legendary items feel weaker than well-rolled Rares -- this means your unique design is not providing build-enabling effects.
- Every slot has an obvious "best" affix combination with no tradeoffs.

**Phase to address:**
Core Systems phase (itemization is THE core value of this game -- must be designed early and iterated throughout).

---

### Pitfall 2: Combat That Lacks "Juice" -- The Wet Noodle Problem

**What goes wrong:**
Attacks connect with enemies but nothing communicates impact. Hits feel like swinging through air. Players describe combat as "floaty" or "lifeless." This is the number one killer of ARPG prototypes -- the loot loop cannot function if the moment-to-moment combat is not satisfying.

**Why it happens:**
Developers focus on systems (damage numbers, skill trees, stats) and treat visual/audio feedback as polish to add later. But combat feel is not polish -- it is the foundation. A game with placeholder combat feel will never get honest feedback about its other systems because testers will bounce off the feel before engaging with loot.

**How to avoid:**
- Implement hit feedback from day one, even with placeholder art:
  - Hit pause/freeze frames (5-15ms pause on impact)
  - Screen shake (subtle, 2-4 pixels, scaled to damage)
  - Enemy knockback or stagger animation
  - Hit flash (white flash on the damaged sprite for 1-2 frames)
  - Sound design -- impact sounds are more important than visual effects early on
- Use easing curves on all movement and animations, never linear interpolation.
- Add secondary effects to abilities: particles, debris, ground cracks.
- Make enemies react to hits with visible state changes, not just health bar decrements.

**Warning signs:**
- You can mute the game and combat feels exactly the same.
- Enemies die by their health reaching zero with no visible anticipation of death.
- Basic attacks feel identical to each other regardless of weapon type.
- Watching gameplay footage with no HUD is boring.

**Phase to address:**
Character/Combat phase. Must be the first thing that feels good before layering systems on top.

---

### Pitfall 3: Procedural Dungeons That Are Technically Random but Feel Identical

**What goes wrong:**
Generated dungeons are all corridors connecting rectangular rooms. Every run feels the same despite being technically different. There is no sense of place, progression, or narrative within a dungeon. Players describe it as "running through randomly assembled boxes."

**Why it happens:**
Developers implement the generation algorithm (BSP, random walk, room placement) and consider the dungeon "done." But generation is only 30% of the problem -- the other 70% is theming, pacing, encounter design, and landmark placement. Diablo 2's randomized maps work because each area has a distinct visual identity, fixed landmarks (waypoints, quest locations), and hand-crafted set pieces mixed with random layouts.

**How to avoid:**
- Use a hybrid approach: hand-designed room templates assembled procedurally, not purely algorithmic generation.
- Define dungeon "grammar" -- rules about pacing. E.g., after 2 combat rooms, place a treasure room or safe zone. After a long corridor, open into a large arena.
- Place landmarks and points of interest non-randomly: boss rooms at the end, shrines in dead ends, treasure behind optional challenges.
- Vary room shapes and sizes. Do not just use rectangles -- L-shapes, circular arenas, narrow bridges.
- Implement a lock-and-key structure: require the player to find keys/switches to access deeper areas, creating non-linear exploration.

**Warning signs:**
- You cannot tell which floor or area you are in without looking at the UI.
- There is no moment of "oh, interesting" during exploration.
- Players run straight to exits without engaging with the space.
- Every room feels like a combat arena with no environmental storytelling.

**Phase to address:**
Dungeon Generation phase. But must be revisited in Content/Polish phase to add theming and variety.

---

### Pitfall 4: Scope Creep Disguised as "Core Features"

**What goes wrong:**
The project balloons from a vertical slice into a full game. "We need just one more class," "crafting is essential for ARPGs," "we should add multiplayer early." Over 70% of indie game postmortems cite scope as the primary reason for failure or burnout. ARPGs are particularly dangerous because every system (items, skills, classes, monsters, dungeons, balance) multiplies the work of every other system.

**Why it happens:**
ARPGs are systems-heavy games where everything interconnects. Adding one class does not just mean new animations -- it means new skills, new skill-item interactions, new balance passes, new itemization considerations. Developers underestimate these multiplicative costs because they think in terms of individual features rather than system interactions.

**How to avoid:**
- The PROJECT.md already correctly scopes v1 as a vertical slice with 1 class. Enforce this ruthlessly.
- Define a "core loop litmus test": does this feature directly serve "kill monsters, find loot, get stronger"? If not, defer it.
- Maintain an explicit "NOT building" list (already started in Out of Scope). Add to it whenever temptation strikes.
- Set calendar deadlines, not feature milestones. Ship what is done by the date, not when everything is "ready."
- Each new system must justify itself against the question: "Would the vertical slice be better if we spent this time polishing combat/loot instead?"

**Warning signs:**
- The task list is growing faster than tasks are completed.
- You are designing systems that interact with other systems that do not exist yet.
- The phrase "it would be easy to just add..." appears in your thinking.
- You have not playtested the core loop in over 2 weeks because you are building infrastructure.

**Phase to address:**
Every phase. But especially critical during planning -- the roadmap itself must be the scope control mechanism.

---

### Pitfall 5: Godot 4.x Isometric Rendering and Z-Ordering Nightmares

**What goes wrong:**
Characters walk behind walls they should be in front of. Tiles at different heights render in wrong order. Multi-layer tilemaps cannot be offset vertically, so stacked tiles overlap incorrectly. Click-to-move targeting picks the wrong tile in isometric space. These are not bugs in your code -- they are fundamental challenges of 2.5D in Godot's 2D renderer.

**Why it happens:**
Godot's TileMap system supports isometric tiles but does not natively solve the full 2.5D depth problem. There is no built-in tilemap layer vertical offset (this is an open proposal, godot-proposals #6715). Converting between screen-space clicks and isometric tile coordinates requires custom math. Y-sorting works for flat maps but breaks with height variations.

**How to avoid:**
- Decide early: pure 2D isometric (flat, no height) or true 2.5D (height levels). Pure flat is dramatically simpler and sufficient for a v1 vertical slice.
- If using height, consider the 3D-with-2D-sprites approach: use Godot's 3D renderer with billboarded sprites. This gives you correct depth sorting and physics for free. Several successful Godot isometric games use this pattern.
- If staying in 2D, implement custom Y-sort logic using the `y_sort_enabled` property on CanvasItem nodes, and manually manage draw order for objects at different heights.
- Build a small rendering test scene with walls, characters, and overlapping objects BEFORE committing to a rendering approach.

**Warning signs:**
- Sprites flicker between render orders when moving.
- You are writing increasingly complex custom sorting code.
- Click-to-move sends the character to the wrong location on isometric maps.
- You spend more time fighting the renderer than building gameplay.

**Phase to address:**
Foundation/Core Rendering phase. This must be the very first technical decision and prototype. Wrong choice here means rewriting everything.

---

### Pitfall 6: Performance Death by a Thousand Nodes

**What goes wrong:**
The game runs at 60fps with 5 enemies. At 20 enemies -- a normal ARPG screen -- it drops to 30fps. At 40 enemies (a dense pack) it becomes unplayable. ARPGs require dozens of simultaneously active entities with pathfinding, animations, projectiles, damage calculations, and loot drops.

**Why it happens:**
Each enemy is a full scene tree with NavigationAgent2D, AnimatedSprite2D, collision shapes, health bars, status effect managers, and AI scripts. Godot 4.x has known performance issues with large numbers of CharacterBody2D/3D nodes and NavigationAgents (reported in issue #93184 with production-level scenes). Each NavigationAgent recalculates paths frequently, and physics collision checks scale quadratically.

**How to avoid:**
- Object pooling from day one. Never use `queue_free()` and `instantiate()` in hot paths. Pre-allocate enemy pools.
- Tiered AI: only run full pathfinding for enemies near the player. Distant enemies use simplified movement or freeze entirely.
- Reduce navigation update frequency: enemies do not need new paths every frame. Update paths every 0.25-0.5 seconds with jitter to spread the load across frames.
- Use Godot's AStar2D for grid-based pathfinding instead of NavigationAgent2D for simpler enemies -- it is significantly lighter.
- Profile early and often with Godot's built-in profiler. Set a performance budget: the game must maintain 60fps with 40 active enemies on-screen.
- Consider using Godot's `MultiMeshInstance2D` for rendering large numbers of similar enemies instead of individual sprite nodes.

**Warning signs:**
- Frame time spikes correlate with enemy spawns.
- The profiler shows physics or navigation taking more than 5ms per frame.
- You are avoiding spawning many enemies because "it might be slow" without having measured.
- Load testing with 50+ enemies has never been done.

**Phase to address:**
Foundation phase (object pooling architecture), then validated in Combat phase with real enemy counts.

---

### Pitfall 7: The "I'll Balance It Later" Trap

**What goes wrong:**
All development time goes into building systems. Numbers are placeholder. By the time you try to balance, the systems are too intertwined and poorly parameterized to tune. A single damage formula change breaks three other systems. The game is either trivially easy or impossibly hard with no middle ground.

**Why it happens:**
Balance requires all systems to exist simultaneously, so developers postpone it. But waiting means the systems calcify around arbitrary placeholder values. Damage formulas, health scaling, affix power levels, and monster difficulty all need to be designed as a coherent mathematical model, not tuned ad-hoc after the fact.

**How to avoid:**
- Design the math model on paper before implementing. Define: base damage formula, how stats scale, health/damage curves per level, expected time-to-kill for trash vs elite vs boss.
- Make ALL balance values data-driven from the start (JSON/resource files, not hardcoded). Every number a designer would want to tweak must be externalized.
- Build a simple spreadsheet/calculator that models DPS vs enemy health at each level to catch obvious breaks before they are in the game.
- Playtest balance at every milestone, not just at the end. "Can I kill floor 1 monsters in 2-4 hits? Does the floor 3 boss take 30-60 seconds?"

**Warning signs:**
- Damage numbers are magic constants in code (`deal_damage(50)`).
- You have never calculated expected DPS at any level.
- Enemies either die instantly or take forever with no tuning knobs between.
- Adding a new skill requires editing damage formulas in multiple places.

**Phase to address:**
Must start in Core Systems phase (data-driven architecture) and be validated continuously.

---

### Pitfall 8: Click-to-Move Input That Fights the Player

**What goes wrong:**
The character gets stuck on geometry. Click-to-move paths through enemies instead of around them. The character oscillates at the destination instead of stopping cleanly. Skill targeting feels imprecise -- the player clicks to cast a spell but the character walks to the click point instead. These input frustrations compound into "the game feels bad" without players being able to articulate why.

**Why it happens:**
Click-to-move is deceptively complex. It requires: pathfinding, obstacle avoidance, smooth path following, arrival behavior (deceleration), interrupt handling (new click overrides current path), seamless transition between movement and abilities, and correct isometric coordinate conversion. Most implementations nail 4 of these 7 and the remaining 3 create constant micro-frustrations.

**How to avoid:**
- Separate movement commands from ability commands. If the player clicks on empty ground, move. If they click on an enemy, attack. If they press a skill hotkey and click, cast. This state machine must be explicit.
- Implement arrival radius (stop within N pixels of destination, do not oscillate trying to reach exact point).
- Use path smoothing -- raw A* paths are jagged. Funnel algorithm or string-pulling creates natural movement.
- Handle dynamic obstacles: if an enemy moves into the path, recalculate. But not every frame -- add a "path stale" check on a timer.
- Test input feel with a stopwatch: time from click to character visibly responding. Must be under 100ms or it feels laggy.

**Warning signs:**
- Character visibly pauses before moving after a click.
- Character walks into walls and slides along them.
- Players accidentally walk into enemies when trying to attack.
- Kiting (move-attack-move) feels clunky instead of fluid.

**Phase to address:**
Character/Movement phase. This is the first thing the player interacts with and must feel tight before any other system is tested.

---

## Technical Debt Patterns

Shortcuts that seem reasonable but create long-term problems.

| Shortcut | Immediate Benefit | Long-term Cost | When Acceptable |
|----------|-------------------|----------------|-----------------|
| Hardcoded balance values | Faster initial implementation | Every balance change requires code edits, recompilation, cannot iterate quickly | Never -- use exported vars or resource files from day one |
| One mega-scene per enemy type | All enemy logic in one place | Cannot reuse components, adding new enemy types means copy-paste | Never -- use composition with shared components |
| GDScript for everything | Fast prototyping, no build step | Performance ceiling for hot paths (damage calc, pathfinding, particle systems) | Acceptable for v1, but architect hot paths to be replaceable with C# or GDExtension |
| Skip object pooling | Simpler spawning code | GC pauses and frame spikes when many enemies spawn/die | Only in first prototype, must add before combat polish |
| Monolithic item database | Easy to query | Impossible to mod, slow to load, merge conflicts if collaborating | Acceptable for v1, but use structured resource files not one big Dictionary |
| Synchronous scene loading | Simple code flow | Loading screen freezes, hitches when entering new dungeon floors | Acceptable for v1 vertical slice if floors are small |

## Performance Traps

Patterns that work at small scale but fail as ARPG enemy counts grow.

| Trap | Symptoms | Prevention | When It Breaks |
|------|----------|------------|----------------|
| NavigationAgent2D per enemy | Frame drops during hordes | Use AStar2D for simple enemies, reserve NavigationAgent for elites/bosses | 15-20+ active NavigationAgents |
| Individual AnimatedSprite2D per enemy | Draw call explosion | Use MultiMeshInstance2D for groups of identical enemies, sprite atlases | 30+ unique animated sprites on screen |
| Per-frame `get_node()` calls | Steady FPS drain | Cache node references with `@onready var` | Hundreds of calls per frame across all enemies |
| Unthrottled AI evaluation | AI logic dominates frame time | Run AI on staggered timers (not every frame), use state machines not behavior trees for simple mobs | 20+ enemies with complex behavior trees |
| No physics layer separation | Quadratic collision checks | Use collision layers to prevent enemy-enemy checks when unnecessary | 30+ physics bodies |
| Spawning loot as full scenes | Frame spike on mob death | Pool loot drop nodes, use lightweight data objects until player approaches | 10+ enemies dying simultaneously (common in ARPGs) |

## UX Pitfalls

Common user experience mistakes in Diablo-like ARPGs.

| Pitfall | User Impact | Better Approach |
|---------|-------------|-----------------|
| Inventory Tetris without auto-sort | Players spend more time managing inventory than playing | Implement auto-sort, or use slot-based (not grid-based) inventory for v1 |
| No item comparison tooltip | Players must memorize equipped stats to evaluate drops | Show equipped vs. dropped item side-by-side on hover |
| Loot drops obscuring gameplay | Screen cluttered with item labels during combat | Show loot names only when holding Alt key or after combat ends |
| Tiny click targets for items | Frustrating to pick up specific items in a pile | Implement item label stacking and selection cycling |
| No minimap in procedural dungeons | Players get lost, backtrack excessively | Add a fog-of-war minimap that reveals explored areas |
| Skill tooltips without real numbers | Players cannot make informed build decisions | Show exact damage, duration, cooldown, scaling formula |

## "Looks Done But Isn't" Checklist

Things that appear complete but are missing critical pieces.

- [ ] **Item system:** Often missing affix weighting and ilvl gating -- verify that higher-level areas drop strictly better base items
- [ ] **Combat:** Often missing hit feedback layers -- verify that muting audio, removing screen shake, or removing hit flash each noticeably degrades feel
- [ ] **Dungeon generation:** Often missing traversability validation -- verify that every generated layout is completable (no walled-off rooms, no unreachable exits)
- [ ] **Pathfinding:** Often missing dynamic obstacle handling -- verify that enemies repath when blocked by other enemies or new obstacles
- [ ] **Skill system:** Often missing animation canceling rules -- verify that using a new skill during another skill's animation has defined, intentional behavior
- [ ] **Inventory:** Often missing edge cases -- verify behavior when inventory is full and player picks up an item, when items stack, when equipped item is better than nothing
- [ ] **Save system:** Often missing item serialization -- verify that complex items with random affixes serialize and deserialize with all properties intact
- [ ] **Boss encounter:** Often missing phase transitions -- verify that the boss does not feel like a large health-pool normal enemy

## Recovery Strategies

When pitfalls occur despite prevention, how to recover.

| Pitfall | Recovery Cost | Recovery Steps |
|---------|---------------|----------------|
| Flat itemization | MEDIUM | Introduce ilvl gating and affix tiers without changing existing affixes; add new tiers on top |
| No combat juice | LOW | Add hit flash, screen shake, and sound as a focused 1-week sprint; these are additive, not structural |
| Samey dungeons | MEDIUM | Create hand-designed room templates and swap them into existing generator; add theming layers |
| Scope creep | HIGH | Cut features ruthlessly; if past the point of no return, redefine v1 scope to ship what exists |
| Wrong rendering approach | HIGH | If deep into 2D isometric with height and it is broken, switching to 3D-with-sprites requires rewriting level design tooling |
| Performance issues at scale | MEDIUM | Retrofit object pooling and AI throttling; painful but modular if components are well-separated |
| Unbalanced numbers | LOW-MEDIUM | If values are data-driven, rebalance in spreadsheet. If hardcoded, must refactor to externalize first (MEDIUM) |
| Bad click-to-move | LOW | Input handling is relatively isolated; can rework pathfinding and input state machine without touching other systems |

## Pitfall-to-Phase Mapping

How roadmap phases should address these pitfalls.

| Pitfall | Prevention Phase | Verification |
|---------|------------------|--------------|
| Isometric rendering/Z-order | Foundation (Phase 1) | Build test scene with overlapping sprites at different depths; verify correct draw order |
| Performance architecture | Foundation (Phase 1) | Object pool system exists; frame budget documented |
| Click-to-move input | Character/Movement (Phase 2) | Stopwatch test: click-to-response under 100ms; kiting feels fluid |
| Combat juice | Combat (Phase 2-3) | Watch gameplay footage muted -- still looks impactful; each feedback layer independently noticeable |
| Itemization depth | Item System (Phase 3) | Identifying a Rare item is exciting; ilvl gating produces visible power progression |
| Balance model | Core Systems (Phase 3) | Spreadsheet model exists; all values in resource files; TTK targets defined |
| Dungeon generation quality | Dungeon Gen (Phase 4) | 10 generated dungeons reviewed -- each feels distinct; no dead-end rooms or unreachable areas |
| Scope creep | Every Phase | Task list not growing; core loop playable and tested every 2 weeks |

## Sources

- [Gamedeveloper.com: 6 Mistakes That Drain the Juice](https://www.gamedeveloper.com/design/6-mistakes-that-ll-drain-the-juice-out-of-your-game) -- combat feel fundamentals
- [Gamedeveloper.com: The Devil Is in the Details of ARPGs](https://www.gamedeveloper.com/design/the-devil-is-in-the-details-of-action-rpgs---part-one-the-logistics-of-loot) -- loot system design
- [Gamedeveloper.com: Defining Loot Tables in ARPG Design](https://www.gamedeveloper.com/design/defining-loot-tables-in-arpg-game-design) -- affix and drop table design
- [Diablo IV Forums: Itemization critique](https://us.forums.blizzard.com/en/d4/t/d4-is-a-loot-based-arpg-with-terrible-itemization/86742) -- what modern ARPGs get wrong
- [Wayline.io: Scope Creep in Indie Games](https://www.wayline.io/blog/scope-creep-indie-games-avoiding-development-hell) -- 70%+ of indie projects cite scope
- [Last Epoch Forums: Infinite scaling critique](https://forum.lastepoch.com/t/the-infinite-scaling-is-the-bane-of-modern-arpgs/77188) -- endgame scaling problems
- [Godot Proposals #6715: TileMap layer offset](https://github.com/godotengine/godot-proposals/issues/6715) -- isometric height limitation
- [Godot Issue #93184: CharacterBody3D performance](https://github.com/godotengine/godot/issues/93184) -- many-entity performance
- [Godot Forum: Optimizing many enemies pathfinding](https://forum.godotengine.org/t/how-to-optimize-multiple-pathfinding-optimizing-a-huge-number-of-enemies/50709) -- navigation scaling
- [Godot Navigation Performance Docs](https://docs.godotengine.org/en/latest/tutorials/navigation/navigation_optimizing_performance.html) -- official optimization guidance
- [Medium: 5 Subtle Mistakes in Godot 4.3](https://medium.com/@maxslashwang/5-subtle-mistakes-to-avoid-when-programming-games-in-godot-4-3-45fb821f0210) -- Godot-specific code pitfalls

---
*Pitfalls research for: Diablo-like ARPG in Godot 4.x*
*Researched: 2026-03-15*
