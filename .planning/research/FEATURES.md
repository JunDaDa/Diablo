# Feature Research

**Domain:** Diablo-like ARPG / Isometric Hack-and-Slash Loot Game
**Researched:** 2026-03-15
**Confidence:** HIGH

## Feature Landscape

### Table Stakes (Users Expect These)

Features users assume exist. Missing these = product feels incomplete or broken.

#### Combat & Controls

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Click-to-move pathfinding | Genre-defining input method since Diablo 1; anything else feels wrong | MEDIUM | Needs A* or navigation mesh, obstacle avoidance, smooth interpolation |
| Skill hotbar (6-8 slots) | Every ARPG uses a limited action bar; players expect keybind muscle memory | LOW | Map skills to number keys / mouse buttons; keep it under 10 active skills |
| Basic attack / auto-attack | Players need a no-cooldown fallback action for resource generation | LOW | Left-click default attack, animates weapon swing/projectile |
| Health and mana globes / orbs | Iconic visual language of the genre since Diablo; players scan these peripherally | LOW | Bottom-left health, bottom-right mana; animated fill level |
| Potion system (health/mana) | Core survival mechanic; belt slots or flask system expected | LOW | Cooldown-based, not unlimited spam; keybind to 1-4 |
| Hit feedback (screen shake, flash, sound) | Combat without juice feels lifeless; players expect visceral impact | MEDIUM | Hit pause frames (2-4 frames), enemy flash white, screen shake on crits, blood/spark particles |
| Enemy telegraph / wind-up animations | Players must be able to dodge or react to dangerous attacks | MEDIUM | Clear anticipation poses, ground indicators for AoE, color-coded danger |
| Death and respawn | Dying is expected; what matters is the penalty design | LOW | Checkpoint/town respawn, small XP or gold penalty, corpse run optional |

#### Itemization & Loot

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Item rarity tiers | Normal/Magic/Rare/Unique is genre canon since Diablo 2 | MEDIUM | Color-coded names (white/blue/yellow/gold/green); each tier adds affix slots |
| Random affixes on items | THE core mechanic that makes loot exciting; no two drops identical | HIGH | Requires affix pool database, weighted roll tables, tier scaling by item level |
| Equipment slots (paper-doll) | Helm/chest/gloves/boots/belt/amulet/2 rings/weapon/offhand minimum | MEDIUM | Visual character model updates when gear changes; stat recalculation on swap |
| Inventory grid | Bag of holding for loot; grid-based (Diablo 2) or list-based (D3) | MEDIUM | Items occupy 1x1 to 2x4 cells; drag-and-drop management |
| Item comparison tooltip | Players need instant "is this better?" feedback | MEDIUM | Show current equipped vs hovered item; green/red stat deltas |
| Loot drops from monsters | Monsters explode with loot; the dopamine moment | MEDIUM | Loot tables per monster type, area level filtering, rarity weight curves |
| Item identification (optional) | Unidentified items add anticipation layer | LOW | Scroll of identify or auto-ID after returning to town; D4 removed this -- acceptable to skip |
| Gold currency | Universal currency for vendors, repairs, basic transactions | LOW | Drops from monsters and item sales; auto-pickup preferred |
| NPC vendors (buy/sell) | Town economy baseline; sell junk, buy basics | LOW | Vendor inventory refreshes; sell prices are fraction of buy price |

#### Character Progression

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Experience and leveling | Kill monsters, gain XP, level up -- fundamental RPG loop | LOW | XP curve scales exponentially; level cap 50-100 for v1 |
| Stat allocation (Str/Dex/Int/Vit) | Players expect control over base attributes per level | LOW | Auto-distribute option for casual players; manual for min-maxers |
| Skill tree or skill system | Meaningful build choices are what differentiate ARPGs | HIGH | Tree structure (not just a list); branching paths, prerequisites, synergies |
| At least 1 playable class with distinct identity | Players need a class fantasy to embody | HIGH | Each class = unique skill set, animations, stat weights, playstyle |
| Passive abilities / talents | Complement active skills with always-on bonuses | MEDIUM | Separate tree or integrated; percentage-based modifiers to core stats/skills |

