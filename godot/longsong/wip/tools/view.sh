#!/bin/bash
# MY OWN VIEW OF THE PROJECT, for trying changes to shared files before the house gets them: everything is a link into godot/, but what I have put there as a file of its own stays mine.
#   bash work/view.sh            bring the links up to date
#   bash work/view.sh take <path under godot/>...   make a copy of a file here, to be changed
#   bash work/view.sh give       which files here differ from the house's (to be copied back by hand)
S=/tmp/claude-0/s/204396838936/scratchpad; V=$S/leadproj; G=/home/user/krator-master/godot
if [ "$1" = take ]; then shift; for f in "$@"; do rm -f "$V/$f"; cp "$G/$f" "$V/$f"; echo "mine: $f"; done; exit; fi
if [ "$1" = give ]; then cd $V; find . -maxdepth 4 -type f | while read f; do cmp -s "$f" "$G/$f" || echo "$f"; done; exit; fi
mkdir -p $V/longsong/{shaders,data,tools}
for f in $G/* $G/.godot $G/.gitignore; do b=$(basename "$f"); [ "$b" = longsong ] && continue; [ -e "$V/$b" ] || ln -sfn "$f" "$V/$b"; done
for d in . shaders data tools; do
  for f in $G/longsong/$d/*; do b=$(basename "$f"); [ -d "$f" ] && [ "$d" = . ] && [[ " shaders data tools " == *" $b "* ]] && continue; t="$V/longsong/$d/$b"; [ -f "$t" ] && [ ! -L "$t" ] && continue; ln -sfn "$f" "$t"; done
  find $V/longsong/$d -maxdepth 1 -xtype l -delete
done
# the people, until they live in the house
for f in ls_bodies.gd ls_dress.gd ls_folk.gd; do [ -e $G/longsong/$f ] || ln -sfn $S/lsfolk/$f $V/longsong/$f; done
for f in $S/lsfolk/shaders/*; do [ -e $G/longsong/shaders/$(basename $f) ] || ln -sfn $f $V/longsong/shaders/$(basename $f); done
[ -e $G/longsong/data/folk ] || ln -sfn $S/lsfolk/data/folk $V/longsong/data/folk
