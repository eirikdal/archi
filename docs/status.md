# Owlboys: Night Shift · Project status

Last reviewed 29 December 2026. Reviewed implementation [d660789](https://github.com/eirikdal/archi/commit/d660789) includes the first playable 21.4 pass.

## Direction

A playable PC-first Godot 4.8 pixel-art action game about two partners helping people. The core design question is whether players choose partners deliberately, read threats and combine their abilities, rather than simply holding fire. Preserve playable missions and the existing tone while expanding variety.

## Current state

- Lviv (Oak Forest and bridge) and Kyiv (defense and extraction) have playable routes, retries, garage progression and standard-gear testing.
- Milestone 21.1 is implemented in the baseline: one-button partner assists and direct Teamwork finishers. Earlier 19.3–19.4 controls are historical; see the current [phase-two plan](phase-two.md#211--partner-assists-and-direct-finishers).
- Assists give distinct choices. Rys exposes a shield for follow-up fire. Sova can stop a marksman shot while Rys advances. At full Teamwork, the gold E line says “Spend all · Switch to Rys” or “Spend all · Switch to Sova”, followed by the finisher name. Normal assists still name the partner. The web footer lists C and E. The active hero name and HP use separate areas above the health bar.
- Real iPad touch controls/native iPad export are not verified. Keep them separate from the current PC combat pass.

## 21.4 · Rys claws and pounce

- With either kit, tap **C** to swipe in front of Rys or dive diagonally once per landing. One exposed soldier or drone takes 8 damage within 34 px. A hit opens ordinary Crossfire for 1.35 s. A pounce hit also rebounds, preserving any unused air jump. The 0.36 s claw cooldown is independent of Q and E. There is no invulnerability. Armor can block the hit. Bosses and winches still use their existing rules.
- Godot 4.8 stable on Linux. Baseline `bash tools/check.sh --import` passed. Final `bash tools/check.sh` passed 37 checks, including 11 new checks covering armor, held input, Sova follow-up, air jump, a miss against the first log and switching. The first audit hit the 38,000-frame cap at the street epilogue and reported resources in use on forced exit. Increased both runners to 39,000 frames. `bash tools/check.sh --audit` passed all 511 checks with no engine errors, including standard kits, both Kyiv routes, assists and finishers. Windows runner untested.
- Re-exported Web with writable XDG config after the first editor settings errors. Clean export. Chromium/SwiftShader at 1152×648 via Enter → Oak Forest with keyboard input, no staged enemies. Switched to Rys, saw the three teal arcs on a grounded C, jumped the log, pounced on the first rifleman and saw the rebound, air jump ready, gold Crossfire countdown and switch to Sova on 1. The C hint fits in Options and the footer. Existing arrow glyphs in Options appeared as boxes in Chromium. Software rendering sampled only a few frames of the sweep.
- [CI](https://github.com/eirikdal/archi/actions/runs/52493799251) and [Pages](https://github.com/eirikdal/archi/actions/runs/52494060774) passed. CI logged missing fontconfig support during export. The [served build](https://eirikdal.github.io/archi/) returned the new footer and an `index.pck` matching Git blob `c2bd80a` in [gh-pages cf7f2f0](https://github.com/eirikdal/archi/commit/cf7f2f0) from `d660789`. Repeated Enter, 2, grounded C, run, jump, pounce, rebound and 1 for Sova on Pages. The isolated Chromium test ignored certificate errors after a local trust failure. The separate pack check used curl with normal TLS verification.
- Human feel tests for 21.2–21.4 are deferred. Audio, crowded fights and whether players choose this over held fire remain unverified. No known blocker.

## 21.3 · Light infantry reactions

- Ground riflemen and assault troops recoil on hits. A rushing soldier shifts back while keeping his warning lean. With Sova active, white E lifts these targets 11 px for 0.60 s within the existing 1.6 s freeze. Their collision moves with them. A standing rifle shot still connects near the apex. They land at their original position. No changes to damage, attack timers, gold E, boss phases or controls.
- Godot 4.8 stable on Linux. Baseline `bash tools/check.sh --import` passed. The first audit caught a lost charge warning and inconsistent single-frame fire input. Preserving the lean and holding shoot for two physics ticks resolved both. Final `bash tools/check.sh --audit` passed 500 checks with no engine errors, including both lifts, four damage per airborne hit, landing, resumed attacks and both finishers.
- Captured both targets at 1152×648 through the configured menu → Enter → Oak Forest. A temporary fixed-clock pilot ended the radio, isolated each enemy, positioned Sova 115 px away and used E and shoot. All eight checks passed. Only the temporary capture reported music resources still in use on shutdown (PineWatch.wav and OakForestV2.mp3).
- [CI](https://github.com/eirikdal/archi/actions/runs/52486096935) and [Pages](https://github.com/eirikdal/archi/actions/runs/52486390335) passed. The served `index.pck` matched Git blob `e30b4ce` in [gh-pages 59f49b8](https://github.com/eirikdal/archi/commit/59f49b8) from `7fdcd80`.
- Played the deployed test site in Chromium/SwiftShader via Enter → Oak Forest with keyboard input. Jumped the first log, used E and X against the first rifleman and saw Teamwork charge, Sova stay active, the target lose health and fire again after thaw.
- Human playtests of 21.2 and 21.3 are still pending. Crowded fights, perceived timing and audio need player judgment. No blocker identified for this pilot.

## 21.2 · First finisher pass

- Death From Above puts Sova high behind Rys. Three descending ice trails mark the hit with a vertical camera kick and lower fusion tone. The Alley-Oop sends Rys forward above Sova’s single gold shot, with horizontal recoil and a higher tone. The controlled hero stays at the player position. Damage and control transfer still happen on E, with the existing 85 ms half-speed beat.
- Godot 4.8 stable, Linux. Baseline `bash tools/check.sh --import` passed. Final `bash tools/check.sh --audit` passed 492 checks with no engine errors, including both damage and switch cases, camera direction and reset after switching.
- Native 1152×648 captures via the configured main scene → Enter → Oak Forest, using a temporary fixed-clock pilot that ended the radio, staged a stationary heavy and filled Teamwork before each E. Both prompts switched to the expected hero with zero meter. The capture harness reported a resource still in use at shutdown before and after the change. Verbose output identified OakForestV2.mp3. The audit exited cleanly.
- No blocking gameplay issue observed. Real-time feel, audio mix, crowded encounters and this pass in the Web build still need review. The gold prompt still needs an uncoached player.

## Teamwork HUD verification

- Godot 4.8 `bash tools/check.sh --audit` passed with zero failures and no engine errors. The audit checks the white assist text and the gold cost, switch and finisher text for both heroes. Both E finishers emptied Teamwork and handed control to the named partner.
- Exported Web with Godot 4.8 and played in Chromium/SwiftShader at a 1152×648 browser viewport. Via Start → Oak Forest, checked both white assist prompts. Via Continue → Kyiv with an isolated save and standard kits, five Rys assists filled the meter. Checked the gold line as Sova, switched to Rys with 2, and checked the gold line again. The next E emptied Teamwork, switched Rys to Sova and restored “E • Rys Assist”. The reverse handoff was verified in the audit.
- [CI](https://github.com/eirikdal/archi/actions/runs/52480133056) passed for [32a877f](https://github.com/eirikdal/archi/commit/32a877f). GitHub Pages reported a successful build for [480119b](https://github.com/eirikdal/archi/commit/480119b), and the served `index.pck` matched that deployment's Git blob.
- An uncoached first-time player test is still pending.

## Previous combat readability review

Played the [owner’s Pages build](https://eirikdal.github.io/archi/) with Playwright keyboard input in Chromium/SwiftShader at 1152×648. Godot reported 4.8 stable. The served `index.pck` matched the Git blob at [gh-pages 7ed84fd](https://github.com/eirikdal/archi/commit/7ed84fd), deployed from [b7fcd24](https://github.com/eirikdal/archi/commit/b7fcd24). Checked with `git hash-object --stdin`, `git ls-tree` and `git diff --stat b7fcd24..f847c68`.

- **E changes visibly, but the cost and switch are easy to miss.** Via Continue • Kyiv (isolated save with Lviv cleared, standard kits), crouched opposite the first rifleman. Each of four Rys assists left Sova in control and showed a countdown. On the fifth, the teal bar turned gold and “E • DEATH FROM ABOVE” replaced the countdown immediately. It stayed visible while the rifleman resumed firing. The next E emptied the bar, changed Rifle to Slug Carbine and showed Rys with “E • Sova Assist”. At the exact moment the partner matters most, his name disappears from the prompt. The gold reads as an upgrade to the familiar call. The handoff only became explicit after pressing E.
- **Recovery is easier to follow than to time precisely.** Via Start → Oak Forest → Retry Mission, held X facing away to keep the first shooter alive. In successive frames the small orange bar filled above Sova even during red damage flashes, then vanished as fire resumed. Its position helps separate it from the dashed incoming fire. The next shot was clearer confirmation than the disappearing bar. With X held, firing resumed automatically. The existing 1.10 s burst and 0.38 s pause are source values, unchanged.
- **Limits.** Informed design review from browser captures. Software rendering sampled only a few frames per pause. Exact real-time perception, released-trigger timing, audio, the reverse finisher and busy multi-enemy fights remain unverified in this pass. No uncoached human test. No gameplay edits or new audit run.

## Earlier verification

- HUD implementation, Godot 4.8: `bash tools/check.sh --audit` passed with zero failures. The new assertions cover Sova and Rys at 100 and 75 HP after entering via Start. The same short test against the baseline Web pack failed all four HUD assertions. It passed against the updated Web pack.
- Played the running local Web export through Start in Chromium with SwiftShader. Both labels were readable for both heroes at 100 and 80 HP in a 1152×648 browser viewport. Checked both heroes at 100 and 75 HP in native Godot at 1152×648 windowed and 1600×900 fullscreen. The native capture script reported resources still in use at shutdown after all eight captures. The Web shell's fullscreen control was unverified. These checks did not assess audio or game feel.

- At `fbefd85` (docs only since the implementation above), Godot 4.8 `bash tools/check.sh --audit` passed with zero failures. A temporary Kyiv scene test confirmed both assists against the carrier and marksman and both handoffs with a preset full meter.
- In a 45 s simulated Kyiv street run with standard kits, frequent E attempts and no optional relay, Teamwork filled at 18.5 and 42.8 s. Both finishers fired. A separate modified run failed the scripted relay sequence after switching to Rys. The stock audit passes that sequence. No tuning conclusion from one route.
- Played the existing [web export](https://github.com/eirikdal/archi/commit/3978012b11cbeaddd42bc49e354530c14d3b0d37) locally in Chromium/SwiftShader with keyboard input, 1152×648 window, standard kits. Used Start and Continue to Kyiv (isolated save with Lviv cleared). Five Rys assists froze the rifleman and charged Death From Above. E spent the meter and switched to Rys, who then called Sova near the marksman. Shield exposure, exact interception and Alley-Oop were verified in simulation only. No uncoached human, audio, fullscreen or recovery-bar assessment.
- The repository currently auto-publishes a web export on pushes to main and pull requests targeting main. The owner treats this web build as their test version and accepts the automatic deployment of verified main changes. A separate public release needs its own decision; changing the release workflow is a separate task.

## One recommended next step

Playtest just the first Oak Forest patrol with standard gear. Compare holding fire with jumping toward the rifleman, tapping C near the apex and choosing between Space and 1 after impact. Ask “What did the bounce let you do next?” Check whether the opening is visible before tuning the timing. Keep 21.5 separate.

## Start the next chat

Read this file and [AGENTS.md](../AGENTS.md), check the current branch and relevant plan. Ask for or take exactly one authorised task at a time. Update this snapshot at handoff with the reviewed implementation commit, result/verification (including failures or limits), remaining issue and recommended next task. Keep detailed historical design rationale in [first reboot](first-reboot.md) and the roadmap in [phase two](phase-two.md).
