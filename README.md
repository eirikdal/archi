# Owlboys: Night Shift

A PC-first pixel-art run-and-gun set in Ukraine. When the phone lines went dead, Sova and Rys promised to answer every call for help. After the Owlboys clear a bridge for Petro’s passengers, he offers them a ride. His bus now takes the team across Ukraine to help people caught in the invasion.

**[Campaign story bible](docs/story-bible.md)** · **[Character profiles and equipment](docs/characters.md)** · **[Cast and cutscene guide](docs/cutscenes.md)** · **[First reboot decisions and lessons](docs/first-reboot.md)** · [Proposed next phase](docs/phase-two.md) · [Instructions for coding assistants](AGENTS.md)

## Try it

Open `project.godot` in **Godot 4.8 stable**, press **F5** and select **Start**. After the rooftop prologue, stay by the radio for Petro’s call, or run ahead or switch to Rys to cut it short. Retry Mission skips the call.

Listen in on Sova and Rys between patrols. They speak one at a time overhead. Look for Sova’s owl helmet in blue or Rys’s lynx visor in yellow. A pointer marks a visible speaker. Radio bars beside a portrait mean your partner is out of view. Returning the teddy changes the village exchange. Keep moving as you read. Danger can cut a conversation short, and Retry skips lines you’ve already seen.

Open **Options** for controls. For the two-hand layout, keep your left hand on A/D, S, Space and Shift. Use J to fire, K for technique, L for assist or a full-meter finisher, I for signature and M to switch to the other hero. Both keyboard layouts are active. Follow the arrows to the right and jump over logs. The green first-aid kit restores up to 25 HP if you're hurt. Your remaining health carries onto the bridge. Kyiv offers retries at the rail signal and at extraction once you reach them.

| Action | Keyboard | Controller |
| --- | --- | --- |
| Move | A / D or left / right arrows | Left stick or D-pad left / right |
| Switch heroes | M toggles, 1 selects Sova, 2 selects Rys | LB or RB |
| Jump | Space | South |
| Sova · Glide / Precision | Hold K or C, release on gold | Hold LT, release on gold |
| Rys · Claw / Pounce | Tap K or C | Tap LT |
| Fire | Hold J, X or Z | Hold RT |
| Crouch and turn in place | Hold S or Down, use left / right to face a target | Hold stick or D-pad down, use left / right to turn |
| Fire low | Hold crouch and J, X or Z | Hold crouch and RT |
| Drop through a one-way platform | Hold S or Down and tap Space | Hold down and tap South |
| Slide on the ground | Shift | East |
| Use the current hero's signature move | I or Q | West |
| Call your partner or spend full Teamwork | L or E | North |
| Replay the current mission after victory or defeat | R or select Retry Mission | Select Retry Mission |
| Take the next call after a win | Select Next Call in the garage | Select Next Call in the garage |
| Advance a rooftop or residence line | Space | West |
| Skip the current story scene, epilogue, travel call or map | Enter | South |
| Choose a button | Arrow keys and Enter, or click | Left stick / D-pad and South |
| Back from Options or the garage | Esc or select Back / Menu | East or select Back / Menu |
| Pause / resume during play | | Start |
| Return to the title during play | Esc | Start, then Return to Menu |

South, East, West and North refer to the positions of the four face buttons. LB/RB are the left/right shoulder buttons and LT/RT are the left/right triggers. Tap jump for a short hop, hold it for height, and press it again in the air as Rys. Hold crouch to finish a slide low. Dropping on solid ground jumps normally.

On the Web build, focus the game canvas and press a controller button so the browser can detect it. If the pad disconnects or the game loses focus during Sova's aim, return LT to neutral before charging again.

### Pack at the garage

Finish Lviv to see the long table at the presidential residence after the bus crosses the bridge. Kyiv has a short return to the residence after Olha boards. Each scene advances automatically and skips separately. The garage opens after the story or immediately after a defeat. Retry bypasses the prologue. Hover or focus an attachment to preview it, even while locked. Click, press Enter or press South on an unlocked choice to equip it. Each hero carries one attachment. You can always return to the standard powers.

