# Python patch script for Dual-Layer Architecture in template.html
import re

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'r', encoding='utf-8') as f:
    text = f.read()

# 1. Update HTML Header for Dual-Layer Architecture
old_header_sel = """      <!-- Preset and Region Switcher -->
      <div style="display:flex; gap:8px; align-items:center; flex-wrap:wrap;">
        <label for="stk-preset-sel" style="font-size:12px; font-weight:600;">Region:</label>
        <select id="stk-preset-sel" style="padding:5px 8px; border-radius:6px; font-size:13px; font-weight:500;">
          <option value="ancients-valley">Ancient's Valley (10-Min Epic + Beat Quantized Combat)</option>
          <option value="iziz">Iziz Arcology (Citadel Ruins &amp; Gale)</option>
          <option value="hyperjungle">Hyperjungle (Canopy 60s Loop + Tribal Cadence)</option>
          <option value="savannah">Savannah (Gale Wind &amp; Crickets)</option>
        </select>
        <button type="button" class="btn" id="stk-load-preset-btn">Load Region</button>
        <button type="button" class="btn" id="stk-save-btn">Save</button>
        <button type="button" class="btn" id="stk-export-json-btn">Export JSON</button>
      </div>"""

new_header_sel = """      <!-- Dual-Layer Architecture: Layer 1 Biome + Layer 2 Culture Motif -->
      <div style="display:flex; gap:8px; align-items:center; flex-wrap:wrap; background:rgba(0,0,0,0.3); padding:8px 12px; border-radius:8px; border:1px solid var(--line);">
        <div style="display:flex; align-items:center; gap:5px;">
          <label for="stk-biome-sel" style="font-size:12px; font-weight:700; color:var(--accent);">L1 Biome:</label>
          <select id="stk-biome-sel" style="padding:4px 8px; border-radius:6px; font-size:12px; font-weight:600; max-width:180px;"></select>
        </div>
        <div style="display:flex; align-items:center; gap:5px;">
          <label for="stk-culture-sel" style="font-size:12px; font-weight:700; color:#e6a23c;">L2 Culture:</label>
          <select id="stk-culture-sel" style="padding:4px 8px; border-radius:6px; font-size:12px; font-weight:600; max-width:180px;"></select>
        </div>
        <div style="display:flex; align-items:center; gap:6px; background:var(--bg-card); padding:3px 8px; border-radius:6px; font-size:11px;">
          <span style="font-weight:700; margin-right:2px;">Mode:</span>
          <label style="cursor:pointer; display:flex; align-items:center; gap:2px;"><input type="radio" name="stk-mode" id="stk-mode-combo" value="combo" checked> Combo (L1+L2)</label>
          <label style="cursor:pointer; display:flex; align-items:center; gap:2px; margin-left:5px;"><input type="radio" name="stk-mode" id="stk-mode-culture" value="culture"> Edit Culture</label>
          <label style="cursor:pointer; display:flex; align-items:center; gap:2px; margin-left:5px;"><input type="radio" name="stk-mode" id="stk-mode-biome" value="biome"> Edit Biome</label>
        </div>
        <select id="stk-preset-sel" style="display:none;"></select>
        <button type="button" class="btn primary" id="stk-load-preset-btn" style="font-size:12px; font-weight:600; padding:5px 10px;">Load</button>
        <button type="button" class="btn" id="stk-save-btn" style="font-size:12px; padding:5px 8px;">Save</button>
        <button type="button" class="btn" id="stk-export-json-btn" style="font-size:12px; padding:5px 8px;">Export JSON</button>
      </div>"""

if old_header_sel in text:
    text = text.replace(old_header_sel, new_header_sel)
    print("Replaced soundtrack header UI!")
else:
    print("Warning: old_header_sel not found!")

with open(r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html', 'w', encoding='utf-8') as f:
    f.write(text)
