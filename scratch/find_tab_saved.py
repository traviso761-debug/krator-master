with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

for term in ['id="tab-saved"', "id='tab-saved'", 'id="cut-list"', "id='cut-list'"]:
    idx = text.find(term)
    if idx != -1:
        print(f'Match {term} at {idx}:')
        print(text[max(0, idx-50):min(len(text), idx+300)])
        print('-'*40)
