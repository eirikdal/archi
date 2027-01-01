# Owlboys · Cutscene direction

The first mission makes a promise on a roof and keeps it on a bridge. The palace scene lets the player enjoy knowing something the people in charge have yet to discover. The bus made it.

This guide covers the two Lviv scenes the Kyiv callback and Poltava in Godot. See the [campaign bible](story-bible.md) for the full arc. [The field guide](characters.md) covers the heroes. [StoryCutscene.gd](../scenes/StoryCutscene.gd) holds the current script and durations. [StoryStage.gd](../scenes/StoryStage.gd) holds the blocking, camera and sprite regions. Edit spoken lines in StoryCutscene.gd first and carry the changes into the bible.

## Direction for every scene

- Establish where and when we are. Name Ukraine early. Add an intertitle only to orient the player or land a joke. Give the picture time to answer it.
- Track what each side knows. Lviv gives the Ministry two unknowns, Left and Right. Kyiv adds the same bus. Save the network for Poltava. Check the bible and the preceding shot before revealing a name, prop or clue.
- Let Rys volunteer them both. Give Sova the dry, economical reply. Alternate quiet human beats with official farce. Let curiosity earn an occasional visual joke. Never gate progress on it or interrupt a rescue.
- Identify partners by helmet portrait and colour in play. Keep Sova blue and Rys yellow, with one readable line at a time. In staged scenes give the actors room. Check silhouettes and palette against the source sprites and record new art sources here.
- When a combat stance reads wrong, draw a relaxed pose for the scene. Play a thought with a glance, a hand or a shift of weight. Hold still long enough to see the response.
- Start around three seconds for a short staged line. On longer lines, allow a second to find the speaker and roughly 12–15 characters per second to read. Tune by watching. Give a glance or punchline an extra beat when it earns one. Advance automatically when the hold ends. Let Space or West advance early and Enter or South skip. Pause freezes both acting and dialogue. Playable overhead banter stays short, never blocks input and yields to danger.
- Keep the next objective clear after a skip or retry. Watch from the real entry point at normal speed, pause and advance, then inspect rendered screenshots at game scale for eyelines, caption clearance and continuity.

## Current cast and staging

Use titles in palace captions and player-facing transcripts. Velikin is PRESIDENT, Gerasimkin is GENERAL, Blinov is SECRETARY and Grubov is CHEF. Use MINISTER for the foreign minister, who stays silent in this scene. Keep character names in the beat data for poses, colours and sound. The rooftop still labels SOVA and RYS.

ImageGen adapted five supplied portrait references into original transparent pose sheets in [art/night](../art/night). The real names below identify visual inspiration only. The characters, dialogue, photograph, briefing and dinner service are fictional. Keep the source photographs outside the game. Use the existing sheets for visual continuity.

| Character and visual reference | Keep visible at gameplay size | How to play the joke |
| --- | --- | --- |
| Velikin · Vladimir Putin · [sheet](../art/night/velikin.png) | Thinning pale hair, high forehead, small closed mouth, dark suit. Seated facing right at the left head of the table. Chair and figure occupy 82 stage pixels vertically. | He expects people to travel to him. Read, turn the page, look up, hold out a palm. Keep the expression mild. The room does the exaggerating. |
| Gerasimkin · Valery Gerasimov · [sheet](../art/night/gerasimkin.png) | Hatless, grey side part, heavy eyelids, olive uniform, 100 pixels. | He delivers the report with complete confidence. Look sideways at Blinov, study the print, rub a temple. Let “About mathematics” explain the pause. |
| Blinov · Dmitry Peskov · [sheet](../art/night/blinov.png) | Swept sandy grey fringe, neat moustache, charcoal suit, burgundy tie, 95 pixels. | Treat a correction as a courtesy. Hold the photo at chest height, offer it, fold empty hands, raise a finger for a precise qualification. Leave space between “A bus” and “Allegedly.” |
| Foreign minister · Sergey Lavrov · [sheet](../art/night/minister.png) | Long face, thin silver glasses, navy suit, blue tie and folder, 100 pixels. No spoken name yet. | Wait beside the flowers. Start to volunteer an answer just as the second pan lands. Lower the hand, then adjust the glasses. Nobody acknowledges him. |
| Grubov, the Chef · Yevgeny Prigozhin · [sheet](../art/night/grubov.png) | Bald head, red neckerchief, white chef’s coat. Frame separately behind the kitchen counter. | Thunder at the potatoes. Lower the spoon, reach for the red phone and switch immediately to immaculate restaurant manners. |

