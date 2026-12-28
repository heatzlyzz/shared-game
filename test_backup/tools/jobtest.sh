# usage: jobtest.sh <project>  : fresh copy, stubs for anything missing, run test
set -e
SP='C:/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad'
G="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.8-stable_win64_console.exe"
T="$SP/job-test-$$"; mkdir -p "$T"; cd "$1"
tar --exclude=.git --exclude=.godot -cf - . | tar -xf - -C "$T"; cd "$T"
mkdir -p world/sounds world/house
[ -f world/sounds/sound_box.gd ] || { echo "(stub sounds)"; printf 'class_name SoundBox\nextends Node\nfunc play(_s: String, _v := 0.0, _p := 0.0) -> void: pass\nfunc play_at(_s: String, _a: Vector3, _v := 0.0, _p := 0.05) -> void: pass\nfunc start_loop(_s: String, _v := -12.0) -> void: pass\nfunc stop_loop(_s: String) -> void: pass\n' > world/sounds/sound_box.gd; }
[ -f world/house/house.tscn ] || { echo "(stub house)"; {
echo '[gd_scene load_steps=2 format=3]'; echo; echo '[ext_resource type="Script" path="res://world/block.gd" id="1"]'; echo; echo '[node name="R" type="Node3D"]'
b(){ printf '\n[node name="%s" type="StaticBody3D" parent="."]\ntransform = Transform3D(1,0,0,0,1,0,0,0,1,%s,%s,%s)\nscript = ExtResource("1")\nsize = Vector3(%s,%s,%s)\n' $*; }
m(){ printf '\n[node name="%s" type="Marker3D" parent="%s"]\ntransform = Transform3D(1,0,0,0,1,0,0,0,1,%s,%s,%s)\n' $*; }
b Floor 0 -0.1 0 9 0.2 8; b Bench 1.5 0.25 3.65 3.6 0.5 0.5
m LootStart . 0.1 0.5 3.6; m Exit . 3.95 0 3.6; m PlayerSpawn . 1.8 0.05 1.9; m Rooms . 0 0 0; for r in 1 2 3 4; do m Room$r Rooms 0 0 0; m PhotoCamera Rooms/Room$r 4.1 2.55 3.7; m PhotoTarget Rooms/Room$r $((r*2-5)) 0.35 -1.3; m Spots Rooms/Room$r 0 0 0; for i in 0 1 2 3 4; do m S$i Rooms/Room$r/Spots $((i*2-4)) 0 $((r-4)); done; done; } > world/house/house.tscn; }
timeout 60 "$G" --headless --path . --import 2>&1 | grep -E -A2 'ERROR|WARN|Parse' || echo "import clean"
cp "$SP/test3.gd" t3.gd; cp "$SP/test4.gd" t4.gd
for p in A B C D; do case $p in A|B) S=t3.gd;; *) S=t4.gd;; esac; (PART=$p timeout 55 "$G" --path . --script "res://$S" > "out_$p.txt" 2>&1; echo "exit $?" >> "out_$p.txt") & done; wait
for p in A B C D; do echo "== part $p"; grep -vE "^\s*$|^Godot|^Vulkan" "out_$p.txt" | tail -45; done
cp project.godot "$SP/project.after"