#### World & Dungeons

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Procedurally generated dungeon layouts | Replayability depends on maps feeling different each run | HIGH | BSP, cellular automata, or room-and-corridor algorithms; tile-based for isometric |
| Multiple dungeon tileset themes | Visual variety prevents monotony (crypt, cave, hell, etc.) | MEDIUM | Minimum 2-3 tilesets for v1; each needs floor, wall, door, deco variants |
| Town hub / safe zone | Respite between dungeon runs; access to vendors, stash, skills | MEDIUM | Non-combat zone; NPCs, waypoint, stash chest |
| Minimap / automap | Players get lost without it; dungeon crawling requires spatial awareness | MEDIUM | Fog of war reveal; overlay or corner minimap; show explored vs unexplored |
| Waypoint / portal system | Returning to town and resuming dungeon progress without walking | LOW | Town portal scroll or ability; waypoints at dungeon level entrances |

#### Monsters & Encounters

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Varied enemy types per area | Melee, ranged, caster, swarm enemies at minimum | HIGH | Each type needs unique behavior, animations, stats; 4-6 types per tileset |
| Champion / elite monsters | Rare spawns with affixes (extra fast, fire enchanted, etc.) | MEDIUM | Monster affixes system mirrors item affixes; visual indicators required |
| Boss encounters | Milestone fights that test player builds | HIGH | Unique arenas, multi-phase mechanics, special loot tables; minimum 1 for v1 |
| Destructible objects (barrels, urns) | Smashing things is satisfying; can drop gold/potions | LOW | Simple breakable objects with particle effects and small loot tables |

### Differentiators (Competitive Advantage)

Features that set the product apart. Not all needed, but these are where a game competes for player attention.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Deep affix system with crafting synergy | D2-depth affixes where item mods fundamentally change how skills work, not just +5% damage | HIGH | Affixes that enable builds (e.g., "Fireball chains to 2 additional targets") create "aha moments" that keep players theorycrafting |
| Skill specialization trees (Last Epoch model) | Each skill has its own mini talent tree, letting players customize HOW skills work, not just damage numbers | HIGH | Last Epoch's standout innovation: a Fireball can become a shotgun nova, a single huge meteor, or a DoT spreader depending on points spent |
| Dual-class or mastery hybrid system | Pick two class archetypes that combine (like Grim Dawn/Titan Quest); creates exponential build variety from fewer base classes | HIGH | 3 base classes = 6 hybrid combinations; dramatically increases replayability without needing 10+ classes |
| Loot filter system | Let players define rules for what drops to highlight/hide; essential for endgame when hundreds of items drop per run | MEDIUM | Path of Exile proved this is beloved; can start simple (show/hide by rarity) and grow |
| Meaningful set items and unique items | Named items with lore and build-defining properties, not just stat sticks | MEDIUM | Set bonuses that synergize (2-piece, 3-piece, full set); uniques that enable otherwise impossible builds |
| Socketing system (gems/runes) | Items with sockets that accept modular components; adds customization layer on top of random affixes | MEDIUM | D2 runes/gems model; socket count as additional item property; runewords as discovery content |
| Endgame scaling system (map device / rift / monolith) | Post-campaign content that scales infinitely with rewards to match | HIGH | Last Epoch Monolith, PoE Maps, D3 Rifts -- all variants of "harder content = better drops"; essential for retention |
| Dynamic difficulty / monster scaling | Content that matches or challenges current power level so the game never becomes trivially easy | MEDIUM | Area-level scaling, optional difficulty modifiers, or PoE-style map mods |
| Stash with tabs/categories | Shared stash across characters with organizational tools | LOW | Quality of life that becomes essential; tab labels, search, sorting |
| Seasonal / league mechanics | Fresh-start cycles with new modifiers to the core game | HIGH | Extremely high retention driver but massive ongoing development cost; defer to post-v1 |

### Anti-Features (Commonly Requested, Often Problematic)

Features that seem good but create real problems, especially for a vertical slice indie project.

