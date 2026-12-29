# Owlboys: Night Shift · Project status

Last reviewed: 29 December 2026. HUD implementation reviewed at [`dec558f`](https://github.com/eirikdal/archi/commit/dec558f) and integrated into `main` at [`b7fcd24`](https://github.com/eirikdal/archi/commit/b7fcd24f84e09614e399b89ae62113967c04a66b). Check current `main` before starting the next change.

## Direction

A playable PC-first Godot 4.8 pixel-art action game about two partners helping people. The core design question is whether players choose partners deliberately, read threats and combine their abilities, rather than simply holding fire. Preserve playable missions and the existing tone while expanding variety.

## Current state

- Lviv (Oak Forest and bridge) and Kyiv (defense and extraction) have playable routes, retries, garage progression and standard-gear testing.
- Milestone 21.1 is implemented in the baseline: one-button partner assists and direct Teamwork finishers. Earlier 19.3–19.4 controls are historical; see the current [phase-two plan](phase-two.md#211--partner-assists-and-direct-finishers).
- Assists give distinct choices. Rys exposes a shield for follow-up fire. Sova can stop a marksman shot while Rys advances. The gold move name signals a change, but gives no advance indication that E will spend the meter and swap heroes. The web controls footer omits E. The active hero name and HP use separate areas above the health bar. The web export had been placing the labels at the same origin.
- Real iPad touch controls/native iPad export are not verified. Keep them separate from the current PC combat pass.

## Verification

- HUD implementation, Godot 4.8: `bash tools/check.sh --audit` passed with zero failures. The new assertions cover Sova and Rys at 100 and 75 HP after entering via Start. The same short test against the baseline Web pack failed all four HUD assertions. It passed against the updated Web pack.
- Played the running local Web export through Start in Chromium with SwiftShader. Both labels were readable for both heroes at 100 and 80 HP in a 1152×648 browser viewport. Checked both heroes at 100 and 75 HP in native Godot at 1152×648 windowed and 1600×900 fullscreen. The native capture script reported resources still in use at shutdown after all eight captures. The Web shell's fullscreen control was unverified. These checks did not assess audio or game feel.

- At `fbefd85` (docs only since the implementation above), Godot 4.8 `bash tools/check.sh --audit` passed with zero failures. A temporary Kyiv scene test confirmed both assists against the carrier and marksman and both handoffs with a preset full meter.
- In a 45 s simulated Kyiv street run with standard kits, frequent E attempts and no optional relay, Teamwork filled at 18.5 and 42.8 s. Both finishers fired. A separate modified run failed the scripted relay sequence after switching to Rys. The stock audit passes that sequence. No tuning conclusion from one route.
- Played the existing [web export](https://github.com/eirikdal/archi/commit/3978012b11cbeaddd42bc49e354530c14d3b0d37) locally in Chromium/SwiftShader with keyboard input, 1152×648 window, standard kits. Used Start and Continue to Kyiv (isolated save with Lviv cleared). Five Rys assists froze the rifleman and charged Death From Above. E spent the meter and switched to Rys, who then called Sova near the marksman. Shield exposure, exact interception and Alley-Oop were verified in simulation only. No uncoached human, audio, fullscreen or recovery-bar assessment.
- The repository currently auto-publishes a web export on pushes to main and pull requests targeting main. The owner treats this web build as their test version and accepts the automatic deployment of verified main changes. A separate public release needs its own decision; changing the release workflow is a separate task.

## Next tasks (recommended, not automatically authorised)

1. **Uncoached cue test:** Start Kyiv with standard kits, let a new player build full Teamwork with assists, then ask what pressing gold E will do before they use it. Check whether they anticipate the switch and can choose when to spend Teamwork.
2. **Recovery bar:** Observe it under fire before proposing any timing or visual changes.
3. **21.2 cinematic finishers, then 21.3 enemy reactions:** take one at a time, following the acceptance questions in [phase two](phase-two.md). Pause for an integrated playtest before the broader 21.4+ expansion. If the owner chooses a different priority, update this list.

## Start the next chat

Read this file and [AGENTS.md](../AGENTS.md), check the current branch and relevant plan. Ask for or take exactly one authorised task from the list. Update this snapshot at handoff with the reviewed implementation commit, result/verification (including failures or limits), remaining issue and recommended next task. Keep detailed historical design rationale in [first reboot](first-reboot.md) and the roadmap in [phase two](phase-two.md).
