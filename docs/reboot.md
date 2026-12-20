# Night Guardians · Reboot review

**Milestone 3 · Ready for a first playtest.** Start in the [forest](../scenes/ForestCrossing.gd), clear ten fallen logs, evade or shoot fourteen [scouts](../scenes/enemies/ForestScout.gd) and reach the bridge. One optional first-aid kit restores up to 25 HP. Health carries into the duel. Retry resets the full mission. The automated run took 45.2 seconds to reach the bridge and 55.6 seconds including the fight and result checks. The 60–90 second first-play target still needs human timing.

**Milestone 2 · Playable in Godot 4.5.** The tank holds its ground and marks a fixed shot for 0.85 seconds. A higher tone and a brighter line signal the last 0.27 seconds. A hit costs 25 HP. A dodge exposes the tank for 1.35 seconds, raising damage from 1 to 7 per bullet. The audit checks that holding fire alone loses and that timed jumps with return fire can win at full health. [Controls and automated checks](../README.md)

**Playtest feedback · Revisit combat after the crossing.** The owner found dodging and combat unsatisfying and asked to try the full mission before changing the fight. Keep the Milestone 2 timing and damage as a baseline. After the mission playtest, find out which part of the fight needs work first, from reading the warning to landing the counterattack.

## What we set out to make

The 2025 project discussions describe a 1990s-style side-scrolling PC shooter about a Ukrainian superhero team. Web builds were a convenient way to share prototypes. The project's working name is Owlboys. The later menu request and artwork use **Night Guardians**, so this review uses that title. The Godot project and folder still use `sova`.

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

[Run the checks](../README.md#check-a-change) with Godot 4.5 stable. The short check passed all eight assertions on the working copy and a fresh import of the commit. The extended run used a fixed seed, 60 simulated frames per second and the current starting positions. Use these numbers as a baseline when testing changes.

| Input | Observed result | Implication |
| --- | --- | --- |
| Stand still | The player hit zero HP after about 14.5 seconds. The scene continued. | Damage works. There is no loss state. |
| Hold fire from spawn | The tank disappeared after about 6.4 seconds. Sova had 76 HP left. The scene continued. | The player can win without moving. More health alone would lengthen the wait. |
| Tap Shift | Sova dipped 61.8 world pixels below the starting floor, resurfaced behind the tank and took no damage during the sample. | A dodge must preserve floor collision. The tank also needs to track a player behind it or the arena must constrain movement. |

Separate probes confirmed that repeat damage at zero can emit `died` again, movement still works at zero HP, and Esc during the explosion can leave the menu at `Engine.time_scale = 0.25`. The player lacks the `player` group that aimed shots look for. [Weapon.gd](../Weapon.gd) gates shots on sound playback, so the headless firing rate needs comparison with real audio.

**Local work at the start of the review.** An empty animation in the edited [debris scene](../scripts/effects/DebrisPiece.tscn) produced four errors when the tank exploded. Milestone 1 fixed the reference and added a fallback for empty frames. Both death sheets were preserved. The active tank still uses the existing effect sequence.

## Proposed build order

Each row is a playable review point. Finish one and let the result guide the next.

| Step | AI implementation | Ready to move on when… |
| --- | --- | --- |
| **1 · Finish a round ✓** | [Game.gd](../Game.gd) handles both outcomes. [RoundResult](../ui/RoundResult.tscn) provides Retry and Menu. | Both outcomes happen once. Retry starts a full-health round with one tank and no old shells. Esc during slow motion leaves normal speed. Three consecutive retries and the extended check pass. |
| **2 · Make dodging matter · Playtest** | The [tank](../scenes/enemies/SteamTankBoss.gd) locks its aim, draws the lane and generates two warning tones. The [shell](../scenes/weapons/TankShell.gd) reports a hit or dodge to open the counterattack window. | Holding fire alone loses. A new player can explain the cue, dodge on purpose and land a counterattack. A missed dodge costs a predictable amount of health. |
| **3 · Build one short mission · Playtest** | Follow signs, clear logs, avoid scouts, collect first aid and fight the tank in a single run. | Someone can finish without instructions. Ask where the route got confusing or repetitive and whether they want another run. |
| **4 · Test the signature idea** | Start with one fusion, such as Spread + Freeze. Show the change in the weapon, projectile and HUD. Try a second hero later if swapping creates a different tactical choice. | Players notice what changed and seek out the combination on purpose. Use that evidence to decide on more weapons, heroes or the drone. |

Keep PC as the first playtest target. Before sharing a Web build, align the intended 320 × 180 view with the actual camera and project settings, test the custom host at two sizes and check audio after interaction. The [workflow](../.github/workflows/deploy.yml) currently uploads the artifact before copying the custom HTML and includes deployment on pull-request runs. Separate verification from publication and test the exact bundle people will receive. Review the 14 tracked scene backups in a separate cleanup.

## Working with AI

**Your role is creative direction and playtesting.** Give a short description of the experience you want. Pick between a couple of meaningful alternatives when the difference is visible or audible. Feedback like “I can see the flash, but the shell hits before I can jump” is enough. You don't need to identify which script caused it.

**AI owns implementation and evidence.** Read the actual scenes, propose the smallest change, edit scripts and scene files together, import assets, run checks and show the result. Keep a short record of the decision and the next experiment. For story beats, draft two short alternatives in context and test how long they take to read while playing. For audio, compare level, loop seams and timing during real play. A passing automated check cannot judge those.

### Asset workflow

The older art sessions repeatedly ran into uneven grids, missing transparency, clipped pixels and inconsistent facing. Fix the handoff between concept and playable art before commissioning a large batch.

1. **Choose one reference.** The moonlit indigo and gold of the menu inspired the bridge, river landscape and Sova in [art/night](../art/night). Codex drew these original PNGs with scripted pixel art for this project. Check that the gold goggles, red scarf and rifle stand out against both the river and the trees.
2. **Keep the frame dimensions consistent.** `sova.png` has eight 48 × 40 cells per row. The rows are idle, run, jump and slide. Face right and anchor grounded poses at (24, 36). Review at the fight's normal 512 × 288 world view with a steady horizon.
3. **Generate one pose, then a short sequence.** Keep a reference pose, palette and silhouette. Use AI to create or refine individual poses. Pack approved frames on a fixed grid with a script. Keep muzzle flash separate so animation timing can change independently. Have AI wire the actual SpriteFrames, animation names and muzzle marker.
4. **Review in motion.** Check alpha against light and dark backgrounds, frame edges, feet, facing, gun alignment and looping. The audit measures visible bounds and flags edge contact. Tank frames currently touch edges, which calls for inspection. Compare idle → run → fire in the level at normal zoom.
5. **Keep a source record.** For each accepted asset record the file, creator or generator, reference, source link or prompt, edits and usage terms. Keep source drafts outside exported resources. Start with the [Oak Woods pack note](../scenes/levels/oakforest/readme.TXT), mountain layers, music and sound effects. Mark unknowns for review before distribution.

### Next playtest

Try one full run without coaching. Note where the forest starts to feel repetitive, how much health reaches the bridge and whether restarting from the forest feels fair. Revisit combat feel with that context before expanding the weapon system.

The new `art/night/woodland.png` strip uses original scripted pixel art drawn for this project in the same palette as the bridge. The scout, logs, signs and first aid are drawn in GDScript.
