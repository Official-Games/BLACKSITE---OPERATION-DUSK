# BLACKSITE: OPERATION DUSK

Offline-first Godot 4 FPS prototype.

## Requirements
- Godot Engine **4.4.x** (standard build).
- No runtime internet connection or external asset downloads are required.

## Run
1. Open Godot Project Manager.
2. Import `project.godot` from this folder.
3. Open the project and press **F6/F5** (or click Run Project).

## Controls
- `W A S D`: move
- `Mouse`: look
- `Left click`: fire
- `R`: reload
- `Space`: jump
- `Shift`: sprint
- `Esc`: release mouse; click the game to recapture it

## Current build scope
This is a playable **foundation prototype**, not a finished AAA game. It includes a generated night compound, first-person movement, hitscan shooting, ammunition/reload, simple hostile AI, damage, and a basic HUD. All geometry is generated locally by Godot; there are no remote assets or runtime network dependencies.

## Android
Android export requires Godot 4.4 export templates and the Android SDK/JDK configured in Godot Editor > Editor Settings > Export. The current prototype's controls are keyboard/mouse; touch controls and device-performance tuning are the next development milestone. Do not publish this prototype as a finished mobile game yet.

## Assets and licensing
No third-party game assets are bundled. The prototype uses original procedural primitive geometry and Godot's built-in resources. Godot is MIT-licensed; see https://godotengine.org/license.
