# Diablo-like ARPG

## What This Is

A Diablo-style auto-battle ARPG built with Godot Engine for PC. Features 2.5D isometric perspective, fully automatic combat (player configures builds, characters fight autonomously), deep Diablo 2-style itemization with random affixes, and Brotato-inspired visual style (simple sprite characters with shader-based wobble animation, weapons auto-attacking nearby enemies). Designed as a single-player experience first with architecture that supports future multiplayer.

## Core Value

Players experience the addictive loot grind loop: configure a build, watch it auto-fight through dungeons, find better gear with random properties, optimize the build, tackle harder content. The combination of deep itemization and auto-combat creates an "idle ARPG" where strategic build configuration IS the gameplay.

## Requirements

### Validated

(None yet — ship to validate)

### Active

- [ ] Isometric 2.5D game world with tile-based rendering
- [ ] At least 1 playable character class with unique skills
- [ ] Fully automatic combat (auto-move, auto-attack, auto-skill, Brotato-style weapon targeting)
- [ ] Randomly generated dungeon levels
- [ ] Deep item system with random affixes (Diablo 2-style)
- [ ] Item rarity tiers (normal, magic, rare, unique)
- [ ] Equipment slots and paper-doll inventory
- [ ] Monster AI with varied enemy types
- [ ] At least 1 boss encounter
- [ ] Character progression (leveling, stat allocation, skill tree)
- [ ] 2-3 character classes designed (1 fully playable in v1)

### Out of Scope

- Multiplayer/networking — v1 is single-player only, architecture should allow future addition
- Mobile platform — PC desktop only
- Full story/campaign — v1 is a vertical slice, not a full narrative
- Trading/economy system — no players to trade with in v1
- Crafting system — defer to post-v1
- PvP — not relevant for single-player v1

## Context

- The project draws heavy inspiration from Diablo 2's itemization depth: random affixes, set items, gem/rune socketing
- Visual style inspired by Brotato: simple sprite characters with wobble/bounce animation, weapons auto-targeting nearby enemies
- Key difference from Brotato: wobble animation must use GPU shaders (not CPU AnimationPlayer) for performance
- Reference codebase: F:\Brotato (Godot 3.x) — for weapon auto-attack patterns and visual style reference only
- Combat is fully automatic — player's gameplay is configuring builds between dungeon runs (idle ARPG hybrid)
- Skills designed like Diablo 3 style — auto-cast on cooldown during combat
- 2-3 classes planned: melee warrior, ranged archer, spellcaster — but v1 focuses on making 1 class feel great
- v1 dungeons simplified: large scene maps with random scene switching (complex proc-gen deferred to v2)
- The "vertical slice" v1 goal means: 1 class, a few dungeon levels, complete loot system, 1 boss — enough to experience the full core loop
- Godot 4.x chosen as the engine — open source, lightweight, good for indie development

## Constraints

- **Engine**: Godot 4.x — committed choice, all systems built on Godot's architecture
- **Platform**: PC desktop (Windows primary) — no mobile or console considerations for v1
- **Art Style**: 2.5D isometric — impacts all visual systems, map generation, and camera
- **Scope**: Vertical slice — resist feature creep, prove the core loop first

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Godot 4.x engine | Open source, free, lightweight, good 2D/2.5D support | — Pending |
| 2.5D isometric perspective | Classic ARPG feel, manageable art requirements | — Pending |
| Single-player first | Reduces complexity dramatically, prove core loop before adding networking | — Pending |
| Diablo 2-depth itemization | This IS the core value — deep loot is what makes the game addictive | — Pending |
| Random dungeon generation | Essential for replayability in a loot grinder | — Pending |
| Vertical slice as v1 | Ship small, validate the loop, then expand | — Pending |
| Auto-combat (not manual) | Player configures builds, not controls combat — reduces input complexity, focuses on loot strategy | — Pending |
| Brotato-style visuals | Simple sprites + shader wobble — manageable art, distinctive look | — Pending |
| Shader-based wobble | GPU shader instead of CPU AnimationPlayer — better performance at scale | — Pending |

---
*Last updated: 2026-03-15 after initialization*
