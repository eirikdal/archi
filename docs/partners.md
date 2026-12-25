# Owlboys: Night Shift · The last bus and the next shift

## The bus route

Petro drives the Owlboys wherever a call comes from. Each mission answers one person’s request and shows how that helps the community resist the invasion. The bus carries their gear, their passengers and the consequences of the last call. Keep the jokes dry and let the passengers have the last word.

1. **Epilogue.** Show the result on the ground. Let someone the player helped react to a decision they made. Finish the rescue even if the player skips the scene.
2. **Garage.** Bank progress and rewards, let the player see and change both kits, and offer the next destination alongside Retry and Menu. A defeat offers another attempt at the same stop.
3. **Next call.** Stay in the garage after the player packs. Give the caller a distinct voice and an immediate problem. Let the crew respond and board the bus.
4. **Across Ukraine.** Start with the country in view. Follow the moving bus and the red line to the next city. The ticket names the next mission. A fresh Enter skips just the current scene.
5. **Arrival.** Start the level with the player in control. Use the live setting, a few bubbles and radio effects to establish the local problem and show the first choice. Running ahead ends the exchange. Retry skips travel and the intro.

The first mission opens directly in the forest. The last available mission ends in the garage. Keep [the itinerary](../scripts/Campaign.gd) in play order. Each new destination supplies its city, map point, incoming road, call and playable scene. Give that scene its own encounter, arrival lines and epilogue, then test both continuous play and title-screen resume. Preserve the order of released stops because garage saves refer to their indices.

## Original partner proposals

> Milestones 12–15 were implemented with revisions. See the [handoff](first-reboot.md) for the resulting decisions, including the garage flow and cat placement. The [phase two proposal](phase-two.md) develops the return trip suggested in milestone 16.

The goal is for players to see an incoming volley and think about what they could do with it. Let Sova turn it back on the shooter. Let Rys get behind the line and take the squad apart. Let a well-timed switch join those actions together.

These are proposed playtests. Timings are starting values. Ship each step separately so we can judge the feel before building levels around it.

## 12 · The last bus

After the tank falls on a full mission win, hold on the quiet bridge for about 12 seconds. Let the engine tick as the smoke clears. Petro's headlights sweep over both heroes. Six lit windows pass, a small hand waves and Rys waves back. Use the opening radio's lettering and chirp.

> **Rys**  All six families?
>
> **Petro**  Safe. Tell your мама I'll be late.
>
> **Rys**  You're going back?
>
> **Petro**  Bus goes both ways, Rys.

A tractor putters into frame towing a very small trailer. Cut to the existing results screen. If the player reached the rooftop cat, let it ride beside Petro.

Keep combat stopped throughout. Allow a fresh press of Enter to skip, so held fire never skips the scene. Defeat and local debug rematches go straight to the garage. Verify skip and natural completion give identical rewards and leave retry, rematch and menu working.

## 13 · Make each Q worth saving

Replace Wing Burst with **Mirror Wing**. Keep Sova's normal rifle for the first test. The interesting cost is giving up fire to catch a volley. Rys keeps his double jump. Start with the existing shared six-second cooldown so choosing one power commits the team. Show both hero icons, the available power and a clear ready cue.

| Power | What the player does | What makes it feel powerful |
| --- | --- | --- |
| Sova · Mirror Wing | Tap Q to unfurl a forward shield for 1.2 seconds. Face the incoming burst. Movement slows and firing stops. | Every frontal tracer streaks back toward its shooter, even above Sova. A full burst should drop its gunner through frontal armor. A gold feather flashes at each catch. Build a rising metallic chord and give the first impact a brief pause. |
| Rys · Lynx Strike | Q launches the existing protected dash on the ground or in the air. Pass through a group to strike each enemy once. Keep the extra jump. | A teal claw trail snaps shut behind Rys. Clear ordinary infantry and drones in one pass and stagger a heavy. Give the final hit a bass accent and show a safe landing point. |

**Give timing an extra payoff.** Catch a shot in the first 0.25 seconds to open the existing 1.35-second Crossfire switch window once per cast. Hold the prompt through shield recovery. Switching ends the shield. Rys's incoming freeze clears nearby tracers and pins survivors. It works while Q recharges. Keep the reverse combination too, where Rys dodges and tags Sova for a piercing shot.

**Keep the tank interesting.** A perfect catch returns a cannon shell for a heavy hit and exposes the tank. A late shield blocks the shell without exposure. Lynx Strike can rip through the drones or spend an exposed opening on a heavy hit. Respect existing phase limits. Ground blasts, rear attacks and the sustained sweep bypass the shield. Telegraph those attacks with distinct shapes and sound. Preserve the single-hit pickup as insurance after active defenses fail.

**First playable test.** Reuse one forest gunner, a drone and the bridge. Try early, perfect and late shields, then clear the same patrol with Rys. Check for reflected shots hitting twice, lost shooters, cooldown resets on swaps, dash clipping and damage after victory. A player should be able to name a moment they would save each Q for. If everyone waits behind Sova, tune the firing lock or the enemy mix first.

## 14 · The relay at the bus stop

Build one optional puzzle by the village workshop. Keep the street open. The heroes occupy one position, so make their actions leave something useful behind.

1. A cable runs from a dark rooftop winch to a street receiver. A sentry fires a repeating, clearly marked pulse. Its beam briefly lights the cable.
2. As Sova, face the sentry and reflect a pulse. The receiver sits on the return path and intercepts the shot. The cable lights up and a maintenance ladder drops halfway. Any successful reflection works.
3. Switch to Rys, double jump from the ladder and dash across the roof to release a supply crate. The winch stays powered while Q recharges. The crate falls to street level so the reward is easy to collect.

Make the pulse source independent of killable enemies. Allow retries without damage during the lesson. A missed jump should cost seconds. Keep the existing cat route accessible. Test whether a first-time player follows the cable without a text box.

If that works, reverse the order in a second encounter. Rys reaches a high switch and lowers a metal screen. Sova uses its cover to face a gunner on the opposite side. Save timed versions for optional mastery challenges.

## 15 · Pack for the next call

Open the equipment board automatically in the garage after the mission. Pick one attachment per hero, with a useful default and a one-button start. Preview each choice in a short looping demonstration. Let players change their minds freely.

| Earned from | Choice | Tradeoff |
| --- | --- | --- |
| Petro's first rescue | Sova's wide wing | Catch a wider angle but shorten the shield duration. |
| Workshop crate | Rys's braking claws | Tap again to stop the dash with a shockwave, trading reach for control. |
| First clean shell return | Sova's tuned mirror | Extend the perfect window in exchange for a shorter total guard. |

Keep Spread, Freeze and fusion as discoveries during the run. Both base heroes can solve every required puzzle. Bank unique finds on collection and mission rewards on victory, once each. Show new gear in the garage. Retry keeps the selected kit and resets field pickups. Local debug rematches preserve the current battle setup. Verify saves across desktop restart and browser reload, handle unavailable storage, and let old saves start with defaults.

## 16 · One More Stop

After the Lviv bridge rescue, a radio operator outside Kyiv calls from a village checkpoint. Petro drives east overnight. At dawn the heroes head left on foot, either clearing the guards for the bus or operating a winch above the street. Olha takes her radio along for the ride. The [pickup](../scenes/DawnEpilogue.gd) remembers which route opened the gate.

Play the route with default gear and both earned kits. Watch for different decisions, especially whether players switch voluntarily outside the puzzle. If the same approach wins every time, improve the encounter before adding more equipment.
