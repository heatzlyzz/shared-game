export G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.8-stable_win64_console.exe"
export SP=/c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad W=C:/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad
export H="${H:-}"; export P="$SP/dev${H:+_$H}" GD="$SP/g${H:+_$H}" OUTDIR="$W/${H:+pics_$H/}"
cd "$P"
sheet(){ local o=$1 c=$2 w=$3; shift 3; local l=(); for f in "$@"; do l+=("${OUTDIR}$f.png"); done; "$G" --headless --path $W/sheet --script w.gd -- ${OUTDIR}$o.png $c $w "${l[@]}" </dev/null >/dev/null 2>&1; }
# go name script [VAR=..]: one quiet window in the background
go(){ local n=$1 s=$2; shift 2; (. $SP/slot.sh one; cd $GD; env "$@" UNBURGLARS_SAVE=$GD/save_$n.cfg RES=${RES:-960x540} timeout ${T:-60} nice -n 15 "$G" --path . --script res://$s.gd </dev/null >out_$n.txt 2>&1; echo "exit $?" >>out_$n.txt); }
calm(){ powershell.exe -NoProfile -ExecutionPolicy Bypass -File $W/calm.ps1 -Seconds ${1:-60} >/dev/null 2>&1 & }
show(){ for n in "$@"; do echo "== $n $(grep -c ^PASS $GD/out_$n.txt) pass"; grep -vE '^\s*$|^Godot|^Vulkan|^PASS|leaked at exit|instance_notify|Dependency|cleanup|still in use|resource.cpp' $GD/out_$n.txt | head -${N:-20}; done; }
sync(){ bash $SP/sync.sh </dev/null 2>&1 | grep -v "first_scan" | tail -${1:-12}; (cd $GD; timeout 60 "$G" --headless --path . --script res://compile_all.gd </dev/null 2>&1 | grep -vE "^$|^Godot" | tail -${1:-12}); }
