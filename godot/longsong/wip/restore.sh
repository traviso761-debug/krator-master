#!/bin/bash
# Lays the work in progress out again as it lay when it was saved, so that its tools find what they need:
#     bash godot/longsong/wip/restore.sh <a folder outside the repo>
# README.md beside this file says what is what. Nothing in the repo is changed.
set -e
[ -n "$1" ] || { echo "say where: restore.sh <folder>"; exit 1; }
R=$(cd "$(dirname "$0")/../../.." && pwd); W=$R/godot/longsong/wip
mkdir -p "$1"; S=$(cd "$1" && pwd)
[ -e "$S/leadproj" ] && { echo "$S has a leadproj already: take another folder"; exit 1; }
mkdir -p "$S"/{work/briefs,views,shots,lsproj,ref,lsfolk/data,tailor/out/pack3}
cp -r "$W"/people/lsfolk/. "$S"/lsfolk/; cp -r "$W"/people/tailor/. "$S"/tailor/; cp "$W"/people/data/* "$S"/tailor/out/pack3/
ln -sfn "$S"/tailor/out/pack3 "$S"/lsfolk/data/folk
find "$W"/tools -maxdepth 1 -type f -exec cp {} "$S"/work/ \;
cp "$W"/tools/views/* "$S"/views/; cp "$W"/briefs/* "$S"/work/briefs/; cp "$W"/ref/* "$S"/ref/
for f in sh.py dial_shot.gd draws.py worn_probe.gd sets1.txt sets2.txt; do mv "$S/work/$f" "$S/$f"; done
ln -sfn "$S"/lsfolk "$S"/lsproj/longsong
printf 'config_version=5\n[application]\nconfig/name="lsproj"\nconfig/features=PackedStringArray("4.7", "Forward Plus")\n[rendering]\ntextures/default_filters/anisotropic_filtering_level=3\n' > "$S"/lsproj/project.godot
for d in core kits biomes; do ln -sfn "$R/$d" "$S/$d"; done
# the paths of the machine it was saved on
grep -rlI "/tmp/claude-0/s/204396838936/scratchpad\|/home/user/krator-master" "$S"/work "$S"/tailor "$S"/lsfolk "$S"/*.py "$S"/*.gd --include="*" 2>/dev/null | while read -r f; do
	[ -L "$f" ] || sed -i "s#/tmp/claude-0/s/204396838936/scratchpad#$S#g; s#/home/user/krator-master#$R#g" "$f"
done
# my private view of the project: links into godot/, and over them the files that differ
mkdir -p "$S"/leadproj/tests
for f in "$R"/godot/tests/*; do ln -sfn "$f" "$S/leadproj/tests/$(basename "$f")"; done
bash "$S"/work/view.sh
(cd "$W"/hamlets && find . -type f) | while read -r f; do mkdir -p "$S/leadproj/$(dirname "$f")"; cp --remove-destination "$W/hamlets/$f" "$S/leadproj/$f"; done
# copies borrowed from two other branches (the bodies and movements of the palace's people, the cloth of the graphics branch)
[ "$2" = "--with-people" ] && grep -v "^#" "$W"/ref/FETCH.txt | while IFS=$'\t' read -r b p d l; do
	mkdir -p "$S/ref/$(dirname "$d")"
	if [ "$l" = lfs ]; then git -C "$R" show "$b:$p" | git -C "$R" lfs smudge > "$S/ref/$d"; else git -C "$R" show "$b:$p" > "$S/ref/$d"; fi
done
echo "laid out in $S"
