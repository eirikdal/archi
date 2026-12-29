# Phase two · Combat expansion

For the current baseline, verification and next bounded task, start with [project status](status.md). This file is the detailed design roadmap; proposals are not automatic instructions to implement.

## 19.1 · Crouch and drop

Hold S or Down to plant your feet and aim low. Turn, fire or switch partners in place. Hold Down through a slide to finish in a crouch. Down and Space drops through the current one-way deck. Solid ground still supports a normal jump. Rys keeps his midair jump after dropping.

Playtest the second lookout and Kyiv’s raised rail yard step. Can you drop onto the intended level, turn and fire immediately? On the bridge, try crouch fire during the high sweep, then dodge a shell. Check that players can tell when staying low is safe.

## 19.2 · Vertical combat

Kyiv opens with a high burst that crouch fire answers. A rifleman past the checkpoint shoots low, giving the player a reason to jump. The first station wave alternates high, low and high with time to read each new lane. The west rail deck has a sentry whose fire stays at deck height. Use the one-way deck to drop below it or take the street. The barrel points into the dashed warning line, and the tracer follows that line.

Playtest the first defense wave with standard gear. Does the barrel and tracer height give you enough time to switch from crouch to jump and back? Evaluate Rys’s movement before prototyping an additional pounce.

## 19.3 · Tag-team prototypes

