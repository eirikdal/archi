# Working on Owlboys: Night Shift

Start with `git status --short`. Preserve existing work. Read [README.md](README.md) and [the first reboot handoff](docs/first-reboot.md) for the live game and the reasons behind its design. For planning, consult [project status](docs/status.md) first, then [phase two](docs/phase-two.md). The [original review](docs/reboot.md) and [partner pitches](docs/partners.md) are historical references. Proposals are options. Follow the user's current request when choosing scope.

## Use the AI budget efficiently

The owner prefers economical AI-driven development. Spend the budget on implementation, art and difficult problems. Use the following model preferences when selecting models for new chats or delegated tasks, subject to the owner's instructions and model availability.

| Task | Model | Reasoning |
| --- | --- | --- |
| Routine fixes, scene wiring, configuration and UI | GPT-6.2 Sol | Low |
| Gameplay systems and programming | GPT-6.2 Sol | Medium |
| Complex architecture or difficult bugs that resist a focused attempt | GPT-6.3 Astra | Medium, increase to High when justified |
| Character animation and animation direction | GPT-6.3 Astra | Medium |
| New artwork and image edits | ImageGen | |

- Default to one implementation chat per feature. Use parallel agents only when tasks are independent and the benefit justifies their coordination and context cost.
- Keep each feature small, player-visible and tied to clear acceptance criteria. Use the current repository and its documentation for context. Read historical chats only when needed to resolve a specific question.
- Read the relevant files and test results once. Reuse verified findings, batch independent checks and keep progress reports concise. Investigate failures and rerun affected checks after fixes.
- Run targeted tests during implementation and perform one integrated regression pass before handoff or publication. Repeat the full suite if subsequent changes could affect its results.
- Use short player playtests for creative decisions, visuals and game feel. Deliver a playable result with a concise explanation of what changed and what needs the owner's judgment.

## Working across Codex chats

- Start a fresh implementation chat for one bounded feature, bug or verification task. Begin from the current branch and [project status](docs/status.md), not an earlier chat transcript. Check the linked plan and only the relevant files. An ongoing discussion may propose changes; it does not authorise them automatically.
- Before coding, state the desired outcome, acceptance check and out-of-scope work. If the status snapshot is older than `main`, inspect the intervening changes and use the repository as the source of truth.
- One writer to `main` at a time. Use small sequential commits under the existing push policy; ask before parallel implementation that might overlap or before adopting a different branch/release strategy.
- On handoff, update `docs/status.md`: last reviewed implementation commit, what works, actual verification (command/run and result), what remains unverified, next recommended task and blockers. Update the existing plan only if a decision or priority actually changed. Do not duplicate a changelog or carry an exhaustive chat transcript.
- Correct the status if tests are pending or fail. Do not treat simulator/automated checks as a real-device or human playtest, and distinguish proposed work from explicitly approved work.
- Finish with a short summary, commit/reference, verification and next step. Keep unrelated ideas in the plan, not in the active task.

For narrative work only, read [the scene review guide](docs/narrative-review.md) first and use the [Owlboys narrative skill](.agents/skills/owlboys-narrative/SKILL.md). Check the [campaign bible](docs/story-bible.md) against the live scripts before calling a planned beat playable.

## Animate the action

