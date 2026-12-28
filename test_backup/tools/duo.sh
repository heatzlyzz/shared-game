# duo.sh <script>: runs it as host and guest, quietly
. $SP/slot.sh two
cd $GD; rm -f mp_* mpf_*
for r in host guest; do (UNBURGLARS_SAVE=$GD/save_$r.cfg ROLE=$r RES=960x540 timeout ${T:-60} nice -n 15 "$G" --path . --script res://$1.gd </dev/null > out_$r.txt 2>&1) & done; wait
for r in host guest; do echo "== $r"; grep -E "PASS|FAIL|INFO|SCRIPT|res://|rpc|RPC|not found" out_$r.txt | cut -c1-220 | head -${N:-20}; done
