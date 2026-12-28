export H=; . /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/e.sh
sync 5; calm 400; export T=170
(go nd1 nd HS=cottage,observatory,mansion) & (go fn fn) & (go hd2 hd HS=townhouse,manor,toyworks) & (go hd3 hd HS=lighthouse,igloo,observatory) & wait
for n in nd1 fn hd2 hd3; do N=60 show $n | grep -aE "^==|FAIL|SCRIPT|DONE|exit [1-9]" | cut -c1-260; done
sheet s2 3 640 fn_paper0 fn_paper1 fn_paper2 nd_cottage_c0 nd_observatory_c0 nd_mansion_c0
