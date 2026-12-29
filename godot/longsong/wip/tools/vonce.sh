#!/bin/bash
# once.sh in my own view: bash work/vonce.sh <zones> [arguments]
Z=$1; shift; S=/tmp/claude-0/s/204396838936/scratchpad; L=$S/work/vonce_${Z//,/_}.txt
bash $S/work/view.sh; cd /home/user/krator-master
python3 tools/harness.py lock --desc "longsong: try shared changes with $Z" --priority --lane auto --stall 5 -- godot --headless --path $S/leadproj res://longsong.tscn -- --zones="$Z" --no-gi --once "$@" > "$L" 2>&1
grep -v "^$" "$L" | grep -v "^harness: lane\|RID alloc\|PagedAlloc\|Leaked instance\|ObjectDB\|still in use at exit\|~Dependency\|cleanup (core\|clear (core\|^Godot Engine" | cut -c1-330 | awk '!seen[$0]++' | head -${LINES_MAX:-60}
if grep -q "SCRIPT ERROR\|SHADER ERROR\|Parse Error" "$L"; then echo "== errors"; exit 1; fi
echo "== clean"
