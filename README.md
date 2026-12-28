# Marrowwake

![Marrowwake main menu with the Penitent](title.png)

**A first-person roguelite for Godot 4.8** · 10 depths · 9 playable vessels · 102 relics · 18 pocket items · 6 puzzle types

Descend from the Hollow House into a living brain and a hospital caught in a dream. Experiment with relics, find secret chambers and learn to dodge your own attacks. Survive the duel in the ward to take flight above the clouds.

**[Soundtrack](#soundtrack) · [The descent](#the-descent) · [Vessels and unlocks](#records-and-vessels) · [Puzzles](#exploring) · [Developer lab](#developer-lab)**

![The Last Custodian rises over a city suspended under an eclipse](docs/screenshots/sky.jpg)

## Play

1. Import [project.godot](project.godot) in Godot 4.8 and press **F5**.
2. Choose **New run**, select a vessel and press **Descend**. Space, Enter or Esc skips a cutscene.
3. Move with **WASD**, aim with the mouse, fire with **LMB** and activate your skill with **RMB**. Press **E** to interact.

Use **F9** at the main menu to try any depth, creature, puzzle or relic combination without writing to your run or Records.

| The Cortex · Depth VIII | The Sleeping Ward · Depth IX |
| --- | --- |
| ![Fighting The Synapse in the Cortex](docs/screenshots/synapse.jpg) | ![Facing the Penitent in The Sleeping Ward](docs/screenshots/reflection.jpg) |
| The Synapse marks your recent positions. Keep moving. | Your double mirrors your movement and returns fire. |

## The Open Sky · Depth X

![Banking away from a shockwave during the second phase](docs/screenshots/custodian.jpg)

Aim for the glowing eye of **The Last Custodian**. The first volley leads your movement. Change direction after the feathers light up. Rings spread at the altitude you held when the warning appeared. Climb or dive to clear them. When the thin ray locks on, bank to either side.

At 68% health the guardian drops below the floating wards and the eclipse turns violet. At 33% it climbs into the sunrise and attacks more frequently. Each change of phase restores one charge toward your active relic. A marker points back to the eye if you lose sight of it. The ending and victory record follow the final encounter.

| Flight controls | Action |
| --- | --- |
| WASD and mouse | Fly, strafe and aim |
| Space / Ctrl | Rise / dive |
| Shift | Boost |
| B | Launch a bomb toward the crosshair |

## What's new

| Split River · Hollow House | The Anvil · Grayhold |
| --- | --- |
| ![Two trenches and a bridge in the house](docs/screenshots/river.jpg) | ![A narrow entry into a four-winged arena](docs/screenshots/gate.jpg) |
| Hold the bridge or flank along the walls. | Break a sightline through the ore or draw the pack into a side bay. |

A crystal floats above your mechanical glove. It changes colour with your vessel, and up to five floating fragments show the relics you have collected. Rooms now have shafts of window light, pools of torchlight and contact shadows. Fractured ore reveals a glowing core.

| Library | Shop |
| --- | --- |
| ![Two books in the Library](docs/screenshots/library.jpg) | ![Discounted relics at the market](docs/screenshots/shop.jpg) |
| Spend one key at the door and choose one of two books. Try Hunter Folio to lance every exposed enemy. | Spend coins on a relic, buy a spare bomb or pay to change the stock. |

- **30 more relics** include four active books and five bomb upgrades. Combine Prism Shell, Spring Nail and Briar Hook to bank a shot twice and release two piercing shards on the first rebound.
- **Nine tarot cards and nine runes** share one pocket. Try The Moon to reach a cracked wall with a bomb, or save Etching until you have two keys and two bombs.
- **Room rewards** appear after victory. Marked enemies can carry a bonus pickup. Press **B** to plant a bomb and **E** to open a chest.
- **Wayfinder, Conduit and Lucid** each have a new skill and an unlock objective. The vessel screen tracks your progress.
- **Six new enemies** join the Cortex and the Sleeping Ward, from a shielded Glia to a Scanner that marks the ground before it strikes.
- **The Scales and The Vigil** turn an open chamber into a balance puzzle or a timed test of movement.
- **Seven angel gifts and five devil deals** change how you fire, defend yourself and recharge skills.

## Settings and audio

Open **Settings** from the main menu or pause screen to set Master, Music and SFX. Adjust sensitivity, invert Y, field of view, head motion, crosshair size, shot and hit flashes, fullscreen, VSync and frame rate there too. Lower **3D scale** to render the world at 85%, 70% or 55% while keeping the interface at full resolution. **F8** mutes music or restores its previous level. Settings are stored separately from checkpoints in `user://audio.cfg` and `user://view.cfg`.

### Soundtrack

![Soundtrack player with the Angel Room intro selected](docs/screenshots/soundtrack.jpg)

Open **Soundtrack** beside Developer lab on the main menu to listen without starting a run. Use **1 / 2** for the two lists, **Left / Right** to skip, **Space** to pause and **Esc** to return. Click the timeline to seek. On **Rooms and bosses**, press **I** to replay the entrance or **L** to jump to the looping section. The pale tick on the timeline marks where the intro ends.

The 22 in-game tracks run **19 minutes and 45 seconds** on their first pass. The quiet piano of Paper Lanterns comes back in the ward, this time over a heartbeat. Grayhold marches in seven, the Ossuary turns in a crooked waltz and Cinderfall brings in distorted guitar and live drum samples. The guardian's three phases change the speed and filtering of The Sky Opens.

Special rooms and bosses have **12 musical introductions**. Angel Room opens with rising harp, bells and a choir. Devil Room answers with four falling blows from the low brass and drums. Each intro plays once on entry. Only the music after it loops. Resuming a checkpoint starts at the loop.

| Location | Music | Length | Intro |
| --- | --- | ---: | ---: |
| Hollow House | [Paper Lanterns](audio/music/paper_lanterns.ogg) | 1:05 | — |
| Grayhold | [Iron Parade](audio/music/iron_parade.ogg) | 1:05 | — |
| The Ossuary | [Marrow Dance](audio/music/marrow_dance.ogg) | 1:00 | — |
| Saltworks | [Salt and Static](audio/music/salt_and_static.ogg) | 1:03 | — |
| Drowned Belfry | [Below the Tide](audio/music/below_the_tide.ogg) | 1:06 | — |
| Cinderfall | [Firewalk](audio/music/firewalk.ogg) | 1:01 | — |
| The Living Core | [Pulse Engine](audio/music/pulse_engine.ogg) | 1:06 | — |
| The Cortex | [Sleeping Synapses](audio/music/sleeping_synapses.ogg) | 1:09 | — |
| The Sleeping Ward | [Ward at Dawn](audio/music/ward_at_dawn.ogg) | 1:12 | — |
| The Open Sky | [The Sky Opens](audio/music/the_sky_opens.ogg) | 1:23 | — |
| Shop | [Copper Waltz](audio/music/copper_waltz.ogg) | 0:35 | 3.25 s |
| Library | [Ink and Dust](audio/music/ink_and_dust.ogg) | 0:36 | 4 s |
| Gold Room | [Sun Key](audio/music/sun_key.ogg) | 0:34 | 3.75 s |
| My Reflection on IX | [Amethyst](audio/music/amethyst.ogg) | 0:50 | 4.5 s |
| Secret Room | [Loose Stone](audio/music/loose_stone.ogg) | 0:40 | 4.75 s |
| Sacrifice | [Red Votive](audio/music/red_votive.ogg) | 0:38 | 4.25 s |
| Puzzles | [Clockwork](audio/music/clockwork.ogg) | 0:38 | 3.5 s |
| Challenge Room · before claiming a prize | [The Wager](audio/music/the_wager.ogg) | 0:39 | 3.5 s |
| Challenge Room · waves | [Last Stake](audio/music/last_stake.ogg) | 0:50 | 3 s |
| Angel Room | [Featherlight](audio/music/featherlight.ogg) | 0:50 | 5.5 s |
| Devil Room | [Infernal Contract](audio/music/infernal_contract.ogg) | 0:44 | 5 s |
| Guardians on I–VIII | [Crown of Teeth](audio/music/crown_of_teeth.ogg) | 0:59 | 4 s |
| Menu and results | [Before the Wound](audio/music/before_the_wound.ogg) | 1:04 | — |

The Wager follows you into the Challenge Room. Taking a prize brings in Last Stake, which plays across all waves. The calmer theme returns after the last kill. Special rooms crossfade back to the floor music at the point where you left it.

The arrangements combine sampled instruments from the Windows General MIDI sound bank with guitar and percussion from Marrowwake's earlier recordings. The main menu retains its original recording.

An ascending chime announces an Angel Room. A descending impact announces a Devil Room. Each cue plays once on the SFX bus when the door appears. The entrance music plays on the Music bus and follows the Music slider and F8.

The original arrangements use guitar hits from [MusicRadar SampleRadar](https://www.musicradar.com/news/guitars/sampleradar-400-free-heavy-metal-guitar-samples-228007) and acoustic drums from [Virtuosity Drums by Versilian Studios and Karoryfer Samples](https://github.com/backmeupplz/drumkit-kits#readme). Only the mixed music is included.

## The descent

The first nine depths each have 13 base rooms, a guaranteed Challenge Room and a 30% chance of a Library. A secret room and a shrine can expand the map further. Follow the skull to the guardian. Every guardian on depths I–IX drops a free relic to the left of the central hatch. The golden chest on the right is a separate reward and costs a key. Take the relic before descending. The final guardian on X automatically adds a passive relic to the results. Step off the hatch first if you were standing on it. The Last Pulse opens the way to The Cortex. Dodge the positions marked by The Synapse. In The Sleeping Ward your double mirrors movement and returns fire after a short delay. The final hatch leads directly to the airborne arena on depth X.

### Angel and Devil Rooms

Guardians on **depths II–VIII** can reveal one shrine. Press **I** to see your current odds. You get one roll per floor. The table shows the total chance for a door, based on the last shrine that appeared.

| Red HP lost to damage | Last floor | Two floors ago | Earlier or never |
| --- | --- | --- | --- |
| None | 33.75% | 67.5% | 100% |
| Before the guardian only | 9% | 18% | 36% |
| During the guardian fight | 0.25% | 0.5% | 1% |

Only hits reaching red HP count. Temporary protection, the Seraph Feather and deliberate payments leave the odds intact. The first shrine is a Devil Room. Leave without entering it to make the next shrine an Angel Room. Otherwise each type has an equal share until you buy a devil deal, which rules out future Angel Rooms for this run. Leave through the skull door to reach the hatch.

- Wings and halo mark the Angel Room. Press **E** by the floating relic. There are seven gifts. Dawn Lance adds a piercing shot every third volley. Grace Thread cuts a second off the skill cooldown on each kill. Ward Bell reflects incoming shots for one second after skill use. Glass Choir adds two crystal shots every fourth volley. Mercy Star clears hostile shots within five metres on landing. Vesper freezes hostile projectiles for one second after a kill. Seraph Feather blocks one hit. Its protection recharges on each new floor. A second feather refreshes protection and restores one missing heart.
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
| The Open Sky | The Last Custodian |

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
| B | Plant a bomb at your feet. Leave the warning ring before the 1.65-second fuse runs out. |
| F | Use the card or rune in your pocket |
| Q | Use the selected active relic |
| M | Toggle the full map and pause combat |
| Esc | Close map or open pause menu |
| R after death or victory | Restart with the same vessel |

## Curses and consumables

The first depth is safe from curses. Grayhold always has one. Depths III–IX each have a 40% chance. The Open Sky has clear visibility and no curse. A warning under the minimap gives you four seconds before activation. Black Mist reduces visibility and Lantern helps you see through it. Dislocation attempts to move you to an open spot every 15 seconds of combat. It pauses during time freezes and skips unsafe destinations.

Each exploration floor has a consumable in the entrance and two more in rooms you can clear. Cards and runes share one pocket. Swapping leaves the previous item in the same spot. An unusable item stays in your pocket.

| Item | Effect |
| --- | --- |
| The Chalice | Recover two hearts |
| The Bastion | Resist damage for five seconds |
| The Locksmith | Gain two keys |
| The Tower | Gain three bombs |
| Justice | Gain a coin, a key and a bomb |
| The Magician | Recharge the equipped active relic |
| The Moon | From a cleared room, travel to the unopened crack and gain a bomb |
| The Sun | Recover one heart and scorch exposed foes |
| Wheel of Fortune | Gain two to five coins |
| Stillness | Freeze enemies and hostile shots for five seconds |
| Absolution | Lift the current curse |
| Reversal | Turn hostile projectiles back on nearby foes |
| Splinter | Fire eight seeking shards |
| Pestilence | Poison foes for four seconds |
| Gale | Reset the vessel skill cooldown |
| Mirrorwake | Reflect hostile shots for four seconds |
| Passage | Blink to a safe spot in combat |
| Etching | Copy up to two keys and two bombs from your inventory |

## Records and vessels

![Choose a vessel and see unlock progress](docs/screenshots/vessels.jpg)

Open **Records** from the main menu, pause screen or results. **Tab** also works during a run. Click a section or use **1–4** or **Q / E**. Hover over the grid or navigate with the arrow keys. Use the wheel or Page Up and Page Down to change item pages. Statistics and Achievements track the whole career. Items includes relics, cards and runes. Bestiary reveals an enemy on contact with its room and counts kills by species.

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

Both maps reveal visited rooms and their immediate neighbors. Gold outlines mark unexplored rooms, padlocks mark doors that need a key. Discovered rooms keep their proportions and door symbols. Each descent shows your next stop on a ten-depth route and starts a fresh map. A cyan arrow marks your position and facing. Green rooms are clear. Walk over coins, keys and hearts to collect them. Pickups you cannot use stay on the floor.

The floor branches from the entrance and can form a loop. The shop, Gold Room, sacrifice room and optional rooms each sit at a dead end. The boss waits at the farthest dead end. The shop, Gold Room and Library each cost one key to enter. The door stays open for the rest of the floor. The route to the boss is always accessible without spending keys.

After clearing a room, look for a mint-green crack in the masonry. Plant a bomb near it with **B**, then retreat. Bombs also break rocks and damage nearby enemies and the player. The hidden chamber contains a key, coins, a rune and Fossil Moon. Some chambers also hold a chest. Every fifth volley orbits you before flying out. Subsequent secret rooms offer a heart in place of another moon.

### Six kinds of heart

![Red, double, soul, black, golden and eternal hearts](docs/screenshots/hearts.jpg)

The table gives the distribution when an ordinary room reward or a new chest rolls a heart. A shop heart and the red mark on an enemy still give regular red healing. Try all six together in **F9 → Heart Gallery**.

| Heart | Share | Effect |
| --- | --- | --- |
| Red | 55% | Restore 1 red HP |
| Double | 15% | Restore 2 red HP |
| Soul | 14% | Add 1 temporary HP |
| Black | 7% | Add 1 temporary HP that bursts on breaking, hitting nearby foes or the airborne guardian |
| Golden | 5% | Coat one occupied heart in gold. Losing it to a hit releases three coins. In flight they go directly into your purse. |
| Eternal | 4% | Collect a second one or carry it into the next depth to gain a filled red container for this run |

Up to six Soul and Black Hearts stack outside your red containers. The newest breaks first. The gold border and the winged seal do not add HP. Red healing respects the container limit. Paying for a cursed chest, an offering or a devil deal leaves temporary protection intact.

### Risk and reward

| Challenge Room | Sacrifice |
| --- | --- |
| ![Cursed, silver and golden chests before the fight](docs/screenshots/challenge.jpg) | ![The offering seal](docs/screenshots/sacrifice.jpg) |
| Look around freely. **E** on a relic or chest locks the doors and starts the fight. You can still open the other chests during combat. | Walk onto the seal to trade 1 HP. Step away to reset it. At 1 HP, press **E** to confirm a lethal offering. |

Each exploration floor has one Challenge Room with one of six battle layouts. The door checks your current red and temporary HP together. Once you finish a challenge you can return at any health. In the two-guardian challenge each defeated guardian also drops a free relic.

| Depths | Entry | Battle |
| --- | --- | --- |
| I, III, V, VII, IX | Total HP at least equal to red capacity | Three waves |
| II, IV, VI, VIII | 1 total HP | Two successive guardians. A relic waits in the center, or a free silver chest if the pool is empty. |

On odd floors the initial reward is a relic (35% while a relic is available), one chest (35%) or a group of chests (30%). You can walk away before claiming anything. An unaffordable chest leaves the doors open. The checkpoint remembers opened chests, trades, the current wave and defeated opponents.

Each sacrifice can reveal a floating relic. The chance rises from 5% on the first two offerings to 10% on offerings three through five and 20% from the sixth onward. Other outcomes are a coin (35%), key (10%), bomb (10%), silver chest (15%), golden chest (5%) or nothing (the remaining chance).

| Chest | Price | Chance of an extra relic |
| --- | --- | --- |
| Wooden | Free | 8% |
| Silver | Free | 14% |
| Golden | 1 key | 26% |
| Cursed | 1 HP, requires at least 2 HP | 35% |

Opening a chest gives supplies and rolls for a relic from the available pool. Loot rolls persist through reloading. Old golden chests keep their original price.

Regular rooms pay out on clear. If you have no key on your first ordinary clear of the floor, it grants one. Otherwise, look for coins, a heart, a key, a bomb or a chest. About 12% of non-boss spawns bear a coloured mark. Each marked enemy has a 25% chance to drop its matching supply. The same mark also changes tactics.

| Mark | Tactic |
| --- | --- |
| Red heart | Heals a wounded ally within five metres every 3.5 seconds |
| Orange bomb | Bursts on death, damaging nearby enemies |
| Gold coin | Adds a shot when firing a volley |
| Cyan key | Gives nearby allies 15% faster movement |

### Terrain

![Split floating above its tray in the Gold Room](docs/screenshots/gold.jpg)

In every Gold Room, walk straight to the brass tray in the center and press **E** to take the relic. You can also leave and come back for it later.

Each exploration floor draws six distinct combat rooms from 18 designs. Corners, bridges, cover and enemy positions change together when the room rotates or mirrors. Ground enemies can flank around pits, teeth and cover and recalculate their route when a rock breaks. Shoot a boulder twice to break it. Jump over spikes and pits. Falling into a pit returns you to the entrance. Neighbouring pits share an opening. Shots from either side hit solid cover and can pass above it. A cannonball breaks a boulder in one hit.

| The Vigil | Crossfire |
| --- | --- |
| ![Jump the sweeping beam](docs/screenshots/vigil.jpg) | ![Paired targets across a trench](docs/screenshots/crossfire.jpg) |

Each exploration floor has a movement puzzle and a shooting puzzle. Green marks a completed step. Solving the room covers its pits and retracts the spikes. Untimed puzzles remember progress when you resume. Timed attempts restart on reload.

| Room | Objective |
| --- | --- |
| The Cipher | Step on seals 1–4 in order. A wrong seal resets the sequence. |
| Hourglass | Touch all four seals in any order within 8.5 seconds of the first. Watch the alternating spikes. |
| The Watch | Stand in the central ring. Shoot the four glowing eyes in order within nine seconds of the first hit. |
| Crossfire | Stand on a numbered seal and hit the eye with the same number across the trench. |
| The Scales | Step onto weighted seals to reach the target. Step off and back on to remove a weight. |
| The Vigil | Hold each seal for 0.85 seconds. Jump the rotating red beam between charges. |

Completed seals and selected weights persist on reload. Prior maze completions still count toward Wayfinder.

| Room | Exchange |
| --- | --- |
| Crown · Gold Room | 1 key to enter, one free relic inside |
| Coin · Shop | 1 key to enter. Three offers for 3, 5 and 7 coins. One is discounted by 2. Chalice reduces each price by 2, down to 1. |
| Drop · Sacrifice | Offer 1 HP for a chance at a relic, supplies or a chest |
| Book · Library | 1 key to enter, choose one of two books |

The shop sells one heart for 2 coins, one bomb for 3 and one key for 4. Restocking unsold relics costs 2 coins the first time and one more on every use. Swapped relics stay put.

## Passive relics

Try **Ice Mine + Spore Charge + Iron Rain** for a blast that chills and poisons survivors and scatters twelve darts. **Quiet Fuse** clears nearby hostile shots and **Powder Keg** widens the blast from 3.4 to 4.65 metres. Pair **Chill Wire** with **Rime Bell** to spread slow effects and detonate chilled foes on death.

| Relic | Effect during this run |
| --- | --- |
| Second Heart | Gain three full heart containers |
| Mending | Recover 1 HP when descending to a new floor |
| Vital Sight | Show health bars above visible enemies |
| Mouse Tail | Shrink by 22%, lowering the camera and reducing the hitbox |
| Titan Root | Grow by 22% and gain 30% of base damage |
| Wind Spur | Move 18% faster |
| Ratchet | Fire 30% faster |
| Red Oath | Gain 35% of base damage |
| Halo Shard | Shift 25 percentage points of a split shrine roll toward Angel |
| Black Seal | Shift 25 percentage points of a split shrine roll toward Devil |
| Ember Veil | Burn nearby enemies twice per second within 3.5 metres |
| Pulse Pearl | Shots expand and contract, hitting harder when larger |
| Siege Core | Fire explosive rounds with six times the damage and five times the reload time |

Halo Shard and Black Seal cancel each other. Mouse Tail and Titan Root cancel the size change while retaining the damage bonus.

## Active relics

The middle stall carries an active relic while one remains available. You can carry one active relic. Taking another leaves your previous one above that tray with its remaining cooldown. Swapping back is free. Winning fights recharges your equipped relic.

| Relic | Effect | Fights to recharge |
| --- | --- | --- |
| Sun Dial | Freeze enemies and their shots for four seconds | 2 |
| Storm Bell | Clear hostile shots and damage exposed enemies | 2 |
| Mercy Urn | Restore two hearts | 3 |
| Book of Cinders | Fan out nine piercing embers | 2 |
| Tide Codex | Return up to eight shots and reflect incoming shots for three seconds | 2 |
| Mercy Psalm | Resist damage for 3.5 seconds | 3 |
| Hunter Folio | Slow exposed enemies and launch a lance at each one | 2 |

Mint grants two coins on activation. Aftershock adds a blast around you. Rose Quartz doubles healing from red and double hearts. Reservoir doubles the value of dropped coins.

## Save and resume

One local checkpoint records the map, depth, inventory and health. Entering a room, clearing it and collecting loot after combat update the checkpoint. Saving during a fight resumes at room entry or at the current challenge wave. Starting a new run overwrites the checkpoint. Death or victory ends that run. The old prototype's separate user directory is untouched.

## Developer lab

Press **F9** at the main menu. Choose **The Open Sky → Full floor** for flight, or **Heart Gallery** to try all six hearts in the Hollow House. The final guardian always uses the sky arena. Ground encounters selected on depth X use the ward. Pick a vessel, then choose a whole floor, a puzzle, a special room, a single enemy or any of the 18 named battle layouts. The shop, library, challenge, sacrifice, secret and Gold Room presets include test currency, bombs and a key. Tick any combination of passive relics and one active relic. Use the pocket selector to start with a specific card or rune. Every test includes the vessel's starting relic. Hover for descriptions. Lab progress stays in memory. Use **Esc** to return to the lab or main menu.

## Development

- Use `godot --script test_audio.gd` to check all 23 loops, room intros, crossfades and floor position after a detour. Run `godot --script test_jukebox.gd` to check both soundtrack lists, pause, seeking and restoration of the menu music.

- Use `godot --headless --script test_formations.gd` to check floor branches, spawns and routes from all four doors. The pursuit test checks enemy pathfinding.
- Run `godot --headless --script test_treasury.gd` to check key use, free re-entry, pickups and older Gold Room saves across all nine exploration floors.
- Run `godot --headless --script test_boss_rewards.gd` to check guaranteed boss drops, active swaps, challenge rewards and the finale.
- Use `godot --resolution 1280x720 --disable-vsync --script test_duels.gd -- --formations` to play four ordinary combat rooms with scripted controls and normal damage.
- Use `godot --headless --script test_spoils.gd` to check seeded room rolls, marked enemies, shops, chests and challenge checkpoints.
- Run `test_synergy.gd` and `test_omens.gd` with the same options for the new relic combinations, cards and runes.
- Use `godot --resolution 1280x720 --disable-vsync --script test_duels.gd -- --challenge` for three live challenge fights at normal damage. Append `--scaled` for a 70% render scale.

- Run `godot --headless --script test_dream.gd` to verify puzzle saves, character unlocks, guardians, enemies and deals.
- Use `godot --script test_duels.gd -- --dream` for the Cortex and ward fights with normal damage.
- Use `godot --resolution 1280x720 --script test_duels.gd -- --sky` for a rendered fight against the final guardian using normal damage.
- Run `test_challenge.gd`, `test_shrines.gd`, `test_vitality.gd` and `test_flight.gd` with `godot --headless --script` for entry rules, probability checks, heart interactions and the final encounter.

Run from the project directory with Godot 4.8 on PATH.

- `godot --headless --script test_records.gd` checks migration, secrets, plates, unlocks, results and save isolation. Add `-- --capture` with a graphical renderer for screenshots in `.godot/`.
- `godot --headless --script test_circuits.gd` checks merged pits, puzzle resets, six routes, special room placement, relics and cover.
- `godot --headless --script test_synergies.gd` checks angel gifts and projectile interactions.
- `godot --resolution 1280x720 --disable-vsync --script test_duels.gd` measures rendered combat with scripted controls, normal damage, native physics and no added protection. It logs fight duration, remaining health, damage, average FPS, frame time at the 95th percentile and peak draw calls. Append `-- --relics` for three fights using the new relics. Run on an idle system for comparable measurements.
- `godot --script bake_catalog.gd` regenerates the icon sheet from the models when the catalog changes. Reimport it before testing.
- `godot --headless --script test_rooms.gd` checks 100 layouts, automatic pickups, costs and persistence.
- `godot --headless --script test_combat.gd` checks enemy attacks, projectile meshes, clear lanes and damage scaling.
- `godot --headless --script test_trials.gd` checks door locks, breakable rocks, traps, platform jumps and pressure plates.
- `godot --headless --script test_ascent.gd` checks the boss, hatch, Angel Room, ward and descent.
- `godot --headless --script test_entry.gd` checks entry clearance from all four directions on nine floors.
- `godot --headless --script test_menu.gd` checks vessel selection, pause and checkpoints.
- `godot --headless --script test_campaign.gd` checks routing across ten depths with damage protection and a test save.
- `godot -- --demo` runs an autonomous live game without changing your save.
- `godot --script gallery.gd` regenerates in-game screenshots. Append `-- --readme` for the title and README gallery.
- `forest.tscn` is the earlier top-down prototype. Open that scene and press F6 to try it. The original exercise scene remains in `main.tscn`.
