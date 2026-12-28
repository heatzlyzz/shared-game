G='C:/Users/degro/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.8-stable_win64_console.exe'; T=C:/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/house-test
P="C:/Users/degro/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/scratch-workspaces/645f3234-f486-486c-afd7-17897d12f9f4/6455c14e-0999-4af9-8b25-8b6662d27948/scratch-2026-12-27-f1f2bf/shared-game"
sync_glb(){ mkdir -p $T/world/furniture/models; cp -u "$P"/world/furniture/models/*.glb $T/world/furniture/models/; }
build(){ timeout 90 "$G" --headless --path "$T" --import 2>&1 | grep -iE "error" | head; timeout 90 "$G" --headless --path "$T" -s tools/build.gd 2>&1 | grep -v "^WARN\|at:\|leaked\|Leaked\|^own" | head -${1:-60}; }
shots(){ timeout 90 "$G" --path "$T" --resolution 1280x720 -s tools/shots.gd -- "$@" > shots.log 2>&1; grep -v "at:" shots.log | tail -n +3 | head -40; }
verify(){ timeout 90 "$G" --headless --path "$T" -s tools/verify.gd 2>&1 | grep -v "^WARN\|leaked\|Leaked\|BUG\|string_name\|allocator"; }
FIN=C:/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/house-final
stage(){ rm -rf "$FIN"; mkdir -p "$FIN"; (cd "$P"; tar --exclude=.git --exclude=.godot -cf - .) | tar -xf - -C "$FIN"
 for d in lib materials furniture house; do mkdir -p "$FIN/world/$d"; cp -r $T/world/$d/. "$FIN/world/$d/"; done
 cp "$P"/world/furniture/models/* "$FIN/world/furniture/models/"; cp -n $T/world/furniture/models/*.import "$FIN/world/furniture/models/"
 cd "$FIN/world/furniture/parts"; rm -f {sofa,armchair,coffee_table,side_table,bookcase,fireplace,floor_lamp,dining_chair,dog_bed,clock,ottoman,plant,placeholder}.gd*
 sed -i -E '/^\s*solid(_round)?\(/d' *.gd; perl -0pi -e 's/var solids := \[\]\n//; s/func solid\(.*?(?=## Row of books)//s' ../../lib/piece.gd
 mkdir -p "$FIN/tools"; cp $T/tools/{shots,verify}.gd "$FIN/tools/"; cd - >/dev/null
 timeout 90 "$G" --headless --path "$FIN" --import 2>&1 | grep -iE "error|invalid" | head
 timeout 90 "$G" --headless --path "$FIN" -s tools/verify.gd 2>&1 | grep -iE "fail|error|invalid|total" | grep -v "BUG\|allocator"; }
deliver(){ for d in lib materials furniture house; do mkdir -p "$P/world/$d"; done
 cp "$FIN"/world/lib/* "$P/world/lib/"; cp "$FIN"/world/materials/* "$P/world/materials/"; cp -r "$FIN"/world/house/. "$P/world/house/"
 cp "$FIN"/world/furniture/*.tscn "$P/world/furniture/"; mkdir -p "$P/world/furniture/parts"; cp "$FIN"/world/furniture/parts/* "$P/world/furniture/parts/"; cp -n "$FIN"/world/furniture/models/*.import "$P/world/furniture/models/"; }
