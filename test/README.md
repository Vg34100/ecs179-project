# Gameplay checks

Run these from the project folder with Godot 4.7.2. Replace `godot` with the path to your Godot executable if needed.

```sh
godot --headless --editor --import --quit
godot --headless --path . --script res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -a res://test -c -rd res://.godot/test-reports
```

These are GdUnit4 suites, following Exercise1. Each named test gets a fresh scene through `scene_runner()` and uses the framework assertions and cleanup. You can also run cases from the GdUnit panel in the editor. For input/UI checks, the editor run is the preferred final check.

The command runs all cases, returns a nonzero exit code on failure, and writes the normal HTML/JUnit reports under `.godot/test-reports`. The committed XML results are snapshots from verified branch runs.

- `gameplay/gameplay_test.gd`: whistle bindings, selected color, free throws, moving-target throws, latching, recall, carrying requirements, delivery and food rewards.
- `obstacles/obstacle_test.gd`: worker cancellation, cleared passages, electric knockback, geyser cycles, passable vents, immunity, panic, whistle rescue and delayed death.
- `onion/onion_test.gd`: storage, field capacity, overflow, upgrades, unlocks, menu input and restarting.

Start opens the original main level. Obstacle test opens `scenes/test_level.tscn`; Progression test inherits that test scene with red-only starting Pikmin. The main level layout is kept unchanged.

The automated tests create their own test level and hold unrelated enemies still. They check rules, not how nice movement feels. The reports record actual run results; commit dates are separately assigned dates.

The integration suite checks shared audio, jump controls, job interruption and campaign/test-level transitions. Space / L3 jumps; left click / A throws.

Before merging, try these in the editor:

1. Choose Obstacle test from the title screen. Recall the squad, switch colors and throw at each obstacle. All colors should attempt work. Only yellow damages the electric gate; any color can damage a geyser, but vulnerable colors panic during an active burst.
2. Recall workers halfway through. Damage should stop, then resume when they return. Check that Olimar and a carried object can pass after completion.
3. Walk Olimar and Pikmin through a geyser while it is off. Wait for it to turn on. A vulnerable Pikmin should run away with a status label; whistle to cure it before 3.5 seconds. Leaving the geyser alone does not cure it. Red resists fire, blue resists water, and yellow resists electricity. Check that touching an electric gate pushes Olimar back.
4. Near the Onion, press F / controller Y. Deposit and withdraw each available color. Try a full field and an empty storage count. Close with Escape and check that gameplay resumes.
5. Choose Progression test from the title screen. Start with red, collect the yellow Onion behind dirt, collect the blue Onion behind fire, then use yellow to clear the electric gate and bring back Flarlic.
6. Complete a treasure delivery, recall carriers halfway through another delivery, and restart. Check the counts and that rewards happen once.

For playtest or review evidence, record the actual commit, steps, expected result, observed result and any fix. Leave untested cases marked untested. These checks do not replace a teammate review or demonstrate a course mastery claim on their own.

This project already includes GdUnit4 6.2.0, the same version as Exercise1. Its original MIT license is retained in `addons/gdUnit4/LICENSE`.
