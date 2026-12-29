#!/bin/bash
# vwalk.sh <zones> <part> [args]: the walk test in my own view of the project (leadproj), and only what is wrong
S=/tmp/claude-0/s/204396838936/scratchpad; z=$1; p=$2; shift 2; f=$S/work/vw_${z//,/_}_$p.txt
bash $S/work/view.sh; cd /home/user/krator-master
python3 tools/harness.py lock --desc "longsong: walk $z $p (the lead's view)" --priority --lane auto --stall 15 -- godot --headless --fixed-fps 60 --audio-driver Dummy --path $S/leadproj --script res://tests/longsong_walk_test.gd -- "--zones=$z" "--part=$p" "$@" > $f 2>&1
echo "=== $z $p"
grep -v 'WARNING\|at: \|RID\|shaders of type\|PagedAlloc\|GDScript backtrace\|\[0\]\|\[1\]\|\[2\]' $f | cut -c1-400 | grep -A24 "FAIL\|longsong_walk:\|SCRIPT\|ERROR" | head -${N:-70}
