export H=; . /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/e.sh
sync 6; calm 900; export T=150
run(){ for s in "$@"; do go $s $s; done; }
run tc sm fn & run te me ts1 & run wk gs sk1 & run ta sb & wait
for n in tc te sm me wk gs fn sk1 ts1 ta sb; do N=60 show $n | grep -aE "^==|FAIL|SCRIPT|INFO (night|end)|DONE|exit [1-9]" | cut -c1-260; done
