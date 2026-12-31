# The Un-Burglars: game plan

A funny first-person 3D simulator. You are a burglar in reverse: sneak into homes at night and put stolen things back exactly where they were.
For one player, or up to four on the same Wi-Fi. Godot 4.8 standard, not .NET (both people must use this one).

## How a round works
1. You start on the roundabout. Walk to a house and press E to go in. Locked houses cost money and pay more.
2. A photo shows each room with everything in its place. Alone there is no countdown; with friends everybody presses ready. Tab brings the photos back during the job, with time of its own for each room. Move the mouse to use the magnifying glass. The first job uses one room, later jobs up to four.
3. The stolen items wait on the shelves in the box truck outside. Carry each one in through the front door or a window and put it back where the photo showed it.
4. The computer in the truck shows live cameras in every room, and sells another look at the photos ($15, then $10 more each time).
5. Press E beside the driver's door to leave, or get cut off at sunrise.
6. Perfect spot (within 0.25 m): $20. A little off only costs money: the pay goes down smoothly to $4 at 1.5 m, on the same floor. Further away, in the garden or never brought back is wrong: $0, and the round costs you one upgrade level. The house multiplies the pay. In code: `job.is_back(item)` is the 1.5 m, `Job.HOME_DISTANCE` (0.6 m) is "right on its spot".
7. Spend money on upgrades, clothes and houses. Everything is saved on your computer. Each job adds one more item, up to 8.

## Sneaking
- Windows: hold E to open one (slow and quiet while sneaking, fast and loud otherwise), then E to climb through. You can carry an item with you.
- Grandpa sees up to 2.6 m in the dark and 7.5 m in full light. The eye at the bottom left shows how visible you are. Light switches turn a room dark.
- Grandpa or grandma sleeps in the bed of the room called Bedroom (`gameplay/sleeper.gd`), stirs when it gets noisy, sits up when waking, and gets out beside the bed.
- What you see while hiding is a model for each place (`art/blender/furniture/hiding.py`).
- Hide with E in wardrobes, under the bed and under the desk, with empty hands and while he is not looking at you.
- Loose floorboards creak unless you sneak. V whistles, which lures grandpa and the dog.
- From the second job on, a night can be special: thunderstorm, power cut, midnight snack, creaky floor, sleepwalker or balloon party (`gameplay/night.gd`).
- Three stars for each house: everything back, all perfect, nobody woke up.

## Heavy things and modes
- From job 2 on there can be a couch or a piano (`is_big` in `shared/item_kinds.gd`). It waits beside the ramp and pays three times as much. One person can only drag an end (loud, unless sneaking), two people lift it (`gameplay/heavy_lifting.gd`). On stairs it slides down.
- Where they can stand is in `shared/big_spots.gd`. Run `art/rooms/big_spots.gd` again after moving furniture.
- The door of a house opens the mode selector (`nights/mode_screen.gd`): Classic, Moving Day, Eyewitness, Rush Hour, Chaos Night, Fright Night, Sweet Dreams, The Long Night, Job of the Day. Rules and pay are in `nights/modes.gd`. `Net.go_to_job(house, mode)` starts one.

## Surprises
- Naughty things (`gameplay/mischief.gd`): from job 3 on, one or two small things wake up when they are picked up. Some sing, some ring when left alone, some hop away when nobody looks, some slip out of the hands. They calm down at home. They have no eyes on purpose. To make another kind naughty, add it to `TRICKS`.
- Grabby Gary (`gameplay/rival.gd`): on his nights he comes in through the front door and steals things back. Get close, whistle or throw something, and he drops it and $15. If he gets away, the thing lies in the front garden.
- Dares (`gameplay/dares.gd`): one bonus goal a night from job 2 on, never in the Long Night, the job of the day or Sweet Dreams.
- `Job.slip_from_hands(index, velocity)` (host) takes something out of anybody's hands. `Grabbable.hush(seconds)` makes its bumps silent.

