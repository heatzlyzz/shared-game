# Rules for every helper on The Un-Burglars (Godot 4.8, GDScript)

Two friends, beginners, make this funny first-person game: a burglar in reverse sneaks into homes at night and puts stolen things back.
The user's own words: "take more time on it all and make the whole game and especially the gui better", "take more time on all the models",
"cartoony, not that realistic", "less ai looking", "not just round shapes, more detail", "dont copy anyone". Rejected before: things that look
rushed, lantern/plant trees for skills. NEVER change the game's logo, the title lettering or `main/logos/`.

## Your workspace
H is your short name. Start EVERY bash call with:
`export H=<name>; . /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/e.sh`
- That puts you in $P = $SP/dev_<name>, your git worktree on branch a/w-<name>. Edit only there. $GD = $SP/g_<name> is your test copy.
- `sync` refreshes and imports the test copy and compiles every script ("loaded N scripts", nothing BROKEN). `calm 60` (once before tests) keeps test windows quiet and off the monitors.
- `go <run> <script> VAR=x` runs $GD/<script>.gd in one hidden, low-priority test window; `show <run>` prints the result. env T = seconds (default 60), RES = window size.
  Test scripts `extends "res://base.gd"` (read $GD/base.gd: frames, shot, check, act, aim, until, start_job) and end with `print("DONE"); quit()`. Do not name autoload-dependent classes (Net, HidingSpot...) in them.
  `shot("abc")` saves $SP/pics_<name>/abc.png; `sheet s1 2 960 abc def` puts pictures on one sheet, then look at it with the Read tool at C:\Users\degro\AppData\Local\Temp\claude\s\558263978564\scratchpad\pics_<name>\s1.png
- Blender: `cp -r art/blender/. $SP/town_$H/art/` then `timeout 100 bash $SP/blend.sh $W/town_$H/art/X.py $W/town_$H/name.glb $W/pics_$H/pic.png`. Several at once is fine (max 3). Copy the .glb into the project yourself. Read art/blender/README.md and clay.py first.

## Hard limits
- The user may be playing Minecraft and the game itself. ONLY start test windows with `go` or $SP/duo.sh: up to four on the whole computer, shared by all helpers and handed out by slot.sh while memory allows, so it may wait. Never full screen, never grab the mouse, never sound.
- Do not touch the folder shared-game (their playable copy), other helpers' folders, or programs you did not start. Never push. No downloads. Nothing goes on the internet.
- Never delete through shell variables; use literal full paths, and only files you made.
- Tool calls stop at 120 s: run long things with run_in_background, split them, and keep test scripts around a minute. Start no agents of your own.
- Multiplayer must stay the same on every computer: anything random is seeded. Node names, button names and texts that tests click stay the same, unless you also fix the tests.
- Gadgets "sticky notes, noise-proof socks, squeaky decoy toy" belong to the friend: leave them alone.
- Stay in your own files (your task lists them). If you need another file, make the smallest change and mention it in your report.
- Keep code short and clear with short doc comments like the code around it. Commit .uid and .import files, never .godot. Commit often (the folder lives in Temp), message ending with:
  Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>

## How to work
Take your time. Take pictures of what is there now, judge them like a strict art director, improve, look again, and repeat until it is really good. At least three rounds for each important thing.
The look: chunky, hand-made, funny, slightly crooked cartoon with a lot of small thoughtful detail (bevels, seams, screws, stitches, wear, one joke per object). Warm lamp light against blue night.
Report at the end, briefly: what changed, test results as they are (also failures), what you could not check, and the names of your best pictures.
