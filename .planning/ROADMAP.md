# Roadmap: Diablo-like ARPG

## Overview

This roadmap delivers a vertical slice of an auto-battle ARPG: one playable class, deep Diablo 2-style itemization, auto-combat with Brotato-inspired visuals, and enough dungeon content to experience the complete loot grind loop. Phases progress from rendering foundation through combat, enemies, itemization, dungeons, and finally the progression/UI systems that tie everything into a playable game.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [x] **Phase 1: Foundation & Rendering** - Isometric world, sprites, GPU shaders, and project scaffolding (completed 2026-03-15)
- [x] **Phase 2: Auto-Combat Core** - Player character with automatic movement, weapon targeting, skills, and hit feedback (completed 2026-03-16)
- [ ] **Phase 3: Enemies & Encounters** - Monster AI with behavior trees, champion affixes, and boss encounter
- [ ] **Phase 4: Itemization** - Random affix engine, rarity tiers, loot tables, sockets, and loot filtering
- [ ] **Phase 5: Dungeons & World** - Scene-based dungeon maps, difficulty layers, town hub, and minimap
- [ ] **Phase 6: Progression, UI & Polish** - Leveling, skill tree, inventory UI, HUD, tooltips, and save/load

## Phase Details

### Phase 1: Foundation & Rendering
**Goal**: A visible, shader-animated isometric game world that validates the core rendering approach
**Depends on**: Nothing (first phase)
**Requirements**: REND-01, REND-02, REND-03, REND-04, REND-05
**Success Criteria** (what must be TRUE):
  1. An isometric TileMap renders on screen with correct Y-sorting and camera following
  2. Sprite characters appear on the map with correct isometric positioning and depth ordering
  3. Idle wobble/bounce animation runs via GPU shader (visible oscillation on standing sprites)
  4. Hit flash shader triggers visibly when a test damage signal is sent
  5. Outline shader renders colored outlines on items/entities (rarity colors distinguishable)
**Plans**: 3 plans

Plans:
- [ ] 01-01-PLAN.md -- Project scaffold: folder structure, GUT install, autoloads, test scaffolds
- [ ] 01-02-PLAN.md -- Isometric world: TileMapLayer, Y-sort hierarchy, entity scenes with placeholder sprites
- [ ] 01-03-PLAN.md -- GPU shaders: wobble, hit flash, outline; ItemDrop rarity wiring; visual checkpoint

### Phase 2: Auto-Combat Core
**Goal**: A single playable class that autonomously moves toward enemies, attacks with weapons, uses skills, and delivers satisfying hit feedback
**Depends on**: Phase 1
**Requirements**: CMBT-01, CMBT-02, CMBT-03, CMBT-04, CMBT-05, PROG-04
**Success Criteria** (what must be TRUE):
  1. Player character automatically navigates toward the nearest enemy and engages without any player input
  2. Melee weapon performs sweep/thrust attacks and ranged weapon fires projectiles at detected enemies (Area2D targeting)
  3. Skill hotbar shows 4-6 skills that auto-cast on cooldown during combat
  4. Hits produce visible freeze frames, screen shake, flash effects, and sound
  5. One recognizable character class exists with a distinct visual identity and skill set
**Plans**: 9 plans

Plans:
- [ ] 02-01-PLAN.md -- Wave 0: Resource type scripts (CharacterClass, WeaponData, SkillData, Hitbox, Hurtbox) + all 6 GUT test stubs
- [ ] 02-02-PLAN.md -- Enemy health/death system + Hurtbox in Enemy.tscn + Events signals (enemy_died, skill_cast)
- [ ] 02-03-PLAN.md -- Warrior CharacterClass resource (warrior.tres) + character class tests
- [ ] 02-04-PLAN.md -- Player auto-movement rewrite + nearest-enemy targeting + class integration
- [ ] 02-05-PLAN.md -- MeleeWeapon scene with Hitbox sweep attack on cooldown
- [ ] 02-06-PLAN.md -- RangedWeapon + Projectile scene with lifetime and Hitbox
- [ ] 02-07-PLAN.md -- Skill auto-cast system in Player + MeleeWeapon wired to Player._ready()
- [ ] 02-08-PLAN.md -- Hit juice: freeze_frame + screen_shake in Game.gd + Camera2D + damage signal wiring
- [ ] 02-09-PLAN.md -- Visual checkpoint: full auto-combat loop approved