## Slapstick
- Running into loose furniture makes it wobble and then fall (`gameplay/wobbly.gd`, `gameplay/knocks.gd`). Something tall in your hands bonks on doorways. E sets things upright.
- House things to mess with (`gameplay/gadget.gd`): flush toilets, start the washer (its rumble hides footsteps), wind the grandfather clock back once for 20 more seconds, eat cold pizza to be fast (then burp), play a whole tune on the piano for a tip, strum the harp, and switch on the television, which grandpa stops to watch.
- The owner comments on every wrong item on the results page (`main/owner_notes.gd`), and friends win silly awards (`gameplay/night_awards.gd`). `gameplay/night_log.gd` remembers what everybody did.
- After each job there is a morning newspaper (`movies/morning_paper.gd`).

## The plan of the house
Every night starts with a cardboard model of the house on the desk (`main/night_plan.gd`, built by `main/house_model.gd` from the real rooms). It is seen from the front, shows both floors, the way in, who sleeps where, and a red cross for each thing a room is missing. M opens it again, also during the work: then it shows where you are, and the night goes on.

## Ways in, and ways to fall
- Rushing on the stairs can go wrong, up or down: a tumble, a lot of noise, and whatever you carry flies out of your hands. Sneaking never slips (`Player.tumble`).
- Some houses lock the front door (`"door": "locked"` in `shared/houses.gd`): climb in through a window, then turn the key from the inside (`gameplay/front_door.gd`). Gary has a key.
- At the townhouse the downstairs windows are painted shut as well. Climb the tree house and ride the zipline into the sewing room (`gameplay/tree_house.gd`).
- The ride takes about 5 seconds and tips to one side: hold A or D against it. All the way over means one hand, and three quick presses to get the other one back. In the green all the way is a perfect ride, which nobody hears (`gameplay/zip_ride.gd`, `zip_balance.gd`).
- Falling hurts from 1.6 m: a sore foot. From 2.8 m head over heels, noise, and a doctor's bill off tonight's pay: $5 to $40, never more than the pay, and none in the nights with shared books. HEAT_CAUTION lands like a hero for free. One can fall off the zipline and jump out of an open window upstairs (`Player.landed`, `gameplay/falls.gd`).
- A thing put back a little off only costs money, see `Job._judge`. Only what is further than 1.5 m away is wrong.
- The ghost: on haunted nights and all through Fright Night, Great-Uncle Mortimer comes through the walls in a bedsheet. Shine your flashlight at him and he is gone, or he shouts BOO, and you scream and drop what you carry. If he meets an owner who is up, the owner goes straight back to bed.
- Normal nights from the third job on have one or two small scares: a lamp, a knock from the wardrobe, a whisper, a shape behind the window, a piano, a mop. "No scares" in the settings turns off what jumps at the camera and the noises.
- Little secrets are listed in `shared/secrets.gd`. Two of them are for HEAT_CAUTION: a road sign and the fireplaces.
- Developer mode (`main/dev_mode.gd`): put a file named `dev mode.txt` next to the game, or set `UNBURGLARS_DEV=1`. F1 opens the menu, F2 flies.
- Burglars are built from `art/blender/burglar_people.py`, `burglar_faces.py` and `burglar_more.py`; their shapes and colors are in `shared/body_shape.gd` and `shared/burglars.gd`. HEAT_CAUTION walks slower and never gets hurt by a fall.

## Streaming
- `stream/stream_chat.gd` reads a public Twitch chat. No account, no password, and nothing is connected until somebody types a channel under Settings, Streaming.
- `stream/chat_vote.gd` lets viewers vote with 1, 2 or 3. To add something that can happen: a line in `EVENTS`, and the work in `_happen` (host only) or `_close` (everybody). Any player in the crew may be the streamer.
- `Career.hides_address` keeps addresses off the screen.

## Towns
- `shared/towns.gd` lists the towns and the order of their houses; `shared/houses.gd` describes every house. The box truck on the street drives to the next town (E beside it, host only).
- Snooze Circle: five houses. Mitten Peak opens at 4 stars: four houses with a layout of their own (`world/house/mountain/`), snow, and better pay.
- Soggy Bottom, the harbor, opens at 8 stars: Gulliver's Houseboat (free) and the S.S. Gherkin, a submarine that looks like a pickle ($3400, `world/house/submarine/`). It has its own music and arrival movie.
- Challenges in Soggy Bottom: the rocking boat, and a sonar (`gameplay/quirks/sonar.gd`). A green ring runs through the submarine every half minute; whoever moves when it passes sets off the horn. Tea in the console keeps it quiet for 50 seconds, once a night. The periscope says which room Grandpa is in.
- Challenges on Mitten Peak: a cuckoo clock that hides all noise while it strikes, toy soldiers that see what is in front of them, ice to slip on, and moon lamps that light up when something moves.

