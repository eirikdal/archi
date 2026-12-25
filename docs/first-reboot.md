# Owlboys: Night Shift · First reboot handoff

**Scope** · Milestones 1–15 and the polish passes through `c34b98e`. One complete mission, **The Last Bus**, runs on desktop and Web. This is the design baseline for the next chat. The [README](../README.md) explains how to play. Check the live scenes for exact tuning. [Phase two](phase-two.md) is a proposal.

**The game in one sentence** · Two amateur superheroes on a Ukrainian night shift answer a bus driver's call, turning incoming fire into opportunities for each other while trying to get six families home.

The reboot started with an unfinished tank fight. Getting death, victory and retry working made it possible to judge a whole run. The biggest design problem then became clear. Holding fire and jumping could do too much of the work. The most promising answer is to give the player a reason to **read a threat, choose a partner and turn the situation around**. Whether players do that voluntarily is still the most important open question.

## Voice and stakes

- **People come first.** Petro once evacuated Rys’s family. The heroes promised to answer calls when the phone lines went down. The bridge matters because of who needs to cross it. Give future missions a person, an immediate need and a visible consequence.
- **Play the danger straight.** Hope comes from ordinary people doing another shift. Let the audience notice the absurdity. Petro asks for the tank in one piece because Mykola is already waiting with a tractor. The heroes take the request seriously. Keep jokes away from the families in danger.
- **Use the rooftop as the tone reference.** Grand heroic poses felt generic. Two smiling friends having a picnic felt too cheerful. In the [chosen menu](../art/menu/rooftop.png), both men watch smoke rise while the cat quietly steals Rys’s sandwich. Aim for that balance of tension, warmth and dry humor. The cat can recur in small, optional details. Petro drives the bus.
- **Keep lines short enough to read in motion.** A little Ukrainian belongs in the dialogue. Test the actual font, reading time and silhouettes behind it. “Bus goes both ways, Rys” earns a second meaning when Petro turns back. Prefer that kind of callback to explaining the joke.
- The public title is **Owlboys: Night Shift**. Night Guardians is the old name. Keep the internal `sova` identity for existing saves unless planning a migration.

## The rhythm of The Last Bus

| Beat | What the player experiences | Lesson to carry forward |
| --- | --- | --- |
| Rooftop → forest radio | Start puts the player in control. Staying gives the full call. Running ahead or switching cuts it short. | Give the premise room to land and let a repeat player get moving immediately. Retry skips the call. |
| First stretch | A log, a rifleman, the Spread case near 9%, then the first upper path near 14%. | Introduce a threat before combining it with another. Put a tempting reward in sight while the player still has time to choose. |
| Forest pressure | First aid near 26%, overlapping attacks, Freeze near 43%, another lookout near 61%. | Alternate pressure, recovery and route decisions. Health carries into the boss, so an early mistake matters. A missed jump should leave a playable ground route. |
| Village around 82% | Petro’s bus, the optional workshop, rooftop cat and last shield. | Change the scenery and the player's task before the boss. A harmless relay lets players experiment without risking a whole run. |
| Bridge | Three phases test timing, restraint and target priority. | Reuse readable attacks in new combinations. Give the player a clear recovery and a chance to cash in a dodge. |
| Aftermath | A full win earns a quiet, skippable 12-second bus crossing. Defeat goes directly to the garage. | Show the people saved. Stop combat. A fresh Enter can skip the scene without losing rewards. Held fire must never skip it. |

**Flow decisions** · Petro’s makeshift [home garage](../art/night/garage.png) opens automatically after either outcome. Retry starts the entire mission. Keep Garage and Bridge Rematch off the title screen. A local desktop debug rematch is useful for tuning, bypasses the rescue epilogue and stays out of Web and release builds. See [Game.gd](../Game.gd), [opening call](../scenes/ForestRadio.gd) and [epilogue](../scenes/BridgeEpilogue.gd).

## Combat and movement

| Feedback or observation | Decision and design consequence |
| --- | --- |
| The view felt cramped and dodging felt unreliable. | Keep space ahead of the player, a steady camera through ordinary jumps and enough visible runway to react. The current [camera](../scenes/Camera.gd) uses 2.25× zoom in [Game](../scenes/Game.tscn). Preserve tap versus held jumps, late takeoff forgiveness and the 0.12 s landing buffer for jump and slide. Check short hops, platform edges and turning after crossing the tank. |
| A jump on the same cue worked up close and landed too early at distance. | Time the bright cue and rising pitch against expected **arrival**. The original [timing experiment](reboot.md) compared 35, 105 and 200 world pixels. Repeat near and far tests whenever speed, camera or jump arcs change. |
| Firing continuously and jumping was too effective. | Rifle bursts, rushing berets, drone operators and armored gunners ask different questions. Mix height, angle, priority and gaps. Let a player exploit a recovery, flank armor or remove a drone source. Try changing the arrangement before increasing health or fire rate. |
| Switching needs a reason beyond traversal. | Sova has faster sustained fire and a directional guard. Rys gets one extra jump and a protected strike. Switching preserves momentum, facing, health, modules and firing cooldown. Landing restores the air jump. A swap should open a new option without resetting the cost of the previous action. |
| Cooldown powers felt underwhelming. | Mirror Wing sends fire back. A perfect catch can return a tank shell and expose the hull. Lynx Strike cuts through infantry and drones but respects solid terrain. Both share six seconds of recharge. Make the result visible and audible enough to justify spending the charge. Wing Burst and Lynx Dash are earlier designs. |
| Waiting for Q can flatten the fight. | Crossfire gives a second rhythm. A clean dodge or perfect catch opens a 1.35 s switch opportunity. Incoming Sova pierces, incoming Rys freezes nearby threats and clears tracers. Damage cancels the opportunity. Keep this available while Q charges. |
| Tank hints gave away the solution. | Use aim, pitch, tracer height, armor reactions and a short gold opening. The high sweep rewards staying down and releasing fire. Later phases layer drones, ground blasts and faster combinations. Distinguish a block, a clean evade and a damaging hit. Keep the detailed solution in the README. |