| Attachment | Earn it by | Tradeoff |
| --- | --- | --- |
| Sova · Wide Wing | Rescue the families on a full mission | Catch higher and lower shots for 0.9 seconds. |
| Sova · Tuned Mirror | Return a tank shell with a perfect catch | Guard for 0.85 s. After a perfect catch (first 0.4 s), hold C / LT to fold the wing early and aim. Release on gold. Stay guarded if another shot is coming. |
| Rys · Braking Claws | Collect the workshop crate | Dash up to 90 px. Tap Q / West again to stop with a shockwave. After a strike opens Crossfire, switch to Sova mid-dash with 1 / LB to stop and pierce the line instead. Both stops end dash protection. |

Unlocks are saved when earned, even if you later lose. The garage remembers both choices for the next mission. Desktop and browser saves are separate. The browser uses local site storage. If storage is unavailable, the garage indicates that changes last only for the current session.

### Choose when to use Q

Sova's **Mirror Wing** reflects incoming bullets back at their shooters for 1.2 seconds. Face the attack and tap **Q**. Catch a shot in the first quarter second to open a tag window. Switching ends the guard, but bullets already on their way back keep flying.

Rys's **Lynx Strike** cuts through infantry and drones in one protected dash. Jump, strike, then jump again to extend your reach. Solid terrain still blocks the dash.

Both moves share one six-second cooldown. Watch the bar under the hero names. You can still switch for Crossfire while Q recharges.

### Spring off a patrol

As Sova, jump the first log and hold **K** or **C** as you crest. The wing fans out to slow your fall. Face the patrol and let the four sights close on an exposed weak point. Release the key while the gold ring drains to deal 12 damage and press **M** or **2** for Rys’s freezing Crossfire. Release too soon and you drop without firing. Wait too long and the shot deals only 4 damage. Aiming replaces automatic fire. Use Rys’s assist to expose a shield first.

As Rys, face a soldier just outside contact range and tap **K** or **C** to rake with the claws. In the air, either key commits to a short diagonal pounce. Try jumping about 110 pixels before a rifleman, then pounce near the peak. A hit springs you back up. Steer away, use a saved second jump or press **M** or **1** for Sova’s Crossfire. Both attacks open the switch window on a hit, even while Q recharges.

You can pounce once per landing. Claws hit one exposed soldier or drone. Frontal armor stops them and there’s no protection on the way in. Call Sova with white **E** to cover your approach.

### Listen to the new score

The original Oak Forest theme plays in the menu. Pine Watch runs for 96 seconds in the forest and Iron River runs for 40 seconds on the bridge. Restarts rotate through different musical phrases. Victory and defeat have separate endings. Music and Effects remain independently adjustable.

### Read the ambush

Rifle and Spread hits deal reduced damage to infantry beyond 145 pixels of bullet travel. Close the distance for full damage. Holding fire gives you a 1.10-second burst followed by a 0.38-second pause. Releasing the trigger lets the rifle cool, and an exhausted burst must finish its pause. The small bar over your hero fills during the pause.

Orange dashes show where the next attack will travel. A shot stays dangerous after its shooter goes down.

| Look for | Attack | Response |
| --- | --- | --- |
| Olive helmet | Three rifle shots, 12 HP per hit | Jump as the tracers approach or slide through them. |
| Red beret | A straight rush for 19 HP | Jump over the charge or slide past and turn to fire. |
| Antenna pack | Up to two drones, each firing for 12 HP | Drop the operator to stop replacements. Shoot the drones when they dip to rifle height. |
| Gold visor and ammunition belt | Five shots, 14 HP per hit | Front armor blocks fire and ice. Dodge the burst, then fire when the ring turns teal, or attack from behind. |
| Long rifle and scope | One fast shot, 18 HP | Watch the scope catch the light as the shot approaches. Move or use Sova’s Mirror Wing. |
| Tall shield | Two shots behind frontal armor | Flank the carrier or use Rys’s Crossfire to lower the shield. |

Close contact can cost 10 HP. Watch for a second enemy behind the first gunner just past the log near 30%. Rys's second jump can keep you above a whole burst.

### Turn the forest against the patrol

