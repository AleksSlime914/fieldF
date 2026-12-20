# FieldF

A first-person atmospheric exploration prototype built with Godot 4 and GDScript.

## Current prototype

- First-person camera and CharacterBody3D movement.
- Desktop WASD controls and mouse look.
- Mobile multitouch: left half starts movement from the initial touch point; right half controls camera look.
- Minimal movement indicator: a thin line from touch origin to finger, hidden on release.
- Fast acceleration toward a 7.5 m/s top speed.
- Procedurally-instanced grass and a muted overcast atmosphere.

## Open in Godot

1. Install Godot 4.3 or newer.
2. Import this repository by opening `project.godot`.
3. Run the project (F6/F5).

Desktop movement uses the arrow/WASD action names; configure the input actions in Project Settings if needed. The next revision will add the default input map and refine desktop testing controls.

## Android

The project is intended for Android phones. Set the Android export template and SDK/JDK paths in Godot Editor before exporting. Use the Mobile renderer on Android; the current project keeps the Compatibility renderer as a safe fallback while the visual baseline is developed.

## Visual direction

A large, quiet field under a heavy grey sky. The first pass establishes the mood and dense grass silhouette; later passes will improve blade geometry, terrain variation, wind response, cloud detail, and distance management.
