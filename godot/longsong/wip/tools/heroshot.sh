#!/bin/bash
S=/tmp/claude-0/s/204396838936/scratchpad; cd /home/user/krator-master
export VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json KRATOR_VRAM=none
python3 tools/harness.py lock --desc "longsong: look at the simulated clothes" --priority --lane auto --stall 15 -- xvfb-run -a -s "-screen 0 1920x1200x24" godot --rendering-driver vulkan --audio-driver Dummy --path $S/gx/godot --resolution 720x960 res://hero_studio.tscn -- --shot-batch=$S/work/hero_batch.json --clouds=off --aa=fxaa > $S/work/hero_shot.txt 2>&1
grep -i "SCRIPT\|shader\|error" $S/work/hero_shot.txt | cut -c1-240 | sort | uniq -c | head -20; echo HERODONE