| Feature | Why Requested | Why Problematic | Alternative |
|---------|---------------|-----------------|-------------|
| Real-money auction house | Monetization; players want to trade valuable finds | Destroyed Diablo 3's loot motivation; if you can buy power, finding loot loses meaning | Keep loot bound to the player experience; no trading in v1 |
| Always-online requirement | Anti-cheat, cloud saves, metrics | Single-player game that requires internet alienates players; adds server infrastructure cost | Offline-first with optional cloud save sync later |
| Inventory Tetris (variable item sizes) | Nostalgia for D2's grid management | Tedious busywork that interrupts the core loop; modern players find it annoying, not strategic | Uniform 1x1 item slots or modest 1x1/1x2/2x2 sizing; keep it simple |
| Massive open world | "Bigger is better" assumption | ARPGs thrive on density and pacing, not wandering empty landscapes; open worlds dilute the loot-per-minute ratio | Tight, dense dungeon floors with high monster density; hub-and-spoke world design |
| Full voice acting for all NPCs | Production value expectations from AAA | Extremely expensive; delays content iteration; indie budget cannot support this | Text dialogue with key moments having voice; narrator voice for atmosphere |
| PvP combat | Competitive players request it | Balancing PvP destroys PvE build diversity; every ARPG that adds PvP ends up nerfing fun PvE builds | Focus entirely on PvE; if PvP is added later, use separate balance rules |
| Complex crafting system at launch | Depth expectations from PoE players | Crafting competes with the drop-based loot excitement; if you can craft perfect items, drops lose value | Simple crafting (reroll one affix, add a socket) that complements drops, not replaces them |
| Permadeath / hardcore as default | Hardcore players are vocal | Alienates 90%+ of players; one lag spike = hours lost; makes players play too cautiously | Optional hardcore mode as a separate character flag; softcore by default |
| Procedural story / quests | "Infinite content" appeal | Generated quests feel soulless ("kill 10 rats in cave #47"); undermines any narrative quality | Handcrafted story beats at key progression points; let dungeon generation handle replayability |
| Too many classes at launch | Variety expectations | Each class needs unique skills, animations, balance, items; 5+ classes at launch means none feel polished | Ship 1 polished class; design 2-3 total; add classes post-launch when the system is proven |

## Feature Dependencies

```
[Random Affix System]
    +--requires--> [Item Rarity Tiers]
    +--requires--> [Loot Table System]
    +--requires--> [Equipment Slots / Paper-Doll]
                       +--requires--> [Inventory Grid]
                       +--requires--> [Item Comparison Tooltips]

[Skill Tree / Build System]
    +--requires--> [Character Classes]
    +--requires--> [XP / Leveling System]
    +--requires--> [Stat Allocation]

[Dungeon Generation]
    +--requires--> [Tileset / Art Assets]
    +--requires--> [Monster Spawning System]
                       +--requires--> [Enemy AI / Behavior Trees]
                       +--requires--> [Loot Table System]

[Boss Encounters]
    +--requires--> [Enemy AI / Behavior Trees]
    +--requires--> [Arena / Level Design]
    +--requires--> [Unique Loot Tables]

[Champion/Elite Monsters]
    +--requires--> [Monster Affix System]
    +--requires--> [Base Enemy Types]

[Combat System]
    +--requires--> [Click-to-Move / Pathfinding]
    +--requires--> [Skill Hotbar]
    +--requires--> [Hit Feedback / Juice]
    +--requires--> [Health/Mana Resource System]

[Endgame Scaling] --requires--> [Dungeon Generation] + [Difficulty System] + [Full Loot System]

[Set Items / Uniques] --requires--> [Random Affix System] + [Loot Tables]

[Socketing System] --enhances--> [Random Affix System]

[Loot Filter] --enhances--> [Loot Drop System]

[Skill Specialization Trees] --enhances--> [Skill Tree / Build System]

[Dual-Class System] --conflicts--> [Many Base Classes]
    (Choose: few classes with hybrid combinations OR many standalone classes; not both)
```

### Dependency Notes

- **Random Affix System requires Loot Tables and Rarity Tiers:** Affixes roll based on item level and rarity tier; the loot table determines what base items drop and the affix system modifies them. These three systems must be designed together.
- **Skill Tree requires Classes and Leveling:** You cannot build skill progression without knowing class identity and the XP curve that gates unlocks.
- **Boss Encounters require functional Enemy AI:** Boss mechanics layer on top of base AI behaviors; build the AI framework first, bosses second.
- **Endgame Scaling requires nearly everything else:** This is a capstone system that remixes all other systems at higher difficulty. It comes last.
- **Dual-Class System conflicts with Many Base Classes:** Grim Dawn proves 6 classes with 15 hybrid combos beats 15 standalone classes. If you go hybrid, keep base classes to 3-4 maximum.
- **Loot Filter enhances Loot Drops:** Not needed until drop volume overwhelms the player, which happens in endgame. Low priority for v1 vertical slice.

## MVP Definition

### Launch With (v1 Vertical Slice)

Minimum viable product -- enough to experience the complete core loop once.

