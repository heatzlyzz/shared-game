# bg.sh script outname : builds art/script.py to outname.glb, picture outname.png
export H=people; . /c/Users/degro/AppData/Local/Temp/claude/s/558263978564/scratchpad/e.sh
cp -r art/blender/. $SP/town_people/art/
timeout 280 bash $SP/blend.sh $W/town_people/art/$1.py $W/town_people/$2.glb $W/pics_people/$2.png > /dev/null
