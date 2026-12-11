# Not Pikmin

Not Pikmin is a small squad-based adventure where you lead colorful creatures to fight enemies, carry treasure, and grow your team before the day ends.

![Olimar with red, yellow, and blue Pikmin beside the ship and Onion](.github/images/gameplay.png)

This is our ECS 179 final project. You control Olimar and decide where to send your Pikmin, when to call them back, and which color to use for a job. Defeated enemies become food, food produces more Pikmin, and treasure goes back to the ship. The prototype also has separate worlds for trying obstacles and Onion progression.

## Project resources

| Resource | Link / status |
| --- | --- |
| Play in your browser |  [itch.io link](https://vglevelup.itch.io/totally-not-pikmin) |
| Gameplay demonstration | [Watch the 32 second recording](.github/videos/gameplay-demo.mp4), captured in Godot with scripted controls |
| Trailer | [Watch link](https://drive.google.com/file/d/12GxW-who6Igu_RKk9ev8HHVlLap3MrOt/view?usp=sharing)|
| Original trailer file | [Drive upload link](https://drive.google.com/file/d/12GxW-who6Igu_RKk9ev8HHVlLap3MrOt/view?usp=sharing) |
| Press kit | [Not Pikmin press kit](https://sites.google.com/ucdavis.edu/not-pikmin-press-kit/home) |
| Initial plan | [Team's completed plan](https://docs.google.com/document/d/1wtYSnezMeW4NOl1sNUobLEd_DceexkStEy8snkJHsXw/edit?usp=drive_link) |
| Progress reports | N/A |
| Festival slides | [link to slide](https://docs.google.com/presentation/d/18DdqWpRDYOYHGNDdb1UIt9uS6s0xNsXP4nWcZs8rlfA/edit?usp=sharing) |
| Final build / source revision | Here |
| Source code | [GitHub repository](https://github.com/Vg34100/ecs179-project) |

## How to play

Choose **Start** to play Day 1. Whistle the nearby Pikmin into your squad, select a color, and throw them at an enemy or toward an object. The landing circle and arc show where a throw is aimed. The left stick moves Olimar and steers the reticle, including aiming closer or further away. The right stick turns the camera. Controller aiming works with either mouse aiming setting. Nearby targets have aim assistance, and throws locked onto a living enemy adjust toward it while airborne.

Large Bulborbs can carry attacking Pikmin on their backs and shake them off. Dwarf Bulborbs take a strong landing hit. Whistle Pikmin back when you want to interrupt their job or keep them out of danger.

Idle Pikmin near a carryable object try to carry it. The count above the object shows how many have actually attached compared with the required number. Food and defeated enemies go to the Onion; treasure goes to the collection circle beside the ship. Deliver all treasure before the timer ends. Completing a day offers **Next Day** when another level remains. The campaign has three days.

Near the Onion, open its menu to store or withdraw followers. The field cap includes Pikmin outside your squad, including workers and airborne Pikmin. Food produced beyond that cap goes into storage. Onion storage and upgrades reset when the level restarts or changes.

Delivering a colored Onion releases three starters of that color, with overflow going into storage. If the field is full and none of the new color are outside, one delivery carrier is replaced with that color and the other two starters go into storage.

After a Pikmin dies, the Onion checks whether an unlocked color has no Pikmin in the field or storage and produces one rescue Pikmin if needed. At the field cap, that Pikmin goes into storage. Workers still count as alive. Running out of time or losing Olimar still ends the day.

Rush sends only the selected Pikmin color toward the cursor; other colors keep following. Red Pikmin deal bonus enemy damage. With an empty squad, the throw button punches one nearby enemy for 2 damage. Mouse aiming is enabled by default and can be changed in the pause menu's controls panel. In that mode, the mouse steers the reticle; hold the middle mouse button or left Alt to rotate the camera. Turning mouse aiming off lets movement steer the reticle too.

### Controls

Face buttons use Godot's standard A/B/X/Y mapping. Shoulder and trigger controls are L/R and ZL (LB/RB and LT on Xbox controllers). Hints switch between controller and keyboard when either is used.

| Action | Keyboard / mouse | Controller |
| --- | --- | --- |
| Move | WASD | Left stick |
| Aim | Mouse, or WASD with mouse aiming off | Left stick |
| Rotate camera | Hold middle mouse / left Alt and move mouse, or just mouse with mouse aiming off | Right stick |
| Throw selected color | Left click | A |
| Hold whistle | Q or right click | B |
| Dismiss squad | E | Hold Y |
| Rush | R | Tap Y |
| Previous / next color | Z / C | L / R |
| Jump and start the squad's delayed jump | Space | X |
| Open Onion menu nearby | F | D-pad Up |
| Pause / controls; close Onion menu | Escape | +; B goes back in menus |
| Look ahead / face camera forward | Tab | ZL |
| Menu navigation | Mouse or keyboard UI controls | D-pad / left stick; A confirms; B goes back |

In the Onion menu, L/R also switches between unlocked colors. Press down from the color cards to reach Amount, then use left/right to adjust it. Press down again for Withdraw, or left from Withdraw for Deposit. A confirms the focused button; B or + closes the menu.

### Extra scenes

- The campaign continues through [Day 2](scenes/world_2.tscn) and [Day 3](scenes/world_3.tscn).
- **Obstacle test** opens [the obstacle arena](scenes/test_level.tscn). Dirt accepts every color. Electric gates can shock vulnerable Pikmin and push Olimar back; yellow Pikmin can damage them safely. Fire and water geysers are passable and periodically activate. Red resists fire and blue resists water. Whistling can rescue a vulnerable Pikmin before its danger timer runs out.
- **Progression test** opens [the progression arena](scenes/progression_demo.tscn), starting with red Pikmin and a smaller field cap. Yellow/blue Onion pickups unlock those colors, and Flarlic increases capacity. These encounters are separate from the campaign layouts.

## Running and testing the project

Open [project.godot](project.godot) in **Godot 4.7.2** and run the project. The main scene is the title screen. Let Godot finish importing assets before playing.

[Gameplay checks](test/README.md) has the GdUnit4 commands and the manual checklist. The project includes the same GdUnit4 version used by Exercise 1.

| Recorded check | Result | Evidence |
| --- | --- | --- |
| Obstacle branch before merge | 47 tests passed; no failures, errors, skips, or flaky tests reported | [Obstacle report](reports/obstacles.xml) |
| Obstacles + Onion progression before merge | 66 tests passed; no failures, errors, skips, or flaky tests reported | [Combined report](reports/onion-progression.xml) |
| Merged source before the later charge and mouse aiming additions | 66 tests passed on revision `47a7288` | [Final merged report](reports/final-merged.xml) |
| Local browser smoke check | Title screen, Start, and keyboard movement checked in Edge | Web release; Compatibility renderer; single threaded |

### Current limitations

- Carryables use navigation paths where available, with a straight route as a fallback. Difficult delivery routes still need checking through a full playthrough.
- Onion storage, unlocked colors, and capacity do not persist between levels.
- Only 3 Pikmin Types, 1 Obstacle Type each, and 2 Enemy Types, more would have been preferred. No chance to add a full boss.
- No persistent world levels that are revisited across several days, levels instead play more as Dandori challenges from Pikmin 4 where you must collect all treasures during a strict time limit as a particular multi-tasking challenge.  


## Team

| Team member | GitHub | Main role | Subrole |
| --- | --- | --- | --- |
| Pablo Rodriguez Quinonez | [Vg34100](https://github.com/Vg34100) | Game Logic | Game Feel |
| Jocelyn Vu | [jocelynvu](https://github.com/jocelynvu) | User Interface and Input | Press Kit and Trailer |
| Pei Yu Lin / Jasmine | [LinpyJasmine](https://github.com/LinpyJasmine) | Movement/Physics | Audio |
| Henry Nguyen | [henrynguyen05](https://github.com/henrynguyen05) | Level and World Designer | Gameplay Testing |
| Johnny Betmansour | [jbetmans](https://github.com/jbetmans) | AI and Behavior Designer | Player Onboarding and Tutorial Design |
| William Tulius | [wftulliusucd](https://github.com/wftulliusucd) | Narrative and Cutscenes | [] |

The roles organize our work. The sections below describe individual contributions and should be updated as more work is integrated.

---
## Pablo Rodriguez Quinonez - Vg34100

### Main role: Game Logic

My contribution covers the initial squad commands, color selection, throwing and recall, enemy combat, carrying and delivery, food production, obstacle work, and Onion storage/progression. I kept the systems fairly small so the other roles could improve movement, behavior, presentation, and levels on top of them.

The main code is in [player aiming](scripts/player/player_aim.gd), [squad commands](scripts/player/player_squad.gd), [Pikmin behavior](scripts/pikmin/pikmin.gd), [carrying](scripts/pikmin/pikmin_carrying.gd), [carryable objects](scripts/objects/carryable.gd), [enemy combat](scripts/enemies/enemy.gd), [obstacle work](scripts/pikmin/pikmin_working.gd), [hazard reactions](scripts/pikmin/pikmin_hazards.gd), and [Onion storage](scripts/objects/onion_storage.gd).

### Subrole: Game Feel

The initial aiming and throwing went through several changes: steering the reticle with movement instead of camera rotation, making side-to-side aiming faster, adding forgiving target snapping, and guiding locked throws toward moving enemies. These are control and gameplay changes. Jasmine's later acceleration, following, jumping, and audio work is her contribution.

Evidence: [enemy aim assistance](https://github.com/Vg34100/ecs179-project/commit/4d0f773), [moving-target throw guidance](https://github.com/Vg34100/ecs179-project/commit/dadf050), and [carryable aim assistance](https://github.com/Vg34100/ecs179-project/commit/2659c83).

### Contributions outside these roles

I added GdUnit4 gameplay/integration tests and the two controlled test worlds. I also implemented the initial functional Onion menu so storage could be tested before its presentation was refined.

### Joint contributions

The later work was integrated with Jasmine's movement, squad jumping, audio, and second level, and Jocelyn's title screen, HUD, pause menu, and day-end flow. I adjusted the integration boundaries and added checks around them. Their original systems should not be counted as my individual implementation. Johnny later added [charge](https://github.com/Vg34100/ecs179-project/commit/d6085cf), [red Pikmin bonus damage](https://github.com/Vg34100/ecs179-project/commit/b71c141), and [optional mouse aiming](https://github.com/Vg34100/ecs179-project/commit/4d425c5).

See [the integration fix](https://github.com/Vg34100/ecs179-project/commit/a346fbe), [integration tests](test/integration/team_integration_test.gd), [obstacle PR #1](https://github.com/Vg34100/ecs179-project/pull/1), and [Onion PR #2](https://github.com/Vg34100/ecs179-project/pull/2).

### Competency claim: Debugging and Testing (Mastered)

The geysers were one issue I caught while trying the obstacles. They were raised above the ground, blocked movement, and stayed active constantly. I wanted everyone to be able to cross while they were off, with vulnerable Pikmin needing rescue when caught in a burst. Separating passage, activation timing, and immunity made the behavior easier to check. Only allowing the correct color to approach would have been simpler, but letting every color try gives the player a mistake they can recover from with the whistle. The [obstacle tests](test/obstacles/obstacle_test.gd) check passage, cycles, immunity, rescue, and death without rescue.
I also wanted to check the cases separately instead of assuming the hazard worked because one Pikmin survived it. An immune Pikmin should keep working, a vulnerable one should panic, and whistling should rescue it before the timer runs out. Checking those separately helped show whether the problem was the hazard itself or how the Pikmin reacted to it.

I also added checks for [carrying and recall](test/gameplay/gameplay_test.gd), [Onion progression](test/onion/onion_test.gd), and [integration with teammate systems](test/integration/team_integration_test.gd), using GdUnit4's scene runners like Exercise 1. A fresh checkout of merged revision `47a7288` passed all 66 tests with no test errors or failures. The [report](reports/final-merged.xml) records that run. 

Another issue I caught was that whistling while walking stopped Olimar's feet from moving. The command animation was replacing the whole walking animation. I changed it to use an [upper-body layer](https://github.com/Vg34100/ecs179-project/commit/2f9751e) so the legs could keep walking underneath. The test checks the actual foot and arm poses against the source animations, which helped confirm that both were playing together. 

I also investigated the freezing reported when passing through the Day 3 underpasses in the HTML build. The roof changed rendering modes whenever the player entered or left. I [changed the roof fading](https://github.com/Vg34100/ecs179-project/commit/a59f73f) to keep the rendering mode fixed and only change its opacity. The [integration test](test/integration/team_integration_test.gd) checks that the roof still fades and returns to full opacity without switching modes. I'm pretty sure this fixed it.

### Competency claim: Code Standards and Review (Mastered)

For Code Standards, I split aiming and squad commands out of the player script and put carrying, obstacle work, and hazard reactions in their own helpers. I wanted each job to handle its own cleanup so recalling a Pikmin would not leave an old carrying reservation or work assignment behind. The [player refactor](https://github.com/Vg34100/ecs179-project/commit/678ddda), [carrying helper](scripts/pikmin/pikmin_carrying.gd), and [work helper](scripts/pikmin/pikmin_working.gd) show that organization. I wanted someone working on movement or levels to be able to improve their part without having to understand every command first. For example, changing how a Pikmin moves toward an object should not change how its carrying spot gets released. Keeping that cleanup in the carrying helper gave the different commands one place to use.

For Review, I asked Jasmine to review [the obstacle PR](https://github.com/Vg34100/ecs179-project/pull/1). [She approved it](https://github.com/Vg34100/ecs179-project/pull/1#pullrequestreview-6199023781) and supported keeping the obstacles in a separate test world without affecting the campaign levels. The [obstacle encounters commit](https://github.com/Vg34100/ecs179-project/commit/9e0f6dc) shows that separation. I kept it because it gave us repeatable encounters while other people continued working on the levels. Her feedback addressed the scene organization. The [gameplay](test/gameplay/gameplay_test.gd) and [integration tests](test/integration/team_integration_test.gd) check recall, level separation, and campaign transitions. Her approval was not a detailed review of every helper, and the main Pikmin script still has several responsibilities.

### Competency claim: Versioning and Team Development (Mastered)

While my changes were still local, Jasmine added movement, jumping, audio, and another level. I updated my branches around that work and Jocelyn's interface changes. The [integration fix](https://github.com/Vg34100/ecs179-project/commit/a346fbe) corrected tracked audio references and added controller jumping while keeping A as throw.

I separated [obstacles into PR #1](https://github.com/Vg34100/ecs179-project/pull/1) and [Onion progression into PR #2](https://github.com/Vg34100/ecs179-project/pull/2). The second depended on the first branch. That kept the reviews smaller, but made the merge order less obvious. PR #2 was merged into the obstacle branch, then PR #1 brought both into main. I contacted Jasmine for review, and her approval is recorded on PR #1. A fresh checkout of the combined revision passed all 66 checks, including the [team integration suite](test/integration/team_integration_test.gd); the [results are here](reports/final-merged.xml). 
Next time I would check team updates earlier and put the dependency and merge order directly in both descriptions. I needed to check the shared player and campaign after integration, not only the obstacle world where I had been testing my own changes. The audio references had to load, jumping had to work alongside throwing, and winning a campaign level still had to lead to the next day. Those became integration checks because they crossed the boundaries between our contributions. The separate test worlds helped with repeatable encounters, but they could not tell me on their own whether the combined game still worked. That is why the merged checkout was another important check.

### Competency claim: Interaction Loops (Mastered)

The loop is to gather Pikmin, choose a color and job, watch its progress, receive a reward, and decide where to send the squad next. [Carrying](scripts/objects/carryable.gd) needs enough attached Pikmin to move. Calling them back can stop the delivery, so assigning them is a commitment the player can interrupt. My own playtesting also changed the hazard loop. Constantly active barriers mostly asked for the correct color. Passable geysers with timed bursts add a timing and rescue decision. Letting vulnerable Pikmin attempt the job makes the whistle useful when something goes wrong. I wanted recalling Pikmin to be an actual decision. Calling carriers back gives the player their squad again, but it can leave the object without enough Pikmin to move. The player then has to decide whether to finish that delivery, send them somewhere else, or collect more Pikmin first. That is why clearing the old assignment matters to the loop.

[Food and Onion logic](scripts/objects/onion.gd) turn deliveries into more Pikmin, while unlocks and Flarlic change the available colors and capacity. The [gameplay](test/gameplay/gameplay_test.gd), [hazard](test/obstacles/obstacle_test.gd), and [Onion tests](test/onion/onion_test.gd) cover interrupted work, delivery rewards, rescue, and progression. My initial version used a fixed carry speed and straight routes. Johnny later added [carrying navigation](https://github.com/Vg34100/ecs179-project/commit/83cdd94) and [a speed bonus for extra carriers](https://github.com/Vg34100/ecs179-project/commit/7a879b6), so those parts of the loop have since changed. The campaign routes still need a full playthrough with the latest version.

At the festival, we discussed how collecting a colored Onion did not make it clear enough that something had been unlocked. The starter Pikmin went into storage, so the player did not immediately see the new color in the world. I [changed the Onion behavior](https://github.com/Vg34100/ecs179-project/commit/8453133) to release three starters when there is room, store the extras, and show a message explaining the unlock. This gave the delivery a visible result before the player opened the Onion menu. The [Onion tests](test/onion/onion_test.gd) check available space, overflow, and what happens when the field is already full.

The [gameplay recording](.github/videos/gameplay-demo.mp4) shows a delivery being interrupted and resumed, food producing more Pikmin, and a whistle rescue. It was captured in Godot using timed controls in the existing test world.

---
## Jocelyn Vu — jocelynvu

### Main role: User Interface and Input

My contribution covers the menus and on-screen information the player sees from the title screen to the end of Day 3: the HUD, pause menu, controls screen, Onion menu redesign, and title screen. My goal was to make the game feel responsive and easy to read: the player should always know what's happening and see the game react to what they do. 

- **HUD:** day timer with progress bar, squad count and field count, selected Pikmin type, treasure counter, and a pause hint. In the last 30 seconds of the day, the timer turns red and flashes. When the squad changes, the number pops, and a "+N Pikmin!" message floats up when new Pikmin are made. The health bar shakes when Olimar is hit and flashes when health is low. 
- **Pause menu:** Resume, Restart, Controls, Main Menu, and Quit. It keeps running while the rest of the game is paused, and it opens with Escape or controller's + button.
- **Onion menu redesign:** I replaced the first functional layout with three color cards that show stored counts, fade out locked colors, add an On Field bar, and center the open and close hint. 
- **End of day screen:** shows whether the day was finished, time ran out, or the captain went down, with Next Day / Play Again and Main Menu buttons. Day 3 shows "Expedition Complete!"
- **Title screen:** created a 2D background (sky, sun, moving clouds, hills, trees, dirt, grass, flowers) behind a 3D scene with the Onion, ship, a rubber duck, and a Dwarf Bulborb on the hill. Pikmin run in from both sides at different times, gather in the middle, and celebrate, then wander around. Smaller clouds move slower so they look farther away. A Levels menu lets players start any day directly, and Esc or B goes back.
- **Visual style:** I picked the fonts (DynaPuff for titles and Balsamiq Sans for everything else) and gave every panel and button the same rounded corner style, with hover, pressed, and focus styles, so mouse, keyboard, and controller players can see what is selected. 

The main implementation is in the [HUD](https://github.com/Vg34100/ecs179-project/blob/main/scripts/ui/hud.gd), [pause menu](https://github.com/Vg34100/ecs179-project/blob/main/scripts/ui/pause_menu.gd), [Onion menu](https://github.com/Vg34100/ecs179-project/blob/main/scripts/ui/onion_menu.gd), and [title screen](https://github.com/Vg34100/ecs179-project/blob/main/scripts/ui/title_screen.gd).

Evidence: [HUD](https://github.com/Vg34100/ecs179-project/commit/1604d1c6826218e62c3cc541a4e7b4f2f74c6c1c), [pause menu](https://github.com/Vg34100/ecs179-project/commit/34cec26f6ff55d4a1b7bf66328d7008f1ce406b3), [controls screen](https://github.com/Vg34100/ecs179-project/commit/43169cdc491f83fa5ea0451c351a271afb4310aa), [end of day screen](https://github.com/Vg34100/ecs179-project/commit/e7b266c058621a82d7f459ad23e75cb2c8c29545), [win screen](https://github.com/Vg34100/ecs179-project/commit/586c103658c53909e6fe53fdccc935da143a020c), [flashing timer](https://github.com/Vg34100/ecs179-project/commit/da587ec778f21a07a8e8586533542533c98d4324), [treasure counter](https://github.com/Vg34100/ecs179-project/commit/cb0fe89ab10034a692ff063e772a1c3694c1c47d), [health bar and hit juice](https://github.com/Vg34100/ecs179-project/commit/fe46e62b51b9da2829b657d27a83f83305b766b5), [squad pop and Pikmin popup](https://github.com/Vg34100/ecs179-project/commit/d2dfbba4ef5659674a96434e1df764acfac44625), [Onion menu redesign](https://github.com/Vg34100/ecs179-project/commit/6bb2f8971f8f2be1e9bb81d2afcda3cb47ea5cb2), [fonts](https://github.com/Vg34100/ecs179-project/commit/fe0994eec75f16990f0aaaf1249a3f5cde03e304), [title screen redesign](https://github.com/Vg34100/ecs179-project/commit/2e29b4bd39241851a15c716acd96e3245f1b1662), [finished title screen](https://github.com/Vg34100/ecs179-project/commit/9797425f960d5089d496ed5b4f63dd21a7dcbb17), [level select](https://github.com/Vg34100/ecs179-project/commit/3b8036d9ca60b159fed34ccf1e20c315fa73cc0e).

### Subrole: Press Kit and Trailer

I made a 56-second trailer with a structure like a captioned game trailer. It opens on the title screen with a short story intro, shows one gameplay shot per core mechanic with a caption (Lead Your Squad, Fight Back, Grow Your Army, Every Color Has a Job, Bring the Treasure Home, Just Don't Let the Sun Go Down), and ends with the title. I recorded the clips in Godot and edited them in CapCut. The captions use the game's font and the title's outline style so they match the game.

I also made a press kit website using Google Sites. It has the title header, the trailer, features, screenshots, factsheet, the story, controls, credits, system requirements, and a footer saying it is not affiliated with Nintendo. I kept the style consistent with the game by using the same green color and fonts, and the same control names as the in game controls screen. 

Evidence: [trailer](https://drive.google.com/file/d/12GxW-who6Igu_RKk9ev8HHVlLap3MrOt/view?usp=sharing), [original trailer file](https://drive.google.com/file/d/1QiszHyTyHBkACLXxyJrffklbaZqGmSf7/view?usp=drive_link), and [press kit](https://sites.google.com/ucdavis.edu/not-pikmin-press-kit/home).

### Contributions outside these roles

- **Day 3 difficulty:** Day 3 felt too easy when I played it, so I made the player start with only red Pikmin. Players have to find the yellow and blue Onions to unlock those colors. I also added water geysers around the yellow Onion and fire geysers on the ramp, so players need the right color to go through. I added three new treasures, and one of them sits on top of a hill guarded by fire geysers. At the end there's a gauntlet with an electric gate, a row of fire geysers, a row of water geysers, and a heavy final treasure guarded by a Bulborb. I also added more enemies throughout the map and a dirt wall blocking the tunnel. [See Harder Day 3](https://github.com/Vg34100/ecs179-.project/commit/b1dd6972c9d4fcee2022367db180a7066185893a)
- **Level fixes:** While playtesting, I found that the player could jump over the world 2 border walls, so I [raised their collision height](https://github.com/Vg34100/ecs179-project/commit/749efaadc3f0060cf9678f7ce200409d45788677). I also fixed a warning on the tunnel dirt wall by [resizing its collision shape](https://github.com/Vg34100/ecs179-project/commit/4bb303ff7fda4132d10a75bb9f9046d55f335512) instead of stretching the whole wall. 
- **Missing UID file:** After pulling the pathfinding update, I noticed it was missing the `navigation.gd.uid`, so Godot made a different one on each person's computer. Since it was Johnny's script, I opened [PR #3](https://github.com/Vg34100/ecs179-project/pull/3) instead of pushing to main, so he could check it first. He reviewed and merged it.

### Joint contributions

My UI is built on top of systems my teammates made. The HUD shows Pablo's squad, Onion storage, and treasure systems, and my health bar uses Johnny's [captain health system](https://github.com/Vg34100/ecs179-project/commit/15b93fdb2afad3c62e59d19b34514c041e5fb985). My Onion menu redesign is based on Pablo's [original Onion menu](https://github.com/Vg34100/ecs179-project/commit/7147971a121042f42c37c592a41774ef2d125834) and storage logic, and I merged his [Onion PR #2](https://github.com/Vg34100/ecs179-project/pull/2). My end of the day screen uses his next level setting to move from one day to the next. 

Teammates also added to the UI I built. Johnny added [mouse aiming](https://github.com/Vg34100/ecs179-project/commit/5d2901ca838caccfefa650b24c77b31201afe552) to the pause menu, and Pablo added [gameplay feedback](https://github.com/Vg34100/ecs179-project/commit/6eca186f0b2abf84e9afa56e209d08bbffd55642) and [controller and browser input](https://github.com/Vg34100/ecs179-project/commit/da7216f3101a3c64ebd55c2798dc32b9fcf41e80#diff-42f699c5e3406aedeea28688f204e6452571ea72cb2d56063fcf718b3390dcbe), including Pikmin portraits and controller hints in the HUD. Jasmine first added practice day buttons to the title screen. I later [removed them](https://github.com/Vg34100/ecs179-project/commit/0ab8bfe582d1553da05c6ee2a3739c3b53d4235f) to clean up the menu, then added a [Levels menu](https://github.com/Vg34100/ecs179-project/commit/3b8036d9ca60b159fed34ccf1e20c315fa73cc0e) so players can still start any day directly. Henry built the Day 3 layout and the [tunnel](https://github.com/Vg34100/ecs179-project/commit/033c1e95d65f827174066c253735ec86564e656e), and Jasmine built world 2. My work on those levels focused more on difficulty and fixes, not building the levels themselves. 

The original systems and these additions remain my teammates' individual contributions. 

### Competency claim: Interaction Design (Mastered)

I designed the HUD so players can read what is important at a glance and see the game reacts to what they do. In the last 30 seconds of the day, the timer red and flashes, so players notice the time is running out without reading the numbers. The squad count pops when it changes, and a "+N Pikmin!" message floats up when more Pikmin are made. Johnny previously made the captain's health system, but I turned the health bar to where it shakes when he gets hit, and flashes when the health gets low. I kept these effects short so they stand out without getting in the way. My goal was to make the game more interactive to the actions you choose to make as a player. 

Every menu button has a normal, hover, pressed, and focus states, and focus moves to the first button when a menu opens. I did this so keyboard and controller plays can always see what is selected.

At the class festival, players outside the team tried the game. I noticed that majority of the people were  lost and didn't know things like going back to the Onion to unlock new colors. After the festival, Pablo added more hints to the HUD. A limitation is that it was hard for me to tell what was missing from a new player's perspective, because I already knew how the gaem works. The festival showed me that the HUD was good at showing what happened, but not at telling what the player should do next.

**Evidence:** [flashing timer](https://github.com/Vg34100/ecs179-project/commit/da587ec778f21a07a8e8586533542533c98d4324), [squad pop and Pikmin popup](https://github.com/Vg34100/ecs179-project/commit/d2dfbba4ef5659674a96434e1df764acfac44625),[health bar and hit juice](https://github.com/Vg34100/ecs179-project/commit/fe46e62b51b9da2829b657d27a83f83305b766b5), [button styles](https://github.com/Vg34100/ecs179-project/commit/287c1edeaf46ec0385b29aed0519a6f941efb84c).

### Competency claim: Interaction Loops (Mastered)

The core loop is: gather Pikmin, throw them at enemies, carry the bodies to the Onion, get more Pikmin, and use the bigger squad to carry treasure. I made the HUD show each step so the player can see the loop is working. The squad count shows how many Pikmin that are following you, the "+N Pikmin!" pop confirms when the Onion makes new Pikmin, and the treasure counter shows the progress toward finishing the day. The timer adds pressure, so every trip you have to decide whether you want to grow your squad or go for the treasure. When the time runs out or all the treasure is collected, the end of day screen closes the day and next day continues to be a bigger loop. 

On Day 3 I added a second loop on top: find an Onion, unlock a new color, and use it to get past hazards that require that color. I kept Pablo's single "Next Day / Play Again" button instead of adding a separate Continue button, because players can restart the level from the main menu. 

A limitation is that the HUD shows the result of each step but not what to do next. Henry's tutorial now teaches the controls, but we didn't have it yet at the festival, and many players didn't know what the goal was. They didn't realize they were supposed to collect treasure before the time ran out. The HUD shows the treasure counter and timer, but never explains them, so more hints would help new players understand the loop. 

**Evidence:** [treasure count](https://github.com/Vg34100/ecs179-project/commit/cb0fe89ab10034a692ff063e772a1c3694c1c47d), [end of day screen](https://github.com/Vg34100/ecs179-project/commit/e7b266c058621a82d7f459ad23e75cb2c8c29545), [HUD](https://github.com/Vg34100/ecs179-project/commit/1604d1c6826218e62c3cc541a4e7b4f2f74c6c1c), and [harder Day 3](https://github.com/Vg34100/ecs179-project/commit/b1dd6972c9d4fcee2022367db180a7066185893a).

### Competency claim: Evaluation and Iteration (Mastered)

When playing Day 3, I felt that it was too easy. I could finish in two minutes with a large squad count of every color and never needed a real game plan. I decided the problem was that the color rules never mattered, so I made it where the player only starts with red Pikmin and placed yellow and blue Onions behind water and fire geysers. This makes the player earn each color and then use it. I added more treasures, enemies, and obstacles throughout the map. I also added a final gauntlet guarded with electric gates, water geysers, and fire geysers, ending in a heavy treasure, so it tests both the color and squad size. I kept the timer the same amount, so the challenge is coming from planning, and not rushing. 

After the redesign I played it again and found two ways to skip the obstacles. The fire around the hill did not need to be destroyed, so I moved it to on top next to the treasure. The tunnel had no obstacle, so I added a dirt wall that has to be broken first. In world 2, I noticed that you can jump over the border walls and run in the void, so I raised the collisions but kept it to where it doesn't block the camera. 

At the festival, I watched players outside my team try the game, and Day 3 turned out to be way too hard for them, mostly because they didn't know what to do next. When I tested Day 3 myself, it felt balanced, but I already knew the rules and controls, so I couldn't see this. The festival showed me that my changes made the level harder to understand, not just harder to play. 

**Evidence:** [harder Day 3](https://github.com/Vg34100/ecs179-project/commit/b1dd6972c9d4fcee2022367db180a7066185893a) and [world 2 border walls](https://github.com/Vg34100/ecs179-project/commit/749efaadc3f0060cf9678f7ce200409d45788677).

### Competency claim: Versioning and Team Development (Mastered)

Throughout the project, I used Git and GitHub to merge my interface work with my changes. I kept each commit focused on one change and skipped Godot's automatic .import files. I also used prefixes like feat:, style:, or fix:, to show what kind of change I am making. Teammates often pushed while I was still working. When that happened, I committed my work first, fetched, checked whether anyone changed the same files, and then pulled, so I never overwrote anyone's work. I also merged Pablo's [PR #2](https://github.com/Vg34100/ecs179-project/pull/2) into his obstacle branch, which reached main through PR #1, and later built my Onion redesign on top of it. When I noticed navigation.gd.uid was missing from the pathfinding commit, I opened [PR #3](https://github.com/Vg34100/ecs179-project/pull/3) on its own branch instead of pushing to main. The script was Johnny's, so I used the same review process and let Johnny approve the change. He reviewed and merged it. 

I also ran into two problems. When I merged PR #2, I didn't realize at first that it targeted the obstacle branch instead of main. Later, a pull failed because my project folder had untracked files. I checked that they weren't my own changes, discarded them, and pulled again. In the future projects, I would check a PR's target branch before merging and keeping unnecessary files out of my repository folder. 

### Competency claim: Debugging and Testing (Developed)

While playtesting world 2, I found that I was able to jump out of the map from the JumpLog and the steps. The walls' collision was only 1.3 units tall, so I raised it. My first attempt didn't fully fix it, so I went back, resized them, and repeated the same jumps. 

On Day 3, Godot warned that the tunnel dirt wall's non-uniform scale could make physics behave wrong. I think notice that it tended to lag around tunnel, so I reset the scale and resized the collision shape and model instead. I retested that the Pikmin can break and go through the tunnel to carry a treasure. A limitation is that I tested these by playing them myself. If the levels change later, someone would have to replay them to make sure the same bugs don't come back. 

**Evidence:** [world 2 walls](https://github.com/Vg34100/ecs179-project/commit/749efaadc3f0060cf9678f7ce200409d45788677) and [tunnel wall fix](https://github.com/Vg34100/ecs179-project/commit/4bb303ff7fda4132d10a75bb9f9046d55f335512).

### Competency claim: Code Standards and Review (Developed)

I tried to write my UI code my teammates could safely change. In the Onion menu script, I used unique names instead of long node paths, so the layout can be rearranged without breaking the code. In HUD script, I made settings like the day length, warning time, and low health threshold editable in the Inspector, so anyone can adjust them without changing the code.  

I also reviewed Henry's tunnel code after pathfinding was added. I pointed out comments that still described carrying as a straight line with no pathfinding, which can mislead someone placing new tunnels. I suggested new wording and let him know to check my comments, and he later fixed it. My comments focused more on readability rather than bugs. 

**Evidence:** [comment in tunnel.gd](https://github.com/Vg34100/ecs179-project/commit/033c1e95d65f827174066c253735ec86564e656e), and [his README](https://github.com/Vg34100/ecs179-project/commit/e23d7d6fdba4846dcdd3652b65dd31a88d3be337#diff-b335630551682c19a781afebcf4d07bf978fb1f8ac04c6bf87428ed5106870f5). [his tunnel fix](https://github.com/Vg34100/ecs179-project/commit/b46e1fda473489313e39ac1819f6f17fe6b9cb06), and [his README fix](https://github.com/Vg34100/ecs179-project/commit/d6a2fb75874d659090040b900a0b2f309a3d32b2).

### Competency claim: Design Context (Developed)

Since our game is based on Pikmin, I modeled the HUD after the series. Like in Pikmin, the squad count sits in the bottom corner and the selected Pikmin type in the other, so players who know the series can find information where they expect it. The day bar at the top gives the same sense of a day running out that the series uses. 

For trailer and press kit I looked at how real indie games are presented. The trailer tells a quick story with captions over gameplay and ends on the title, so the viewers understand the game in under a minute. The press kit gives the basic info someone would need to write about the game: factsheet, screenshots, and credits. Since the game is based on Pikmin, I added a note that it's a fan project not affiliated with Nintendo. 

**Evidence:** [trailer](https://drive.google.com/drive/home?dmr=1&ec=wgc-drive-hero-goto) and [press kit](https://sites.google.com/ucdavis.edu/not-pikmin-press-kit/home). 

### Competency claim: System Interrelations (Developed)

The HUD depends on systems my teammates built: the squad, Onion storage, treasure delivery, captain health, and the day flow. For the "+N Pikmin!" popup I count Pikmin both on the field and in Onion storage, because the field limit can send them straight into storage. 

On Day 3 I designed around how systems affect each other. Each hazard only lets one color through, and the Onion pickups unlock new colors, so the hazards can affect the order players progress. The heavy final treasure needs a squad close to the field limit. I also learned that when walls move, the navigation mesh has to be rebaked or Pikmin will still walk where the old walls were. A limitation is that with so many systems connected, I couldn't test every situation a player might run into, so some cases can leave a player stuck.

**Evidence:** [squad pop and popup](https://github.com/Vg34100/ecs179-project/commit/d2dfbba4ef5659674a96434e1df764acfac44625) and [Day 3](https://github.com/Vg34100/ecs179-project/commit/b1dd6972c9d4fcee2022367db180a7066185893a).

### Individual contribution and assistance

My individual contribution focused on the user interface (HUD, pause menu, controls screen, end of day screen, Onion menu redesign, and the title screen), the trailer and press kit. I used AI assistance for implementation guidance, debugging, and Godot features. I did the actual building, designing, level design, testing, press kit and trailer. My teammates built the systems my work depends on, including gameplay logic, movement, audio, levels, and pathfinding. 

---
## Pei Yu Lin / Jasmine - LinpyJasmine

### Main role: Movement and Physics

My main contribution was improving player movement and Pikmin squad behavior. I extended the existing movement system with acceleration, deceleration, smooth rotation, dynamic squad formation, local separation, and adaptive catch-up speed. These changes were designed to make movement smoother while preventing Pikmin from excessively overlapping or falling behind the player.

I also implemented player jumping and a wave-based squad jumping mechanic. When the player jumps, following Pikmin jump sequentially according to their formation rows, creating a wave effect while maintaining their existing following behavior.

The main implementation is in [player movement](https://github.com/Vg34100/ecs179-project/blob/main/scripts/player/player.gd), [squad management](https://github.com/Vg34100/ecs179-project/blob/main/scripts/player/player_squad.gd), and [Pikmin movement](https://github.com/Vg34100/ecs179-project/blob/main/scripts/pikmin/pikmin.gd).

### Subrole: Audio

I implemented audio feedback for both the player and Pikmin. Player sounds include footsteps, whistling, throwing, dismissing the squad, and switching Pikmin types. Pikmin sounds include recruitment, throwing, landing, attacking, carrying, and death.

Rather than playing footsteps at a fixed interval, I connected footstep timing to the player's actual movement. I also introduced a centralized audio manager with spatial audio, randomized pitch, voice pooling, playback limits, and sound priorities to manage situations where multiple Pikmin perform actions simultaneously.

Additionally, I incorporated looping background music to support the game's lighthearted exploration atmosphere.

Evidence: [game audio manager](https://github.com/Vg34100/ecs179-project/blob/main/scripts/audio/game_audio.gd), [player audio](https://github.com/Vg34100/ecs179-project/blob/main/scripts/audio/player_audio.gd), [audio assets](https://github.com/Vg34100/ecs179-project/tree/main/assets/audio), and [player scene](https://github.com/Vg34100/ecs179-project/blob/main/scenes/player.tscn).

### Contributions outside these roles: World 2

I designed and implemented the second level to extend the gameplay beyond the original prototype. World 2 introduces a larger environment, additional enemies, multiple treasures, physical obstacles, and areas where players can use the new jumping mechanic.

Instead of introducing an entirely different gameplay system, I reused the existing combat, carrying, squad management, and treasure delivery systems while increasing the complexity of the environment and objectives.

I also added level progression and a direct level-selection option to make the second level easier to access during development and testing.

Evidence: [World 2](https://github.com/Vg34100/ecs179-project/blob/main/scenes/world_2.tscn), [title screen](https://github.com/Vg34100/ecs179-project/blob/main/scripts/ui/title_screen.gd), and [HUD and level progression](https://github.com/Vg34100/ecs179-project/blob/main/scripts/ui/hud.gd).

### Joint contributions

My movement and audio systems were integrated with the team's existing squad commands, combat, carrying, obstacle interactions, and user interface systems.

I worked with the game logic implementation developed by Vg34100 and the interface systems developed by Jocelyn. During integration, I addressed compatibility issues involving the audio manager, player scene, HUD visibility, and input configuration.

Vg34100 later contributed integration fixes for audio setup and controller jumping. I also reviewed the obstacle pull request and supported the decision to introduce new obstacles in a separate test world so that existing level layouts could remain unaffected.

The original combat, carrying, obstacle, Onion progression, and UI systems remain my teammates' individual contributions.

Evidence: [Obstacle PR #1](https://github.com/Vg34100/ecs179-project/pull/1), [my pull request review](https://github.com/Vg34100/ecs179-project/pull/1#pullrequestreview-6199023781), and [shared audio and controls integration](https://github.com/Vg34100/ecs179-project/commit/a346fbe).

### Competency claim: Versioning and Team Development (Mastered)

Throughout the project, I used Git and GitHub to integrate my movement, physics, audio, and level-design contributions with systems developed by other team members.

One integration challenge occurred because the player scene contained both movement-related components and interface elements. Replacing the entire scene with an earlier version could restore outdated HUD elements and create overlapping text. I addressed this by preserving the updated interface configuration and adding only the audio resources and nodes required by my implementation.

I also integrated jumping without removing the existing squad commands. Space was assigned to jumping while mouse-based throwing remained available. Controller jumping was subsequently integrated by my teammate.

I participated in the team's review process through [Obstacle PR #1](https://github.com/Vg34100/ecs179-project/pull/1#pullrequestreview-6199023781). I supported the use of a separate obstacle test world because it reduced interference with campaign development and provided an isolated environment for evaluating new mechanics.

The team's merged version was reported to pass 66 automated tests, including integration checks. These results represent collective team verification rather than tests that I individually authored.

Evidence: [integration fix](https://github.com/Vg34100/ecs179-project/commit/a346fbe), [team integration tests](https://github.com/Vg34100/ecs179-project/blob/main/test/integration/team_integration_test.gd), and [merged test report](https://github.com/Vg34100/ecs179-project/blob/main/reports/final-merged.xml).

In future projects, I would use smaller feature-specific commits and coordinate changes to shared scene files earlier to reduce integration conflicts.

### Competency claim: Interaction Loops (Mastered)

My contribution focused on strengthening the repeated cycles of player movement, squad response, audio feedback, exploration, and objective completion.

The immediate interaction loop begins when the player moves or issues a command. The Pikmin respond through dynamic formation, separation, and adaptive catch-up, while audio feedback communicates actions such as recruitment, throwing, landing, and carrying. These responses help the player understand the consequences of their actions and decide what to do next.

I also introduced wave-based jumping as an alternative to simultaneous squad jumping. Instead of having every Pikmin jump at the same time, I designed a sequential response based on formation rows. This creates a repeated interaction in which the player's action produces a coordinated squad response while preserving the existing following behavior.

At the level scale, I designed World 2 to extend the exploration and treasure-collection loop. Compared with World 1, World 2 introduces a larger environment, additional enemies, physical obstacles, and multiple treasures. Players must repeatedly gather their squad, explore the environment, engage with enemies, assign Pikmin to carry treasures, and return to the ship before completing the level.

I considered simply increasing the number of enemies, but combining exploration, obstacles, and multiple objectives creates more opportunities for players to make decisions about movement and squad allocation. The level reuses the gameplay systems implemented by my teammates rather than introducing unrelated mechanics.

Evidence: [player movement](https://github.com/Vg34100/ecs179-project/blob/main/scripts/player/player.gd), [squad management](https://github.com/Vg34100/ecs179-project/blob/main/scripts/player/player_squad.gd), [Pikmin behavior](https://github.com/Vg34100/ecs179-project/blob/main/scripts/pikmin/pikmin.gd), [audio feedback](https://github.com/Vg34100/ecs179-project/blob/main/scripts/audio/game_audio.gd), [World 2](https://github.com/Vg34100/ecs179-project/blob/main/scenes/world_2.tscn), and [level progression](https://github.com/Vg34100/ecs179-project/blob/main/scripts/ui/hud.gd).

One limitation is that the jumping obstacles are optional, so jumping is not yet essential to completing the exploration loop. Further playtesting could evaluate whether audio feedback improves command recognition and whether the additional objectives in World 2 encourage more meaningful exploration and squad-management decisions.

### Competency claim: Code Standards and Review (Mastered)

I organized the audio implementation into reusable components rather than embedding all sound playback logic directly into the player and Pikmin scripts.

The centralized GameAudio manager handles audio playback, spatial positioning, voice limits, and priorities, while the PlayerAudio component manages player-specific feedback. Gameplay scripts request sounds when relevant actions occur instead of managing individual audio players themselves.

I considered attaching separate audio players to every Pikmin. Although this would have been straightforward for individual characters, it would duplicate playback logic and make simultaneous sound management more difficult. A shared manager provides a more consistent interface and centralizes audio-related configuration.

For movement, I used descriptive variables and exported parameters for acceleration, deceleration, rotation speed, jumping velocity, separation, and wave-jump timing. This allows movement behavior to be adjusted through Godot's Inspector without repeatedly modifying the underlying implementation.

I also participated in reviewing the team's obstacle implementation. My feedback supported keeping experimental obstacles separate from the existing campaign scenes, reducing the risk of unrelated changes affecting level behavior.

Evidence: [GameAudio](https://github.com/Vg34100/ecs179-project/blob/main/scripts/audio/game_audio.gd), [PlayerAudio](https://github.com/Vg34100/ecs179-project/blob/main/scripts/audio/player_audio.gd), [player movement](https://github.com/Vg34100/ecs179-project/blob/main/scripts/player/player.gd), and [my GitHub review](https://github.com/Vg34100/ecs179-project/pull/1#pullrequestreview-6199023781).

My existing review primarily addressed scene organization rather than detailed code-level issues. A more technically specific review of state transitions, resource management, or cancellation behavior would provide stronger evidence for this claim.

### Competency claim: System Interrelations (Mastered)

I implemented movement and audio features that depend on interactions between multiple gameplay systems rather than operating as isolated mechanics.

The wave-jumping system connects player input, squad management, formation ordering, Pikmin states, and character physics. When the player successfully jumps, the squad system calculates a delay for each formation row. Following Pikmin then execute their jumps sequentially while maintaining their existing movement behavior.

A key design decision was to keep jumping Pikmin in their FOLLOWING state rather than switching them to the THROWN state. Reusing the throwing state would have been simpler, but it could interfere with squad membership, attack behavior, and landing logic. Scheduled jumps are also canceled when Pikmin leave the following state, preventing them from performing an outdated movement command while carrying, attacking, or being dismissed.

The audio system demonstrates another interaction between gameplay systems. Footstep playback depends on actual player movement and grounded state instead of keyboard input alone. This prevents footsteps from continuing when the player is stationary, blocked by an obstacle, or airborne.

The shared audio manager also connects Pikmin actions to spatial audio, playback priorities, and voice limits. Death sounds are managed independently of individual Pikmin lifetimes so that removing a character does not immediately interrupt its audio feedback.

Evidence: [player movement](https://github.com/Vg34100/ecs179-project/blob/main/scripts/player/player.gd), [squad management](https://github.com/Vg34100/ecs179-project/blob/main/scripts/player/player_squad.gd), [Pikmin state and movement](https://github.com/Vg34100/ecs179-project/blob/main/scripts/pikmin/pikmin.gd), [player audio](https://github.com/Vg34100/ecs179-project/blob/main/scripts/audio/player_audio.gd), and [game audio manager](https://github.com/Vg34100/ecs179-project/blob/main/scripts/audio/game_audio.gd).

The main limitation is that wave jumping provides coordinated movement but does not implement obstacle-aware pathfinding. Further testing should compare simultaneous and sequential jumping, verify cancellation during state transitions, and evaluate movement and audio behavior under different squad sizes.

### Individual contribution and assistance

My individual contribution focused on movement and physics improvements, squad jumping, audio integration, and the design and implementation of World 2. I used AI assistance for code generation, implementation guidance, audio asset generation, debugging, and documentation. My teammates contributed the underlying gameplay logic, interface, obstacle mechanics, integration fixes, and automated tests.

---
## Henry Nguyen — henrynguyen05

### Main role: Level and World Designer

I designed and built the game's third level, Day 3. The layout decision was based around the existing systems that were already built. From the logic to the (straight-line carrying, Olimar's 1.28 m jump, CharacterBody3D slope limits) so the level works with the team's code without changing it.

I also added the tutorial world, a separate level that teaches new players the controls before Day 1.

#### Day 3 level: (scenes/world_3.tscn)
[World 3](https://github.com/Vg34100/ecs179-project/blob/main/scenes/world_3.tscn)

The map is 64 x 60, so it more than twice the area of Day 2 (40 x 36 m). It is split by a 4.5 m rock ridge running east to west across the middle. Base camp (Ship, Onion, starting squad) sits in the south; most treasure sits north of the ridge, so every trip to get across the ridge is a challenge. 

- **Three ways across the ridge, each with a different feel:**
  - Tunnel (center): the shortest route. Blocked with a dirt wall (needs Pikmins to break it) to create more resistance. 
  - Ridge Pass (west): a raised ramp with 20-degree ramps on both ends. Slower, but Olimar and the whole squad can walk over it. One of the rubber duck treasures comes home this way. Where it is blocked by Fire Geysers making it so that only the red Pikmins can go through. 
  - East Gap: a opening at ground level, framed by two short rock pillars so it reads from base camp. Also blocked by a dirt wall to make it harder to pass. The gold nugget treasure comes home through it.
- **Obstacles**: two fallen logs, five boulders, and 4 m boundary walls on all four sides.
- **Hidden Bunker**: A bunnker in the top right corner with a electrical gate (only yellow Pikmins can destroy it) to protect the Gold Treasure

Designing around straight-line carrying. Our carry code walks items in a straight line to the nearest Ship (treasure) or Onion (food), with no pathfinding. A treasure placed behind a wall would be stuck forever. I placed every treasure and food item so that its straight line home runs through one of the three crossings: the item, the center of its crossing and its drop-off point are all on one line.

#### Tutorial world (scenes/tutorial.tscn)
[Tutorial](scenes/tutorial.tscn) | [Lesson script](scripts/world/tutorial.gd) | [Lesson box](scripts/ui/tutorial_panel.gd)
 
When we playtested the three levels, people didn't know how to use the controls or what they were supposed to do. I decided to fix this with a new world that players go through before Day 1. It has 17 short lessons, and each one has to be done before the next one starts.
 
| Area | What it teaches |
| --- | --- |
| Start | Run, turn the camera, look ahead |
| Logs | Jump, punch |
| Pikmin camp | Whistle, aim and throw, disband, call everyone back, rush a dirt wall |
| Home base | Attack a Dwarf Bulborb, carry food to the Onion, use the Onion menu, switch colors, open the electric gate |
| Treasure room | Defeat the guard and carry the rubber duck to the Ship |
 
- **One thing at a time:** a box at the top says what to do and which keys to press. It switches between keyboard and controller buttons. Most lessons also have an arrow pointing to the goal.
- **The map controls the order:** wooden gates, logs, a dirt wall and an electric gate separate the areas, so players can't skip ahead before learning the control they need.
- **Players can't fail:** there is no timer, Olimar's health refills, and the Onion replaces Pikmin if too many die. If the squad is empty during a lesson that needs Pikmin, the box reminds the player to whistle.
- **Getting there:** Start asks "First time playing?" so new players get the tutorial and everyone else can go straight to Day 1. It is also in the Levels menu, and can be skipped from the pause menu.
 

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
- Playtesting showed that new players didn't understand the controls or the goal, which led to the tutorial world.

### Contributions outside these roles

Level progression to Day 3 (scripts/ui/hud.gd, scenes/world.tscn, scenes/world_2.tscn): the day-end screen originally only knew how to go from Day 1 to Day 2. I worked on making each level's HUD point to the next level, so winning Day 2 now leads to Day 3, the end screen shows the correct day number.

### Joint contributions

- **Carrying system**: Day 3's layout depends on the team's carryable.gd, especially its straight-line movement to the nearest delivery point. The three new carryables are inherited scenes of the shared carryable.tscn. Worked with the team to ensure the pathfinding was correct and implemented the same as all the other levels. 
- **HUD and day flow**: the hud.gd progression change sits inside the HUD's existing day-end logic and needed to fit with its newer Allow Day Advance setting.
- **Tutorial:** it is built from the team's existing systems (squad, throwing, carrying, enemies, Onion menu, obstacles and HUD), so players practice with the same mechanics they use in the real levels. It also adds to Jocelyn's title screen, HUD and pause menu.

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
- New work lives in new files (world_3.tscn, hill.gd, tunnel.gd, new carryable scenes, and the tutorial's tutorial.tscn, tutorial.gd, tutorial_panel.tscn and tutorial_panel.gd), so it can't conflict with teammates' files. Godot .tscn files merge badly, so avoiding shared scenes matters.
- Shared files I touched: hud.gd, title_screen.gd/.tscn, pause_menu.tscn, controller_menu_test.gd, world.tscn, world_2.tscn

#### Development and Iteration
- I am making sure each commit and merge has a description so that my teammates can understand what I am doing.
- Communicating with my team when I am working on it so no overlap happens
- Making sure all the commits and merges do not mess with my teams work beforehand. 

Testing and Evaluation
- After merging, all three levels load and chain together, and the title screen's Levels menu can open the tutorial and any day. Finishing the tutorial leads into Day 1.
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
- Carrying: Carrying originally used straight line, but now it uses the navigation mesh, so treasure can also path around walls
- Movement: Olimar's jump peaks at 1.28 m, so the 1.7 m ledge can't be jumped onto, and walls are 3–4 m so they can't be jumped over even from a hilltop.
- Camera and aiming: the tunnel roof fades because the camera sits behind Olimar; the roof's collider spans 2.6–4.5 m because the aim ray starts 4 m above him.
- Physics: a ramp starting exactly at floor level stopped carried treasure, so every hill sinks 0.3 m into the floor.
- Tutorial: each lesson checks the real game systems to know when it's done. For example, the whistle lesson checks the squad size, the food lesson waits for a delivery to the Onion, and the treasure lesson listens for the Ship's treasure_collected signal.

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
- Playtesting showed that Days 1 to 3 didn't explain enough to new players. The tutorial now teaches dirt walls, electric gates and carrying before players need them in Day 3.

#### My Contribution
The design context and choices of Day 3 are all mine. Making sure the level is more difficult and making the game longer and a challenging twist to it. 

### Competency Claim: Interaction Loops [Developed]
#### Claim

Day 3's layout strengthens the game's core loop and adds smaller loops around each crossing.

#### Technical Approach
- Core loop: explore → gather the squad → clear enemies → carry home → food becomes more Pikmin.
- Growth first: food lies on routes to the Onion. No yellow or blue food to start with. Players need to find the onion on the map in order to gain a yellow or blue food to unlock other treasures
- Crossing loop: choose a crossing, clear its guard, escort the carriers through, return.
- Tutorial loop: the tutorial walks players through the core loop once in a safe place: whistle, throw, defeat an enemy, carry food home, get more Pikmin, open a path, and bring back treasure.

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
- Tutorial: playtesters were confused about the controls and the goal, so instead of only changing the levels, the tutorial world was added before Day 1.

#### Testing and Evaluation
- Each change was checked by replaying the same case.
- Next iteration: pathfinding for carried enemy corpses, and more playtests with other people to tune the timer and see if the tutorial fixed the confusion.

#### My Contribution

The iteration decisions are mine from play testing and debugging. 

---
## Johnny Betmansour — jbetmans

### Main role: AI and Behavior Designer

I extended how Pikmin and the captain respond to the player, building on Pablo's Pikmin states and carrying code. My work covers the charge command, per-type combat stats, captain health (and ability to be damaged), carrying navigation, and mouse-aiming controls.

- **Charge command:** [Charge](https://github.com/Vg34100/ecs179-project/commit/d6085cf) sends the squad to the cursor location through a new CHARGING state in `pikmin.gd`, as in Pikmin, instead of only at snapped targets. Pikmin will automatically attack or carry whatever they find at the location.
- **Per-type stats:** [Red Pikmin deal bonus damage to enemies](https://github.com/Vg34100/ecs179-project/commit/b71c141) (as in the original game), so color choice matters in combat.
- **Captain health:** [Captain health, damage, and death](https://github.com/Vg34100/ecs179-project/commit/15b93fd) gives the player a way to fail. I extended the existing scripts to enable the player to take damage, knock-back, and die. 
- **Carrying navigation:** [Pathfinding while carrying](https://github.com/Vg34100/ecs179-project/commit/83cdd94) replaced straight-line carrying with Godot's navigation. [More Pikmin carry faster](https://github.com/Vg34100/ecs179-project/commit/7a879b6) gives players a reason to assign more Pikmin than needed to a task.
- **Mouse aiming controls:** [Mouse aiming mode](https://github.com/Vg34100/ecs179-project/commit/4d425c5) and [mouse-aim toggle](https://github.com/Vg34100/ecs179-project/commit/5d2901c) added a new control scheme to the game for people who wish to play using mouse and keyboard. I designed it to fit seamlessly with the existing controls, with a toggle in the menu to change as needed plus sensitivity controls.

### Subrole: Player Onboarding and Tutorial Design

I made the new controls visible in the game. [Charge controls](https://github.com/Vg34100/ecs179-project/commit/b4eeb92) and a [mouse-aim toggle](https://github.com/Vg34100/ecs179-project/commit/5d2901c) were added to the pause menu's Controls panel. [Mouse aiming mode](https://github.com/Vg34100/ecs179-project/commit/4d425c5) lets the mouse move the aim cursor and holding a button drag the camera. It is optional, so WASD/stick aiming still works.

### Contributions outside these roles

- I reviewed and merged [PR #3](https://github.com/Vg34100/ecs179-project/pull/3), which Jocelyn opened after finding that `navigation.gd` was missing its `.uid` file, so Godot generated a different one on each machine.
- I designed the original version of the health bar for the HUD in [Captain health, damage, and death](https://github.com/Vg34100/ecs179-project/commit/15b93fd), which Jocelyn later built on and modified.
- I did playtesting of the levels and provided feedback to Henry for the level design.

### Joint contributions

- Pablo wrote the original Pikmin states. I picked it up from there and implemented the new commands and pathfinding in the places he left. He also made slight modifications to the charge later, to make it only target Pikmin of the selected type, and to add a controller button for the command. I also extended his design of the player character to enable them to take damage, knock-back, and die.
- I implemented the original, simple versions of the health bar and mouse control toggle, for the sake of visual feedback. Jocelyn modified them to improve the style in later commits.
- Jasmine built world 2 and Henry built world 3, as well as the tutorial world and its lesson scripts. I provided feedback on the level design. I also manually adjusted navigation meshes around the world design to assure that pathfinding would work properly in the level.

### Competency claim: Engine Usage (Mastered)

**Evidence:** [carrying pathfinding commit](https://github.com/Vg34100/ecs179-project/commit/83cdd94), [navigation.gd](https://github.com/Vg34100/ecs179-project/blob/89c748c3e7514804d293d5d0de40201d22542fe7/scripts/world/navigation.gd), as well as various settings in the editor I don't know how to link here.

Carrying used to move items in a straight line, so levels had to be designed around it and Pikmin could get stuck. I replaced it with Godot's navigation services. A `NavigationRegion3D` holds the navmesh, and each carryable gets a `NavigationAgent3D` that uses the region to choose its carry direction. When an obstacle emits its "completed" signal, the navmesh is rebaked so newly opened paths are used. When a target is unreachable, the item moves in a straight line instead.

I made three decisions about how to use the engine:

- **Static colliders only.** A navmesh bake can parse static colliders, mesh instances, or both. I started with both and saw performance problems. I believe this is because mesh data lives on the GPU and has to be pulled back to the CPU for every runtime rebake. Parsing only static colliders avoids that.
- **Gameplay reason.** Parsing meshes would make Pikmin route around active geysers. Geysers turn on and off, so I think Pikmin should walk over them and the player should time the crossing. That also suits Pikmin being simple workers while the player is the brains behind the operation.
- **One shared region instead of one per color.** I considered a separate region, mesh, and agent per Pikmin color, which would enable, for example, red pikmin to pathfind through fire geysers. I decided against this because every geyser would need two rebakes and every rock wall or electric gate three, and carryables would need logic to choose a region. The only paths that should change are those blocked by hard, impassable walls, so one shared mesh is enough.

### Competency claim: System Interrelations (Mastered)

**Evidence:** [carrying pathfinding commit](https://github.com/Vg34100/ecs179-project/commit/83cdd94), [carry speed commit](https://github.com/Vg34100/ecs179-project/commit/7a879b6), [navigation straight-line fallback](https://github.com/Vg34100/ecs179-project/blob/89c748c3e7514804d293d5d0de40201d22542fe7/scripts/objects/carryable.gd#L73) as well as various settings in the editor I don't know how to link here.

The pathfinding depends on code and levels I didn't write, and I changed it where they interacted.

- **Pablo's carrying code.** His carrying left a space for pathfinding, with a straight line as the placeholder. After testing, I found Pikmin stalling on ledges they were meant to walk off, because the navmesh had no route there. I fixed this by keeping his straight-line code as the fallback when no target is reachable.
- **Obstacles.** Obstacles, designed by Pablo, have a "Passage", and when they're cleared and the passage opens, they signal that they've been completed. Upon receiving this signal, the rebake opens the new route. Geysers, which have an area that deals damage, do not cause any changes.
- **Levels.** I playtested each world and adjusted its bake rules so Pikmin couldn't catch on corners, then checked that rebaking worked in each one. This involved significant testing of the various levels, luring enemies to different locations, testing whether Pikmin could carry items out, and breaking obstacles in different orders to test how the mesh would change.

**Limitation:** This was all mostly manually checked. It's possible that there are edge cases where pathfinding fails.

### Competency claim: Debugging and Testing (Developed)

**Evidence:** [carrying pathfinding commit](https://github.com/Vg34100/ecs179-project/commit/83cdd94), [navigation straight-line fallback](https://github.com/Vg34100/ecs179-project/blob/89c748c3e7514804d293d5d0de40201d22542fe7/scripts/objects/carryable.gd#L73).

I found and fixed three problems in the navigation work:

1. **Stalls on ledges.** After implementing pathfinding and testing each world, I found that the section in world 3, involving a raised, isolated platform that requires Pikmin to be thrown on it, caused Pikmin to completely stall on the edge. The cause was that the navmesh had no route off the ledge, and the fix was the straight-line fallback.
2. **Performance.** Including meshes in the bake caused slowdowns, with the game freezing for short moments. I changed the bake to parse static colliders only, and the problem went away. I believe the cause was GPU-to-CPU data transfer but can't confirm for certain.
3. **Corner snagging.** Pikmin got caught on corners in some worlds, with them continuously trying to walk in a wall and getting stuck in a single location. I tuned the bake settings per world and checked each one again.

**Limitation:** These were manual tests rather than automated ones. I also can't confirm the cause of the performance problems, but my changes did fix them.

### Competency claim: Versioning and Team Development (Developed)

**Evidence:** [merge of main](https://github.com/Vg34100/ecs179-project/commit/1fa632e), [second merge of main](https://github.com/Vg34100/ecs179-project/commit/63d28bd), [PR #3](https://github.com/Vg34100/ecs179-project/pull/3) and [merge](https://github.com/Vg34100/ecs179-project/commit/c361313), [charge](https://github.com/Vg34100/ecs179-project/commit/d6085cf), [mouse aiming](https://github.com/Vg34100/ecs179-project/commit/4d425c5), [mouse aim controls to pause menu](https://github.com/Vg34100/ecs179-project/commit/5d2901c).

I kept each feature in its own commit so a teammate could review or undo one without the others. I merged main into my work before pushing, so my changes sat on top of teammates' updates instead of overwriting them. All of my code was designed to function within the existing systems, such as my mouse aim controls not overwriting any previous controls, and including a toggle to switch between them. When Jocelyn found the missing `.uid` file, she opened PR #3 for me to check instead of pushing to main. I reviewed, confirmed the uid was fine, and merged it. 

### AI Disclosure 

I did not use generative AI for this work. All code handwritten by yours truly.

---
## William Tulius — wftulliusucd

### Main role: Narrative and Cutscenes

I integrated a small narrative and animations into the game to give context to the player's actions. 

### Subrole: []

[]

### Contributions outside these roles

[]

### Joint contributions

[]

### Competency claim: Engine Usage (Developed)

**Evidence:** The AnimationPlayers in worlds 1 and 3 scenes. 

I made use of Godot’s AnimationPlayer and Path3D tools to create dynamic opening cutscenes for 2 of the 3 levels. The level 1 cutscene involves a panning shot followed by a cut, but since the property track in Godot allows only continuous or discrete for the entire playback, the solution (for using one camera) is to place a key frame as close as possible after the position for the final pan to give the illusion of a discrete change in position. Because the camera’s rotation is on a different track, we can set it to discrete and in game, it functionally appears as if there was a camera cut.

### Competency claim: Design Patterns (Developed)

**Evidence:** [CustsceneManager](scripts/narrative/cutscene_manager.gd), [NarrativeManager](scripts/narrative/narrative_manager.gd), [DialogueUI](scripts/narrative/dialogue_ui.gd), [cutscene](scripts/narrative/level_start_trigger.gd) [triggers](scripts/narrative/dialogue_trigger_3d.gd)

To implement the narrative into the game, I separated two controllers that work together to play the moments in between gameplay when control is taken away from the player. The text boxes are controlled by narrative_manager.gd which makes use of dialogue_ui.gd (which encapsulates the visual presentation of the text boxes) to allow the player to either proceed, skip or pause during a cutscene while disabling everything else until there is no longer a cutscene being played. Cutscene_manager.gd is similar, except it controls the play of textboxes by accessing the narrative manager while simultaneously controlling the play of animations. It’s currently hardcoded to play animations with the same name because my cutscenes had similar structure, but it's built to be modularized if needed. While this architecture would not allow animated cutscenes without text boxes, I chose to implement it this way because I believe I was not skilled enough to create a cutscene that would be able to speak for itself without text, and the length of the game does not warrant watching a full length cutscene with nothing else. (Continued in game design reasoning)


### Competency claim: Versioning and Team Development (Developed)

**Evidence:** [my branch](https://github.com/Vg34100/ecs179-project/tree/narrative)

The implementation of the pause menu and ui did not originally account for how I intended for dialogue to interact with it, so I made minimal changes to the existing scripts to allow the logic to work as previously intended while also working with my additions. Since my features were otherwise self-contained, there were minimal issues working in a separate branch because my programs did not rely on heavily modifying any other systems.  

### Competency claim: Game Design Reasoning (Developed)

(Continued from Design patterns) I also decoupled text and animations because originally I was going to have triggered dialogue within the world itself, but it got too in the way of play and the whole urgency of having a time limit (even if you can just pause at any time). Perhaps I could have also implemented smaller floating text bubbles that require no input and triggered off of different game states like taking damage, entering an area, current pikmin actions etc, but this has less ability to convey narrative and is more useful as a method of characterization.

### Competency claim: Evaluation and Iteration (Developed)

**Evidence:** [first implementation](083d21fd28cb75db0426722f847d94b3b1b8b637), [final result](ad25570a87b71c3504d603e273bce9460fb97029). I did not save most of the different variations of cutscenes because it was mostly a lot of minor tweaking.

The introductory cutscene was hard to get right, it needed to be long enough that the player was able to read the (small amount) of exposition while also not so fast in which the cutscene was over while the player was still reading. Currently, it is lined up so that if a player only presses confirm after the text has finished typing, the cutscene will hit its final scene when the player gets to the final text box. I played around with a lot of different durations, camera angles, and transitions. If I were to do something different, it would be to implement a logic that allows the cut to immediately happen when the player gets to the final textbox, but this most likely would involve making it a separate cutscene that plays immediately after. Additionally the pikmin’s movements all share the same path, but after trying different speeds and variations, I found mixing their directions also helped to break up the homogeneity to make the scene feel frantic as intended. 

### AI Disclosure

I used AI to help debug and suggest test cases, but the architecture was written and designed by me.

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

