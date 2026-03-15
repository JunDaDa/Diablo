# Research Summary: Diablo-like ARPG

**Domain:** 2.5D Isometric Action RPG (hack-and-slash loot game)
**Researched:** 2026-03-15
**Overall confidence:** HIGH

## Executive Summary

The Godot 4.x ecosystem in 2026 is mature enough to build a Diablo-like ARPG, but the standard stack is overwhelmingly "use built-in systems + one AI addon + custom everything else." Unlike web development where you compose a dozen libraries, Godot game development favors tight integration with the engine's own systems (TileMapLayer, NavigationServer2D, Control nodes, Resources, AudioStreamPlayer) and building game-specific logic from scratch. The only significant external dependency recommended is LimboAI for monster behavior trees, chosen for its C++ performance advantage over the GDScript-based Beehave alternative.

The critical architectural decision is the isometric rendering approach: 2D isometric TileMap with Y-sorting is the correct choice for a sprite-based Diablo-like. The 3D-with-orthographic-camera approach is only justified for games with true 3D models and rotation, which is out of scope. This decision must be validated with a rendering prototype in the first phase because switching later requires rewriting all level design tooling.

The item system -- random affixes, rarity tiers, loot tables -- is the core value proposition and must be custom-built using Godot's Resource system. No existing Godot addon handles Diablo 2-depth itemization. Wyvernbox is useful as architecture reference but should not be used as a dependency. Every balance value must be data-driven from day one; hardcoded numbers are a critical pitfall that makes later balancing nearly impossible.

The biggest risks are: combat feel (the "wet noodle problem" where hits lack impact), procedural dungeon sameness (technically random but experientially identical), and performance at scale (30+ enemies with pathfinding and AI). All three have known mitigations documented in the pitfalls analysis and should be addressed early in the development timeline rather than treated as polish.

## Key Findings

**Stack:** Godot 4.6.1 + GDScript + LimboAI (C++ behavior trees) + built-in everything else. Custom Resource-based item/affix system. No UI framework, no inventory addon, no proc-gen addon.

**Architecture:** Event bus autoload for decoupling, component-based entity design (HealthComponent, HitBox, HurtBox as reusable nodes), custom Resources for all game data, BSP algorithm for dungeon generation, NavigationServer2D for pathfinding.

**Critical pitfall:** Itemization that feels like a spreadsheet. Random affixes without ilvl gating, affix weighting, and synergy rules produce items nobody cares about. The affix generation engine is the most important custom system in the project.

## Implications for Roadmap

Based on research, suggested phase structure:

1. **Foundation & Isometric Prototype** - Validate the rendering approach before building anything else
   - Addresses: Isometric TileMap setup, Camera2D, Y-sorting, click-to-tile coordinate conversion
   - Avoids: Pitfall 5 (isometric Z-ordering nightmares) and Pitfall 6 (performance architecture from day one)
   - Includes: Object pooling framework, project structure, LimboAI integration

2. **Player Character & Movement** - Click-to-move must feel responsive before combat
   - Addresses: NavigationServer2D pathfinding, click-to-move, player state machine, basic animations
   - Avoids: Pitfall 8 (click-to-move that fights the player)
   - Test gate: Click-to-response under 100ms, smooth path following, no oscillation at destination

3. **Combat Core** - Hit feedback before systems
   - Addresses: Hitbox/Hurtbox components, damage calculation, skill execution, enemy basic AI
   - Avoids: Pitfall 2 (combat lacking "juice")
   - Must include hit pause, screen shake, enemy flash, sound from day one -- these are not polish

4. **Item & Loot System** - The heart of the game
   - Addresses: ItemBase Resources, AffixDefinition Resources, rarity tiers, loot tables, affix rolling engine
   - Avoids: Pitfall 1 (spreadsheet itemization) and Pitfall 7 (balance-later trap)
   - Must design math model on paper first; all values in Resource files

5. **Dungeon Generation** - Replayable content
   - Addresses: BSP algorithm, room templates, TileMapLayer population, monster spawning, NavigationRegion2D baking
   - Avoids: Pitfall 3 (dungeons that feel identical)
   - Must include hand-designed room templates, not purely algorithmic generation

6. **Inventory, Equipment & UI** - Visual layer on top of data systems
   - Addresses: Inventory grid, paper-doll equipment, tooltips with comparison, HUD, skill hotbar
   - Depends on: Item system (Phase 4) must be complete first
   - UI reads state via signals; never stores game state in UI nodes

7. **Progression & Content** - Leveling, skill tree, boss, town
   - Addresses: XP/leveling, stat allocation, skill tree, boss encounter, town hub, multiple dungeon floors
   - Avoids: Pitfall 4 (scope creep) -- resist adding second class or crafting

8. **Polish, Save/Load & Balance** - Ship quality
   - Addresses: Save/load serialization, audio/music, VFX polish, balance pass, difficulty tuning
   - Save system is late because data structures must be stable first

**Phase ordering rationale:**
- Foundation first because wrong isometric approach = rewrite everything
- Movement before combat because combat needs a character that moves correctly
- Combat before items because items modify combat stats -- combat must exist to test items
- Items before dungeon gen because items need enemies to drop from, but the item *system* can be tested with debug spawns
- UI after data systems because UI is a read layer that displays existing state
- Progression last because it layers on top of all other systems

**Research flags for phases:**
- Phase 1 (Foundation): Needs spike/prototype to validate isometric rendering before committing
- Phase 3 (Combat): Likely needs deeper research into damage formula design and hit feedback implementation
- Phase 4 (Item System): Needs detailed affix taxonomy design -- study Diablo 2's affix tables as reference
- Phase 5 (Dungeon Gen): Standard BSP approach is well-documented; unlikely to need additional research

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | Godot 4.6.1 is confirmed latest stable. GDScript vs C# tradeoffs well-documented. LimboAI actively maintained for 4.4+. |
| Features | HIGH | ARPG genre conventions are well-established across D2, PoE, Last Epoch, Grim Dawn. Table stakes are clear. |
| Architecture | HIGH | Component composition + event bus + custom Resources is the community consensus pattern for Godot RPGs. |
| Pitfalls | HIGH | Isometric rendering issues, performance scaling, and combat feel problems are extensively documented in forums and postmortems. |
| Isometric approach | MEDIUM | 2D isometric is recommended but Pitfall 5 notes real Z-ordering challenges with height. Prototype validation required. |

## Gaps to Address

- **LimboAI version pinning:** Exact version compatible with Godot 4.6.1 needs verification at project start (install and test)
- **Isometric rendering with height:** If the game needs multi-level dungeons (stairs, bridges), the pure 2D isometric approach may need supplementation. Defer this decision to after the flat-floor prototype works.
- **Damage formula design:** No research was done on specific ARPG damage formulas. Phase 3 should include research into D2/PoE damage calculation models.
- **Sprite art pipeline:** No research into isometric sprite creation workflows (Aseprite settings, angle conventions, animation frame counts). Needed before art production begins.
- **Save/load serialization of complex items:** Godot Resource serialization with nested custom Resources (items containing arrays of affixes) may have edge cases. Needs testing in Phase 8.
