# Diablo-like ARPG

## What This Is

A Diablo-style action RPG (hack-and-slash loot game) built with Godot Engine for PC. Features 2.5D isometric perspective, randomly generated dungeons, deep itemization with random affixes, and a core gameplay loop centered on grinding loot to grow stronger. Designed as a single-player experience first with architecture that supports future multiplayer.

## Core Value

Players experience the addictive loot grind loop: kill monsters, find better gear with random properties, grow stronger, tackle harder content. The itemization system is the heart of the game.

## Requirements

### Validated

(None yet — ship to validate)

### Active

- [ ] Isometric 2.5D game world with tile-based rendering
- [ ] At least 1 playable character class with unique skills
- [ ] Real-time ARPG combat (click-to-move, skill hotbar)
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
- 2-3 classes planned: melee warrior, ranged archer, spellcaster — but v1 focuses on making 1 class feel great
- Randomly generated dungeons are key to replayability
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

---
*Last updated: 2026-03-15 after initialization*
