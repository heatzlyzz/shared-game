# bt.sh piece view : builds one street piece and its preview
. /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/e.sh
export VIEW=${2:-24}
timeout 115 bash $SP/blend.sh $W/town_town/art/street.py $W/town_town/$1.glb $W/pics_town/bp_$1.png
