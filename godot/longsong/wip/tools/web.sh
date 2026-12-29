#!/bin/bash
# the web of ways of the zones named (or all): web.sh <zones|-> [args]
cd /home/user/krator-master
Z="$1"; shift
[ "$Z" = "-" ] && A="" || A="--zones=$Z"
python3 tools/harness.py lock --desc "longsong: the web of ways" --priority --lane auto --stall 30 -- godot --headless --audio-driver Dummy --path godot --script res://longsong/tools/sim_export.gd -- $A --no-gi "$@" > /tmp/claude-0/s/204396838936/scratchpad/work/web.txt 2>&1
grep -E "WEB|SCRIPT ERROR|Parse|GDScript::" /tmp/claude-0/s/204396838936/scratchpad/work/web.txt | cut -c1-260 | head -${LINES_MAX:-70}
