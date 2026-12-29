# Owlboys: Night Shift · Project status

Last reviewed: 29 December 2026. Implementation baseline: [`ced6647`](https://github.com/eirikdal/archi/commit/ced66472d949fc3e2e9105b1597f416483a5f69b). This is a snapshot, not a guarantee about newer commits; check current `main`.

## Direction

A playable PC-first Godot 4.8 pixel-art action game about two partners helping people. The core design question is whether players choose partners deliberately, read threats and combine their abilities, rather than simply holding fire. Preserve playable missions and the existing tone while expanding variety.

## Current state

- Lviv (Oak Forest and bridge) and Kyiv (defense and extraction) have playable routes, retries, garage progression and standard-gear testing.
- Milestone 21.1 is implemented in the baseline: one-button partner assists and direct Teamwork finishers. Earlier 19.3–19.4 controls are historical; see the current [phase-two plan](phase-two.md#211--partner-assists-and-direct-finishers).
- Assists give distinct choices. Rys exposes a shield for follow-up fire. Sova can stop a marksman shot while Rys advances. The gold move name signals a change, but gives no advance indication that E will spend the meter and swap heroes. The web controls footer omits E. Both hero names overlap HP at 1152×648.
- Real iPad touch controls/native iPad export are not verified. Keep them separate from the current PC combat pass.

## Verification

- At `fbefd85` (docs only since the implementation above), Godot 4.8 `bash tools/check.sh --audit` passed with zero failures. A temporary Kyiv scene test confirmed both assists against the carrier and marksman and both handoffs with a preset full meter.
- In a 45 s simulated Kyiv street run with standard kits, frequent E attempts and no optional relay, Teamwork filled at 18.5 and 42.8 s. Both finishers fired. A separate modified run failed the scripted relay sequence after switching to Rys. The stock audit passes that sequence. No tuning conclusion from one route.
- Played the existing [web export](https://github.com/eirikdal/archi/commit/3978012b11cbeaddd42bc49e354530c14d3b0d37) locally in Chromium/SwiftShader with keyboard input, 1152×648 window, standard kits. Used Start and Continue to Kyiv (isolated save with Lviv cleared). Five Rys assists froze the rifleman and charged Death From Above. E spent the meter and switched to Rys, who then called Sova near the marksman. Shield exposure, exact interception and Alley-Oop were verified in simulation only. No uncoached human, audio, fullscreen or recovery-bar assessment.
- The repository currently auto-publishes a web export on pushes to main and pull requests targeting main. Do not create an unintended public build; distinguish a private preview from a deployment. Changing the release workflow is a separate task.

## Next tasks (recommended, not automatically authorised)

1. **HUD readability:** Separate hero names and HP for both heroes, then check windowed and fullscreen. Recheck the recovery bar under fire before changing it.
2. **Uncoached cue test:** Ask a new player what pressing gold E will do before they use it. Check whether they anticipate the switch and can choose when to spend Teamwork.
3. **21.2 cinematic finishers, then 21.3 enemy reactions:** take one at a time, following the acceptance questions in [phase two](phase-two.md). Pause for an integrated playtest before the broader 21.4+ expansion. If the owner chooses a different priority, update this list.

## Start the next chat

Read this file and [AGENTS.md](../AGENTS.md), check the current branch and relevant plan. Ask for or take exactly one authorised task from the list. Update this snapshot at handoff with the reviewed implementation commit, result/verification (including failures or limits), remaining issue and recommended next task. Keep detailed historical design rationale in [first reboot](first-reboot.md) and the roadmap in [phase two](phase-two.md).
