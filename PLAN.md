# Game plan

## The games
One Godot project with two small 3D first-person games, chosen from a start menu.
- **Don't Wake Grandpa:** grab snacks from the kitchen at night. Every noise fills his wake-up meter.
- **Night Shift:** work alone in a shop overnight. Finish your tasks and spot what has changed before the creature finds you.
- Players: single-player for now (an assumption; tell each other if you want to change it)
- Godot version: 4.8 standard, not .NET (both people must use this one)
- Order: get Don't Wake Grandpa fun first, then Night Shift. They share the same player.

## Who owns what
| Person | Folders | Job |
|---|---|---|
| A (repository owner) | `world/` | Rooms, lighting, models, sound |
| B (friend) | `gameplay/` | Rules, meters, tasks, Grandpa, the creature |
| Both, ask first | `main/`, `shared/`, `project.godot` | Menu, player, pick-up items |

## Tasks
| Task | Person | Status |
|---|---|---|
| Shared player, pick-up items and start menu | A | Done |
| Blockout of the kitchen and the shop | A | Done |
| Grandpa: noise meter on screen that fills from `noise_made`, and losing when it is full | B | To do |
| Grandpa: winning by bringing snacks back to the start | B | To do |
| Grandpa: make the kitchen look like a real kitchen, with more things to knock over | A | To do |
| Grandpa: sounds for bumps and drops | A | To do |
| Night Shift: list of shop tasks, such as restocking items | B | To do |
| Night Shift: more stock, a front door and a back room | A | To do |
| Night Shift: things that change when you are not looking | B | To do |

## Notes for the other side
- Each game is `main/<game>.tscn`, which joins `Room` (`world/`), `Player` (`shared/`) and `Rules` (`gameplay/`).
- Person B starts in `gameplay/grandpa/rules.tscn` and `gameplay/night_shift/rules.tscn`. Both are empty.
- From a script on `Rules`, use `$"../Room"` and `$"../Player"`.
- Pick-up items are in the group `grabbable`. Each emits `noise_made(loudness, at)` on a hard bump. In testing, throwing the cookie jar gave about 3.5 to 5, and a soda can about 1.
- The player emits `grabbed(item)` and `released(item)`.
- Rooms have markers: `PlayerSpawn` in both, `GrandpaSpot` in the kitchen and `CreatureSpawn` in the shop.
- Controls: WASD move, Shift sneak, left click pick up or drop, right click throw, Esc menu.
