# Asset sources and integration plan

## First rigged character candidate
**Vinish.Dev — Rigged GLB Mannequins (CC BY 4.0)**
- Two humanoid characters, male and female.
- 65-bone Mixamo-compatible skeleton with finger bones.
- 36 embedded animations, including combat clips.
- GLB format; about 3 MB per character.
- License: CC BY 4.0. Credit the creator in the game's credits.

Source: https://vinish.dev/free-3d-models/character-animations

## Alternative
**Vuena — Free Low-Poly Characters (CC0)**
- 8 characters, shared Mixamo-compatible skeleton.
- GLB and FBX, 10 animations per character.
- CC0 public-domain license.
- Stylized/blocky look; useful for a lightweight prototype, not a realistic MMA final look.

Source: https://github.com/Vuena/free-low-poly-characters-cc0

## Import instructions
When the GLB files are obtained, place them in:
- `assets/fighters/fighter_blue.glb`
- `assets/fighters/fighter_red.glb`

Then import the project in Godot 4. Godot will create the imported scene and expose its embedded animations. We must inspect the actual node tree and animation names before wiring them to the combat state machine.

## Important
The current fighters are procedural placeholder meshes. No third-party model has been copied into this repository yet. The Vinish model is the stronger next candidate because it has finger bones and a broad animation set. Its CC BY 4.0 attribution must be preserved in the game's credits.
