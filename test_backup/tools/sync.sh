# sync.sh: refresh the test copy "g" from the project and import it
SP=/c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad; T=$GD; mkdir -p $T
P=${P:-$SP/dev}
cd "$P"; tar --exclude=.git --exclude=.godot --exclude=art -cf - . | tar -xf - -C $T
bash $SP/quiet.sh $T; cd $T; timeout 100 "$G" --headless --path . --import 2>&1 | grep -E -A3 'ERROR|WARN|Parse' | head -60 || true
