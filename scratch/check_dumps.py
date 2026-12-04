import sys, json
sys.stdout.reconfigure(encoding='utf-8')

for p in [r'C:\Users\travi\Documents\krator-master\scratch\dump_step_3135.json', r'C:\Users\travi\Documents\krator-master\scratch\dump_step_3607.json']:
    print('==============================', p)
    with open(p, 'r', encoding='utf-8') as f:
        data = json.load(f)
    tc = data.get('tool_calls', [{}])[0]
    content = tc.get('args', {}).get('Content', '')
    start = content.find("'ancients-valley': {")
    if start != -1:
        print('Found ancients-valley at', start)
        print(content[start:start+3500])