- After the first aid kit, sight the amber hook above the armored gunner. Release **C / LT** on gold as Sova, then switch to Rys while the crate falls to intercept the burst. Rys can also jump and claw the hook.
- Between the two outpost guards, swipe the sparking teal box with Rys. The arc stalls nearby infantry. Switch to Sova for piercing Crossfire.
- Past the outpost, each striped board absorbs one ordinary shot from either side. Wait behind it, walk past it or break through with claws or a gold shot. All three props are optional and reset on retry.

### Try a midair switch

Run toward the first log. Jump as Sova, press **2** near the top of the jump and tap **Space** again. Rys can jump once in midair. Landing restores the extra jump. Press **1** to switch back to Sova for the first scout.

The heroes share health, weapon modules and firing cooldown. Sova's rifle fires 7 volleys per second during a burst. Rys's slug carbine fires 4, hits infantry harder and can punch through the first exposed scout or drone to reach a second target. Line up a patrol before firing. Switching preserves your momentum and facing, even during a slide.

### Reach the lookouts

Look for the wooden platforms around **14%** and **61%** of the crossing. Run toward the first deck as Rys, hold Space, release near the top of the arc and hold Space again. You can jump up through the planks. Once you're on top, try switching to Sova for faster fire and jumping from the end of each deck. If you miss a landing, keep going on the ground or turn back for another attempt.

Each upper route offers a shield that absorbs one hit. You can carry one shield at a time, including onto the bridge. A blocked shell uses up the shield without exposing the tank. The ground route still leads to first aid, the forestry outpost and the bridge.

### Cross the village

At 82%, look for a bus shelter and a teal bus. After the bus, double jump as Rys toward the workshop with blue and yellow flags. Jump again near the right edge to reach the brick building. A cat guards the last shield. Stand still beside the inspector and hold Down to bow. Both roofs are optional. The street leads past two more soldiers and on to the bridge.

At the shelter, either hero can hold **S / Down** or controller down by the teddy for half a second. Watch the bus windows after the bridge. Look for another chance to help at the dark steps in the Kyiv rail yard. Both stops are optional and use no Teamwork.

### Power the workshop

Just past the village bus, face right as Sova and press **Q** to reflect the workshop pulse into the receiver. The pulse is harmless. Follow the lit cable up the ladder as Rys. The winch stays powered while Q recharges.

Double jump onto the workshop and use **Q** to dash through the winch. Drop back to the street to collect the crate for health and one hit of armor. You can also skip the puzzle and head straight to the bridge.

### Earn weapon modules

Each mission starts with the heroes’ standard weapons. Walk through an open case to collect it, or jump over it and come back later. The weapon name appears under the health bar. Garage attachments persist between missions. Field weapons last for the current mission only.

| Case | Where to earn it | Effect |
| --- | --- | --- |
| Spread | Lviv, about 52%. Defeat the heavy and drone operator at the forestry outpost. Watch the two lamps above the shutter. | Three amber shots in a fan. |
| Spread | Kyiv, about 47%. Clear the three-person rail yard squad guarding the case. | The same three-way volley. |
| Freeze | Kyiv, about 57%. Follow the cable from the pulse receiver to the suspended blue case. | Cyan shots briefly stop a scout. |
| Permafrost Fan | Collect both Kyiv cases in either order. | Three piercing ice shots that can freeze multiple scouts. |

<details>
<summary>Rail yard relay solution</summary>

Face left on the painted marks and reflect a test pulse with Sova. A missed pulse repeats. Switch to Rys, double jump to the raised step and then to the winch roof. Once Q is ready, strike through the winch and drop back to street level for the case.

</details>

### Trigger Crossfire

A regular switch leaves a brief partner silhouette. Crossfire keeps both partners visible longer, with gold arcs for Sova or ice blue for Rys. You can move immediately.

Dodge an incoming shot, then switch to your partner within 1.35 seconds. Press **1** to bring in Sova for a piercing shot or **2** to bring in Rys to freeze nearby enemies and clear tracers. Taking damage closes the window. When heavy gunners split their fire across two heights, try sliding into a swap.

### Call your partner with E

Tap **E / North** near a patrol. You keep moving and shooting as your current hero. The partner name and three-second cooldown appear under Teamwork. Q recharges separately.

