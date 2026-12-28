export H=; . /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/e.sh
until ! ps -W 2>/dev/null | grep -q xxxx; do sleep 1; done
sync 5; calm 500; export T=170
(go fn fn) & (go hd1 hd HS=cottage,chalet,mansion) & wait
for n in fn hd1; do N=60 show $n | grep -aE "^==|FAIL|SCRIPT|INFO|DONE|exit [1-9]" | cut -c1-240; done
sheet s2 3 640 fn_walk fn_bump fn_party fn_pop fn_dream fn_paper0 fn_paper1 fn_paper2 hd_chalet_2
