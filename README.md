# Marrowwake

![Marrowwake main menu with the Penitent](title.png)

**A first-person roguelite for Godot 4.8** · 9 depths · 9 playable vessels · 6 puzzle types

Descend from the Hollow House into a living brain and a hospital caught in a dream. Experiment with relics, find secret chambers and learn to dodge your own attacks.

**[The descent](#the-descent) · [Vessels and unlocks](#records-and-vessels) · [Puzzles](#exploring) · [Developer lab](#developer-lab)**

## Play

1. Import [project.godot](project.godot) in Godot 4.8 and press **F5**.
2. Choose **New run**, select a vessel and press **Descend**. Space, Enter or Esc skips a cutscene.
3. Move with **WASD**, aim with the mouse, fire with **LMB** and activate your skill with **RMB**. Press **E** to interact.

Use **F9** at the main menu to try any depth, creature, puzzle or relic combination without writing to your run or Records.

| The Cortex · Depth VIII | The Sleeping Ward · Depth IX |
| --- | --- |
| ![Fighting The Synapse in the Cortex](docs/screenshots/synapse.jpg) | ![Facing the Penitent in The Sleeping Ward](docs/screenshots/reflection.jpg) |
| The Synapse marks your recent positions. Keep moving. | Your double mirrors your movement and returns fire. |

## What's new

- **Wayfinder, Conduit and Lucid** each have a new skill and an unlock objective. The vessel screen tracks your progress.
- **Six new enemies** join the last two floors, from a shielded Glia to a Scanner that marks the ground before it strikes.
- **The Scales and The Vigil** turn an open chamber into a balance puzzle or a timed test of movement.
- **Seven angel gifts and five devil deals** change how you fire, defend yourself and recharge skills.

## Audio

Open **Settings** from the main menu or pause screen to set Master, Music and SFX. Adjust sensitivity, invert Y, field of view, head motion, crosshair size, shot and hit flashes, fullscreen, VSync and frame rate there too. **F8** mutes music or restores its previous level. Settings are stored separately from checkpoints in `user://audio.cfg` and `user://view.cfg`.

| Location | Music |
| --- | --- |
| Menu and results | Before the Wound |
| Hollow House | A Sea Without Light |
| Grayhold | Afterglass |
| The Ossuary | The Weight Below |
| Saltworks | Hollow Tide |
| Drowned Belfry | Where the Bells Sank |
| Cinderfall | Fall of Embers |
| The Living Core | Last Procession |
| The Cortex | Afterglass (reprise) |
| The Sleeping Ward | Where the Bells Sank (reprise) |
| Guardians | The Gnawing Crown |
| Angel Room | The Mercy of Glass |
| Devil Room | Debts in Iron |

An ascending chime announces an Angel Room. A descending impact announces a Devil Room. Each cue plays once on the SFX bus when the door appears. Entering the room changes the music. Leaving resumes the floor track.

The original arrangements use guitar hits from [MusicRadar SampleRadar](https://www.musicradar.com/news/guitars/sampleradar-400-free-heavy-metal-guitar-samples-228007) and acoustic drums from [Virtuosity Drums by Versilian Studios and Karoryfer Samples](https://github.com/backmeupplz/drumkit-kits#readme). Only the mixed music is included.

## The descent

Each run has nine depths, each with 14 connected rooms and one guardian. A secret room and a shrine can expand the map. Follow the skull to the boss. On the first eight floors, defeating the guardian opens a hatch in the center of the room. Step into the shaft to fall to the next floor. If you were already standing on the hatch, step off it first. The Last Pulse opens the way to The Cortex. Dodge the positions marked by The Synapse. The Sleeping Ward ends with a duel against a reflection of your chosen vessel. It mirrors movement and answers shots after a short delay.

Each floor starts in a safe room with open doors. By default, defeating one of the first eight guardians gives a 35% chance of an Angel Room, a 35% chance of a Devil Room and a 30% chance of neither. The result persists on return. Leave the shrine through the skull door to reach the hatch.

- Wings and halo mark the Angel Room. Press **E** near the altar. There are seven gifts. Dawn Lance adds a piercing shot every third volley. Grace Thread cuts a second off the skill cooldown on each kill. Ward Bell reflects incoming shots for one second after skill use. Glass Choir adds two crystal shots every fourth volley. Mercy Star clears hostile shots within five metres on landing. Vesper freezes hostile projectiles for one second after a kill. Seraph Feather blocks one hit. Its protection recharges on each new floor. A second feather refreshes protection and restores one missing heart.
- A horned mask marks the Devil Room. Ashen Horn costs two heart containers and adds 30% of base damage. Soul Tithe costs one container and restores one heart per copy every eight kills. Black Crown fires a ring when hit. Debt Chain adds up to 45% of base damage for held coins. Both cost one container. Hellmouth adds five embers every fourth volley for two containers. Two different deals appear, and all purchases leave at least one container.

Player shots are cyan or blue. Enemy shots are red or pink. Wick fires single embers, Shears charges after winding up, Nautilus alternates between two and four shots, and Corona releases a ring of ten.

| Depth | Guardian |
| --- | --- |
| Hollow House | The Dollmaker |
| Grayhold | Iron Headsman |
| The Ossuary | The Butcher |
| Saltworks | Salt Regent |
| Drowned Belfry | The Last Bell |
| Cinderfall | The Harrow |
| The Living Core | The Last Pulse |
| The Cortex | The Synapse |
| The Sleeping Ward | My Reflection |

In the Cortex, look for Axon volleys, Coil charges and spinning Glia shields. In the ward, Drip sways between paired shots, Scanner sweeps a red line across the floor and Orderly flanks you at close range.



| Input | Action |
| --- | --- |
| WASD and mouse | Move and aim |
| Left mouse button | Hold to fire |
| Right mouse button | Use vessel skill |
| I | Toggle detailed combat statistics |
| Tab | Open or close Records |
| F9 in the main menu | Open Developer lab |
| Space | Jump |
| E | Take or swap a card, rune or relic, or purchase an offer |
| F | Use the card or rune in your pocket |
| Q | Use the selected active relic |
| M | Toggle the full map and pause combat |
| Esc | Close map or open pause menu |
| R after death or victory | Restart with the same vessel |

## Curses and consumables

The first depth is safe from curses. Grayhold always has one, and later depths each have a 40% chance. A warning under the minimap gives you four seconds before activation. Black Mist reduces visibility and Lantern helps you see through it. Dislocation attempts to move you to an open spot every 15 seconds of combat. It pauses during time freezes and skips unsafe destinations.

Each newly generated floor has a consumable in the entrance and two more in rooms you can clear. Cards and runes share one pocket. Swapping leaves the previous item in the same spot. An unusable item stays in your pocket.

| Item | Effect |
| --- | --- |
| The Chalice | Recover two hearts |
| The Bastion | Resist damage for five seconds |
| The Locksmith | Gain two keys |
| Stillness | Freeze enemies and hostile shots for five seconds |
| Absolution | Lift the current curse |
| Reversal | Turn hostile projectiles back on nearby foes |

## Records and vessels

![Choose a vessel and see unlock progress](docs/screenshots/vessels.jpg)

Open **Records** from the main menu, pause screen or results. **Tab** also works during a run. Click a section or use **1–4** or **Q / E**. Hover over the grid or navigate with the arrow keys. Statistics and Achievements track the whole career. Items includes relics, cards and runes. Bestiary reveals an enemy on contact with its room and counts kills by species.

The game retains existing totals, achievements and discoveries in `user://marrowwake-records.cfg`. On the first write it backs up an existing file with the suffix `.bak`. Earlier versions stored only the total kill count. Individual species counts and damage tracking start with this update. Milestones unlock choices. Every new run starts with the selected vessel's base values.

| Vessel | Hearts | Starting relic | Right mouse skill | Unlock |
| --- | --- | --- | --- | --- |
| Penitent | 10 | Thorn | Penance pierces a line of enemies | Available |
| Ravager | 7 | Leech | Frenzy fires seven shots in a fan | Available |
| Warden | 9 | Frost | Reprisal reflects incoming shots for 2 seconds | Available |
| Cantor | 8 | Echo | Still Song freezes the fight for 2 seconds | Defeat a guardian |
| Veil | 7 | Ricochet | Mist Step dashes in your movement direction | Reveal a secret room |
| Falconer | 8 | Red Lens | Hunt launches three seeking darts | Reach depth 3 |
| Wayfinder | 8 | Lodestone | True North fires eight piercing needles in a circle | Solve The Scales and The Vigil across runs |
| Conduit | 7 | Chain | Discharge damages and slows nearby enemies | Defeat The Synapse |
| Lucid | 9 | Pulse Pearl | Awaken turns up to eight incoming shots into homing stars | Defeat My Reflection |

**Mirror Seed** unlocks at 10 discovered items and returns shots from walls at reduced damage. Ricochet bounces first. **Forked Tongue** unlocks after 12 cleared rooms. With Chain its two smaller darts steer towards other targets. **Grave Compass** unlocks at 15 encountered species and redirects a wall bounce into the nearest exposed enemy. Unlocked relics enter the pool on newly generated floors.

## Exploring

Both maps reveal visited rooms and their immediate neighbors. Gold outlines mark unexplored rooms, padlocks mark doors that need a key. Discovered rooms keep their proportions and door symbols. Each descent shows your next stop on a nine-depth route and starts a fresh map. A cyan arrow marks your position and facing. Green rooms are clear. Walk over coins, keys and hearts to collect them. A heart stays on the floor while you are at full health.

The shop, treasury and boss each have one ordinary entrance. Walking up to a locked shop or treasury spends one key on the first visit. The route to the boss is always accessible without spending keys.

After clearing a room, look for a mint-green crack in the masonry. Shoot it to reveal a hidden chamber with a key, coins and Fossil Moon. Every fifth volley orbits you before flying out. Subsequent secret rooms offer a heart in place of another moon.

Gold Rooms cycle through an open treasury, a raised pressure plate and twin plates guarded by spikes. Land on the amber plates to unlock the pedestal.

Five combat layouts mix raised platforms, pits, spikes and boulders. Shoot a boulder twice to break it. Jump over spikes and pits. Falling into a pit returns you to the entrance. Neighbouring pits share an opening. Shots from either side hit solid cover and can pass above it. A cannonball breaks a boulder in one hit.

| The Vigil | Crossfire |
| --- | --- |
| ![Jump the sweeping beam](docs/screenshots/vigil.jpg) | ![Paired targets across a trench](docs/screenshots/crossfire.jpg) |

Each floor has a movement puzzle and a shooting puzzle. Green marks a completed step. Solving the room covers its pits and retracts the spikes. Untimed puzzles remember progress when you resume. Timed attempts restart on reload.

| Room | Objective |
| --- | --- |
| The Cipher | Step on seals 1–4 in order. A wrong seal resets the sequence. |
| Hourglass | Touch all four seals in any order within 8.5 seconds of the first. Watch the alternating spikes. |
| The Watch | Stand in the central ring. Shoot the four glowing eyes in order within nine seconds of the first hit. |
| Crossfire | Stand on a numbered seal and hit the eye with the same number across the trench. |
| The Scales | Step onto weighted seals to reach the target. Step off and back on to remove a weight. |
| The Vigil | Hold each seal for 0.85 seconds. Jump the rotating red beam between charges. |

Completed seals and selected weights persist on reload. Prior maze completions still count toward Wayfinder.

Single relics appear on the central altar. In the purple Locked Vault a hanging key marks the altar.

| Room | Exchange |
| --- | --- |
| Crown · Gold Room | 1 key to enter, one free relic inside |
| Coin · Shop | 1 key to enter. Three offers for 3, 5 and 7 coins. Chalice reduces each price by 2. |
| Drop · Sacrifice | Permanently lose 2 heart containers for the run, keeping at least one |
| Lock · Locked Vault | 1 key for a relic |
| Heart · Rest Chamber | Recover up to 2 hearts on the first visit |

## Passive relics

| Relic | Effect during this run |
| --- | --- |
| Second Heart | Gain three full heart containers |
| Vital Sight | Show health bars above visible enemies |
| Mouse Tail | Shrink by 22%, lowering the camera and reducing the hitbox |
| Titan Root | Grow by 22% and gain 30% of base damage |
| Wind Spur | Move 18% faster |
| Ratchet | Fire 30% faster |
| Red Oath | Gain 35% of base damage |
| Halo Shard | Raise the Angel Room chance to 60% |
| Black Seal | Raise the Devil Room chance to 60% |
| Ember Veil | Burn nearby enemies twice per second within 3.5 metres |
| Pulse Pearl | Shots expand and contract, hitting harder when larger |
| Siege Core | Fire explosive rounds with six times the damage and five times the reload time |

Halo Shard and Black Seal cancel each other. Mouse Tail and Titan Root cancel the size change while retaining the damage bonus.

## Active relics

The middle stall carries an active relic while one remains available. You can carry one active relic. Taking another leaves your previous one on that pedestal with its remaining cooldown. Swapping back is free. Winning fights recharges your equipped relic.

| Relic | Effect | Fights to recharge |
| --- | --- | --- |
| Sun Dial | Freeze enemies and their shots for four seconds | 2 |
| Storm Bell | Clear hostile shots and damage exposed enemies | 2 |
| Mercy Urn | Restore two hearts | 3 |

Mint grants two coins on activation. Aftershock adds a blast around you. Rose Quartz doubles healing from dropped hearts. Reservoir doubles the value of dropped coins.

## Save and resume

One local checkpoint records the map, depth, inventory and health. Entering a room, clearing it and collecting loot after combat update the checkpoint. Saving during a fight resumes at room entry. Starting a new run overwrites the checkpoint. Death or victory ends that run. The old prototype's separate user directory is untouched.

## Developer lab

Press **F9** at the main menu. Pick any depth and vessel, then choose a whole floor, a puzzle, the Locked Vault with a free key or a single enemy. Tick any combination of passive relics and one active relic. Every test includes the vessel's starting relic. Hover for descriptions. Lab progress stays in memory. Use **Esc** to return to the lab or main menu.

## Development

- Run `godot --headless --script test_dream.gd` to verify puzzle saves, character unlocks, guardians, enemies and deals.
- Use `godot --script test_duels.gd -- --dream` for the last two boss fights with normal damage.

Run from the project directory with Godot 4.8 on PATH.

- `godot --headless --script test_records.gd` checks migration, secrets, plates, unlocks, results and save isolation. Add `-- --capture` with a graphical renderer for screenshots in `.godot/`.
- `godot --headless --script test_circuits.gd` checks merged pits, puzzle resets, six routes, vault placement, relics and cover.
- `godot --headless --script test_synergies.gd` checks angel gifts and projectile interactions.
- `godot --resolution 1280x720 --disable-vsync --script test_duels.gd` measures rendered combat with scripted controls, normal damage, native physics and no added protection. It logs fight duration, remaining health, damage, average FPS, frame time at the 95th percentile and peak draw calls. Append `-- --relics` for three fights using the new relics. Run on an idle system for comparable measurements.
- `godot --script bake_catalog.gd` regenerates the icon sheet from the models when the catalog changes. Reimport it before testing.
- `godot --headless --script test_rooms.gd` checks 100 layouts, automatic pickups, costs and persistence.
- `godot --headless --script test_combat.gd` checks enemy attacks, projectile meshes, clear lanes and damage scaling.
- `godot --headless --script test_trials.gd` checks door locks, breakable rocks, traps, platform jumps and pressure plates.
- `godot --headless --script test_ascent.gd` checks the boss, hatch, Angel Room, ward and descent.
- `godot --headless --script test_entry.gd` checks entry clearance from all four directions on nine floors.
- `godot --headless --script test_menu.gd` checks vessel selection, pause and checkpoints.
- `godot --headless --script test_campaign.gd` simulates a seeded campaign in an imported project using a test save.
- `godot -- --demo` runs an autonomous live game without changing your save.
- `godot --script gallery.gd` regenerates in-game screenshots. Append `-- --readme` for the title and README gallery.
- `forest.tscn` is the earlier top-down prototype. Open that scene and press F6 to try it. The original exercise scene remains in `main.tscn`.
