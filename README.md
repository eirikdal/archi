# Night Guardians

A PC-first pixel-art run-and-gun set in Ukraine. **Milestone 1 is a replayable duel between Sova and a steam tank.** The first combatant to reach zero health loses. Combat stops immediately so a stray shell can't change the outcome.

**[Read the project review and reboot plan](docs/reboot.md)** · [Instructions for coding assistants](AGENTS.md)

## Try it

Open `project.godot` in **Godot 4.5 stable**, press **F5** and select **Start**. Hold fire from spawn to try the tank finale. Press R after victory, then let the tank hit you to try the defeat screen.

| Action | Keyboard |
| --- | --- |
| Move | A / D or left / right arrows |
| Jump | Space |
| Fire | Hold X or Ctrl |
| Slide on the ground | Shift |
| Retry after victory or defeat | R or select Retry |
| Choose a button | Arrow keys and Enter, or click |
| Return to menu | Esc |

Slide through the tank to dodge damage briefly. Turn around to fire back. The tank can target you on either side.

## Check a change

Use PowerShell 7 from the repository root. The first run imports the project if needed.

```powershell
pwsh -File tools/check.ps1
pwsh -File tools/check.ps1 -Audit
```

The short check drives the menu, movement, combat, health display and return to menu. The audit adds sprite measurements, slide collision, both outcomes, three consecutive retries and an interrupted slow-motion finale. Both commands fail on Godot errors or incomplete runs. See `.godot/check-playtest.log`.

The script looks for `GODOT_BIN`, `godot` on PATH or the Godot 4.5 console executable on the Windows desktop. Pass `-Godot 'C:\path\to\Godot_v4.5-stable_win64_console.exe'` to override. Add `-Import` after changing imported assets. Use a windowed playtest for visuals, audio, keyboard focus and game feel.