- As **Sova**, call Rys to freeze up to three enemies and lower carrier shields. Fire into the opening.
- As **Rys**, call Sova to clear nearby hostile tracers and fire covering shots at up to two enemies. Use the gap to close in.

Try freezing the rifleman past the first log, then hold **C / LT** and release on gold. Repeat over the second log. As the rush comes under the walkway, press **2 / RB** during Crossfire to freeze the runner. Or switch early, pounce on the pair and bring Sova back with **1 / LB**.

Each successful assist adds 20 Teamwork. A gold precision shot or connected claw or pounce adds 20 once per enemy, shared between heroes. A blocked volley without an interception costs nothing. Clean dodges, perfect reflections, useful Crossfire and armor breaks also build charge. A perfect catch or connected Lynx Strike still opens ordinary Crossfire. Switching with **1 / 2** always saves your meter.

When the bar turns gold, **E / North** immediately calls a finisher, even during assist cooldown. No timed switch is needed. A missed call costs nothing.

- **Death From Above** hands control to Rys. Sova covers his landing from above. The opening hit freezes the patrol and the frost ring damages nearby enemies.
- **The Alley-Oop** hands control to Sova. Rys vaults over the shot as it punches through the nearest target and into enemies lined up behind it.

Ordinary assists target patrols and hostile tracers. Save a gold meter to force a boss opening at close range. On the bridge, a charged move can add up to four damage within the tank’s normal counter limit. Teamwork carries onto the bridge and resets on mission start or retry.

### Fight the tank

Time Mirror Wing just before a shell reaches you to send it back and expose the tank. Raising the wing too early only blocks the shell if the guard is still up. Save Lynx Strike for the drones or dash through the tank while it's exposed.

During the high sweep, crouch to keep firing or stay grounded and release fire. Low shots, shells and ground blasts can still hit a crouching hero. Watch for drones and ground blasts in phase two, then expect faster combinations below 35% health. Save your bursts for exposed armor. Armored hits alone cannot finish a phase.

The dashed line shows where the tank will fire. When it brightens and the pitch rises, press **Space** to jump or **Shift** to slide. The cue follows the shell's expected arrival, so use the same cue up close and at a distance. If you slide through the tank, release the movement keys to turn back toward it automatically. You can press jump or slide up to 0.12 seconds before landing.

A teal ring and chime mark a clean dodge. The hull turns gold, its engine vent opens and two brackets open above it. The shrinking gold bar shows how much time you have to fire. The first volley deals 10 damage and the rest deal 7 for the remainder of the 1.55-second opening. Armor reduces each volley to 1 damage outside that window. The tank resists freezing. A hit from a shell costs Sova 25 HP and causes a red flash.

### See the last bus home

Win the full mission to see Petro cross the bridge. Press Enter to skip directly to Petro’s garage.

### Take the bus to Kyiv

In the garage after **The Last Bus**, choose **Next Call • KYIV**. Olha calls the crew at the workbench. Follow Petro’s bus east on the map. Enter or South skips the call and map one at a time. Your gear comes along. You can also choose **Continue** from the title after clearing the bridge, including on older saves with Wide Wing.

On the outskirts, clear the roofs and jump left from the back of the bus to the gold beacon on the pursuing van. Hold the jump for distance. Rys can jump again in the air. Watch for two striped signs. Hold **S / Down** or push the stick down until each passes overhead. Clear the reinforcements and jump back to Petro. A missed jump usually costs 15 HP and puts you back on the bus. **Retry Rooftop** restarts the chase.

You step off at dawn with full health in **One More Stop**. Kyiv retries skip the chase. Head left through the apartment blocks. Either defeat the two checkpoint guards on the street or take the roofs and strike the winch as Rys. Both routes lead to the rail yard, where the two optional weapon challenges await.

Past the tracks, the signal box marks a retry point. If you fall after reaching it, **Retry at Signal** restores full health, the route you opened and earned weapon modules. The checkpoint lasts for this session’s retry chain. Returning through the title starts the mission again.

Hold the warning station against three waves from both directions while Olha broadcasts. Once the gate opens, head west to her bus stop. The last exchange reflects your checkpoint route.