## Houses
- Every house has its own rooms. The seven later ones are written down in `art/rooms/houses.py`; `python art/rooms/houses.py <house>` builds one again. Five of them have two stories, Goose Manor too. `art/rooms/house_check.gd` checks rooms and photo cameras. Do not edit those room scenes by hand.
- Upstairs windows can be reached from outside with the ladder from the shop.

## Mouse and menus
- Only `shared/pointer.gd` changes the mouse. A scene calls `Pointer.play_with(mode)`, a menu calls `Pointer.borrow(self)` when it opens and `Pointer.give_back(self)` when it closes. Never set `Input.mouse_mode` yourself, or the mouse jumps and disappears.
- Screens are paper, tape and cardboard: `main/ui_look.gd`, `main/cut_paper.gd` and `main/ui_icon.gd`.

## Skill tree
- Every job gives experience: 10 for a perfect item, 4 for a close one, 15 for each star, and more in houses that pay better. A new level gives one point.
- Thirty skills in five branches of six: Shadow, Brains, Hands, Charm and Business (`shared/skills.gd`). One skill leading to it is enough to reach the next, and the last of each branch is a big one. Skills are never lost. The upgrades bought with money still are.
- To add one: a line in `Skills.ALL`, a drawing in `main/skill_icon.gd`, and `Skills.has/knows/crew_knows` where it works. The screen is `main/skill_tree.gd`, drawn by `main/skill_board.gd`.
- Ask `Skills.has("id")` for the player here, `Skills.knows(peer_id, "id")` for anybody, and `Skills.crew_knows("id")` when one person's skill helps everybody.

## Burglar shop
- "The Crooked Crowbar" stands beside the entrance of every town, and the menu has a Shop button. Both open `main/shop_screen.gd`.
- Gear (`shared/gear.gd`) is bought once and kept. Ask `Gear.has("id")` for the player here, `Gear.knows(peer_id, "id")` for anybody, and `Gear.crew_knows("id")` when one person's thing helps everybody.
- Burglars (`shared/burglars.gd`) are who you are: a body, a perk and mostly a drawback. Who somebody is travels in their look as `look["who"]`. Everybody keeps their own clothes in `Career.looks`.
- Olga brings her own ladder, so `Gear.has("ladder")` is true for her too. `LadderProp` (`gameplay/ladder_prop.gd`) is the ladder: 3.6 m, its foot at the origin, with `lean(foot, top)`.
- After buying something on the street, `Net.share_kit()` tells the others.
- The inside is a 3D room (`main/shop_room.gd`) and the building shows real gear in its windows (`world/street/shop_front.gd`).
- Models: `art/blender/burglar_shop.py` (shop, ladder, gear), `art/blender/shop_room.py` (room and shopkeeper) and `art/blender/burglar_more.py` (clothes).

## The hideout, looks and moves
- Clicking the character in the menu opens the hideout (`main/hideout/`): mirrors, nine tabs, live pictures and three saved outfits.
- `shared/looks.gd` has body, face, hair and color choices; `own` means as that burglar was born. `Wardrobe.clean` repairs any look from an old save or another player.
- Hold G for the funny moves (`shared/emotes.gd`).

## The Long Night and the job of the day
- The board on the street starts both. `nights/` keeps their own books: a job has `job.shift` (null in a normal job), and the career does not change.
- Use `Houses.open()` for houses people can visit.
- After a job, `movies/replay/` shows the funniest moment as a security camera saw it. `job.tape` records it.
- The first job is kinder: ask `job.is_first()`.

## Who owns what
| Person | Folders | Job |
|---|---|---|
| A (repository owner) | `world/`, `shared/items/` | Houses, items, lighting, sound |
| B (friend) | `gameplay/` | Gadgets, and tuning the homeowner and dog |
| Both, ask first | `main/`, other files in `shared/`, `project.godot` | Round rules, player, menu |