The waiter carries a tray and supplies a moving measure of the table’s length. Keep him smaller at 88 pixels. The four principal palace actors have distinct silhouettes even with the captions covered. Blinov and the minister both raise a finger. Blinov finishes his correction. The minister never gets to start.

## Play the sequence

1. **Rooftop, about 23 seconds.** Let the partners wait together in relaxed poses. Rys has already promised they will go. Let Sova’s “We go” land before the radio flashes. The player still takes Petro’s call with control in the forest.
2. **Bridge, then residence.** Give the rescue its own ending. Begin the roughly 106-second residence scene after the bus crosses. Start close enough to read a page turn. The title gives away the absurdity of the undisclosed location.
3. **The first pan.** Take 6.5 seconds to travel 1,536 stage pixels on “Yes, Mr President.” The flowers, clock, waiter and minister establish distance. At the far end, the general’s report is twenty minutes old. The photograph is eight minutes old. Give the audience time to do the subtraction.
4. **The long walk.** Blinov retrieves the print and sets off. Cut to “Eleven minutes later” and pick up the walk near Velikin. Match the card to the outstretched hand. The print proves the bus survived. The palace has no names for the two figures yet. Blinov calls them “Left” and “Right” with complete professional confidence. Save any identification for a scene that earns it. Cut to a closer view of the bus for the next question.
5. **The second pan.** The President wants the two people who stopped a tank found. The audience knows what “General” costs now. Start again, travel just 520 pixels in 1.6 seconds and stop by the flowers. During the hold, the minister’s raised finger falls at 0.55 seconds. He straightens his glasses at 1.18 seconds. Keep “Never mind. Get me the Chef.” with Velikin.
6. **Kitchen.** Cut from blue windows to copper pans. Keep the handset on the cradle until Grubov answers. End on “Good evening. How many in your party?” Let the garage own the next input.
7. **Kyiv, about 30 seconds.** Finish boarding first. Cut directly to the Secretary with the photograph. Recognise the two figures before the plate. The President signed the report, so the Secretary finds a way to leave it intact. The Chef did find the pair. Withholding his fee until he stops them changes the contract. Use the two fixed ends of the table, with no pan.

## Intertitles

Orient the player once per journey. LVIV, UKRAINE appears over the rooftop’s caption strip for nearly four seconds. Leave the moving sky and street lights visible. The first trip to the palace opens on a two-line gold card that locates us in Russia and withholds the address. The architects answer over the room. Preserve ELEVEN MINUTES LATER as a single line. Cut straight to the Secretary on the next visit.

The 9.9-second transition includes the original 6.8-second travel map. Stamp the destination at 5.5 seconds and leave the last 3.1 seconds for KYIV, THE FOLLOWING MORNING. It skips with the map. Future map stops supply their own `arrival` in [Campaign.gd](../scripts/Campaign.gd). Use a card to cover distance, a changed season or a comic delay. Pass on it if the next shot already does the job.

## Drawing and timing

Use the early Monkey Island adventures as a reference for staging, colour clusters and comic pauses. Build original Owlboys sets. Keep gilt and reflected light in the room, broad readable shapes on the actors and a few bright pixels on the prop that matters. Check at normal size before adding facial detail. Preserve the smaller ensemble proportions and the red neckerchief from cast option B.

- Godot 4.8 renders a 384 × 168 stage at 3× inside the 1152 × 648 frame. Keep Owl Radio captions and input hints at full resolution outside the stage. Use the existing Effects cues and let silent beats stay silent.
- Each beat contains a shot, seconds, speaker, line and optional action. Use stage time for a reaction that restarts with a line and the shared clock for motion spanning lines. Both respect pause. `hold_seconds` keeps the last pose up for any extra reading time, while the shared clock keeps the scenery alive. Silent moves retain their authored duration. Time radio lines by hand with the same reading budget and keep movement live where available.
- ImageGen adapted the game sprites into unarmed poses for [rooftop.png](../art/night/rooftop.png) under the project owner’s output terms. Downsample with Lanczos, clean the alpha edges and register each lower body in an 80 × 80 cell. Sova looks level, up and down on row one. Seated Rys rests, offers a palm, points to himself and lifts his chin on row two. Keep his boots clear of the radio. Use the beat’s action tag so skipping resets the gesture.
- Draw the hall in world coordinates. Apply the pan once. After mirroring the general, restore the negative camera offset before drawing Blinov. Keep the chair planted across page turns and align Blinov’s hips across the wider handoff cell. The walk uses his first torso over distance-driven legs.
- Treat the photo as one still. Sample a fixed pose for each hero in print coordinates. Keep the live rooftop animation separate. The bus close-up crops the same composition without moving anything inside the frame.
- The minister uses four equal cells in one row. Grubov uses four individually anchored regions in two rows. Keep transparent padding, mipmaps and the checked-in import settings. The original ministry sheet still supplies the waiter and kitchen details. The older gestures sheet is superseded.
- The set uses generated [interiors](../art/night/residence.png), [props](../art/night/table.png) and [supporting cast](../art/night/ministry.png) under the project owner’s OpenAI output terms. Extend the middle tabletop between fixed end caps. Preserve clean sight lines above it.

