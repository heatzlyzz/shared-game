# slot.sh one|two: waits for a free test window slot (two for the whole computer), and gives it back on exit.
# It only ever removes these three empty marker folders, always by their full names.
mkdir -p /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/slots
_HAS_1=; _HAS_2=; _HAS_PAIR=
_free_1(){ rmdir /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/slots/1 2>/dev/null; }
_free_2(){ rmdir /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/slots/2 2>/dev/null; }
_free_pair(){ rmdir /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/slots/pair 2>/dev/null; }
_done(){ [ -n "$_HAS_1" ] && _free_1; [ -n "$_HAS_2" ] && _free_2; [ -n "$_HAS_PAIR" ] && _free_pair; true; }
trap _done EXIT
# a marker older than this many seconds was left behind by something that was stopped
_old(){ local _t; _t=$(stat -c %Y "/c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/slots/$1" 2>/dev/null) || return 1; [ $(( $(date +%s) - _t )) -gt "$2" ]; }
_try(){ mkdir "/c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/slots/$1" 2>/dev/null; }
_get_1(){ _old 1 240 && _free_1; _try 1 && _HAS_1=1; }
_get_2(){ _old 2 240 && _free_2; _try 2 && _HAS_2=1; }
_get_pair(){ _old pair 600 && _free_pair; _try pair && _HAS_PAIR=1; }
if [ "$1" = two ]; then
	until _get_pair; do sleep 1; done; until _get_1; do sleep 1; done; until _get_2; do sleep 1; done
else
	until _get_1 || _get_2; do sleep 1; done
fi
