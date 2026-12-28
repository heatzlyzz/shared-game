export H=; . /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/e.sh
sync 5; calm 500; export T=170
(go sm sm) & (go me me) & (go sk1 sk1) & (go fn fn) & wait
for n in sm me sk1 fn; do N=60 show $n | grep -aE "^==|FAIL|SCRIPT|DONE|exit [1-9]" | cut -c1-260; done
M=$SP/menu-test; (cd $P; tar cf - --exclude=.git --exclude=.godot .) | (cd $M; tar xf -); bash $SP/quiet.sh $M >/dev/null 2>&1; cd $M; timeout 100 "$G" --headless --path . --import </dev/null >/dev/null 2>&1; cp t.cfg run.cfg
(. $SP/slot.sh one; UNBURGLARS_SAVE=$M/run.cfg RES=960x540 timeout 170 nice -n 15 "$G" --path . --script res://menutest.gd </dev/null 2>&1 | grep -aE "FAIL|SCRIPT|^ok" | tail -6)
cd $P; T=100 bash $SP/duo.sh sc 2>&1 | grep -avE "^PASS" | tail -12
