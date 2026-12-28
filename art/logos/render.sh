# Redraws the truck's sign with Microsoft Edge. Run from the project folder in Git Bash.
# The studio logo is logo.svg (emblem.svg without the name); open it in any browser or drawing program.
EDGE="/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
HERE="$(pwd -W)"; TMP="$(mktemp -d)"
"$EDGE" --headless=new --disable-gpu --allow-file-access-from-files --user-data-dir="$TMP" --hide-scrollbars --default-background-color=00000000 --window-size=1680,620 --screenshot="$HERE/world/street/truck_sign.png" "file:///$HERE/art/logos/truck_sign.html"
