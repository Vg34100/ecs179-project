# Not Pikmin

Not Pikmin is a small squad-based adventure where you lead colorful creatures to fight enemies, carry treasure, and grow your team before the day ends.

![Olimar with red, yellow, and blue Pikmin beside the ship and Onion](.github/images/gameplay.png)

This is our ECS 179 final project. You control Olimar and decide where to send your Pikmin, when to call them back, and which color to use for a job. Defeated enemies become food, food produces more Pikmin, and treasure goes back to the ship. The prototype also has separate worlds for trying obstacles and Onion progression.

## Project resources

| Resource | Link / status |
| --- | --- |
| Play in your browser | [] itch.io link and tested browser |
| Gameplay demonstration | [Watch the 32 second recording](.github/videos/gameplay-demo.mp4), captured in Godot with scripted controls |
| Trailer | [] watch link |
| Original trailer file | [] class Drive upload link |
| Press kit | [] |
| Initial plan | [] team's completed plan |
| Progress reports | [] |
| Festival slides | [] link to our slides |
| Final build / source revision | [] release link and commit |
| Source code | [GitHub repository](https://github.com/Vg34100/ecs179-project) |

## How to play

Choose **Start** to play Day 1. Whistle the nearby Pikmin into your squad, select a color, and throw them at an enemy or toward an object. The landing circle and arc show where a throw is aimed. By default, movement steers the reticle; rotating the camera by itself does not move the held world-space aim offset. Nearby targets have aim assistance, and throws locked onto a living enemy adjust toward it while airborne.

Large Bulborbs can carry attacking Pikmin on their backs and shake them off. Dwarf Bulborbs take a strong landing hit. Whistle Pikmin back when you want to interrupt their job or keep them out of danger.

Idle Pikmin near a carryable object try to carry it. The count above the object shows how many have actually attached compared with the required number. Food and defeated enemies go to the Onion; treasure goes to the collection circle beside the ship. Deliver all treasure before the timer ends. Completing Day 1 offers **Next Day**; Day 2 can also be opened from the title screen.

Near the Onion, open its menu to store or withdraw followers. The field cap includes Pikmin outside your squad, including workers and airborne Pikmin. Food produced beyond that cap goes into storage. Onion storage and upgrades reset when the level restarts or changes.

Johnny also added a charge command for the selected color and bonus enemy damage for red Pikmin. Optional mouse aiming can be enabled on the Player's Aim node in the Inspector. In that mode, the mouse steers the reticle; hold the middle mouse button to rotate the camera.

### Controls

Controller buttons use Xbox names.

| Action | Keyboard / mouse | Controller |
| --- | --- | --- |
| Move and steer the reticle | WASD | Left stick |
| Rotate camera | Mouse | Right stick |
| Throw selected color | Left click | A |
| Hold whistle | Q or right click | B |
| Dismiss squad | E | X |
| Charge selected color | F (also used for Onion interaction) | No binding yet |
| Previous / next color | Z / C | LB / RB |
| Jump and start the squad's delayed jump | Space | Click left stick |
| Open / close Onion menu nearby | F | Y |
| Pause / controls; close Onion menu | Escape | [] no dedicated pause action is mapped |
| Menu navigation | Mouse or keyboard UI controls | [] verify all menus on controller |

### Extra scenes

- **Practice Day 2** opens [the second level](scenes/world_2.tscn).
- **Obstacle test** opens [the obstacle arena](scenes/test_level.tscn). Dirt accepts every color. Electric gates can shock vulnerable Pikmin and push Olimar back; yellow Pikmin can damage them safely. Fire and water geysers are passable and periodically activate. Red resists fire and blue resists water. Whistling can rescue a vulnerable Pikmin before its danger timer runs out.
- **Progression test** opens [the progression arena](scenes/progression_demo.tscn), starting with red Pikmin and a smaller field cap. Yellow/blue Onion pickups unlock those colors, and Flarlic increases capacity. These encounters are separate from the campaign layouts.

[] Add the final level walkthrough and any changes to the controls or objectives.

## Running and testing the project

Open [project.godot](project.godot) in **Godot 4.7.2** and run the project. The main scene is the title screen. Let Godot finish importing assets before playing.

[Gameplay checks](test/README.md) has the GdUnit4 commands and the manual checklist. The project includes the same GdUnit4 version used by Exercise 1.

| Recorded check | Result | Evidence |
| --- | --- | --- |
| Obstacle branch before merge | 47 tests passed; no failures, errors, skips, or flaky tests reported | [Obstacle report](reports/obstacles.xml) |
| Obstacles + Onion progression before merge | 66 tests passed; no failures, errors, skips, or flaky tests reported | [Combined report](reports/onion-progression.xml) |
| Merged source before the later charge and mouse aiming additions | 66 tests passed on revision `47a7288` | [Final merged report](reports/final-merged.xml) |
| Final browser build | [] not recorded yet | [] browser, controls/audio check, and results |
| Teammate playtest | [] | [] observations and resulting changes |

The XML files are snapshots of actual runs, not proof that every future revision or the browser export passes. The tests check gameplay rules and integration; they do not establish whether movement, difficulty, or feedback feels good.

### Current limitations

- Carryables move straight toward a delivery point. They do not navigate around obstacles.
- Onion storage, unlocked colors, and capacity do not persist between levels.
- Obstacle and progression encounters are currently demonstrated in separate test worlds.
- The Onion menu is a basic functional version.
- F is currently shared between charge and Onion interaction.
- [] Add remaining bugs, browser issues, and unfinished features found during final testing.

## Team

| Team member | GitHub | Main role | Subrole |
| --- | --- | --- | --- |
| Pablo Rodriguez Quinonez | [Vg34100](https://github.com/Vg34100) | Game Logic | Game Feel |
| Jocelyn Vu | [jocelynvu](https://github.com/jocelynvu) | User Interface and Input | Press Kit and Trailer |
| Pei Yu Lin / Jasmine | [LinpyJasmine](https://github.com/LinpyJasmine) | Movement/Physics | Audio |
| Henry Nguyen | [henrynguyen05](https://github.com/henrynguyen05) | Level and World Designer | Gameplay Testing |
| Johnny Betmansour | [] | AI and Behavior Designer | Player Onboarding and Tutorial Design |
| William Tulius | [] | User Interface and Input | [] |

The roles organize our work. The sections below describe individual contributions and should be updated as more work is integrated.

---
## Pablo Rodriguez Quinonez - Vg34100

### Main role: Game Logic

My contribution covers the initial squad commands, color selection, throwing and recall, enemy combat, carrying and delivery, food production, obstacle work, and Onion storage/progression. I kept the systems fairly small so the other roles could improve movement, behavior, presentation, and levels on top of them.

The main code is in [player aiming](scripts/player/player_aim.gd), [squad commands](scripts/player/player_squad.gd), [Pikmin behavior](scripts/pikmin/pikmin.gd), [carrying](scripts/pikmin/pikmin_carrying.gd), [carryable objects](scripts/objects/carryable.gd), [enemy combat](scripts/enemies/enemy.gd), [obstacle work](scripts/pikmin/pikmin_working.gd), [hazard reactions](scripts/pikmin/pikmin_hazards.gd), and [Onion storage](scripts/objects/onion_storage.gd).

### Subrole: Game Feel

The initial aiming and throwing went through several changes: steering the reticle with movement instead of camera rotation, making side-to-side aiming faster, adding forgiving target snapping, and guiding locked throws toward moving enemies. These are control and gameplay changes. Jasmine's later acceleration, following, jumping, and audio work is her contribution.

Evidence: [enemy aim assistance](https://github.com/Vg34100/ecs179-project/commit/4d0f773), [moving-target throw guidance](https://github.com/Vg34100/ecs179-project/commit/dadf050), and [carryable aim assistance](https://github.com/Vg34100/ecs179-project/commit/2659c83).

[]

### Contributions outside these roles

I added GdUnit4 gameplay/integration tests and the two controlled test worlds. I also implemented the initial functional Onion menu so storage could be tested before its presentation was refined.

### Joint contributions

The later work was integrated with Jasmine's movement, squad jumping, audio, and second level, and Jocelyn's title screen, HUD, pause menu, and day-end flow. I adjusted the integration boundaries and added checks around them. Their original systems should not be counted as my individual implementation. Johnny later added [charge](https://github.com/Vg34100/ecs179-project/commit/d6085cf), [red Pikmin bonus damage](https://github.com/Vg34100/ecs179-project/commit/b71c141), and [optional mouse aiming](https://github.com/Vg34100/ecs179-project/commit/4d425c5).

See [the integration fix](https://github.com/Vg34100/ecs179-project/commit/a346fbe), [integration tests](test/integration/team_integration_test.gd), [obstacle PR #1](https://github.com/Vg34100/ecs179-project/pull/1), and [Onion PR #2](https://github.com/Vg34100/ecs179-project/pull/2).

### Competency claim: Debugging and Testing (Mastered)

The geysers were one issue I caught while trying the obstacles. They were raised above the ground, blocked movement, and stayed active constantly. I wanted everyone to be able to cross while they were off, with vulnerable Pikmin needing rescue when caught in a burst. Separating passage, activation timing, and immunity made the behavior easier to check.

Only allowing the correct color to approach would have been simpler, but letting every color try gives the player a mistake they can recover from with the whistle. The [obstacle tests](test/obstacles/obstacle_test.gd) check passage, cycles, immunity, rescue, and death without rescue.

I also added checks for [carrying and recall](test/gameplay/gameplay_test.gd), [Onion progression](test/onion/onion_test.gd), and [integration with teammate systems](test/integration/team_integration_test.gd), using GdUnit4's scene runners like Exercise 1. A fresh checkout of merged revision `47a7288` passed all 66 tests with no test errors or failures. The [report](reports/final-merged.xml) records that run. These checks cover the rules; they do not establish whether the rescue timing feels fair or whether the browser build works.

### Competency claim: Code Standards and Review (Mastered, draft)

I split aiming and squad commands out of the player script and put carrying, obstacle work, and hazard reactions in their own helpers. I wanted each job to handle its own cleanup so recalling a Pikmin would not leave an old carrying reservation or work assignment behind. The [player refactor](https://github.com/Vg34100/ecs179-project/commit/678ddda), [carrying helper](scripts/pikmin/pikmin_carrying.gd), and [work helper](scripts/pikmin/pikmin_working.gd) show that organization.

I asked Jasmine to review the obstacle PR. [She approved it](https://github.com/Vg34100/ecs179-project/pull/1#pullrequestreview-6199023781) and said she liked having the obstacles in a separate test world without affecting the existing levels. I kept that separation because it made testing repeatable and let other people keep working on the campaign.

Her feedback supported the scene organization; it did not request a code change or review every helper. The [gameplay](test/gameplay/gameplay_test.gd) and [integration tests](test/integration/team_integration_test.gd) check recall, the original level layout, and campaign transitions. A more detailed review of cancellation would strengthen this claim. The main Pikmin script also still has several responsibilities.

### Competency claim: Versioning and Team Development (Mastered)

While my changes were still local, Jasmine added movement, jumping, audio, and another level. I updated my branches around that work and Jocelyn's interface changes. The [integration fix](https://github.com/Vg34100/ecs179-project/commit/a346fbe) corrected tracked audio references and added controller jumping while keeping A as throw.

I separated [obstacles into PR #1](https://github.com/Vg34100/ecs179-project/pull/1) and [Onion progression into PR #2](https://github.com/Vg34100/ecs179-project/pull/2). The second depended on the first branch. That kept the reviews smaller, but made the merge order less obvious. PR #2 was merged into the obstacle branch, then PR #1 brought both into main.

I contacted Jasmine for review, and her approval is recorded on PR #1. A fresh checkout of the combined revision passed all 66 checks, including the [team integration suite](test/integration/team_integration_test.gd); the [results are here](reports/final-merged.xml). Next time I would check team updates earlier and put the dependency and merge order directly in both descriptions. Jasmine and Jocelyn's features remain their contributions.

### Competency claim: Interaction Loops (Mastered)

The loop is to gather Pikmin, choose a color and job, watch its progress, receive a reward, and decide where to send the squad next. [Carrying](scripts/objects/carryable.gd) needs enough attached Pikmin to move. Calling them back can stop the delivery, so assigning them is a commitment the player can interrupt.

My own playtesting also changed the hazard loop. Constantly active barriers mostly asked for the correct color. Passable geysers with timed bursts add a timing and rescue decision. Letting vulnerable Pikmin attempt the job makes the whistle useful when something goes wrong.

[Food and Onion logic](scripts/objects/onion.gd) turn deliveries into more Pikmin, while unlocks and Flarlic change the available colors and capacity. The [gameplay](test/gameplay/gameplay_test.gd), [hazard](test/obstacles/obstacle_test.gd), and [Onion tests](test/onion/onion_test.gd) cover interrupted work, delivery rewards, rescue, and progression. One weakness is that extra carriers do not increase speed, so there is little reason to commit more than the minimum. Carryables also cannot navigate around obstacles yet.

The [gameplay recording](.github/videos/gameplay-demo.mp4) shows a delivery being interrupted and resumed, food producing more Pikmin, and a whistle rescue. It was captured in Godot using timed controls in the existing test world. [] Add any actual observations from another person trying the loop.

---
## Jocelyn Vu — jocelynvu

### Main role: []

[]

### Subrole: []

[]

### Contributions outside these roles

[]

### Joint contributions

[]

### Competency claims

[]

---
## Pei Yu Lin / Jasmine - LinpyJasmine

### Main role: []

[]

### Subrole: []

[]

### Contributions outside these roles

[]

### Joint contributions

[]

### Competency claims

[]

---
## Henry Nguyen — henrynguyen05

### Main role: Level and World Designer

I designed and built the game's third level, Day 3. The layout decision was based around the existing systems that were already built. From the logic to the (straight-line carrying, Olimar's 1.28 m jump, CharacterBody3D slope limits) so the level works with the team's code without changing it.

#### Day 3 level: (scenes/world_3.tscn)
The map is 64 x 60, so it more than twice the area of Day 2 (40 x 36 m). It is split by a 4.5 m rock ridge running east to west across the middle. Base camp (Ship, Onion, starting squad) sits in the south; most treasure sits north of the ridge, so every trip to get across the ridge is a challenge. 

- **Three ways across the ridge, each with a different feel:**
  - Tunnel (center): the shortest route. Blocked with a dirt wall (needs Pikmins to break it) to create more resistance. 
  - Ridge Pass (west): a raised ramp with 20-degree ramps on both ends. Slower, but Olimar and the whole squad can walk over it. One of the rubber duck treasures comes home this way. Where it is blocked by Fire Geysers making it so that only the red Pikmins can go through. 
  - East Gap: a opening at ground level, framed by two short rock pillars so it reads from base camp. Also blocked by a dirt wall to make it harder to pass. The gold nugget treasure comes home through it.
- **Obstacles**: two fallen logs, five boulders, and 4 m boundary walls on all four sides.
- **Hidden Bunker**: A bunnker in the top right corner with a electrical gate (only yellow Pikmins can destroy it) to protect the Gold Treasure

Designing around straight-line carrying. Our carry code walks items in a straight line to the nearest Ship (treasure) or Onion (food), with no pathfinding. A treasure placed behind a wall would be stuck forever. I placed every treasure and food item so that its straight line home runs through one of the three crossings: the item, the center of its crossing and its drop-off point are all on one line.

#### Hill system (scripts/world/hill.gd, scenes/hill.tscn)

A reusable terrain block that builds its own 3D mesh and collision from numbers in the Inspector: top size, height, and a separate slope width for each of the four sides. One script makes hills, ramps, plateaus, cliffs, walls, logs and boulders; all terrain pieces in Day 3 are Hill nodes with different settings.

- **Walkable vs. wall is a design setting.** Slope angle = atan(height / slope width). Under 45°, Olimar, Pikmin, enemies and carried treasure walk up it; steeper, or a slope of 0, makes a cliff.

- **Separate top and side colours** so hills read as grass on top with dirt or rock sides.
Collision matches the mesh exactly, since both are built from the same eight corner points (a ConvexPolygonShape3D).

#### Tunnel system (scripts/world/tunnel.gd, scenes/tunnel.tscn)

A passage through rock with two walls and a roof, sized from the Inspector (length, inner width and height, wall thickness, total height).

- The roof fades while Olimar is inside. Our camera follows from behind and above, so inside a tunnel the roof would hide Olimar completely. An Area3D inside the tunnel fades the roof to 12% opacity over 0.25 s when Olimar enters and brings it back when he leaves. It checks the player group, so Pikmin walking through don't trigger it.
- Aiming still works inside. The roof's collider is placed from 2.6 m to 4.5 m high. Olimar's aim ray starts 4 m above him, which is inside the roof, so the ray ignores the roof and the aim circle lands on the tunnel floor instead of on top of the tunnel.
- Sized for big treasure: a 5 m wide passage so the engine and its 8 carriers fit through.
- Also used to make the den/bunker in the top right corner


### Subrole: Gameplay Testing

- I tested every route, obstacle and wall in all three levels by playing them and pushing on the edges: jumping at every wall, carrying every treasure home, and trying to climb things that should be unclimbable.
- I made sure all the treasures can get back to the Ship. To ensure that they don't get stuck and the game will not be complete.
- I made sure all the foods can get back to the Onion so that they can duplicate so that the other features in the map can be completed as well
- Made sure the levels were able to be completed

### Contributions outside these roles

Level progression to Day 3 (scripts/ui/hud.gd, scenes/world.tscn, scenes/world_2.tscn): the day-end screen originally only knew how to go from Day 1 to Day 2. I worked on making each level's HUD point to the next level, so winning Day 2 now leads to Day 3, the end screen shows the correct day number.

### Joint contributions

- **Carrying system**: Day 3's layout depends on the team's carryable.gd, especially its straight-line movement to the nearest delivery point. The three new carryables are inherited scenes of the shared carryable.tscn. Worked with the team to ensure the pathfinding was correct and implemented the same as all the other levels. 
- **HUD and day flow**: the hud.gd progression change sits inside the HUD's existing day-end logic and needed to fit with its newer Allow Day Advance setting.

### Competency claims

[]

---
## Johnny Betmansour — []

### Main role: []

[]

### Subrole: []

[]

### Contributions outside these roles

[]

### Joint contributions

[]

### Competency claims

[]

---
## William Tulius — []

### Main role: []

[]

### Subrole: []

[]

### Contributions outside these roles

[]

### Joint contributions

[]

### Competency claims

[]

## Credits and external resources

| Resource | Use / attribution |
| --- | --- |
| Godot Engine | Engine and built-in scene, input, physics, animation, and UI systems. |
| GdUnit4 6.2.0 | Test framework by Mike Schulze and contributors. [Included MIT license](addons/gdUnit4/LICENSE). The test organization follows Exercise 1. |
| Godot Git plugin | Included editor plugin. [Included license](addons/godot_git/LICENSE); [godot-cpp license](addons/godot_git/thirdparty/godot-cpp-LICENSE.md). |
| Godot MCP | Editor connection used during development and screenshot capture. [] |
| Models and textures | I (Pablo) made most of the models off Blockbench |
| Sounds and music | [] |
| Tutorials and design references | []  |
| Generative AI | Codex helped me (Pablo) with merge conflicts to create PRs |

## Before final submission

- [ ] Replace remaining required `[]` entries and have each teammate confirm their own contribution/claim sections.
- [ ] Publish and test the final browser build; link it above.
- [ ] Add the trailer, original video upload, and press kit links.
- [ ] Add our festival slides and check the class project spreadsheet entry.