## Tasks
| Task | Person | Status |
|---|---|---|
| Photo, placing, pay, downgrades, upgrade shop | A | Done |
| Six-room house, furniture, stolen items, sounds | A | Done |
| Wake-up meter, homeowner, dog with treats | A | Done |
| Gadgets: sticky notes, noise-proof socks, squeaky decoy toy | B | To do |
| Roundabout, five unlockable houses, box truck with computer | A | Done |
| Menu, clothes, saving | A | Done |
| Multiplayer on the same network | A | Done |
| Windows, hiding, light switches, creaky floor, whistle | A | Done |
| Stars, special nights, closer photo, new town and characters | A | Done |
| Scene curtain, checklist, first-job guide, trophies, golden goose, new pause, settings and computer screens | A | Done |
| A challenge for each house: squeaky toys, guard geese, lighthouse beam, laser doors | A | Done |
| Characters with faces, knees and gestures; intro movie; end-of-night scenes | A | Done |
| Second town with four houses, skill tree, house map on the computer, new intro, fancy graphics switch | A | Done |
| Photos for every room, two-story Goose Manor, new burglars, slapstick, awards, newspaper, funny voices, stream chat votes | A | Done |
| Hideout with looks and moves, eight reworked burglars, The Long Night, job of the day, replays, voice chat | A | Done |
| Smooth new character models, eyelids and hair that never clip, new walk and crouch, stair falls, locked doors, tree house with zipline | A | Done |
| 3D plan of the house before every night | A | Done |
| Snowball fights in the snow town, rolled by hand | A | Done |
| Shorter nights, quieter sounds, new cars, photo cards for the modes | A | Done |
| Ghost, small scares and Fright Night | A | Done |
| Zoom on the plan, things spread over up to 6 rooms, sounds for each item, rebuilt item, furniture and town models | A | Done |
| Third town (harbor) with the houseboat and the submarine | A | Done |
| Own rooms for every house, stairs, burglar shop, 30 skills, sleeping grandpa, hiding views, new menus and models, better walking | A | Done |

## How B's part plugs in
`gameplay/extras.tscn` is loaded in every round and holds the noise meter, homeowner and dog. Make each gadget its own scene in `gameplay/` and add it there. From a script there:
- `var job: Job = get_tree().get_first_node_in_group("job")`
- `job.started(items)` signal: the photo is over and the player can move. Set up here.
- `job.finished(results, pay)` signal: the round is over. Stop everything.
- `job.finish(true)`: the player was caught. Ends the round with half pay.
- `job.player`: `global_position`, `held_item`, and signals `stepped(sneaking)`, `grabbed`, `placed`, `thrown`.
- Each item (group `grabbable`) has the signal `noise_made(loudness, at)`. In testing, a throw gave 1.4 to 7.3, and careful carrying gave none.
- `job.sounds.play("name")` and `job.play_for_all("name", position)` (host only, everybody hears it) play files from `world/sounds/`.
- Anything else E should work on: extend `Usable` (`gameplay/usable.gd`) and add it to `job.tools.things`, in the same order on every computer.
- Each house can have a challenge of its own: extend `Quirk` (`gameplay/quirks/quirk.gd`) and add it to `Quirk.make()` and to the house in `shared/houses.gd`.
- Characters: `Avatar`, `HomeownerModel` and `DogModel` only do looks. Set `face.mood`, `face.target` and `gesture`, then call `animate()` every frame.
- Little movies live in `movies/`: extend or use `Movie` (`begin`, `shoot`, `say`, `end`). Every movie can be skipped.
- Anything with `@rpc` functions needs a fixed `name` before it is added, or messages between players get lost.
- Move physics items only right after `await get_tree().physics_frame`, or the move is undone.

Controls: WASD move, Shift sneak, F flashlight, left click pick up or put down (in the snow town: click to bend down and roll a snowball, then hold and let go to throw it), right click throw (to a friend, if you look at one), 1 2 3 answer when caught, Space weave out of the way of the bat (while the ball is in the green), Tab peek, M house plan, Q give the dog a treat, V whistle, B talk (voice chat, off until turned on), G funny moves, E doors, windows, light switches, hiding, computer and driving off, Esc menu.

## Multiplayer
`main/net.gd` (autoload `Net`) connects players and changes scenes for everybody. The host decides everything in a round: items (`main/job.gd`), grandpa and dog (`gameplay/extras.gd`). Guests ask the host with functions marked `@rpc` and copy what it sends. Alone, you are simply a host without guests, so write new things once, the online way. It uses port 24565 and works on the same Wi-Fi.

