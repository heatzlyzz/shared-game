# quiet.sh <test copy folder>: that copy stays off the owner's monitors, silent, and never grabs the mouse
SP=/c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad
case "$1" in $SP/*) ;; *) echo "only for test copies"; exit 1;; esac
cp $SP/override.cfg $SP/test_guard.gd "$1/"
for d in main gameplay shared world; do [ -d "$1/$d" ] && grep -rlE 'Input\.mouse_mode = Input\.MOUSE_MODE_(CAPTURED|HIDDEN)' --include=*.gd "$1/$d" | xargs -r sed -i -E 's/Input\.mouse_mode = Input\.MOUSE_MODE_(CAPTURED|HIDDEN)/Input.mouse_mode = Input.MOUSE_MODE_VISIBLE/'; done
[ -f "$1/shared/pointer.gd" ] && sed -i "s/Input\\.mouse_mode = mode/Input.mouse_mode = Input.MOUSE_MODE_VISIBLE/" "$1/shared/pointer.gd"
true
