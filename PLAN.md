# The Un-Burglars: game plan

A funny first-person 3D simulator. You are a burglar in reverse: sneak into homes at night and put stolen things back exactly where they were.
For one player, or up to four on the same Wi-Fi. Godot 4.8 standard, not .NET (both people must use this one).

## How a round works
1. You start on the roundabout. Walk to a house and press E to go in. Locked houses cost money and pay more.
2. A photo shows each room with everything in its place. Move the mouse to use the magnifying glass. The first job uses one room, later jobs up to four.
3. The stolen items wait on the shelves in the box truck outside. Carry each one in through the front door and put it back where the photo showed it.
4. The computer in the truck shows live cameras in every room, and sells another look at the photos ($15, then $10 more each time).
5. Press E beside the driver's door to leave, or get cut off at sunrise.
6. Perfect spot (within 0.25 m): $20. Close (within 0.6 m): $10. Wrong: $0, and the round costs you one upgrade level. The house multiplies the pay.
7. Spend money on upgrades, clothes and houses. Everything is saved on your computer. Each job adds one more item, up to 8.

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

## How B's part plugs in
`gameplay/extras.tscn` is loaded in every round and holds the noise meter, homeowner and dog. Make each gadget its own scene in `gameplay/` and add it there. From a script there:
- `var job: Job = get_tree().get_first_node_in_group("job")`
- `job.started(items)` signal: the photo is over and the player can move. Set up here.
- `job.finished(results, pay)` signal: the round is over. Stop everything.
- `job.finish(true)`: the player was caught. Ends the round with half pay.
- `job.player`: `global_position`, `held_item`, and signals `stepped(sneaking)`, `grabbed`, `placed`, `thrown`.
- Each item (group `grabbable`) has the signal `noise_made(loudness, at)`. In testing, a throw gave 1.4 to 7.3, and careful carrying gave none.
- `job.sounds.play("name")` and `job.play_for_all("name", position)` (host only, everybody hears it) play files from `world/sounds/`.
- Move physics items only right after `await get_tree().physics_frame`, or the move is undone.

Controls: WASD move, Shift sneak, F flashlight, left click pick up or put down, right click throw, Tab peek, Q give the dog a treat, E doors, computer and driving off, Esc menu.

## Multiplayer
`main/net.gd` (autoload `Net`) connects players and changes scenes for everybody. The host decides everything in a round: items (`main/job.gd`), grandpa and dog (`gameplay/extras.gd`). Guests ask the host with functions marked `@rpc` and copy what it sends. Alone, you are simply a host without guests, so write new things once, the online way. It uses port 24565 and works on the same Wi-Fi.

Models: our own Blender scripts are in `art/blender/`, and each one rebuilds its `.glb` files.

## Notes for the other side
Write new signals, functions or scenes the other person needs here.
