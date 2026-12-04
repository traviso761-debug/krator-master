import sys
sys.stdout.reconfigure(encoding='utf-8')

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

for fn in ['ensureSoundtrackDefaults', 'persistActiveSoundtrack', 'stkLive.busTransitions']:
    pos = text.find(fn)
    print(f"Match {fn}: pos={pos}")
    if pos != -1:
        print(text[pos:pos+400])
        print('-'*30)
