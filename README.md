# Night Guardians

A PC-first pixel-art run-and-gun set in Ukraine. **Milestone 7 opens two high routes through the forest.** Stay on the trail or use Rys's second jump to reach the lookouts, fight the scouts above and bring a shield to the bridge.

**[Read the project review and reboot plan](docs/reboot.md)** · [Instructions for coding assistants](AGENTS.md)

## Try it

Open `project.godot` in **Godot 4.5 stable**, press **F5** and select **Start**. Follow the arrows to the right, jump over logs and shoot or vault the scouts. Each contact hit costs 10 HP. The green first-aid kit restores up to 25 HP if you're hurt. Your remaining health carries onto the bridge. Retry restarts the whole mission.

| Action | Keyboard |
| --- | --- |
| Move | A / D or left / right arrows |
| Select Sova or Rys | 1 or 2 |
| Jump | Space, then tap Space again in the air as Rys |
| Fire | Hold X or Ctrl |
| Slide on the ground | Shift |
| Replay the full mission after victory or defeat | R or select Retry Mission |
| Fight the tank again after a bridge result | Select Bridge Rematch |
| Choose a button | Arrow keys and Enter, or click |
| Return to menu | Esc |

### Try a midair switch

Run toward the first log. Jump as Sova, press **2** near the top of the jump and tap **Space** again. Rys can jump once in midair. Landing restores the extra jump. Press **1** to switch back to Sova for the first scout.

The heroes share health, weapon modules and firing cooldown. Sova's rifle is set to 7 volleys per second during a burst and Rys's to 4. Switching preserves your momentum and facing, even during a slide.

### Reach the lookouts

Look for the wooden platforms around **17%** and **74%** of the crossing. Run toward the first deck as Rys, jump and tap Space again near the top of the arc. You can jump up through the planks. Once you're on top, try switching to Sova for faster fire and jumping from the end of each deck. If you miss a landing, keep going on the ground or turn back for another attempt.

Each upper route offers a shield that absorbs one hit. You can carry one shield at a time, including onto the bridge. A blocked shell uses up the shield without exposing the tank. The ground route still leads to both weapon pickups, first aid and the bridge.

### Try weapon fusion

Walk through a capsule to equip it or jump over it to skip it. The current weapon appears beneath Sova's health bar. You can backtrack for a missed capsule before reaching the bridge.

| Pickup | Trail progress | Effect |
| --- | --- | --- |
| Spread | About 11% | Fires three amber shots in a fan. |
| Freeze | About 52% | Fires a cyan shot that briefly stops a scout. |
| Both, in either order | On the second pickup | The **Permafrost Fan** fires three ice shots that pierce scouts and can freeze more than one in a line. |

**Bridge Rematch** starts a fresh duel with full health, the selected hero and the equipped weapon. **Retry Mission** returns you to the forest as Sova with the rifle and restores both pickups.

### Fight the tank

The dashed line shows where the tank will fire. When it brightens and the pitch rises, press **Space** to jump or **Shift** to slide. The cue follows the shell's expected arrival, so use the same cue up close and at a distance. If you slide through the tank, release the movement keys to turn back toward it automatically. You can press jump or slide up to 0.12 seconds before landing.

A teal ring and chime mark a clean dodge. Fire at the gold tank while **EXPOSED** is visible. The first volley deals 10 damage and the rest deal 7 for the remainder of the 1.55-second opening. Armor reduces each volley to 1 damage outside that window. The tank resists freezing. A hit from a shell costs Sova 25 HP and causes a red flash.

## Check a change

Use PowerShell 7 from the repository root. The first run imports the project if needed.

```powershell
pwsh -File tools/check.ps1
pwsh -File tools/check.ps1 -Audit
```

The short check drives the menu, movement, combat, health display and return to menu. The audit plays the ground route through victory and retry. Separate trials start near each lookout and use movement, jump and fire inputs to reach both shields. The audit also checks both heroes' sprites, switching, jump recharge, firing rates, fusion, shield absorption, bridge rematches, repeated retries and interrupted slow motion. Both commands fail on Godot errors or incomplete runs. See `.godot/check-playtest.log`.

The script looks for `GODOT_BIN`, `godot` on PATH or the Godot 4.5 console executable on the Windows desktop. Pass `-Godot 'C:\path\to\Godot_v4.5-stable_win64_console.exe'` to override. Add `-Import` after changing imported assets. Use a windowed playtest for visuals, audio, keyboard focus and game feel.
