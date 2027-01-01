# Owlboys: Night Shift · Reboot review

**Milestones 17–18 · Earned weapons and Kyiv.** The first forest cache opens after defeating two outpost guards. Freeze and fusion move to Kyiv. The expanded [westbound rescue](../scenes/DawnRescue.gd) links two checkpoint routes, a guarded Spread case, the [rail relay](../scenes/KyivFreezeRelay.gd), a retry signal and a three-wave defense before extraction. ImageGen created the [three dawn panoramas](../art/night/kyiv_dawn.png) from an original brief for residential blocks, a freight yard and a riverside radio district. [KyivArt](../scenes/KyivArt.gd) scrolls the layers and draws street furniture. Next playtest the length and challenge without the guide. Milestone 19 focuses on enemy variety and cooperation. The proposed helicopter boss belongs to milestone 20.

**Milestone 16 · One More Stop.** The [campaign playbook](partners.md#the-bus-route) now connects two playable missions. Petro takes Sova and Rys from Lviv to Kyiv to pick up Olha, the last operator at a village warning station. The garage saves the last completed stop with the crew’s equipment. The second mission tests a street fight and a rooftop shortcut in the same village at dawn.

> Historical review, milestone notes and asset provenance. For the first reboot design and open questions, start with the [first reboot handoff](first-reboot.md) and [phase two proposal](phase-two.md). Earlier entries describe the game at the time of each experiment.

**Field supplies** · ImageGen created the [six-prop sheet](../art/night/supplies.png) for the two weapon cases, first aid, armor, workshop crate and painted trail markers. FieldSupplies uses the original 1536 × 1024 coordinates and a cutout shader for clean edges at gameplay scale. A soft two-second pulse marks pickups. Signs stay unlit and the workshop crate lights up when it lands.

**Title screen** · ImageGen created [the rooftop watch](../art/menu/rooftop.png) using the previous title art and Petro’s garage as references. Sova and Rys watch the bridge while the cat steals a bite of Rys’s sandwich. The river glints and radio light use coordinates in the artwork.

**Feel and discovery pass** · The title screen starts a run directly. Victory and defeat lead to Petro’s garage. ImageGen created [the workshop](../art/night/garage.png) from a brief for a home mechanic’s bench, improvised gear and a bus in moonlight. The first playtest should compare tap and held jumps, then try reading the bridge attacks without the written walkthrough. Watch whether the sight on the gun makes the sweep understandable.

**Equipment art** · [The gear atlas](../art/night/gear.png) was generated with ImageGen using a gameplay capture as reference. The brief requested a weathered tractor with a wooden trailer, a brass-rimmed owl shield and three distinct barrel attachments on transparency. The shield follows Sova's animated grip. The tractor rotates the wheel interiors independently of the body. Keep mipmaps enabled for gameplay scale.

**Milestone 15** · [The bus garage](../README.md#pack-at-the-garage) saves equipment from the rescue, workshop and first shell return. Try the same patrol with both dash variants. Does the shockwave justify giving up reach? Use the answer to tune the [return trip](partners.md) in milestone 16.

**Milestone 14** · [The workshop relay](../README.md#power-the-workshop) rewards a reflected pulse and a rooftop Lynx Strike with health, armor and Braking Claws.

**Milestones 12 and 13** · [The last bus and the two new Q powers](partners.md). Win the full mission to see Petro again. Compare reflecting a volley with cutting through the same patrol as Rys.

**The last bus · Opening call.** At the [forest radio](../scenes/ForestRadio.gd), Rys recognizes the driver who evacuated his family. Petro treats seven rescue runs as an ordinary shift. The Guardians promised to answer every call. Now they have to clear the bridge for six families, and Mykola would quite like to tow the tank home.

**Crossfire and 8B.** Try a slide and partner switch against split volleys, then fight through all three tank phases.

**Milestone 11 · The last bus.** [The village](../scenes/Village.gd) extends the crossing from 6,100 to 7,450 world pixels. It adds a street encounter, two climbable rooftops and an optional shield guarded by a cat. Built-in ImageGen created the [village atlas](../art/night/hamlet.png) from a gameplay reference with a prompt for six transparent side-view props, including two flat roofs, a cottage, a stranded bus, a shelter and an orange tabby. No external pack was used.

**Milestones 9 and 10 · Combat and signature playtest.** Compare blocked shots with direct hits, then try the [two signature moves](../README.md#choose-when-to-use-q). Both share one cooldown across hero switches.

**Audio playtest before 8B.** Keep Oak Forest in the menu. Compare the rifle and the fused weapon, then listen for the two tank signals under fire. Can you time the dodge by ear? The four new stereo WAVs in `art/music` are original synthesized compositions for this project. The 21 `ng_*.wav` effects in `art/effects` were synthesized from layered noise, percussion, pitched transients and oscillators. No third-party samples were used for these additions.

**Milestone 8A · Forest combat playtest.** [Four ground roles](../scenes/enemies/ForestScout.gd) now cover the trail. Riflemen fire bursts, red berets rush, operators send [drones](../scenes/enemies/ForestDrone.gd) and armored gunners suppress a lane. An orange line marks the attack. A teal ring marks a gunner's recovery window. [How to counter each role](../README.md#read-the-ambush)

**Milestone 7 · Forest lookouts.** Two [optional routes](../scenes/ForestCrossing.gd) offer three platforms, two scouts and a single-hit shield each. Rys can reach the first deck with a double jump. Sova can cross both gaps with single jumps. A shield carries onto the bridge and can block a shell, but a block doesn't open the counterattack window. [How to reach the lookouts](../README.md#reach-the-lookouts)

**Milestone 6 · Two-hero playtest.** Select Sova with **1** for faster fire or Rys with **2** for one additional jump per landing. The [live player](../scenes/Player.gd) keeps health, movement, weapon power and shot cooldown through a switch. Bridge Rematch keeps the selected hero. Retry Mission starts again as Sova. [Midair switch exercise](../README.md#try-a-midair-switch)

**Milestone 5 · Combat feel playtest.** The tank locks its shot as before. The bright cue now aims for 0.38 seconds before predicted contact. Jump and slide accept an input just before landing, and sliding through the tank with the direction released turns Sova back toward it. A clean dodge produces a teal ring and chime, followed by 1.55 seconds of exposed armor. The first counter volley deals 10 damage and the rest deal 7. Bridge Rematch restores both fighters to full health and keeps the weapon. [Controls](../README.md#fight-the-tank)

**Milestone 4 · Weapon fusion playtest.** The forest has two optional [weapon capsules](../PowerUpCapsule.gd). Spread and Freeze combine in either order into the Permafrost Fan. The [weapon](../Weapon.gd), shots and HUD change together. Ice can stop scouts, and the combined attack can pierce a group. The tank keeps its existing timing, with one damage event per volley. [How to play](../README.md#try-weapon-fusion)

**Milestone 3 · Ready for a first playtest.** Start in the [forest](../scenes/ForestCrossing.gd), clear ten fallen logs, evade or shoot fourteen [scouts](../scenes/enemies/ForestScout.gd) and reach the bridge. One optional first-aid kit restores up to 25 HP. Health carries into the duel. Retry resets the full mission. The automated run took 45.2 seconds to reach the bridge and 55.6 seconds including the fight and result checks. The 60–90 second first-play target still needs human timing.

**Milestone 2 · Playable in Godot 4.5.** The tank holds its ground and marks a fixed shot for 0.85 seconds. A higher tone and a brighter line signal the last 0.27 seconds. A hit costs 25 HP. A dodge exposes the tank for 1.35 seconds, raising damage from 1 to 7 per bullet. The audit checks that holding fire alone loses and that timed jumps with return fire can win at full health. [Controls and automated checks](../README.md)

**Why revisit combat?** The owner found dodging and fighting unsatisfying. A timing check on Milestone 4 showed that a jump on the bright cue cleared the shot from 35 and 105 world pixels away. From 200 pixels, the same jump landed too early. A 300 ms delay worked at 200 pixels and failed at 35. The bright cue always came 0.27 seconds before launch even though the time to reach Sova varied with distance.

## What we set out to make

The 2025 project discussions describe a 1990s-style side-scrolling PC shooter about a Ukrainian superhero team. The game was previously called Night Guardians. The internal project name stays as `sova` to preserve saves.

The early plan proposed Sova, Rys and Bilka swapping in combat, a Wing Slide, two pickups combining into a new weapon, an owl drone and staged boss encounters. The first roadmap tried to fit nearly all of this into a month. The actual work took a different path.

| Period | What the history shows |
| --- | --- |
| June–July 2025 | Initial design, repository and Godot project |
| August | Web export, player animation and movement, first tank combat, scrolling terrain, music |
| September | Combat audio, health bars and a title menu with options |
| October | Godot 4.5, web layout, shooting animation, tank destruction and sound |

This review used the original planning conversation and follow-up discussions, the scene files, 50 commits on `main` and fresh local runs. The original design canvas was unavailable. Treat the proposed mechanics as a backlog, with no assumed deadlines. On 20 December 2026 the remote `main` tip matched local `c04e72e`, dated 12 October 2025.

## Original assessment before milestone 1

The table and measurements below describe the starting point at `c04e72e`. They are retained for comparison with the new loop.

| Area | Evidence and remaining work |
| --- | --- |
| Start and return | The active main scene is [MainMenu](../ui/MainMenu.tscn). Start loads [Game](../scenes/Game.tscn) and Esc returns. Fullscreen and volume controls exist. Window layout, keyboard navigation and sound still need hands-on review. |
| Sova | Running, jumping, automatic fire and health work. The active character uses the shared player scene. Jump and slide reuse the run animation. Shift temporarily disables the entire body collider. |
| Combat | Bullets damage the tank. Shells damage Sova and update the HUD. The tank has smoke stages, recoil, explosions, camera effects and a defeat signal. The game scene never resolves victory or defeat. |
| Level | A following camera, mountain parallax, looping music and streamed ground support one flat arena. There is no authored route, enemy wave, objective or exit. |
| Additional systems | The three hero scenes reuse the same player. Swap code is commented out. The unused `actors/PlayerBase.tscn` has the wrong root type for its script. A grunt script, golf-cart art and a partial fusion table exist. There is no playable pickup chain or drone. The loot scene has no attached script and the tank has no loot scene assigned. |
| Delivery | A Web preset, custom host and GitHub Actions workflow exist. Only 4.4.1 export templates were found locally. A fresh Web export, live site and packaged PC build were not verified. |

### Evidence from running the project

The original checks ran on Godot 4.5 stable. The short check passed all eight assertions on the working copy and a fresh import of the commit. The extended run used a fixed seed, 60 simulated frames per second and the starting positions at the time. [Run the current checks](../README.md#check-a-change).

| Input | Observed result | Implication |
| --- | --- | --- |
| Stand still | The player hit zero HP after about 14.5 seconds. The scene continued. | Damage works. There is no loss state. |
| Hold fire from spawn | The tank disappeared after about 6.4 seconds. Sova had 76 HP left. The scene continued. | The player can win without moving. More health alone would lengthen the wait. |
| Tap Shift | Sova dipped 61.8 world pixels below the starting floor, resurfaced behind the tank and took no damage during the sample. | A dodge must preserve floor collision. The tank also needs to track a player behind it or the arena must constrain movement. |

Separate probes confirmed that repeat damage at zero can emit `died` again, movement still works at zero HP, and Esc during the explosion can leave the menu at `Engine.time_scale = 0.25`. The player lacks the `player` group that aimed shots look for. [Weapon.gd](../Weapon.gd) gates shots on sound playback, so the headless firing rate needs comparison with real audio.

**Local work at the start of the review.** An empty animation in the edited [debris scene](../scripts/effects/DebrisPiece.tscn) produced four errors when the tank exploded. Milestone 1 fixed the reference and added a fallback for empty frames. Both death sheets were preserved. The active tank still uses the existing effect sequence.

## Original build order

Each row is a playable review point. Finish one and let the result guide the next.

| Step | AI implementation | Ready to move on when… |
| --- | --- | --- |
| **1 · Finish a round ✓** | [Game.gd](../Game.gd) handles both outcomes. [RoundResult](../ui/RoundResult.tscn) provides Retry and Menu. | Both outcomes happen once. Retry starts a full-health round with one tank and no old shells. Esc during slow motion leaves normal speed. Three consecutive retries and the extended check pass. |
| **2 · Make dodging matter · Playtest** | The [tank](../scenes/enemies/SteamTankBoss.gd) locks its aim, draws the lane and generates two warning tones. The [shell](../scenes/weapons/TankShell.gd) reports a hit or dodge to open the counterattack window. | Holding fire alone loses. A new player can explain the cue, dodge on purpose and land a counterattack. A missed dodge costs a predictable amount of health. |
| **3 · Build one short mission · Playtest** | Follow signs, clear logs, avoid scouts, collect first aid and fight the tank in a single run. | Someone can finish without instructions. Ask where the route got confusing or repetitive and whether they want another run. |
| **4 · Test the signature idea · Playtest** | Find Spread and Freeze in the forest. Compare a one-module run with the combined Permafrost Fan. | Players notice what changed and seek out the combination on purpose. Use that evidence to decide on more weapons, heroes or the drone. |
| **5 · Improve combat feel** | Make the dodge cue consistent across distances, give clear feedback on hits and clean dodges, and offer another attempt on the bridge. | Players can read the shot at different distances, respond with a counterattack and tell why they took damage. |
| **6 · Switch heroes** | Trade Sova's firing speed for Rys's second jump during a run. Carry the same weapon through the switch. | Players can name a moment where they wanted to switch and see when the air jump is ready again. |
| **7 · Choose a route** | Use Rys to reach two elevated forest paths, clear the upper scouts and collect a shield. Keep the ground trail playable all the way to the bridge. | Players spot the climb in time and can decide whether the reward is worth leaving the trail. |
| **8A · Infantry and drones** | Mix bursts, charges, low drone passes and armored gunners. Keep the high routes and the bridge fight intact. | Holding fire and jumping only logs loses. Reacting to fire and attacking during recovery can win the whole mission. |
| **8B · Tank overhaul · Implemented** | The tank adds drone support and ground blasts, then accelerates its attack rotation. | The fight stays readable even when the player arrives with low health. |
| **9 · Combat feedback** | Distinguish blocked shots, hits, evasions and enemy defeats in motion. | Players can tell when firing pays off and when to avoid a burst. |
| **10 · Hero signatures** | Spend the shared Q charge on Sova's Wing Burst or Rys's Lynx Dash. | Players find a use for each move without bypassing armor or terrain. |

Keep PC as the first playtest target. Before sharing a Web build, align the intended 320 × 180 view with the actual camera and project settings, test the custom host at two sizes and check audio after interaction. The [workflow](../.github/workflows/deploy.yml) currently uploads the artifact before copying the custom HTML and includes deployment on pull-request runs. Separate verification from publication and test the exact bundle people will receive. Review the 14 tracked scene backups in a separate cleanup.

## Working with AI

**Your role is creative direction and playtesting.** Give a short description of the experience you want. Pick between a couple of meaningful alternatives when the difference is visible or audible. Feedback like “I can see the flash, but the shell hits before I can jump” is enough. You don't need to identify which script caused it.

**AI owns implementation and evidence.** Read the actual scenes, propose the smallest change, edit scripts and scene files together, import assets, run checks and show the result. Keep a short record of the decision and the next experiment. For story beats, draft two short alternatives in context and test how long they take to read while playing. For audio, compare level, loop seams and timing during real play. A passing automated check cannot judge those.

### Asset workflow

Use the [production gate](cutscenes.md#production-gate) for scene acceptance. Reject placeholders at the point of interaction. Check same-size live frames and normal-speed action against Lviv and Kyiv, with sound and muted. Track technical verification and uncoached player feedback separately.

**Standing animation direction.** First check what reads at normal gameplay size. Preserve the original silhouettes, palette, weapon alignment and crisp edges. Use a pixel pose or two to reinforce a good effect where it helps. Leave a working action alone if extra poses reduce quality or delay input. A clear effect can carry a shot, a freeze or a group hit. Keep the player's response immediate and time accents to real impacts. Review both directions at normal speed with sound off. Watch for obscured hazards, color-only signals, rapid flashes and excessive camera motion.

**Tag-team reference.** [TeamStrike.gd](../scripts/effects/TeamStrike.gd) uses the original [Sova](../art/night/sova.png) and [Rys](../art/night/rys.png) atlases via the player's SpriteFrames. Compare the spring, vault and landing to the regular movement at the same zoom. Use the reach of the actual follow-up to judge the frost and shot effects.

The older art sessions repeatedly ran into uneven grids, missing transparency, clipped pixels and inconsistent facing. Fix the handoff between concept and playable art before commissioning a large batch.

1. **Choose one reference.** Use the approved tactical owl and lynx designs from option B. Check that the amber visor and red scarf on Sova and the copper mask and teal scarf on Rys stand out against both the river and the trees.
2. **Keep the frame dimensions consistent.** Each right-facing sheet has two idle and two slide poses across the top, eight running poses in the middle and four jump poses on the bottom. The [player scene](../scenes/Player.tscn) uses individual atlas crops and margins to align them on a 384 × 352 canvas with a foot anchor at (192, 304). At ⅛ scale this gives a 48 × 44 frame. Review at the fight's normal 512 × 288 world view.
3. **Generate one pose, then a short sequence.** Keep a reference pose, palette and silhouette. Use AI to create or refine individual poses. Pack approved frames on a fixed grid with a script. Keep muzzle flash separate so animation timing can change independently. Have AI wire the actual SpriteFrames, animation names and muzzle marker.
4. **Review in motion.** Check alpha against light and dark backgrounds, frame edges, feet, facing, gun alignment and looping. The audit measures visible bounds and flags edge contact. Tank frames currently touch edges, which calls for inspection. Compare idle → run → fire in the level at normal zoom.
5. **Keep a source record.** For each accepted asset record the file, creator or generator, reference, source link or prompt, edits and usage terms. Keep source drafts outside exported resources. Start with the [Oak Woods pack note](../scenes/levels/oakforest/readme.TXT), mountain layers, music and sound effects. Mark unknowns for review before distribution.

### Earlier radio and controls playtest

Choose Next Call after the bridge and let the trip play once. Is the first thing you want to do at dawn clear before the HUD appears? Compare a street run with a rooftop retry using Braking Claws. Use the results to shape the next call.

### Campaign assets

The [travel map](../scenes/TravelMap.gd) uses a simplified [outline and Dnipro](../scenes/Ukraine.gd) derived from Natural Earth 1:50m [countries](https://github.com/nvkelso/natural-earth-vector/blob/master/geojson/ne_50m_admin_0_countries.geojson) and [rivers](https://github.com/nvkelso/natural-earth-vector/blob/master/geojson/ne_50m_rivers_lake_centerlines.geojson), under [Natural Earth’s public domain terms](https://www.naturalearthdata.com/about/terms-of-use/). The outline includes Crimea. The ticket, route, terrain markings, dawn sky and radio tower are drawn in Godot. Travel reuses the village coach, bridge engine effect, garage illustration and animated hero sprites.

Rust hatching marks enemy occupation in the story. The shapes in `Ukraine.OCCUPIED` approximate the supplied campaign reference. They are fixed for this trip and carry no date. The map clips them to the outline and draws the river, labels and bus route on top.

ImageGen created [Olha](../art/night/olha.png) for the game from a capture of the village rescue. The brief called for one transparent right-facing radio operator with headphones, a handheld radio, red jacket, yellow scarf, braid and shoulder bag. The sprite uses the generated alpha, with mipmaps for gameplay scale.

The opening uses the existing hero sprites and trestle. The field radio is drawn in GDScript. The two new effects, `ng_radio.wav` and `ng_page.wav`, were synthesized for this project from tones and filtered noise.

The dialogue uses [Trail Radio](../art/fonts/TrailRadio-Regular.ttf), adapted with FontTools from [Jersey 10 by the Soft Type Project Authors](https://github.com/google/fonts/tree/main/ofl/jersey10) under the [SIL Open Font License](../art/fonts/OFL.txt). It adds Л and Й and maps the matching А, К, М, О and Т shapes for the Ukrainian words АЛЛО (hello), МАМА (mum), ТАК (yes) and ОЙ (oh). Petro’s thanks, дякую, appears as DYAKUYU for English readers.

The new `art/night/woodland.png` strip uses original scripted pixel art drawn for this project in the same palette as the bridge. The scout, logs, signs and first aid are drawn in GDScript.

Built-in ImageGen created [Sova](../art/night/sova.png) and [Rys](../art/night/rys.png) for this project using the owner's selected middle row of the first hero comparison. The prompt requested transparent four-by-four animation sheets with the same right-facing stance, horizontal rifle, two idle poses, two feet-first slides, a full running cycle and a jump from takeoff through landing. Rys used Sova's sheet as a second pose reference. Both are original outputs with no third-party sprite pack. Godot uses the same 32 timed steps for both heroes. The visible shots travel from the higher barrels into the existing collision path.

Codex drew `art/night/trestle.png` for this project using original scripted pixel patterns. The 160 × 120 transparent strip takes its warm timber and lantern colors from the trail. The top row marks the walkable surface. Crop the support posts at the grass line.

### Enemy art reference

**Direction A · Modern military pixel art.** The [field army atlas](../art/night/field_army.png) was generated for Night Guardians with built-in ImageGen using the selected top row of the project's three-style comparison as the reference. The prompt requested a left-facing, low-profile main battle tank above four left-facing walking poses of a rifleman. The PNG preserves the original transparency. Godot selects the poses and mirrors them for right-facing movement. No third-party art pack was used for this atlas.

Use dark outlines, olive camouflage, muted highlights and white recognition markings for future enemies. Give each role a different silhouette. Check the rifle, boots, tank tracks and cannon at normal gameplay scale against both trees and open sky.

Built-in ImageGen created the [specialist atlas](../art/night/infantry.png) for 8A using the existing field army rifleman as its reference. The prompt requested four left-facing animation poses each for a red-beret runner, radio operator with a controller, armored gunner and small quadcopter on transparent backgrounds. [InfantryArt](../scenes/enemies/InfantryArt.gd) defines the crops, boot anchors and scale. No third-party pack was used.