Models: our own Blender scripts are in `art/blender/`, and each one rebuilds its `.glb` files.

## Notes for the other side
- The pictures on the mode cards are photos of our own models: `art/pictures/modes.gd` takes them, into `nights/pictures/`.
- How long a night lasts: the constants at the top of `main/job.gd` and `Career.round_seconds()`. How loud the game is at full slider: `LOUDEST` in `main/settings.gd`.
- Snowballs are in `world/street/snowballs.gd`: the host checks every throw and says who is hit. `player.work` (one of `Emotes.WORK`) is something both hands are busy with: nobody walks meanwhile, and the camera stays put. `palm(side)` is where a glove is. Sounds: `art/sounds/snowballs.gd`.
- On the house plan the mouse wheel zooms and dragging moves it.
- Each item has its own sounds: `item.sound("lift")`, `"set"` or `"hit"` gives the name for `job.sounds.play()`. They are made by `art/sounds/items.gd`. A new item needs all three.
- `main/job.gd` spreads the things over up to `MAX_ROOMS` rooms and both floors, and gives extra time for each extra room.
- Caught? `gameplay/excuse.gd` asks the burglar one question about the house, once a night each. Add questions in `_question()` and `ABOUT`. Right: he goes to bed. Wrong or too slow: he comes with the bat. `job.may_act()` says whether menus let the player move.
- The bat: `gameplay/bat_fight.gd` runs the chase (`Homeowner.State.CHASING`), the swings and who is hit. All numbers are at the top. During a swing `Engine.time_scale` goes down for the whole crew, so real-time things must use `Time.get_ticks_msec()`. The green strip is `gameplay/weave_bar.gd`, the step aside is `player.weave()`. The second bonk ends the night. Sounds: `art/sounds/bat.gd`.
- Weapons: `gameplay/bat.gd` has what each owner swings (`HOUSES`, `KINDS`). A new house has the bat until it gets a line there.
- Throwing at the owner: `BatFight.is_stopped()` decides. He sees stars, or while he swings he hits it back to the thrower, who can catch it.
- Second bonk with friends: locked up in a wardrobe (`HidingSpot.is_locked`), a friend holds E to pick the lock, and after `LOCK_HOLDS` seconds it breaks. Caught only when nobody is left to help. Alone, you pick the lock from the inside (`rattle()`, three times in the green), once a night.
- The dog steals (`gameplay/dog.gd`, states FETCHING and PLAYING, holder `Dog.ID`): on some nights, once, something small and low. `lose()` when a burglar pulls it out (`player.snatch` makes that easier), a biscuit or `drop()` lets go, a whistle brings it.
- Prank calls (`gameplay/prank_call.gd`): the computer in the truck rings the phone in the room on the screen, twice a night. The owner goes there (ANSWERING, sees burglars), then talks (ON_PHONE, sees nobody). A noise of `LOUD` or bumping into him ends it. New talks: `TALKS`.
- Gadgets (`gameplay/gadget.gd`) are found by the name of the furniture scene, like hiding spots. `KINDS` says how loud each is. The host counts uses in `state`; odd means running for the washer and the television. A new one needs a line in `KINDS`, a prompt and a case in `set_state`. Their sounds come from `art/sounds/toys.gd`.
- Television, armour and cooker hood are Blender models from `art/blender/furniture/grand.py`. Surface pictures are painted by `art/textures/make.py`.
- The ghost is `gameplay/haunting.gd` (the host moves him, `come()` calls him), and he is drawn by `gameplay/ghost_model.gd` with `bedsheet.gdshader`. Small scares are in `gameplay/scares.gd`: a new one needs a name in `KINDS` and a branch in `_begin()`. `player.startle(strength)` shakes the camera. Ask `Career.has_scares` before anything jumps at somebody. Their sounds come from `art/sounds/spooky.gd`.
- `gameplay/catches.gd`: a thrown thing is caught by a friend who faces it with empty hands. Throwing while looking at a friend aims by itself (`player.pass_to`). `job.hand_over(index, id)` puts a thing into somebody's hands (host only).
- Both players need the same version: `Net.VERSION` is 20, and older games cannot join. Raise it when a message between players changes.
Write new signals, functions or scenes the other person needs here.
