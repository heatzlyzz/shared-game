# usage: blend.sh script.py out.glb preview.png   (runs Blender's Store launcher, waits for the result)
L="$LOCALAPPDATA/Microsoft/WindowsApps/blender-launcher.exe"
LOG="$3.log"; rm -f "$2" "$3" "$LOG"
BL_LOG="$LOG" timeout 90 "$L" --background --factory-startup --python "C:/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/wrap.py" -- "$2" "$3" "$1" "$LOG" > "$LOG.out" 2>&1
for i in $(seq 80); do grep -q '^FINISHED' "$LOG" 2>/dev/null && break; sleep 1; done
grep -E 'SAVED|Error|line |FINISHED' "$LOG" 2>/dev/null | tail -12 || { echo "no log"; tail -5 "$LOG.out"; }
