# sq.sh out columns size a b c d : square pictures side by side
export H=people; . /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/e.sh
o=$1 c=$2 w=$3; shift 3; l=(); for f in "$@"; do [ -f "${OUTDIR}$f.png" ] || { echo missing $f; exit 1; }; l+=("${OUTDIR}$f.png"); done
timeout 60 "$G" --headless --path $W/sheet_people --script w.gd -- ${OUTDIR}$o.png $c $w "${l[@]}" < /dev/null > /dev/null 2>&1
