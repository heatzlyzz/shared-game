# every test group, two windows at a time
. /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/e.sh
T=100
rm -f $GD/save_tv.cfg $GD/save_mv.cfg; calm 900
lane1(){ go ta ta; go tc tc; go td td; go tx tx; go tm1 tm HOUSE=chalet; go tm2 tm HOUSE=toyworks; }
lane2(){ go tb tb; go tv tv; go te te; go ts1 ts1; go tm3 tm HOUSE=igloo; go tm4 tm HOUSE=observatory; }
lane1 & A=$!; lane2 & B=$!; wait $A $B
bash $SP/tests.sh mp >/dev/null 2>&1; T=60 bash $SP/duo.sh mm > $GD/out_mm.txt 2>&1; T=80 bash $SP/duo.sh md > $GD/out_md.txt 2>&1
