import sys

sys.stdout.reconfigure(encoding='utf-8')

template_path = r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html'

with open(template_path, 'r', encoding='utf-8') as f:
    text = f.read()

target = """      <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">
        <h3 style="margin:0;">Cut clips</h3>
        <label style="font-size:11px; color:var(--muted); display:inline-flex; align-items:center; gap:5px;">
          Group by:
          <select class="mini-select saved-cuts-groupby-select" onchange="setSavedCutsGroupBy(this.value)">
            <option value="biome">Biome</option>
            <option value="culture">Culture</option>
            <option value="category">Category</option>
            <option value="flat">Flat (Recent first)</option>
          </select>
        </label>
      </div>"""

replacement = """      <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px; margin-bottom:8px;">
        <div style="display:inline-flex; align-items:center; gap:8px; flex-wrap:wrap;">
          <h3 style="margin:0;">Cut clips</h3>
          <div style="display:inline-flex; align-items:center; gap:5px;">
            <button type="button" class="btn mini primary" id="btn-backup-all-cuts" title="Backup all cuts to protected folder: krator-audio/saved_presets/cuts/">💾 Backup Cuts to Disk</button>
            <button type="button" class="btn mini" id="btn-restore-all-cuts" title="Restore cuts from protected folder: krator-audio/saved_presets/cuts/">📂 Restore from Disk</button>
            <button type="button" class="btn mini" id="btn-import-cuts-file" title="Import cuts JSON file from computer">📥 Import JSON</button>
            <input type="file" id="input-import-cuts-file" accept=".json" style="display:none">
          </div>
        </div>
        <label style="font-size:11px; color:var(--muted); display:inline-flex; align-items:center; gap:5px;">
          Group by:
          <select class="mini-select saved-cuts-groupby-select" onchange="setSavedCutsGroupBy(this.value)">
            <option value="biome">Biome</option>
            <option value="culture">Culture</option>
            <option value="category">Category</option>
            <option value="flat">Flat (Recent first)</option>
          </select>
        </label>
      </div>"""

if target in text:
    text = text.replace(target, replacement)
    print("Replaced Cut clips header (LF)")
else:
    crlf_target = target.replace('\n', '\r\n')
    if crlf_target in text:
        text = text.replace(crlf_target, replacement.replace('\n', '\r\n'))
        print("Replaced Cut clips header (CRLF)")
    else:
        print("WARNING: target not found")

with open(template_path, 'w', encoding='utf-8') as f:
    f.write(text)

print("Saved template.html")