- [ ] Click-to-move pathfinding with smooth character movement
- [ ] 1 playable class (melee warrior recommended -- most intuitive) with 5-6 active skills
- [ ] Skill hotbar with keybind support (4-6 slots)
- [ ] Basic skill tree with meaningful branching (15-20 nodes)
- [ ] XP leveling to ~level 30 cap
- [ ] Stat allocation per level (Str/Dex/Int/Vit)
- [ ] Item rarity tiers (Normal/Magic/Rare/Unique)
- [ ] Random affix system with 30+ affix types
- [ ] Equipment slots (weapon, offhand, helm, chest, gloves, boots, belt, amulet, 2 rings)
- [ ] Inventory grid with drag-and-drop
- [ ] Item comparison tooltips
- [ ] Health/mana globes with potion system
- [ ] 3-5 procedurally generated dungeon floors across 2 tilesets
- [ ] 4-6 base enemy types with distinct behaviors
- [ ] Champion/elite monster variants with 1-2 affixes
- [ ] 1 boss encounter with multi-phase mechanics
- [ ] Town hub with vendor, stash, and waypoint
- [ ] Minimap with fog of war
- [ ] Hit feedback (screen shake, flash, particles, sound)
- [ ] Destructible objects (barrels, urns, crates)
- [ ] Gold economy with buy/sell

### Add After Validation (v1.x)

Features to add once the core loop is proven fun.

- [ ] 2nd and 3rd character classes (ranged archer, spellcaster) -- add when class framework is stable
- [ ] Skill specialization trees per skill -- add when base skill system is validated
- [ ] Set items with set bonuses -- add when base unique items exist
- [ ] Socketing system (gems/runes) -- add when affix system is mature
- [ ] Loot filter (show/hide by rarity/type) -- add when drop volume increases
- [ ] 2-3 additional dungeon tilesets -- add to combat content fatigue
- [ ] Additional boss encounters (2-3 more) -- add with new tilesets
- [ ] Stash tabs with search/sort -- add when players accumulate gear
- [ ] Optional hardcore mode -- add as character creation flag

### Future Consideration (v2+)

Features to defer until the product has proven itself.

- [ ] Dual-class / mastery hybrid system -- requires all base classes to be done first; huge balance effort
- [ ] Endgame scaling system (monolith/rift equivalent) -- requires complete content pipeline
- [ ] Multiplayer co-op -- architecture should allow it, but implementation is a separate major effort
- [ ] Seasonal/league mechanics -- requires active player base and content cadence
- [ ] Advanced crafting (rerolling, slamming affixes) -- only when drop-based loot is satisfying on its own
- [ ] Runewords / discovery-based recipes -- requires deep item system maturity
- [ ] Controller/gamepad support -- quality of life for couch play

## Feature Prioritization Matrix

| Feature | User Value | Implementation Cost | Priority |
|---------|------------|---------------------|----------|
| Click-to-move + pathfinding | HIGH | MEDIUM | P1 |
| Combat feel (hit feedback, juice) | HIGH | MEDIUM | P1 |
| Random affix item system | HIGH | HIGH | P1 |
| Item rarity tiers | HIGH | MEDIUM | P1 |
| Equipment slots + paper-doll | HIGH | MEDIUM | P1 |
| Skill hotbar + 5-6 skills | HIGH | MEDIUM | P1 |
| Skill tree (basic) | HIGH | HIGH | P1 |
| XP / leveling system | HIGH | LOW | P1 |
| Procedural dungeon generation | HIGH | HIGH | P1 |
| Enemy types (4-6 base) | HIGH | HIGH | P1 |
| 1 Boss encounter | HIGH | HIGH | P1 |
| Health/mana globes + potions | HIGH | LOW | P1 |
| Inventory grid + tooltips | HIGH | MEDIUM | P1 |
| Town hub + vendor + stash | MEDIUM | MEDIUM | P1 |
| Minimap | MEDIUM | MEDIUM | P1 |
| Stat allocation | MEDIUM | LOW | P1 |
| Champion/elite monsters | MEDIUM | MEDIUM | P1 |
| Gold + economy | MEDIUM | LOW | P1 |
| Destructible objects | LOW | LOW | P1 |
| Unique/named items | MEDIUM | MEDIUM | P2 |
| Set items + set bonuses | MEDIUM | MEDIUM | P2 |
| 2nd character class | HIGH | HIGH | P2 |
| 3rd character class | MEDIUM | HIGH | P2 |
| Skill specialization trees | HIGH | HIGH | P2 |
| Socketing system | MEDIUM | MEDIUM | P2 |
| Loot filter | MEDIUM | MEDIUM | P2 |
| Additional tilesets | MEDIUM | MEDIUM | P2 |
| Stash tabs + organization | LOW | LOW | P2 |
| Dual-class system | HIGH | HIGH | P3 |
| Endgame scaling (monolith/rift) | HIGH | HIGH | P3 |
| Multiplayer co-op | HIGH | HIGH | P3 |
| Seasonal mechanics | MEDIUM | HIGH | P3 |
| Advanced crafting | MEDIUM | HIGH | P3 |