> Historical controls for 19.3 and 19.4. See 21.1 for the current E input and [play guide](../README.md#call-your-partner-with-e).

A perfect combat reflection opens Death From Above on **2**. Rys dives at a nearby enemy ahead and keeps his freezing Crossfire. A connected Lynx Strike opens The Alley-Oop on **1**. Sova uses the switch to concentrate his burst on one nearby target. Both use the existing 1.35-second tag window and the shared signature cooldown. The bridge keeps its existing Crossfire damage.

Try Death From Above against the final station wave and The Alley-Oop against a compact patrol. Watch whether each trigger is readable and whether the switch feels timely. Compare both with a clean-dodge Crossfire before tuning charge and damage in 19.4.

## 19.4 · Teamwork and balance

Both heroes share a 100-point meter. A clean combat dodge earns 10, a perfect combat reflection earns 15 once per guard, useful ordinary Crossfire earns 20, and a guard break earns 10. Infantry only grant the armor reward once. The charge travels from the forest to the bridge and resets when a mission starts or retries.

At full charge, a perfect combat reflection or a landed Lynx Strike opens the matching tag-team move. Switch during the existing 1.35-second window to spend the charge on a reachable target. A dodge still opens ordinary Crossfire. Against the bridge tank, a charged attack adds up to four damage and respects the existing counter limit. Charged hits have a brief slowdown, a deeper cue and a second pose in the aerial follow-up.

Playtest the first forest-to-bridge run and the final Kyiv station wave with standard gear. Watch how often the player earns a full meter, whether they find a setup before the fight ends, and whether a particular opening dominates.

## 20 · Helicopter extraction

After the station defense, Olha waits at the bus stop while the crew clears the extraction lane. The rotorcraft passes low with three high shots, climbs for two separately marked missile strikes, then lands damaged and fires four alternating shots. Each opening has a visible damage budget. The grounded phase gives the shortest opening. Sova can return a tracer to open the hull early. Rys can use a second jump to stay at vent height. A charged tag-team hit can open the hull at close range.

On defeat, the rotorcraft loses power, skids west and comes to rest before the lane opens. The epilogue holds on the smoky stop as Olha and the crew board the bus and she calls in from aboard.

The signal box is the retry point before extraction. Once the rotorcraft arrives, a defeat offers a fresh attempt from the bus stop.

## 21 · Campaign pacing, audio and difficulty

Standard-garage-gear runs cover Lviv through the bridge and Kyiv through both checkpoint routes. The helicopter trials use the basic weapons. Lviv reached the bridge in about 59 simulated seconds. The full run took about 96 seconds including the pickup scene.

Extraction now has its own retry. It preserves the checkpoint route and field weapon, starts the rotorcraft at full hull, and skips the station defense and westbound patrols. The grounded helicopter leaves more time to land after a low shot and gives both basic weapons a slightly longer opening.

Combat music sits 3 dB lower. The new Warnings bus routes raised windup and lock cues through Effects. The two missile marks use the brighter lock sound at different pitches. In a captured overlap test with music and two weapons firing, the tuned mix peaked at −6.6 dBFS with no clipped samples. Check cue recognition and overall balance by ear during a full playthrough.

## 21.1 · Partner assists and direct finishers

Press **E** for an assist while keeping control. Rys freezes up to three targets and exposes shields. Sova intercepts hostile tracers and fires six damage at each of up to two targets. A successful assist earns 20 Teamwork and starts a shared three-second assist cooldown (21.7) independent of Q. Empty calls cost nothing.

At 100 Teamwork, **E** calls Death From Above as Sova or The Alley-Oop as Rys and hands control to the incoming partner. It bypasses assist cooldown and requires neither a signature move nor a timed switch. Infantry and drone targets must be in sight within 225 pixels. Bosses retain their existing range and damage limits. Timed switches on **1 / 2** keep ordinary Crossfire and never spend Teamwork.

Playtest Kyiv’s shield carrier and marksman with standard gear. Can a new player use Rys to expose the carrier, use Sova to cover an approach and recognize a charged E without reading the controls? Check how often finishers become available before tuning rewards. The earlier 30–45 second target felt too slow. See 21.7 for the opening benchmark.

## Next milestones · Combat and mission variety

- **21.2 · Cinematic finishers.** Give each move distinct two-hero choreography, impact timing, camera and audio. Keep the interruption short.
- **21.3 · Enemy reactions.** Stagger, launch, knockback and collisions. Let Rys launch enemies for Sova to shoot. Limit boss reactions.
- **Playtest checkpoint (deferred).** The owner chose to continue 21.4 without waiting for a manual playtest. When available, watch whether players voluntarily chain assists, switches and follow-up shots, and can distinguish a finisher from an assist. Continue automated regression checks.
- **21.4 · Rys.** Pounces, close-range claws and movement chains.
- **21.5 · Sova.** Gliding, precision shots and visible weak points.
- **21.5a · Controller support.** Map all gameplay actions, menus, pause/retry and hero switching to a coherent gamepad layout while retaining keyboard controls. Use shared input actions, sensible dead zones and context-appropriate prompts; handle controller connection and disconnection without losing control. Test Sova's charged aim: deliberate release fires exactly once; controller disconnect or loss of focus cancels the charge without damage or Crossfire, and reconnection requires fresh input. Check results, retry and garage navigation without keyboard fallback. Verify a full playable route and both partner assists/finishers with a controller on PC and the Web test build; verify iPad browser compatibility with a real paired controller when available. Native iPad and touch controls remain separate work. Revisit mapping and comfort in 21.10.
- **21.6 · Environmental combat.** Suspended cargo, power boxes and destructible cover with in-world cues.
- **21.7 · Encounter redesign.** First pass implemented. Eirik found partner actions hard to discover and Teamwork too slow. The first rifleman teaches freeze into precision. Under the first lookout, a runner now closes on the rifleman, making a second target available for a timed switch. Try glide and freeze from the log or flank and pounce from the platform. The first damaging gold shot, claw or pounce per opponent earns 20, and assists recover in three seconds. An active standard-kit opening reached 100 in 6.8 simulated seconds versus 30 points previously. This is a deliberate opening combo, not a target interval for repeated finishers. Next check uncoached discovery and frequency in longer fights. See [status](status.md) for the replay.
- **21.8 · Petro’s moving bus.** Fight on the roof, duck signs and board pursuing vehicles.
- **21.9 · Rescue interactions.** Short optional objectives with visible consequences for passengers and neighborhoods.
- **21.10 · Integrated playtest.** Revisit combat variety, assist frequency, difficulty and feedback across both missions.
- **22 · Garage progression.** First pass implemented. Tuned Mirror can fold into precision and Braking Claws can stop on a Crossfire switch. Compare both with standard gear at the second patrol before expanding the [equipment list](characters.md).

## Earlier return-trip proposal

> **Updated after milestone 19.** The campaign now travels from Lviv to Kyiv for Olha. The original return-trip ideas below are historical. See the [current route](../README.md#take-the-bus-to-kyiv). Milestone 19 adds a marksman and a shield carrier to the approach and pairs them in the final defense wave. Rys’s Crossfire drops the carrier’s frontal shield for a follow-up burst. Play the Kyiv route with standard gear and watch whether the marksman’s cue prompts a dodge or catch, and whether players exploit the dropped shield. The helicopter boss is proposed for milestone 20. Review pacing, audio and difficulty in 21 and garage progression in 22.

**Proposed, awaiting playtest.** The next question is whether a player will switch partners because they see a better way through a fight. Build on the [milestone 16 pitch](partners.md#16--give-the-gear-a-reason-to-exist) and the [first reboot findings](first-reboot.md). Keep the existing full mission playable throughout.

Petro meant it when he said the bus goes both ways. At first light, he heads back for one more passenger. The player knows this street. Now the bus is going the other way and the safest place to stand has changed.

## 16 · One block, two ways through

**First playable change** · Reuse the workshop and bus stop for a roughly one-minute return encounter. Prototype it through a local debug start. Keep the public menu and the first mission’s ending intact while testing.

1. **Set up the choice.** Start on the right with the bus stopped in cover. Frame a gunner, an overhead service platform and a closed street barrier together. A cable runs from a street receiver to a rooftop winch. Leave a safe moment to look. Check leftward camera lead, enemy facing, signs and fire lanes before adding pressure.
2. **Street.** Break the ambush so Petro can drive through. A burst creates a chance to slide and switch for Crossfire. A drone operator behind the gunner makes choosing a target matter. Stagger their attacks so players can see a safe response. Clearing the street lets Petro raise the barrier manually.
3. **Roof.** Reflect a harmless pulse with Sova to power the service platform. Rys can double jump up and strike the winch to open the barrier early. Let cable lights trace the connection. The charge persists, and reaching the winch gives the shared cooldown time to recover. The gunner remains a threat below. Opening the barrier gives the bus a way out without clearing every enemy.
4. **Pay it off.** The bus moves once, by whichever route succeeds first. Use a brief route-specific reaction from Petro. Give the player a quiet moment to see the passenger board. End the prototype there.

Keep Petro safe while waiting. A bus health bar or escort timer would make it harder to tell whether the choice itself is interesting. Use existing gear and enemies. Skip a new boss, skill tree, third hero and major art commission for this test.

### How to judge it

| Trial | Evidence to look for | If it falls short |
| --- | --- | --- |
| Play the current village and bridge once without coaching. | Record the first voluntary swap, what prompted it, a confusing cue and any long stretch of holding fire. | If the current signals are unreadable, repair the specific cue before reusing it. |
| Try the block with standard gear and no walkthrough. | Can a player see a second option, explain the danger and point to the cause of the bus moving? | Adjust sightlines, order of events and sound before adding text. |
| Replay via the other route. | Both routes work from a fresh start. The player can recover from a missed jump or spent Q. The street offers a reason to swap outside the relay. | If everyone stays on one hero and fires, adjust cover, firing angles or recovery gaps. If everyone waits for Q, give them something useful to do during recharge. |
| Compare Wide Wing and Tuned Mirror, then try Braking Claws. | One attachment changes a player's timing, landing spot or preferred route. Both routes remain viable without unlocks. | Revisit the tradeoff or encounter before adding more gear. |

**Automated checks** · Exercise both routes, including simultaneous completion, a missed pulse, backtracking, retry during the release and a fresh start with no unlocks. Assert the bus departs once, the player cannot soft-lock the encounter and the original mission still reaches its epilogue and garage. Run the [project checks](../AGENTS.md) and test actual browser controls and sound before judging feel.

**Decision after 16** · Ask, “When did you want to switch, and what did you expect the other hero to do?” Expand if players can describe a deliberate switch outside the rooftop puzzle and have a reason to try the other route. If the only answer is “the winch required Rys,” revise this block first.

## 17 · Give the return trip its own rhythm

If the block works, build a short second mission around it. Begin with a quiet reversed landmark, make the route choice the centerpiece, then test the same skill once under pressure near the pickup point. End on the passenger and a dry payoff. Use dawn light and a variation of an existing musical theme to mark the change of shift. Play both missions back to back to catch recycled encounters and repetition.

## 18 · Connect the two shifts

Prototype **Continue** in the post-victory garage alongside Retry Mission and Menu. Keep Start immediate and the garage exclusive to mission endings. Decide how a returning player resumes an unlocked mission before committing to the save format. Test old saves, unavailable browser storage, reload, defeat, retry and reward duplication. Review the actual Web build at two window sizes.

**Review the phase** when a player can finish both missions on standard gear, describe a memorable partner play and name a different approach they would try next. Use their answer to choose the next investment.
