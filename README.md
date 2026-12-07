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

Choose **Start** to play Day 1. Whistle the nearby Pikmin into your squad, select a color, and throw them at an enemy or toward an object. The landing circle and arc show where a throw is aimed. The right stick turns the camera and steers the reticle, including aiming closer or further away. It works with either mouse aiming setting. Nearby targets have aim assistance, and throws locked onto a living enemy adjust toward it while airborne.

Large Bulborbs can carry attacking Pikmin on their backs and shake them off. Dwarf Bulborbs take a strong landing hit. Whistle Pikmin back when you want to interrupt their job or keep them out of danger.

Idle Pikmin near a carryable object try to carry it. The count above the object shows how many have actually attached compared with the required number. Food and defeated enemies go to the Onion; treasure goes to the collection circle beside the ship. Deliver all treasure before the timer ends. Completing Day 1 offers **Next Day**; Day 2 can also be opened from the title screen.

Near the Onion, open its menu to store or withdraw followers. The field cap includes Pikmin outside your squad, including workers and airborne Pikmin. Food produced beyond that cap goes into storage. Onion storage and upgrades reset when the level restarts or changes.

Johnny also added a charge command for the selected color and bonus enemy damage for red Pikmin. Mouse aiming is enabled by default and can be changed in the pause menu's controls panel. In that mode, the mouse steers the reticle; hold the middle mouse button or left Alt to rotate the camera. Turning mouse aiming off lets movement steer the reticle too.

### Controls

Controller buttons use Xbox names.

| Action | Keyboard / mouse | Controller |
| --- | --- | --- |
| Move | WASD | Left stick |
| Aim | Mouse, or WASD with mouse aiming off | Right stick |
| Rotate camera | Hold middle mouse / left Alt and move mouse, or just mouse with mouse aiming off | Right stick |
| Throw selected color | Left click | A |
| Hold whistle | Q or right click | B |
| Dismiss squad | E | X |
| Charge selected color | F (also used for Onion interaction) | No binding yet |
| Previous / next color | Z / C | LB / RB |
| Jump and start the squad's delayed jump | Space | Click left stick |
| Open / close Onion menu nearby | F | Y |
| Pause / controls; close Onion menu | Escape | Start; B goes back in menus |
| Menu navigation | Mouse or keyboard UI controls | D-pad / left stick; A confirms; B goes back |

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
| Local browser smoke check | Title screen, Start, and keyboard movement checked in Edge | Web release; Compatibility renderer; single threaded |
| Teammate playtest | [] | [] observations and resulting changes |

### Web export

The **Web** export preset writes to `builds/web/index.html`. The current upload ZIP is `builds/not-pikmin-html.zip`. On itch.io, choose **HTML**, upload the ZIP, mark it as playable in the browser, and enable fullscreen. Use Click to Play so the browser can enable audio. Builds are ignored by Git.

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

### Competency claim: Engine Use [Mastered]

#### Claim

I can use Godot 4's editor tooling, mesh generation, physics shapes, trigger volumes, signals, tweens and scene inheritance together to build reusable level-design tools. The Hill and Tunnel are editor tools that rebuild their own geometry, and Day 3 is assembled from them.

#### Technical Approach
The problem was building many pieces of terrain in Day 3 that need matching visuals 

- **Editor tools:** hill.gd and tunnel.gd are @tool scripts. Every exported property has a setter that calls rebuild(), so changing Height in the Inspector reshapes the hill immediately.
- **Collision:** a ConvexPolygonShape3D built from the same eight corner points as the mesh, so what you see is exactly what you collide with.

#### Developments and Iterations
- The first version spawned its generated children once in _ready(). That broke when hills were duplicated with Ctrl+D (see Debugging and Testing), so rebuild() now deletes any copied Generated* children before building.
- Generated nodes are created without an owner, so they are never saved into world_3.tscn. The level file stores only the numbers, and geometry is rebuilt on load.

#### Testing and Evaluation
- In the editor, every Inspector change updates the hill immediately, and duplicated hills now show only their own shape.
- In play, Olimar, Pikmin, enemies and carried treasure all collide correctly with hills and tunnel walls, and the tunnel roof fades in and out as Olimar enters and leaves.

#### My Contribution
I built and integrated the Hill and Tunnel tools and the new carryable scenes in our project, placed every piece of Day 3 with them. I also found the Ctrl+D duplication problem while building the level. I used generative AI (Claude) to help write the mesh-generation and tunnel scripts and a step-by-step build guide. I used its help and then implemented, debugged and tuned them myself in the editor.

#### Supporting Evidence
- [Hill Script](scripts/world/hill.gd)
- [Tunnel Script](scripts/world/tunnel.gd)


### Competency Claim: Debugging and Testing [Mastered]

#### Claim

I can find bugs by playtesting edge cases on purpose. Trace where the problem is coming from and fix those issues to make the user's gameplay better. 

#### Technical Approach
My approach was to attack the levels' edges: jump at every wall, carry every treasure home, try to climb what shouldn't be climbable. Made sure nothing was blocked considering our pathfinding method. 
1. Day 1: Players could walk off the map with no boundaries walls
   - Fix: Added Boundary Walls
2. Treasures were being stuck behind walls and could not reach the ship
  - Relocated the treasures in different places so that our pathfinding method worked. 
3. When duplicating the walls, it created a T shape and did not implement correctly
- Fixed the code and added rebuild() code so that it was deleting the copied Generated* children first

