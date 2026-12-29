#!/bin/bash
# lsjobs.sh <name> : the pictures listed in work/<name>.jobs (studio.gd says how a line is written), in one turn at a lane: first whether everything compiles, then the pictures
S=/tmp/claude-0/s/204396838936/scratchpad; cd /home/user/krator-master
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json KRATOR_VRAM=none
L=$S/work/lsjobs_$1.txt
python3 tools/harness.py lock --desc "longsong: robes in the studio ($1)" --priority --lane auto --stall 10 -- bash -c "godot --headless --path $S/lsproj -s res://longsong/tools/folk/check.gd && xvfb-run -a -s '-screen 0 1920x1200x24' godot --rendering-driver vulkan --audio-driver Dummy --path $S/lsproj -s res://longsong/tools/folk/studio.gd -- $S/work/$1.jobs" > $L 2>&1
grep -v "^harness: waiting" $L | grep -iE "SCRIPT|shader|^folk|error|at:|bodies" | cut -c1-260 | sort | uniq -c | sort -rn | head -${LINES_:-24}
