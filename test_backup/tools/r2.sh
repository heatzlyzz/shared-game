export H=; . /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/e.sh
sync 5; calm 400; export T=170
(go nd1 nd HS=cottage,townhouse,manor,chalet,lighthouse) & (go nd2 nd HS=mansion,toyworks,igloo,observatory) & (go fn fn) & wait
for n in nd1 nd2 fn; do N=60 show $n | grep -aE "^==|FAIL|SCRIPT|INFO|DONE|exit [1-9]" | cut -c1-260; done
sheet s3 4 480 $(cd $SP; ls nd_*_c[0-9].png | sed 's/.png//')
