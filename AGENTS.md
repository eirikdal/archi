# Working on Night Guardians

Read [README.md](README.md) and [the reboot plan](docs/reboot.md). Start with `git status --short`. Preserve existing work. The design proposals in the plan are options. Follow the user's current request when choosing scope.

## Make one change playable

- Explain the player-visible outcome in one sentence. Inspect the live scene, scripts, Inspector values, input map and signals before coding. Older chats use speculative paths and an older engine.
- Make the actual file edits, scene wiring, import and tests yourself when implementing. The owner should be able to press F5 and judge the result without assembling code snippets in the editor.
- Use Godot 4.5 and typed GDScript. Keep tunable values near their owner. Prefer local signals for one encounter. Avoid new plugins, global managers and directory reorganizations unless the task needs them.
- The live route is `ui/MainMenu.tscn` → `scenes/Game.tscn` → `scenes/Player.tscn` and `scenes/enemies/SteamTankBoss.tscn`. Player shots use `Weapon.gd` and `Bullet.gd` at the repository root. Shells use `scenes/weapons/TankShell.gd`. Both combatants use `scripts/components/health.gd`. Verify activation before relying on any other scene.
- Keep generated scratch work outside the import tree. Preserve Godot UIDs and intentional import metadata. Exclude unrelated editor changes, caches, temporary scenes, local machine paths and private conversations from patches.

## Verify and hand off

- Run `pwsh -File tools/check.ps1` before and after gameplay changes. Add `-Import` after asset changes. Run `-Audit` for combat, scene transitions and sprites. Compare failures against the baseline. Never hide engine errors to make the run pass.
- Add a regression check for each fixed behavior. If the arena changes, update the test setup so the same behavior is exercised. Keep tests bounded. The playtest runs on a simulated clock and cannot validate real audio timing.
- For art, follow the [asset workflow](docs/reboot.md#asset-workflow). Review transparency, facing, baseline, weapon position and actual gameplay scale. For UI and visual changes, show a capture from the running game when possible. Label anything unverified.
- Report the changed behavior, tests, remaining issues and one short playtest with a specific question about feel. Update the plan's next step if it changed. Do not publish a build or push changes without a request.
