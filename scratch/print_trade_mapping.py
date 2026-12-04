import sys, json
sys.stdout.reconfigure(encoding='utf-8')

# Run the mapping and print each trade with its top matched audio
from check_trade_sounds import coverage_report

for i, r in enumerate(coverage_report, 1):
    print(f"{i:2d}. Trade: {r['trade']:35s} | Building: {r['building']:30s}")
    for m in r['matches'][:2]:
        print(f"    -> [{m[0]}] {m[1]}")
