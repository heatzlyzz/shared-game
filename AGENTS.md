# Rules for every AI working on this game

Two people are building The Un-Burglars, a Godot 4.8 game (GDScript), each with their own AI.
The AIs cannot see each other's chats. This repository is how they share information.

## Before you start
1. Read `PLAN.md`. Know which person you are working for (A or B). If unsure, ask.
2. Check for uncommitted changes. If there are any, ask before switching branches.
3. Switch to `main`, pull the latest version, then make a branch: `a/short-task-name` or `b/short-task-name`.

## While you work
- Edit only your person's folders, listed in `PLAN.md`.
- `main/`, `shared/` and `project.godot` are used by both. Change them only after both people agree, in a small separate pull request.
- Do one small feature per branch.
- Never have two people edit the same `.tscn` scene at once. Make new features their own scenes.
- Name files and folders in `snake_case`, and nodes in `PascalCase`.
- Commit the `.uid` and `.import` files Godot creates. Never commit `.godot/`.
- Only add art and sound you have the right to use.
- Never put passwords or keys in the project.

## When you finish
1. Run the game and check that the Output panel shows no errors. If you could not run it, say so.
2. Update your task in `PLAN.md`. Note anything the other side needs, such as new signals or functions.
3. With your person's OK, commit, push the branch and open a pull request.
4. The other person tests it before it is merged. Never push straight to `main` or force-push.

If there is a merge conflict, do not guess or discard the other side's work. Show both versions to your person.