### Phase 3: Enemies & Encounters
**Goal**: Varied enemies with distinct behaviors challenge the player, culminating in a boss fight with unique mechanics
**Depends on**: Phase 2
**Requirements**: CMBT-06, CMBT-07, CMBT-08
**Success Criteria** (what must be TRUE):
  1. At least 3 visually and behaviorally distinct enemy types exist (e.g., melee rusher, ranged caster, swarm minion) using LimboAI behavior trees
  2. Champion/elite enemies spawn with random affix properties (e.g., extra fast, fire aura) that visibly change their behavior
  3. A boss encounter exists with at least 2 unique mechanics that require different build strategies to handle
**Plans**: TBD

Plans:
- [ ] 03-01: TBD
- [ ] 03-02: TBD
- [ ] 03-03: TBD

### Phase 4: Itemization
**Goal**: Items drop with randomized affixes across rarity tiers, creating the "one more run" loot anticipation that is the game's core value
**Depends on**: Phase 3
**Requirements**: ITEM-01, ITEM-02, ITEM-03, ITEM-04, ITEM-05, ITEM-06, ITEM-07, ITEM-08
**Success Criteria** (what must be TRUE):
  1. Killed enemies drop items with randomly rolled affixes that visibly affect character stats (damage, defense, etc.)
  2. Items appear in 4 distinct rarity tiers (normal, magic, rare, unique) with increasing affix counts and visual distinction
  3. Item level gates which affixes can roll -- higher dungeon levels produce items with access to stronger affix tiers
  4. Equipment slots exist on a paper-doll display; equipping an item visibly changes character stats
  5. Set items grant visible bonus effects when multiple pieces are equipped; gems/runes can be socketed into items with sockets
**Plans**: TBD

Plans:
- [ ] 04-01: TBD
- [ ] 04-02: TBD
- [ ] 04-03: TBD
- [ ] 04-04: TBD

### Phase 5: Dungeons & World
**Goal**: Players move between a safe town hub and increasingly difficult dungeon floors, with a minimap to navigate
**Depends on**: Phase 4
**Requirements**: DUNG-01, DUNG-02, DUNG-03, DUNG-04
**Success Criteria** (what must be TRUE):
  1. Dungeon levels load as large scene maps with random scene switching between runs (different layouts each time)
  2. Multiple dungeon layers exist with visibly increasing difficulty (stronger enemies, better loot on deeper floors)
  3. A town hub area exists where the player can review equipment and configure builds without being attacked
  4. A minimap displays the current area with enemy positions and points of interest visible
**Plans**: TBD

Plans:
- [ ] 05-01: TBD
- [ ] 05-02: TBD
- [ ] 05-03: TBD

### Phase 6: Progression, UI & Polish
**Goal**: The complete game loop works end-to-end -- kill monsters, gain XP, level up, allocate stats, equip loot through inventory UI, save progress, and tackle harder content
**Depends on**: Phase 5
**Requirements**: PROG-01, PROG-02, PROG-03, PROG-05, UI-01, UI-02, UI-03, UI-04
**Success Criteria** (what must be TRUE):
  1. Killing enemies grants XP; leveling up is visually indicated and grants stat/skill points to allocate
  2. A skill tree UI shows unlock paths; spending points unlocks new auto-cast skills that appear in combat
  3. Inventory grid displays collected items; dragging items to equipment slots equips them with stat changes reflected immediately
  4. Hovering over an item shows a tooltip with all affixes; hovering while equipped shows comparison with current gear
  5. Game progress saves to disk and loads back to the exact state (character level, equipped items, dungeon progress)
**Plans**: TBD

Plans:
- [ ] 06-01: TBD
- [ ] 06-02: TBD
- [ ] 06-03: TBD
- [ ] 06-04: TBD

## Progress

**Execution Order:**
Phases execute in numeric order: 1 -> 2 -> 3 -> 4 -> 5 -> 6

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Foundation & Rendering | 3/3 | Complete   | 2026-03-15 |
| 2. Auto-Combat Core | 9/9 | Complete   | 2026-03-16 |
| 3. Enemies & Encounters | 0/3 | Not started | - |
| 4. Itemization | 0/4 | Not started | - |
| 5. Dungeons & World | 0/3 | Not started | - |
| 6. Progression, UI & Polish | 0/4 | Not started | - |
