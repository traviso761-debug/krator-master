#!/bin/bash
# lsfolk.sh <out.png> <cols> <w> <h> <view> who...   : the house's people in a plain studio, on the software driver
S=/tmp/claude-0/s/204396838936/scratchpad; cd /home/user/krator-master
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json KRATOR_VRAM=none
python3 tools/harness.py lock --desc "longsong: robes in the studio" --priority --lane auto --stall 10 -- xvfb-run -a -s "-screen 0 1920x1200x24" godot --rendering-driver vulkan --audio-driver Dummy --path $S/lsproj -s res://longsong/tools/folk/studio.gd -- "$@" > $S/work/lsfolk_$(basename $1 .png).txt 2>&1
grep -iE "SCRIPT|shader|^folk|error|at:|bodies" $S/work/lsfolk_$(basename $1 .png).txt | cut -c1-260 | sort | uniq -c | head -${LINES_:-24}
