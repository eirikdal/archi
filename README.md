# Night Guardians

A PC-first pixel-art run-and-gun set in Ukraine. **Milestone 5 focuses on dodging and counterattacking.** Combine two modules in the forest, take on the tank and practice the duel with your chosen weapon.

**[Read the project review and reboot plan](docs/reboot.md)** · [Instructions for coding assistants](AGENTS.md)

## Try it

Open `project.godot` in **Godot 4.5 stable**, press **F5** and select **Start**. Follow the arrows to the right, jump over logs and shoot or vault the scouts. Each contact hit costs 10 HP. The green first-aid kit restores up to 25 HP if you're hurt. Your remaining health carries onto the bridge. Retry restarts the whole mission.

| Action | Keyboard |
| --- | --- |
| Move | A / D or left / right arrows |
| Jump | Space |
| Fire | Hold X or Ctrl |
| Slide on the ground | Shift |
| Replay the full mission after victory or defeat | R or select Retry Mission |
| Fight the tank again after a bridge result | Select Bridge Rematch |
| Choose a button | Arrow keys and Enter, or click |
| Return to menu | Esc |

### Try weapon fusion

Walk through a capsule to equip it or jump over it to skip it. The current weapon appears beneath Sova's health bar. You can backtrack for a missed capsule before reaching the bridge.

| Pickup | Trail progress | Effect |
| --- | --- | --- |
| Spread | About 11% | Fires three amber shots in a fan. |
| Freeze | About 52% | Fires a cyan shot that briefly stops a scout. |
| Both, in either order | On the second pickup | The **Permafrost Fan** fires three ice shots that pierce scouts and can freeze more than one in a line. |

The weapon stays equipped on the bridge. **Bridge Rematch** starts a fresh duel with full health and that weapon. **Retry Mission** returns you to the forest with the rifle and restores both pickups.

### Fight the tank

The dashed line shows where the tank will fire. When it brightens and the pitch rises, press **Space** to jump or **Shift** to slide. The cue follows the shell's expected arrival, so use the same cue up close and at a distance. If you slide through the tank, release the movement keys to turn back toward it automatically. You can press jump or slide up to 0.12 seconds before landing.

A teal ring and chime mark a clean dodge. Fire at the gold tank while **EXPOSED** is visible. The first volley deals 10 damage and the rest deal 7 for the remainder of the 1.55-second opening. Armor reduces each volley to 1 damage outside that window. The tank resists freezing. A hit from a shell costs Sova 25 HP and causes a red flash.

## Check a change

Use PowerShell 7 from the repository root. The first run imports the project if needed.

```powershell
pwsh -File tools/check.ps1
pwsh -File tools/check.ps1 -Audit
```

The short check drives the menu, movement, combat, health display and return to menu. The audit plays the forest through victory and retry using movement, jump and fire inputs. It also checks sprites, runs isolated duel trials from the bridge, retries three times and interrupts the slow-motion finale. Both commands fail on Godot errors or incomplete runs. See `.godot/check-playtest.log`.

The script looks for `GODOT_BIN`, `godot` on PATH or the Godot 4.5 console executable on the Windows desktop. Pass `-Godot 'C:\path\to\Godot_v4.5-stable_win64_console.exe'` to override. Add `-Import` after changing imported assets. Use a windowed playtest for visuals, audio, keyboard focus and game feel.
