# r.sh project outdir
cd $1; O=C:/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/shots/$2; mkdir -p $O
r(){ timeout 90 "C:/Users/degro/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.8-stable_win64_console.exe" --resolution $4 --position 3000,3000 --script ../render.gd -- $1 $2 $O/$3 2>&1 | grep -iE "error|at:|warn" | head -8; }
r close lamp,vase,clock,globe,teddy,trophy c1.png 1500x1240
r close radio,plant,duck,gnome,gumball,flamingo c2.png 1500x1240
r close toilet,fishbowl,duck c3.png 1500x700
r lineup all lineup.png 1900x760
r nightline all night.png 1900x760
r nightclose lamp,fishbowl,trophy nightclose.png 1500x700
r back gnome,duck,toilet,clock,teddy,fishbowl back.png 1500x1240
r far all far.png 1920x1080