**Priority key:**
- P1: Must have for vertical slice launch
- P2: Should have, add after core loop is validated
- P3: Nice to have, future consideration

## Competitor Feature Analysis

| Feature | Diablo 2 (2000) | Diablo 4 (2023) | Path of Exile 2 (2025) | Last Epoch (2024) | Our Approach |
|---------|------------------|------------------|------------------------|-------------------|--------------|
| Classes at launch | 5 (7 with expansion) | 5 | 6 | 5 (15 masteries) | 1 at v1; 3 planned; hybrid system at v2+ |
| Skill system | Skill trees per class | Skill ranks + enchantments | Gems link to gear sockets | Skill specialization trees | Basic skill tree v1; specialization trees v1.x |
| Item rarity | Normal/Magic/Rare/Unique/Set | Normal/Magic/Rare/Legendary/Unique | Normal/Magic/Rare/Unique | Normal/Magic/Rare/Unique/Set/Legendary | Normal/Magic/Rare/Unique; add Set in v1.x |
| Affix depth | Deep; hundreds of affixes | Simplified; fewer meaningful mods | Deep; gem-socket driven | Moderate; tag-based interactions | Deep (D2-inspired); affixes that change gameplay |
| Crafting | Horadric Cube recipes | Enchanting, tempering, masterworking | Orb-based modification | Forging, shattering, rune of removal | Minimal at v1; complement drops, not replace them |
| Endgame | Baal runs, ubers, cow level | Helltides, Nightmare Dungeons, Pits | Maps system | Monolith of Fate | Defer to v2; v1 is a vertical slice |
| Dungeon generation | Procedural per act | Mix of procedural + handcrafted | Procedural | Procedural + handcrafted | Fully procedural; room-and-corridor algorithm |
| Multiplayer | 8-player | 4-player co-op + shared world | 6-player party | 4-player co-op | Single-player v1; architecture for future multiplayer |

## Sources

- [Tribality - Top ARPGs in 2026](https://www.tribality.com/articles/top-action-rpgs-arpgs-in-2026-the-best-isometric-loot-driven-games/)
- [Gamedeveloper - Defining Loot Tables in ARPG Game Design](https://www.gamedeveloper.com/design/defining-loot-tables-in-arpg-game-design)
- [Game Wisdom - Loot Tables Game Design](https://game-wisdom.com/critical/loot-tables-game-design)
- [BorisTheBrave - Dungeon Generation in Diablo 1](https://www.boristhebrave.com/2019/07/14/dungeon-generation-in-diablo-1/)
- [GameDev.net - Designing a Good Feel ARPG Melee Combat System](https://www.gamedev.net/forums/topic/661629-designing-a-good-feel-arpg-melee-combat-system/)
- [Level Design Book - Enemy Design](https://book.leveldesignbook.com/process/combat/enemy)
- [Gamedeveloper - Designing Enemies With Distinct Functions](https://www.gamedeveloper.com/design/designing-enemies-with-distinct-functions)
- [Goonhammer - Last Epoch Skill System Analysis](https://www.goonhammer.com/the-last-epoch-an-arpg-that-cares-how-skilled-you-are/)
- [PC Gamer - Last Epoch vs Diablo 4 vs Path of Exile](https://www.pcgamer.com/last-epoch-is-everything-i-wished-diablo-4-was-and-the-first-arpg-to-drag-me-away-from-path-of-exile-in-over-a-decade/)
- [Maxroll.gg - Last Epoch Passives and Skills Overview](https://maxroll.gg/last-epoch/resources/passives-and-skills)
- [Medium - Diablo Inventory UI Fan Redesign](https://medium.com/@superscott597/diablo-inventory-ui-fan-redesign-figma-ue4-part-i-ae967d6c4917)
- [Path of Exile Forum - ARPG Loot System Innovation](https://www.pathofexile.com/forum/view-thread/2892904)

---
*Feature research for: Diablo-like ARPG / Isometric Hack-and-Slash Loot Game*
*Researched: 2026-03-15*
