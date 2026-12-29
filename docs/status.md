# Owlboys: Night Shift · Project status

Last reviewed: 29 December 2026. Implementation baseline: [`ced6647`](https://github.com/eirikdal/archi/commit/ced66472d949fc3e2e9105b1597f416483a5f69b). This is a snapshot, not a guarantee about newer commits; check current `main`.

## Direction

A playable PC-first Godot 4.8 pixel-art action game about two partners helping people. The core design question is whether players choose partners deliberately, read threats and combine their abilities, rather than simply holding fire. Preserve playable missions and the existing tone while expanding variety.

## Current state

- Lviv (Oak Forest and bridge) and Kyiv (defense and extraction) have playable routes, retries, garage progression and standard-gear testing.
- Milestone 21.1 is implemented in the baseline: one-button partner assists and direct Teamwork finishers. Earlier 19.3–19.4 controls are historical; see the current [phase-two plan](phase-two.md#211--partner-assists-and-direct-finishers).
- A prior keyboard browser playtest reached the first heavy gunner of Oak Forest. Short bursts were useful; the recovery bar was easy to miss under pressure and the hero name/HP text overlapped. This was an older unpinned export, not evidence for the current baseline.
- Real iPad touch controls/native iPad export are not verified. Keep them separate from the current PC combat pass.

## Verification

- Baseline push: [CI run 52472262711](https://github.com/eirikdal/archi/actions/runs/52472262711) was still running when reviewed. Check its final result against the exact commit; do not infer a full gameplay audit from a web export.
- Use the checks and export process in [AGENTS.md](../AGENTS.md). A real keyboard playtest has worked with Firefox/Mesa where Chromium lacked WebGL 2. Use a pinned export; record viewport, actual input and audio checks separately.
- The repository currently auto-publishes a web export on pushes to main and pull requests targeting main. Do not create an unintended public build; distinguish a private preview from a deployment. Changing the release workflow is a separate task.

## Next tasks (recommended, not automatically authorised)

1. **Verify 21.1:** Play the existing assist and finisher flows with standard gear, including a fresh player-facing cue test. Check whether the player understands the assist versus charged finisher without coaching.
2. **Readability pass:** Reproduce the name/HP overlap and recovery-bar readability on the current build. Fix only confirmed problems; test both heroes and windowed/fullscreen. Do not retune firing timing just to address a visual cue.
3. **21.2 cinematic finishers, then 21.3 enemy reactions:** take one at a time, following the acceptance questions in [phase two](phase-two.md). Pause for an integrated playtest before the broader 21.4+ expansion. If the owner chooses a different priority, update this list.

## Start the next chat

Read this file and [AGENTS.md](../AGENTS.md), check the current branch and relevant plan. Ask for or take exactly one authorised task from the list. Update this snapshot at handoff with the reviewed implementation commit, result/verification (including failures or limits), remaining issue and recommended next task. Keep detailed historical design rationale in [first reboot](first-reboot.md) and the roadmap in [phase two](phase-two.md).
