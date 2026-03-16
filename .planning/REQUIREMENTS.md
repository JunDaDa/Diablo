# Requirements: Diablo-like ARPG

**Defined:** 2026-03-15
**Core Value:** Players experience the addictive loot grind loop with auto-combat — configure builds, watch them fight, find better gear, grow stronger.

## v1 Requirements

### Core Rendering

- [x] **REND-01**: 2.5D isometric game world with tile-based rendering
- [x] **REND-02**: Characters and monsters rendered as simple sprite images
- [x] **REND-03**: Idle wobble/bounce animation via GPU shader (position offset + squash/stretch, not CPU)
- [x] **REND-04**: Hit flash shader for damage feedback (white flash on hit)
- [x] **REND-05**: Outline/highlight shader for item rarity indication

### Auto Combat

- [x] **CMBT-01**: Fully automatic combat — character moves, attacks, and uses skills without player input
- [x] **CMBT-02**: Weapons auto-detect and attack nearest enemies (Area2D range detection, Brotato-style)
- [x] **CMBT-03**: Support melee (sweep/thrust) and ranged weapon types
- [x] **CMBT-04**: Skill hotbar with 4-6 auto-cast skills (Diablo 3 style design)
- [x] **CMBT-05**: Hit feedback "juice" (freeze frames, screen shake, flash, sound effects)
- [ ] **CMBT-06**: Varied enemy types with different behaviors (LimboAI behavior trees)
- [ ] **CMBT-07**: 1 Boss encounter with unique mechanics
- [ ] **CMBT-08**: Champion/elite monster affix system (enhanced enemies with special properties)

### Itemization

- [ ] **ITEM-01**: Random affix system with weighted rolling (Diablo 2 depth)
- [ ] **ITEM-02**: Item rarity tiers (normal, magic, rare, unique)
- [ ] **ITEM-03**: Item level (ilvl) gating for affix tier availability
- [ ] **ITEM-04**: Equipment slots and paper-doll character display
- [ ] **ITEM-05**: Set items with set bonuses
- [ ] **ITEM-06**: Gem/rune socketing system
- [ ] **ITEM-07**: Loot tables with configurable drop rates
- [ ] **ITEM-08**: Loot filter for auto-pickup and low-quality item hiding

### Character Progression

- [ ] **PROG-01**: XP and leveling system
- [ ] **PROG-02**: Stat allocation on level up
- [ ] **PROG-03**: Skill tree with unlock paths
- [x] **PROG-04**: 1 fully playable class in v1
- [ ] **PROG-05**: Respec system for skills and stats

### Dungeon & World

- [ ] **DUNG-01**: Simple large scene maps with random scene switching (v1 simplified dungeon)
- [ ] **DUNG-02**: Multi-layer dungeon with increasing difficulty
- [ ] **DUNG-03**: Town hub / safe area for build configuration
- [ ] **DUNG-04**: Minimap with resource and enemy display

### UI & Systems

- [ ] **UI-01**: Inventory management grid
- [ ] **UI-02**: Item comparison tooltips
- [ ] **UI-03**: HUD (health, mana, XP bar, skill cooldowns)
- [ ] **UI-04**: Save/load system

## v2 Requirements

### Dungeon Complexity

- **DUNG-V2-01**: Complex procedural dungeon generation with obstacles and room templates
- **DUNG-V2-02**: Environmental hazards and interactive objects
- **DUNG-V2-03**: Hand-designed room templates mixed with procedural generation

### World Features

- **WORLD-V2-01**: NPC vendors and services
- **WORLD-V2-02**: Stash/storage system for item hoarding

### Multiplayer

- **MULT-V2-01**: Co-op multiplayer support
- **MULT-V2-02**: Shared loot/instanced loot options

### Content

- **CONT-V2-01**: Additional playable classes (2nd, 3rd)
- **CONT-V2-02**: Crafting system
- **CONT-V2-03**: Endgame progression (map system, rifts, etc.)

## Out of Scope

| Feature | Reason |
|---------|--------|
| Manual combat controls | Core design is auto-battle; player configures build, not controls combat |
| Mobile platform | PC desktop only for v1 |
| Full story/campaign | v1 is a vertical slice, not a narrative experience |
| Trading/economy | No multiplayer in v1, no one to trade with |
| PvP | Not relevant for single-player auto-battle |
| Real-money transactions | Anti-feature; historically damages ARPGs (D3 RMAH) |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| REND-01 | Phase 1 | Complete |
| REND-02 | Phase 1 | Complete |
| REND-03 | Phase 1 | Complete |
| REND-04 | Phase 1 | Complete |
| REND-05 | Phase 1 | Complete |
| CMBT-01 | Phase 2 | Complete |
| CMBT-02 | Phase 2 | Complete |
| CMBT-03 | Phase 2 | Complete |
| CMBT-04 | Phase 2 | Complete |
| CMBT-05 | Phase 2 | Complete |
| CMBT-06 | Phase 3 | Pending |
| CMBT-07 | Phase 3 | Pending |
| CMBT-08 | Phase 3 | Pending |
| ITEM-01 | Phase 4 | Pending |
| ITEM-02 | Phase 4 | Pending |
| ITEM-03 | Phase 4 | Pending |
| ITEM-04 | Phase 4 | Pending |
| ITEM-05 | Phase 4 | Pending |
| ITEM-06 | Phase 4 | Pending |
| ITEM-07 | Phase 4 | Pending |
| ITEM-08 | Phase 4 | Pending |
| PROG-01 | Phase 6 | Pending |
| PROG-02 | Phase 6 | Pending |
| PROG-03 | Phase 6 | Pending |
| PROG-04 | Phase 2 | Complete |
| PROG-05 | Phase 6 | Pending |
| DUNG-01 | Phase 5 | Pending |
| DUNG-02 | Phase 5 | Pending |
| DUNG-03 | Phase 5 | Pending |
| DUNG-04 | Phase 5 | Pending |
| UI-01 | Phase 6 | Pending |
| UI-02 | Phase 6 | Pending |
| UI-03 | Phase 6 | Pending |
| UI-04 | Phase 6 | Pending |

**Coverage:**
- v1 requirements: 34 total
- Mapped to phases: 34
- Unmapped: 0

---
*Requirements defined: 2026-03-15*
*Last updated: 2026-03-15 after roadmap creation*
