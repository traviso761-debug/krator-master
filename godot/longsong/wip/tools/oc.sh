# once.sh with only what matters printed: oc.sh <zones> [args]
cd /home/user/krator-master
O=/tmp/claude-0/s/204396838936/scratchpad/work/oc_$(echo "$1" | tr ',' '_').txt
bash godot/longsong/tools/once.sh "$@" > $O 2>&1
grep -A3 "Parse Error\|SCRIPT ERROR\|sn_mats: no\|SHADER ERROR\|ls_tree:\|^ERROR\|Compile Error" $O | grep -v "RID\|Leaked\|shaders of type\|PagedAlloc\|resources still in use" | cut -c1-230 | head -${N:-30}
tail -3 $O | cut -c1-200
