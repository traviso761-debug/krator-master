#!/usr/bin/env bash
# walk.sh <zones> <part> [args]: the walk test (tests/longsong_walk_test.gd) on some of the house, through a lane.
#   part: reach (floors, prompts, drops, leaks) | look (backs of faces, cracks) | lamps (light through walls) | unseen | things | names | eyes (look, lamps, unseen)
cd "$(dirname "$0")/../../.." || exit 2
zones="$1"; part="${2:-reach}"; shift 2 2>/dev/null
python3 tools/harness.py lock --desc "longsong: walk $zones $part" --priority --lane auto --stall 15 -- \
	godot --headless --fixed-fps 60 --audio-driver Dummy --path godot --script res://tests/longsong_walk_test.gd -- "--zones=$zones" "--part=$part" --no-crowd "$@" 2>&1 \
	| grep -vE '^\s*$|^Godot Engine|^(lane|lock|waiting)|KTEST-END|leaked at exit|ObjectDB|RID alloc|resources still in use' | cut -c1-420
exit "${PIPESTATUS[0]}"
