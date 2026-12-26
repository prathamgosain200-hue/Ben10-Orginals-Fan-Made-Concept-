# BEN 10 ORIGINALS — Game Design Document

## Game identity
- Genre: 2D side-scrolling action platformer with light exploration and boss encounters.
- Platform target: Android first; keyboard support for desktop development.
- Visual target: original 16-bit handheld-inspired pixel art, readable silhouettes, limited palettes, parallax Bellwood environments and expressive animation.
- Tone: Ben 10 Classic adventure, comedy and sci-fi action.
- Fan project: unofficial, non-commercial and not affiliated with the rights holders. Final assets must be original, licensed or supplied with permission.

## Core gameplay loop
Explore a themed stage, fight three escalating enemy waves, learn the boss pattern, defeat the boss, earn score and unlock campaign progress. Each stage ends in a boss encounter. Combat should reward spacing, timing, alien selection and using each alien's distinct strength.

## Controls
Desktop: A/Left move left, D/Right move right, Space jump, J/Z attack, K/X transform, L/C cycle unlocked alien, Esc/P pause, Enter confirm or resume.
Android touch: bottom-left movement, bottom-centre-left jump, bottom-centre alien cycle, bottom-centre-right transform, bottom-right attack, top-right pause.

## Omnitrix rules
- Transformation duration target: 12 minutes (720 seconds).
- When the timer expires, Ben returns to human form.
- Recharge target: 7.5 seconds.
- No automatic re-transformation after recharge.
- HUD displays selected alien, active/recharge state and remaining time.
- Unlocks are campaign rewards; selecting an alien never bypasses its unlock.

## Alien roster and intended combat identities
| Alien | Gameplay identity |
|---|---|
| Heatblast | Heavy fire damage and ranged flame burst |
| Four Arms | High melee damage, slower movement, powerful ground impact |
| XLR8 | Fast movement and quick multi-hit dash |
| Diamondhead | Balanced fighter, crystal guard and ranged shard |
| Wildmutt | Fast close-range attacks and tracking |
| Grey Matter | Small hitbox and puzzle / switch interaction |
| Upgrade | Tech interaction and temporary machine takeover |
| Stinkfly | Aerial movement and ranged goo |
| Ripjaws | Strong underwater movement and bite attacks |
| Ghostfreak | Phase through selected barriers and ambush |
| Ditto | Clone-based pressure and switch puzzles |
| Way Big | Late-game heavy powerhouse, limited special segments |

## Campaign story
Ben, Gwen and Grandpa Max investigate strange disturbances around Bellwood. Dr. Animo's experiments are linked to alien technology appearing across the city. The trail leads through Hex and Charmcaster's magic, Kevin 11's power grab, the Null Void and the Forever Knights. Vilgax finally attacks Earth. An unstable time event sends Ben into the future, where he meets Ben 10,000. The two Bens combine their experience and alien powers to stop a joint Vilgax and Dr. Animo threat.

## Seventeen-stage campaign
1. **Bellwood Forest** — tutorial traversal; wild creatures; boss: Mutant Alpha.
2. **Bellwood Streets** — urban platforming and street gang waves; boss: Gang Leader.
3. **Abandoned Factory** — Animo's lab machines and mutant animals; boss: Dr. Animo.
4. **Bellwood Sewers** — pipes, water hazards and crawlers; boss: Sewer Brute.
5. **Downtown Bellwood** — rooftops and carnival disruption; boss: Zombozo.
6. **Abandoned Carnival** — moving platforms, traps and circus freaks; boss: Freak Leader.
7. **Old Castle** — enchanted armour and castle guards; boss: Hex.
8. **Castle Dungeon** — magic hazards and stone guardians; boss: Charmcaster.
9. **Desert Highway** — vehicle wrecks and long gaps; boss: SixSix.
10. **Alien Crash Site** — wreckage fields and combat drones; boss: Kraab.
11. **Secret Laboratory** — mutation chambers and unstable tech; boss: Kevin 11.
12. **Null Void** — alien terrain and phase hazards; boss: Null Void Warden.
13. **Forever Knights Base** — security gates, soldiers and turrets; boss: Knight Commander.
14. **Vilgax Spaceship** — ship corridors and alien soldiers; boss: Vilgax Champion.
15. **Final Showdown** — multi-phase Vilgax battle; campaign transition.
16. **Welcome to the Future** — future Bellwood, flying traffic, Plumber technology and alien invasion; reveal Ben 10,000.
17. **The Ultimate Team-Up** — young Ben and Ben 10,000 fight together against Vilgax and Dr. Animo.

## Encounter structure
Each mission uses three minion waves followed by a boss. Waves vary by stage and introduce one new enemy behaviour at a time. Bosses require distinct attack patterns, telegraphs, vulnerable windows and phase changes; they should not be simple high-HP minions.

## Boss behaviour targets
- Dr. Animo: mutant summon, leap / swipe, laboratory hazard; interrupt the machine to expose him.
- Zombozo: trick projectiles, short-range rush and decoy phase.
- Hex: ranged spell lanes, summoned enchanted armour and brief shield window.
- Charmcaster: magic portals, construct summons and teleport repositioning.
- SixSix: ranged pressure and close-range counter.
- Kraab: armoured advance, claw strike and exposed-core window.
- Kevin 11: changes attack style as he absorbs energy; punish recovery after heavy attacks.
- Null Void Warden: phase shift and arena hazard control.
- Forever Knight Commander: shield wall, charge and soldier reinforcements.
- Vilgax: multi-phase heavy strikes, energy blast and arena knockback.
- Final duo: Vilgax controls space while Animo deploys mutants; defeat Animo's support device before the final Vilgax phase.

## Save data
Persist current stage, unlocked stage, score, player health, player location, selected and unlocked aliens, transformation state and timer, current wave and enemy health. Validate saved values before applying them.

## Quality requirements
High-contrast mobile HUD, clear hit / damage / transformation / unlock feedback, pause on focus loss, readable boss telegraphs and safe restart after game over.

## Current implementation boundary
The repository contains a playable prototype pass with player movement, basic attack, transformation timer, alien cycling, campaign wave progression, simple enemy chase and contact damage, save/continue, a parallax-style environment and on-screen touch controls. Art is still code-drawn placeholder art. Distinct alien skills, authored stage geometry, animated sprite sheets, real boss pattern scripts, final audio and device QA remain unfinished. This document defines the intended complete game; it does not claim unfinished systems are already implemented.