## Partner portraits

ImageGen adapted the original gameplay helmets from sova.png and rys.png into [partners.png](../art/night/partners.png) under the project owner’s output terms. Keep a plain midnight field, silver swept brow and gold lens for Sova on the left, copper tufts and cyan visor for Rys on the right. Godot reduced the paired image with Lanczos sampling to two 48 × 48 cells. Keep mipmaps off and use nearest filtering.

Use one 30-pixel portrait inside the existing 36-pixel overhead line. Keep the helmet still so it reads during a jump. Signal bars occupy a separate strip when the speaker is absent. A visible speaker gets the pointer instead, including during a handoff. Local radio replies reuse the same art beside the name in the existing tab. Let the actors carry the performance in full cutscenes.

## Off-screen radio callers

The caller shares the existing cream speech bubble. The portrait sits at its left edge, leaving the full two lines of Owl Radio lettering and the pointer to the receiver. A local hero gets the smaller portrait tab. Olha calls into the garage, while Petro answers from the bus. At the Kyiv receiver both voices come over the set. Keep the pickup scenes, overhead banter and palace captions separate.

[callers.png](../art/night/callers.png) is a 96 × 96 atlas. ImageGen created the original square four-pose artwork under the project owner’s output terms. The brief used a midnight background, chunky warm highlights and cool shadows, matched right-facing shoulders, and a fixed head position across each row. Godot reduced the square to 96 pixels with Lanczos sampling. Import without mipmaps and draw each 48 × 48 cell at 2× with nearest filtering before the existing scene zoom.

