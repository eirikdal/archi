# Night Guardians

A PC-first pixel-art run-and-gun set in Ukraine. **Milestone 3 is a forest crossing that ends in a steam tank duel.** Get Sova through the patrols and destroy the tank on the bridge.

**[Read the project review and reboot plan](docs/reboot.md)** · [Instructions for coding assistants](AGENTS.md)

## Try it

Open `project.godot` in **Godot 4.5 stable**, press **F5** and select **Start**. Follow the arrows to the right, jump over logs and shoot or vault the scouts. Each contact hit costs 10 HP. The green first-aid kit restores up to 25 HP if you're hurt. Your remaining health carries onto the bridge. Retry restarts the whole mission.

| Action | Keyboard |
| --- | --- |
| Move | A / D or left / right arrows |
| Jump | Space |
| Fire | Hold X or Ctrl |
| Slide on the ground | Shift |
| Retry after victory or defeat | R or select Retry |
| Choose a button | Arrow keys and Enter, or click |
| Return to menu | Esc |

Each shell costs 25 HP. Once the dashed line appears, the tank can't change its aim. Jump when the line brightens or slide through the tank with **Shift** and turn around to shoot. A clean dodge gives you 1.35 seconds to deal 7 damage per bullet. Armor reduces each hit to 1 outside that window.

## Check a change

Use PowerShell 7 from the repository root. The first run imports the project if needed.

```powershell
pwsh -File tools/check.ps1
pwsh -File tools/check.ps1 -Audit
```

The short check drives the menu, movement, combat, health display and return to menu. The audit plays the forest through victory and retry using movement, jump and fire inputs. It also checks sprites, runs isolated duel trials from the bridge, retries three times and interrupts the slow-motion finale. Both commands fail on Godot errors or incomplete runs. See `.godot/check-playtest.log`.

The script looks for `GODOT_BIN`, `godot` on PATH or the Godot 4.5 console executable on the Windows desktop. Pass `-Godot 'C:\path\to\Godot_v4.5-stable_win64_console.exe'` to override. Add `-Import` after changing imported assets. Use a windowed playtest for visuals, audio, keyboard focus and game feel.