Before calling a scene production-ready, apply the [production gate](docs/cutscenes.md#production-gate). Require technical checks, finished scene-specific assets without central placeholders, same-resolution Godot comparisons with Lviv and Kyiv, normal-speed sound and muted review, and uncoached human field feedback. Report any open step.

- For future cutscenes, read the [cast and staging guide](docs/cutscenes.md). Use Monkey Island 1 and 2 as references for the overall pixel art direction. Compose the whole frame with deliberate colour clusters, selective highlights, strong pools of light and shadow, and crisp edges in place of soft rendering. Keep richness in the scenery. Simplify character detail only slightly, preserving individual features, proportions, expressive poses and the original Owlboys designs. Keep Owl Radio lettering.

- Start with the strongest existing artwork and the timing that feels best to play. Prefer character-specific pixel poses when they improve the action. A single planted stance or recoil can be enough. Leave details still when extra motion hurts quality, responsiveness or readability.
- Subtle effects are welcome. Let a precise hit spark, frost edge or shot trail carry the action when that reads best. Keep silhouettes, hazards and controls clear. Avoid rapid flashes, heavy shake and cues that depend on color or sound alone.
- Compare against the previous interaction from Start at normal speed, zoom and both facings. Keep the stronger version. See the [asset workflow](docs/reboot.md#asset-workflow).

## Make one change playable

- Prefer subtle in-world animation, lighting and artwork for gameplay hints. Give players room to discover the solution without large written instructions.

- Explain the player-visible outcome in one sentence. Inspect the live scene, scripts, Inspector values, input map and signals before coding. Older chats use speculative paths and an older engine.
- Make the actual file edits, scene wiring, import and tests yourself when implementing. The owner should be able to press F5 and judge the result without assembling code snippets in the editor.
- Use Godot 4.8 and typed GDScript. Keep tunable values near their owner. Prefer local signals for one encounter. Avoid new plugins, global managers and directory reorganizations unless the task needs them.
- The live route is `ui/MainMenu.tscn` → `scenes/Game.tscn` → `scenes/Player.tscn` and `scenes/enemies/SteamTankBoss.tscn`. Player shots use `Weapon.gd` and `Bullet.gd` at the repository root. Shells use `scenes/weapons/TankShell.gd`. Both combatants use `scripts/components/health.gd`. Verify activation before relying on any other scene.
- Keep generated scratch work outside the import tree. Preserve Godot UIDs and intentional import metadata. Exclude unrelated editor changes, caches, temporary scenes, local machine paths and private conversations from patches.

## Preview the game in Cloud

- When the owner asks to play a web build, check the current Cloud environment's HTTP preview ports and reuse a running server for this project when appropriate. Port 3000 was used in this environment. If no HTTP preview is configured, ask the owner to add the chosen port under **Edit Environment → HTTP Previews** and apply it to the chat. Use the URL returned by the current environment status.
- Export the current project using Godot 4.8 and matching web export templates. The previous Cloud setup placed the 4.8 web templates under `.godot/check-user/data/godot/export_templates/4.8.stable`. If they are present, run the following from the repository root. Otherwise install the templates for the exact installed Godot version or use its configured data directory. Exporting may update tracked `.import` files, so inspect and preserve any pre-existing edits.

  ```sh
  mkdir -p .godot/test-web
  XDG_DATA_HOME="$PWD/.godot/check-user/data" "${GODOT_BIN:-/workspace/godot-4.8/Godot_v4.8-stable_linux.x86_64}" --headless --path . --export-release Web .godot/test-web/index.html
  ```

- For a new personal HTTP preview on port 3000, start the server from the export directory using the Cloud preview launcher, if available. It records the command to restart it when the environment wakes. Use another configured HTTP port when appropriate and check for existing listeners first.

  ```sh
  cd .godot/test-web
  /usr/bin/python3 -IS /run/codex/preview.py start 3000 python3 -m http.server 3000 --bind 0.0.0.0
  ```

- Verify the server responds on the configured port and the machine's non-loopback address before sharing the current preview URL. Check engine output for errors even when export exits successfully. Browser playability and input need a separate check. The game currently uses keyboard controls. The GitHub Pages web build is the owner's development/test build. Its automatic deployment on a verified push to main is expected and does not need separate approval; a distinct public release or distribution does.

## Verify and hand off

- Use the latest relevant passing run as the baseline if the code is unchanged. Otherwise run `tools/check.sh` on Linux or `pwsh -File tools/check.ps1` on Windows before gameplay changes. Run focused checks while implementing, then run the short check for gameplay changes or `--audit` on Linux or `-Audit` on Windows for combat, scene transitions and sprites before handoff. Add `--import` or `-Import` after asset changes. Compare failures against the baseline. Never hide engine errors to make the run pass.
- Add a regression check for each fixed behavior. If the arena changes, update the test setup so the same behavior is exercised. Keep tests bounded. The playtest runs on a simulated clock and cannot validate real audio timing.
- For art, follow the [asset workflow](docs/reboot.md#asset-workflow). Review transparency, facing, baseline, weapon position and actual gameplay scale. For UI and visual changes, show a capture from the running game when possible. Label anything unverified.
- Report the changed behavior, tests, remaining issues and one short playtest with a specific question about feel. Update the plan's next step if it changed. After completing and verifying features or improvements, commit and push them to main unless the user gives different instructions. The owner accepts the automatic test-web deployment on main; no separate approval is required for it. Do not make a distinct public release or distribution without a request.
