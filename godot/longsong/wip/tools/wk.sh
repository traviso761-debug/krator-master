#!/bin/bash
# wk.sh <zones> <part> [args]: one part of the walk test, and only what is wrong with it (the whole text: work/w_<zones>_<part>.txt)
cd /home/user/krator-master || exit 2
W=/tmp/claude-0/s/204396838936/scratchpad/work
z=$1; p=$2; shift 2
f=$W/w_${z//,/_}_$p.txt
bash godot/longsong/tools/walk.sh $z $p "$@" > $f 2>&1
echo "=== $z $p"
grep -v 'WARNING\|at: \|RID\|shaders of type\|PagedAlloc\|GDScript backtrace\|\[0\]\|\[1\]\|\[2\]' $f | cut -c1-300 | grep -A24 "FAIL\|longsong_walk:\|SCRIPT\|ERROR" | head -${N:-70}
