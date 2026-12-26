# BEN 10 ORIGINALS

Unofficial, non-commercial 2D action-platformer fan-game concept based on the classic Ben 10 era. Built with Godot 4.3, targeting Android first.

## Project contents
- `project.godot` — Godot project settings.
- `main.tscn` — game scene.
- `scripts/player.gd` — player movement, jump and character drawing.
- `scripts/game.gd` — campaign, combat loop, enemy behaviour, HUD, touch input and save/continue.
- `GAME_DESIGN_DOCUMENT.md` — campaign, mechanics, roster and encounter design.
- `export_presets.cfg` — Android export preset.
- `.github/workflows/android.yml` — automated Android build workflow.

## Campaign concept
17 stages from Bellwood Forest through Vilgax's invasion and the Future Collision arc with Ben 10,000.

## Development status
A playable prototype pass is in progress. The current build has basic movement, jump, melee attack, Omnitrix transformation timer, alien cycling, enemy waves, simple enemy chase and contact damage, score, campaign progression, save/continue, a parallax-style backdrop and touch controls. Character and enemy visuals remain code-drawn placeholders. Distinct alien powers, authored platform layouts, unique boss AI, sprite animations, polished sound and real-device testing are not complete.

## Build
Open in Godot 4.3. Configure the Android SDK and export templates, then export the Android preset in `export_presets.cfg`.

This is an unofficial fan-made concept, not affiliated with or endorsed by the Ben 10 rights holders. Use original, licensed or appropriately permitted assets only.