#### Developed and Iteration
- **Bug 3** showed up while building Day 3's walls: duplicated walls turned into a T and then a plus shape. Checking which wall was selected showed the extra bar was 64 m long, WallNorth's size, which pointed to the copy carrying the original's shape.
- **Bug 2** changed how every hill is built, not just the one ramp.

#### Testing and Evaulation
- Replayed each failing case after the fix

#### My Contribution
I found bugs in play and in the editor. I made sure to fix issues that made the game unplayable. 

### Competency Claim: Versioning and Team Development [Mastered]

#### Claim

I can work on a shared Godot project without interfering with my teammates' work, and leave my systems documented so others can build on them.

#### Technical Approach
- New work lives in new files (world_3.tscn, hill.gd, tunnel.gd, new carryable scenes), so it can't conflict with teammates' files. Godot .tscn files merge badly, so avoiding shared scenes matters.
- Shared files I touched: hud.gd, title_screen.gd/.tscn, world.tscn, world_2.tscn, each with small, isolated changes.

#### Development and Iteration
- I am making sure each commit and merge has a description so that my teammates can understand what I am doing.
- Communicating with my team when I am working on it so no overlap happens
- Making sure all the commits and merges do not mess with my teams work beforehand. 

Testing and Evaluation
- After merging, all three levels load and chain together, and the title screen's Practice Day 3 button works.
- Always updating and recloning the GIT to make sure the version I am updating is current
- Always testing what my team is doing to make sure that it is correct.

#### My Contribution
- Working with my team to create a new level and debugging it to make sure it is playable.
- Communicating with my team what needs to be done
- Communicating what issues need to be fixed and what can be improved.
- Creating new files without messing up my teams work.

### Competency Claim: System Interrelations [Developed]
#### Claim

I designed Day 3 around how the team's systems interact, so the level works with their code without changing it.

#### Technical Approach
- Carrying: items walk in a straight line to the nearest Ship (treasure) or Onion (food) with no pathfinding. Each item sits on the line from its drop-off point through the middle of one crossing. 
- Movement: Olimar's jump peaks at 1.28 m, so the 1.7 m ledge can't be jumped onto, and walls are 3–4 m so they can't be jumped over even from a hilltop.
- Camera and aiming: the tunnel roof fades because the camera sits behind Olimar; the roof's collider spans 2.6–4.5 m because the aim ray starts 4 m above him.
- Physics: a ramp starting exactly at floor level stopped carried treasure, so every hill sinks 0.3 m into the floor.

#### Development and Iteration
- First layout had treasure placed by feel; it was redone so every item lines up with a crossing after realising carried items never route around obstacles.

#### Testing and Evaluation
- All items reach home along their planned routes.

#### My Contribution
The layout decisions and integration testing are mine. Carrying, player, camera and aim code belong to my teammmate. 

### Competency Claim: Design Context [Mastered]
#### Claim

Day 3 is designed in the context of the Pikmin series and of our first two levels, using conventions players already know and stepping up difficulty from Days 1 and 2.

#### Technical Approach
- **Series Continuation:** base camp with Ship and Onion, treasure spread across areas with their own hazards, ledges only thrown Pikmin can reach, and bigger treasure needing more carriers.
- **Difficulty Inscreased:** larger map (64 x 60 m vs 40 x 36 m), more enemies, heavier treasure, and a timer stretched to 8 minutes to give the player more time.

#### Development and Iteration
Changed the color to look like a late afternoon (warmer light, darker grass) so Day 3 feels like a later day in the expedition than Days 1 and 2.

#### Testing and Evaluation
- Implementing like features from the first two days to make sure the player knows what they are doing
- Adding harder obstacles to overcome
- Players can solve the puzzles without instructions

#### My Contribution
The design context and choices of Day 3 are all mine. Making sure the level is more difficult and making the game longer and a challenging twist to it. 

### Competency Claim: Interaction Loops [Developed]
#### Claim

Day 3's layout strengthens the game's core loop and adds smaller loops around each crossing.

#### Technical Approach
- Core loop: explore → gather the squad → clear enemies → carry home → food becomes more Pikmin.
- Growth first: food lies on routes to the Onion. No yellow or blue food to start with. Players need to find the onion on the map in order to gain a yellow or blue food to unlock other treasures
- Crossing loop: choose a crossing, clear its guard, escort the carriers through, return.

#### Testing and Evaluation
- Natural play loop is to collect food and then grow your squad and then be able to destroy the obstacles in order to retrieve the treasures back to the ship.
- Each play and test took a while because of failures and resets

#### My Contribution
- The loop design created in Day 3 was created by me

### Competency Claim: Evaluation and Iteration [Mastered]
#### Claim

I improved the levels through rounds of testing and change, rather than building them once.

#### Technical Approach
Each round: play or render the level, note what's wrong, change the design or the tool, and check again.

#### Development and Iteration
- Ramps: carry testing showed the Ridge Pass ramp blocking treasure, which changed how every hill is built.
- Duplication: building the walls exposed the Ctrl+D bug, which changed the Hill script.
- Color: the first renders looked washed out with bright orange slopes, so the colours were toned down.
- Older levels: testing Day 3's walls led to checking Days 1 and 2, which found extra bugs

#### Testing and Evaluation
- Each change was checked by replaying the same case.
- Next iteration: pathfinding for carried enemy corpses, and playtests with other people to tune the timer.

#### My Contribution

The iteration decisions are mine from play testing and debugging. 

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