**Fairness check** · The audit includes a deliberately simple run that holds fire and jumps the logs, plus a successful full run. That establishes two possible outcomes. It cannot establish whether a human understands a death, finds the optimal route too easy or enjoys switching. Leave clear safe space in overlapping attacks and ask a player what they thought hit them.

## Discovery and progression

- Keep essential controls accessible in Options. In the world, show cause and effect through movement, paint, sound and light. At the [workshop](../scenes/WorkshopRelay.gd), reflection powers a cable and ladder, then Rys can reach and strike the winch. The powered state waits through the shared cooldown. Players can leave without solving it.
- **Three different defenses** need distinct feedback. A collected shield absorbs one hit. Mirror Wing is an intentional, directional action. A perfect return earns a counterattack. Spending passive armor on a shell does not expose the tank.
- **Run rewards** change this attempt. Spread and Freeze combine in either order into Permafrost Fan. Leave room to jump over a case or backtrack. Retry restores the field and starts Sova with the rifle.
- **Saved rewards** change how the next attempt plays. Rescue, perfect shell return and workshop discovery unlock Wide Wing, Tuned Mirror and Braking Claws respectively. Bank discoveries when earned, including on a losing run. One reversible choice per hero, a preview and a viable standard kit keep the garage quick. Preserve separate browser and desktop saves and the session-only fallback. See [gear](../scripts/Gear.gd) and [garage](../ui/Garage.gd).

## Art and sound direction

| Reference | Keep | Inspect in the running game |
| --- | --- | --- |
| [Sova](../art/night/sova.png) and [Rys](../art/night/rys.png) · first comparison B | Gritty tactical clothing with improvised owl and lynx helmets, small Ukrainian patches, red and teal scarves. The masks give them superhero silhouettes. Keep the rest restrained. | Feet planted across frames, muzzle aligned with each pose, no bare texture gaps. Sova’s shield sits against his arm at a believable size. A glow can accent a physical prop. |
| [Army](../art/night/field_army.png) and [specialists](../art/night/infantry.png) · A | Modern invading soldiers, muted olive, dark outlines, white recognition marks, distinctive kit and a low tank silhouette. | Can you identify the role before it fires, against both trees and sky? Check facing, weapon, boots, cannon and tracks. |
| [Forest](../art/night/woodland.png), [village](../art/night/hamlet.png) and [gear](../art/night/gear.png) | Layered cool night colors, warm lamps, worn timber and machinery. Keep enough negative space for threats. | At actual speed check wheel travel against the ground, hands against windows, passengers and cat against seats. A good still can hide a broken animation. |
| [Supplies](../art/night/supplies.png) | Cases, canvas bag, steel shield, strapped crate and painted wood. The first pass was too big and saturated. Smaller, cooler props retain the fan, snowflake, cross and chevrons. | A gentle two-second halo identifies pickups. Signs stay unlit. The crate lights on landing. Check readability while running, including the dim part of the pulse. |

**Sound has gameplay work to do.** Give shots weight and separate impacts, armor, clean dodges, fusion and signature powers by ear. Preserve the boss warning over sustained fire. The old short loop wore out quickly. Keep Oak Forest in the menu, use longer location-specific music with rotating restart phrases and let victory and defeat resolve differently. Listen through consecutive retries with music and effects adjusted separately. Simulated time cannot judge this.

## Working with future chats

1. Start with the player's problem and a single observable change. Use [AGENTS.md](../AGENTS.md) for model budget, checks and handoff. Follow live scene wiring. Older scripts and proposals can describe superseded behavior.
2. For a new visual direction, compare a few concepts against the same gameplay backdrop before generating sheets. Reuse the approved references. Follow the [asset workflow](reboot.md#asset-workflow), then show a running capture at normal scale. For motion and sound, do a real-time pass.
3. Keep the cost of iteration low. A focused implementation chat and targeted checks usually suffice. Run the integrated audit for combat, transitions and sprites. The last local audit through this baseline passed 369 checks. Count changes are expected as coverage grows.
4. Distinguish local, pushed, deployed and verified in browser. A push alone once left the player looking at an apparently unchanged game. Check which revision is served before diagnosing gameplay. Respect requests to skip waiting for builds.
5. Record future decisions with the motivating observation, what changed and what remains uncertain. Preserve this snapshot and link the next review from the README. Keep raw conversations out of source control.

**Still unproven** · Do players switch voluntarily under pressure? Can they infer the high sweep and workshop sequence without reading the guide? Does the first run feel fair with standard gear? Does the garage inspire a different second run? Start [the next experiment](phase-two.md) with these questions.
