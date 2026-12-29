#!/usr/bin/env bash
# outline.sh <zones>: finds the shape of everything a hand can do something with (what [Alt] and a look draw a line round) and writes it into things.json, for these zones.
# Run it when a room is done (it writes one file for the whole house, so one waits for the other). `walk.sh <zones> things` says when it is due.
# "-- <id>: NOTHING": it found nothing near the use's point; what stands about is listed, for a hint (BUILDING.md, section 5).
cd "$(dirname "$0")/../../.." || exit 2
exec 9>"${TMPDIR:-/tmp}/longsong_outline.lock"; flock 9
python3 tools/harness.py lock --desc "longsong: outlines $1" --priority --lane auto --stall 10 -- \
	godot --headless --path godot --script res://sanctum/tools/outline_boxes.gd -- --scene=res://longsong.tscn "--zones=$1" --no-gi --no-crowd 2>&1 | grep "^==\|^   -- \|SCRIPT ERROR" | cut -c1-420
