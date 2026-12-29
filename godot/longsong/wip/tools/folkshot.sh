#!/bin/bash
# folkshot.sh <out.png> <cols> <w> <h> <view> who...   : people in a plain studio, on the software driver
S=/tmp/claude-0/s/204396838936/scratchpad; cd /home/user/krator-master
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json KRATOR_VRAM=none
P=${FOLKP:-$S/folkproj}
python3 tools/harness.py lock --desc "longsong: people in the studio" --priority --lane auto --stall 10 -- xvfb-run -a -s "-screen 0 1920x1200x24" godot --rendering-driver vulkan --audio-driver Dummy --path $P -s res://citadel/tools/folk.gd -- "$@" > $S/work/folkshot_$(basename $1 .png).txt 2>&1
grep -i "SCRIPT\|shader\|^folk\|error" $S/work/folkshot_$(basename $1 .png).txt | cut -c1-240 | sort | uniq -c | head -20
