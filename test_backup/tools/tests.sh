SP=/c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad; cd $GD; case " $* " in *" mp "*) rm -f mp_* mpf_*;; esac
GD=${GD:-$SP/g}; case " $* " in *" mp "*|*" tg "*) . $SP/slot.sh two;; *) . $SP/slot.sh one;; esac
one(){ (UNBURGLARS_SAVE=$GD/save_$2.cfg ROLE=$2 RES=${RES:-960x540} timeout 100 nice -n 15 "$G" --path . --script res://$1.gd > out_$2.txt 2>&1; echo "exit $?" >> out_$2.txt) & }
L="${*:-ta tb tc td mp}"; for t in $L; do if [ $t = tg ]; then one tg tg1; one tg tg2; one tg tg3; elif [ $t = mp ]; then one mp host; one mp guest; else one $t $t; fi; done; wait
for t in $L; do for r in $([ $t = mp ] && echo host guest || echo $t); do echo "== $r: $(grep -c ^PASS out_$r.txt) pass"; grep -vE '^\s*$|^Godot|^Vulkan|^PASS' out_$r.txt | head -${N:-14}; done; done