- Row 0 follows the driver's dark peaked cap from the bridge. Give Petro a cream collar, tired eyes and a short grey beard. His sidelong smile belongs on “Seven” and the tractor request.
- Row 1 follows [Olha's field sprite](../art/night/olha.png). Keep the copper braid, headphones, red jacket and yellow scarf. Save her upward glance for “say it twice.” Hold her level gaze through the battery warning.
- Add a row only when a character actually calls. Register the uppercase speaker in `PORTRAIT_ROWS` in [ForestRadio.gd](../scenes/ForestRadio.gd). Put the speaking pose on the left and a small change of eyes or mouth on the right. Check the chin, hair and collar stay put at the transition.
- In the call data, keep speaker, text and duration. Omit the fourth field for a local line. For a remote line use 0.0 to hold the first pose or a positive number of seconds from the line start to switch once. The existing line countdown controls the pose, so pauses and skips need no extra timers or input handling.
- Review at 1152 × 648 from Start through the lookout jump, Next Call in the garage, and the left-facing Kyiv arrival. Check movement, switching, the skip footer, edge clearance and both reactions. Extend the radio atlas checks in `tools/playtest.gd` when adding rows.

## Production gate

Record each result separately. A green automated run establishes the technical result only.

1. **Technical.** In the project Godot version run the import and audit. Enter from the real title with an isolated profile. Exercise first play, direct and wrong choices, interruption, Skip, Retry and the next playable input. Cover keyboard and controller. Label synthetic inputs and record errors.
2. **Art.** Require finished art for the specific place and action. Block central interactions that still use stand-ins, diagram hands, unattached props or a concept plate pretending to be a playable frame. Check materials, light direction, near and far layers, silhouette, grounded feet, grip, release, scale, legibility and Owl Radio at the normal camera.
3. **Evidence.** Save untouched 1152 × 648 Godot frames of setup, contact, response and return to control beside same-size Lviv and Kyiv references. Record the route, build and any staging. Inspect the frames. Show a continuous 1× take with the game mix and muted. Check overlap, holds, sound sync, the joke and exit in motion. List forced advances and distinguish fixed-clock capture from live playback.
4. **Human review.** Give a first-time player the controls without a walkthrough. Record what they do, what they think changed and where they hesitate. Repeat with sound off and collect field feedback on the intended device. Log open issues and the owner’s decision before using a section as the production benchmark. Screenshots and scripted runs cannot close this step.

## Review a future change

Run `bash tools/check.sh --import --audit` after sprite changes. Start fresh from the title, watch once without advancing, then try Space or West to advance and Enter or South to skip each scene independently. Pause mid-pan. Check that Continue, retry and the bridge rematch bypass the rooftop and that a skip preserves progress, gear and settings. Read the next objective without relying on a skipped line.

Read each line at normal speed while watching the actors. Inspect real screenshots at 3× for foot placement, hand contact and text clearance. Watch the photo from hand to hand. Check the far end after the camera settles, the walking silhouette, the minister’s interrupted gesture and the phone cradle. Try the scene muted. If a new line has to explain a gesture, try holding the pose first.

For later chapters, the table can measure the growing distance between a report and reality. Bring it back when that distance changes. Keep the satire aimed at the officials and give civilians their own uninterrupted moments. Poltava introduces the trolley. The Minister still has no spoken name.

## The garage after the rescue

[Salvage.gd](../ui/Salvage.gd) draws original pixel rows and shapes over the existing doorway at 3×. The trailer is empty space before a clear. From Lviv on, Mykola faces his crescent plate. After Kyiv he changes sides to hold the tarp. Keep the rotor tip above his cap and the tires above the equipment cards. Read Gear.last_cleared on redraw. Completing a stop precedes both skips. Gear already recognises old Wide Wing profiles.

At Kyiv the first question belongs to the route. Olha lifts the set at 10.8 s, opens the channel and asks who needs a lift at 12 s. The lit steps change the acknowledgement alone. Cut to the Secretary for 26.6 s. He now recognises the bus and plate in one breath.

Only after a Kyiv win, move left from Retry to Olha’s radio. StoryCutscene.DISPATCH uses the same clock, captions, advance and skip as the table. StoryStage draws an original receiver and two hands over the garage, with callers.png and partners.png facing in. The red sleeve owns the switch. During Nadia’s first line press Down to wedge the cover. Otherwise the yellow glove holds it from Olha’s first word. Check both poses with sound off. Start pauses. Skip and the natural ending both file the count on the result card. Replay resets the hand. No trip, no new save data.

## Poltava · Room for One More

The Kyiv garage opens with Next Call focused. Right selects the optional radio. Skip on either call returns to its own exit. Check both routes to the depot, including Continue from a Kyiv profile.

[PoltavaStory.gd](../scenes/PoltavaStory.gd) supplies lines and blocking to StoryCutscene and StoryStage. ImageGen created [poltava.png](../art/night/poltava.png) for this chapter. The landscape occupies the first 516 rows. Use the two navy-backed portrait regions below row 522. Nadia faces right with silver hair and keys. Taras faces left under his lifted visor. [Depot.gd](../scenes/Depot.gd) uses original ImageGen artwork extracted and packed for this sequence. depot_pit is the empty workshop. depot_cast holds the Rys poses based on rys_crouch, separate gloves, boots and tools. depot_fields holds the ridge, road and yard. depot_road holds the coaches, sign, lifts, stamped fitting and board hardware. The 384 × 168 stage is presented at 3×. The later route and print still use Village. The later trolley and claw retain their existing drawing code. Mykola and the hook share the garage drawing code. Keep the full-size choice labels below the pit and match the stamped numerals on the tools and fitting.

- 03A. Start on one apparent coach. On “mine” let the other two pull out behind Nadia. Skip goes to the pit with both counts intact.
- 03B. Let the player hold on the tool choice. Wrong tools and questions come back to the match. Check that the number on the fitting matches a tool even after skipping the introduction. Follow the same wrench down and back before the polished line. The short original synthesized steel tap is on Effects. Keep both boots under the chassis and both hands around the tool. The selected hero uses their gameplay jump frames during the lift. Skip straight to the lift and watch the board tip. The distance bar clears during the lift and the mechanic credit clears on takeoff. The first roof belongs to Nadia, the first offer to Petro. The incoming plate settles as the upper-right cue changes to JUMP NOW.
- 03C. Separate the four coaches under the columns. Show the inverted arm before the exchange. The next garage reads the saved result even if both scenes are skipped.
- 03D. Cut from the waiter to the faster trolley. The photograph holds the same two helmet silhouettes on one roof. On the return trip keep the note clear of the Secretary. The silent minister still has no line.
