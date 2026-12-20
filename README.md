# Marrowwake

A first-person roguelite for Godot 4.8. Open `project.godot`, press **F5**, choose **New run**, select a vessel and press **Descend**. The project generates its 3D models, animation and effects in GDScript.

![Main menu](title.png)

## The descent

Each run has three depths with 14 connected rooms apiece. Clear the two red boss rooms on each map. After the second seal, stand in the central rift in a boss room and press **E** to descend. The Living Core requires the Harrow's seal before the final fight.

| Depth | Guardians |
| --- | --- |
| The Ossuary | The Butcher and Iron Headsman |
| Cinderfall | Iron Headsman and The Harrow |
| The Living Core | The Harrow and The Last Pulse |

![Cinderfall](depth2.png)

| Input | Action |
| --- | --- |
| WASD and mouse | Move and aim |
| Left mouse button | Hold to fire |
| Space while moving | Dash |
| E | Pick up blood or a key, take a relic, pay an altar or descend |
| M | Toggle the full map and pause combat |
| Esc | Close map or open pause menu |
| R after death or victory | Restart with the same vessel |

## Vessels

| Vessel | Hearts | Trait | Starting relic |
| --- | --- | --- | --- |
| Penitent | 12 | Steady fire | Thorn |
| Ravager | 8 | Fast movement and fire | Leech |
| Warden | 10 | Heavy shots | Frost |

## Exploring

![Depth map](map.png)

A cyan arrow marks your position and facing. Green rooms are clear, red crosses mark bosses, and gold diamonds mark unclaimed relics. You can leave a relic and come back. Loot only changes hands when you press **E**.

| Room | Exchange |
| --- | --- |
| M · Blood Market | 3 blood for a relic |
| S · Sacrifice | 2 hearts for a relic, leaving at least 1 heart |
| V · Locked Vault | 1 key for a relic |
| R · Rest Chamber | Recover up to 2 hearts on the first visit |

![Blood and key pickups](loot.png)

Split doubles shots, Thorn pierces, Brimstone burns nearby enemies, Bile poisons, Frost slows and amplifies follow-up hits, Echo repeats every third volley, Clot trades speed for damage, and Leech restores a heart every third kill. Each additional relic adds 12% of base damage. Duplicates count towards damage, with the unique effect applied once.

## Save and resume

One local checkpoint records the map, depth, inventory and health. Entering a room, clearing it and collecting loot after combat update the checkpoint. Saving during a fight resumes at room entry. Starting a new run overwrites the checkpoint. Death or victory ends that run. The old prototype's separate user directory is untouched.

## Development

Run from the project directory with Godot 4.8 on PATH.

- `godot --headless --script test_rooms.gd` checks 100 layouts, manual pickups, costs and persistence.
- `godot --headless --script test_menu.gd` checks vessel selection, pause and checkpoints.
- `godot --headless --script test_campaign.gd` simulates a seeded campaign in an imported project using a test save.
- `godot -- --demo` runs an autonomous live game without changing your save.
- `godot --script gallery.gd` regenerates example screenshots from in-engine scenes, including staged loot and boss views.
- `forest.tscn` is the earlier top-down prototype. Open that scene and press F6 to try it. The original exercise scene remains in `main.tscn`.

![The Living Core](depth3.png)