Watch the dashed firing line in Kyiv. Crouch under shoulder-high rifle fire and jump over shots aimed at your boots. The first station wave changes height between shots. On the west rail deck, drop through the planks to leave the sentry’s line of fire.

Kyiv marksmen hold their aim before firing one fast shot. Watch for the long dashes to brighten, then jump or catch the shot with Sova. Shield carriers block ordinary shots and ice from the front. Flank them or dodge a shot, then switch from Sova to Rys while **Crossfire** is on screen. Rys drops nearby shields long enough for a burst. A perfect Mirror Wing catch also opens Crossfire, so this works while Q recharges.

### Clear the extraction

The rotorcraft blocks Olha’s bus stop. Its engine shutters pull apart around a teal glow when the hull is vulnerable. The small bar under the vents shows how much damage the current opening can take.

- **Strafing run.** Duck the high burst, then fire as the rotorcraft dips. Reflecting a shot opens the hull early.
- **Missile pair.** Clear each marked impact zone before its brackets converge. The second blast exposes the airborne vents. Jump and fire while the light is teal.
- **Grounded.** Alternate crouching and jumping through four shots, then use the short opening. A charged tag-team hit can force the hull open at close range.

The lane opens after the wreck slides to a stop. Walk up to Olha to board the bus. Once the rotorcraft arrives, **Retry Extraction** starts the fight from phase one with full health and your earned field weapon. Olha’s station defense stays cleared.

### Room for One More · Poltava

After Kyiv, **Next Call • POLTAVA** goes straight to the next trip. Move right once for Olha’s optional radio. A save with Kyiv cleared offers **Continue • POLTAVA** at the title.

- Follow the depot arrows. At the pit, match the numbers on the nut and tool. Move left or right, then Space or West to choose. The questions are optional. Enter or South skips the current scene.
- Read the number, driver and stop below the coach windows. When the upper-right prompt changes from **WAIT** to **JUMP NOW**, follow the indicated direction and hold jump near the edge. Petro comes first. Take Lida or wait for Levko. On the last leg look for **04 NADIA**. A different driver can bring you round again.
- Duck under the claw or leave the striped patch. A missed jump costs health and puts you back on your roof. On Nadia’s roof, switch partners to release the bus.
- Defeat on the roofs offers **Retry Convoy**. Victory adds Mykola’s hook. **Retry Mission** returns to the fields. The title offers **Replay • POLTAVA**. Kharkiv and playable Taras are still planned.

## Check a change

In a local desktop debug run only, press **B** in the garage after a bridge fight to restart the duel with the current hero and weapon. Web and release builds disable this shortcut.

On Linux, run the checks from the repository root. The first run imports the project if needed.

```bash
./tools/check.sh
./tools/check.sh --audit
```

The script looks for `GODOT_BIN`, the workspace Godot 4.8 installation, then `godot` on PATH. Add `--import` after changing imported assets. Test saves and settings are isolated under `.godot/check-user`.

On Windows, use PowerShell 7 from the repository root.

```powershell
pwsh -File tools/check.ps1
pwsh -File tools/check.ps1 -Audit
pwsh -File tools/check-web-host.ps1
```

The short check drives the menu, movement, combat, health display and return to menu. The audit plays the ground route through victory and retry. Separate trials start near each lookout and use movement, jump and fire inputs to reach both shields. The audit also checks both heroes' sprites, switching, jump recharge, firing rates, fusion, shield absorption, bridge rematches, repeated retries and interrupted slow motion. The campaign checks include both Kyiv routes, departure to Poltava, the inspection, returning drivers, the convoy checkpoint and the final handoff. Both commands fail on Godot errors or incomplete runs. See `.godot/check-playtest.log`.

The script looks for `GODOT_BIN`, `godot` on PATH or the Godot 4.8 console executable on the Windows desktop. Pass `-Godot 'C:\path\to\Godot_v4.8-stable_win64_console.exe'` to override. Add `-Import` after changing imported assets. Use a windowed playtest for visuals, audio, keyboard focus and game feel.

The Web host check uses Microsoft Edge and a simulated Godot loader to verify canvas proportions at three browser sizes and focus after clicking or requesting fullscreen. A real Web export requires export templates that match the exact Godot release. During a browser playtest, use the page's Fullscreen button or press F while the game is focused.
