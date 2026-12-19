# Test adventures · 3.2d

Prologue 15 starts just after registration. 03 starts at the van with the gear packed. 07 includes a complete pitch. Stage 3.4 replaces the old fresh-start choice with Start at reception and First morning. Use Shift+F7 again inside a test for Prologue and Reset complete adventure. [Playable prologue](PLAYABLE_PROLOGUE.md)

**Shift+F7** opens the test menu from the title screen or Muddlecombe in a Godot 4.8 editor debug run. This avoids F8, Godot’s Stop shortcut. F3 and F4 still control performance information. The existing Dev Village is on the title screen’s test menu and remains available directly with F6 on `scenes/main/main.tscn`.

## Safe workflow

1. Save any player progress you need to retain between launches. Press Shift+F7. Choose **Test a copy of this adventure** or **Start fresh · Skip introduction**. The fresh route starts at the Morning handover. The **TEST ADVENTURE** badge confirms isolation.
2. Press Shift+F7 again for the controls. Under **Checkpoints**, give a stable moment a short name and select **Create**. Restore any of the six named entries. Deletion requires confirmation. Wait for doors, tools, the lever or the camera to settle first.
3. **Reset adventure** and **Restart chapter** both return Chapter One to its initial Morning state after confirmation. Nothing is erased from manual slots or named checkpoints. **End test** returns to your in-memory original or the main menu. The original copy lasts only until leaving the session. Use a normal manual save before quitting.

The active test store lives under `user://development/saves/` with separate `manual`, `autosave` and `checkpoints` folders. The player store is detached during testing. The normal title screen restores the player store before computing Continue. The standard Settings screen still changes application preferences on Apply.

## Chapter One

Inside a test adventure, press **Shift+F7 → Chapter One**. Use the [16 presets and six resets](CHAPTER_ONE_FIRST_MORNING.md#test-adventures) in this panel. The separate Checkpoints page still holds six named snapshots. To run chapter regressions, use the disposable profile procedure below with a new directory and substitute `res://tests/saves/first_morning.gd` for the first script. Omit the restart invocation for that suite.

## Controls and dependencies

- **Locations** uses seven named destinations for the campervan, campsite reception, country lane, Green entrance, pump, bench and Nigel’s encounter. A fresh scene restores the copied state and checks the field and standing capsule. Arrival can trigger local observations and discovery of the Green.
- **Reset pump** clears inspection, cleaning, turns, operation, both water surfaces and the dependent duck encounter. Resetting the pump or Nigel clears downstream water and tea progress.
- **Reset Nigel** prepares a repaired, unoperated pump. Operate it once to introduce him again.
- **Reset inventory** restores the four starting tools and empty hands. It returns the bucket to reception and clears dependent tea progress. **Reset campervan** closes the door and clears campervan and journal observations.
- **Environment** previews all four light profiles without saving a preference. Restore normal lighting returns to the underlying test profile.
- Add a supported event to the reset dispatcher only after defining its prerequisites, downstream changes and journal consequences. Add a regression case for each new action. Keep unavailable story events hidden.

[The editor implementation](../development/test_adventure.gd) is inside a directory marked with `.gdignore`. Only an editor debug process can request it. Never add it as a preload or export include. A Windows release resource pack made from a temporary project copy contained the save manager and store and excluded the test menu. Exclude `tests/*` from distribution. No Windows release executable was run.

## Repeatable verification

[The suite](../tests/saves/save_regression.gd) requires a new disposable Windows profile for each pair of runs. Run from outside Game. Use the installed Godot console executable and an absolute Game path. Keep both environment variables local to the test process. This PowerShell example uses a child scope and restores both environment variables.

```powershell
& {
    $game = 'C:\Users\info\Documents\Game Development\Dave Last Human\Game'
    $godot = 'C:\Program Files\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64_console.exe'
    $test = Join-Path $env:TEMP ('dlh-save-fixture-' + [guid]::NewGuid())
    $old = $env:APPDATA, $env:LOCALAPPDATA
    New-Item -ItemType Directory -Path $test | Out-Null
    Push-Location $test
    try {
        $env:APPDATA = $test
        $env:LOCALAPPDATA = $test
        & $godot --headless --fixed-fps 60 --path $game --script res://tests/saves/save_regression.gd
        if ($LASTEXITCODE -ne 0) { throw 'Save regression failed' }
        & $godot --headless --fixed-fps 60 --path $game --script res://tests/saves/save_regression.gd -- --restart
        if ($LASTEXITCODE -ne 0) { throw 'Restart regression failed' }
    } finally {
        $env:APPDATA, $env:LOCALAPPDATA = $old
        Pop-Location
    }
}
```

Require zero failures and check console output for runtime errors. Use the independent `res://tests/nigel/pump_encounter_regression.tscn` check for Dev Village. Validate a rendered New Game, opening handover, pause and journal in the same isolated environment. Never point a destructive fixture at player storage.
