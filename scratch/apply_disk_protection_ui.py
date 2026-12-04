import sys

sys.stdout.reconfigure(encoding='utf-8')

template_path = r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html'

with open(template_path, 'r', encoding='utf-8') as f:
    text = f.read()

# 1. Update the Soundtrack top buttons in HTML
old_stk_btns = """        <button type="button" class="btn primary" id="stk-load-preset-btn" style="font-size:12px; font-weight:600; padding:5px 10px;">Load</button>
        <button type="button" class="btn" id="stk-save-btn" style="font-size:12px; padding:5px 8px;">Save</button>
        <button type="button" class="btn" id="stk-export-json-btn" style="font-size:12px; padding:5px 8px;">Export JSON</button>"""

new_stk_btns = """        <button type="button" class="btn primary" id="stk-load-preset-btn" style="font-size:12px; font-weight:600; padding:5px 10px;">Load</button>
        <button type="button" class="btn primary" id="stk-save-btn" title="Save directly to protected folder (krator-audio/saved_presets/soundtracks/) and download backup" style="font-size:12px; padding:5px 10px; font-weight:600;">💾 Save to Protected Folder</button>
        <button type="button" class="btn" id="stk-load-disk-btn" title="Load preset from krator-audio/saved_presets/soundtracks/" style="font-size:12px; padding:5px 8px;">📂 Load from Disk</button>
        <button type="button" class="btn" id="stk-export-json-btn" title="Export current soundtrack as JSON" style="font-size:12px; padding:5px 8px;">Export JSON</button>
        <button type="button" class="btn" id="stk-import-json-btn" title="Import JSON preset from file" style="font-size:12px; padding:5px 8px;">📥 Import JSON</button>
        <input type="file" id="stk-import-file-input" accept=".json" style="display:none">"""

if old_stk_btns in text:
    text = text.replace(old_stk_btns, new_stk_btns)
    print("Replaced soundtrack top buttons (LF)")
else:
    crlf_old = old_stk_btns.replace('\n', '\r\n')
    if crlf_old in text:
        text = text.replace(crlf_old, new_stk_btns.replace('\n', '\r\n'))
        print("Replaced soundtrack top buttons (CRLF)")
    else:
        print("WARNING: Could not find old_stk_btns")

# 2. Add Saved Work top backup buttons in HTML
saved_header_marker = """<div class="saved-sec-head" style="margin-top:16px;">
        <h3>Saved Cut Clips</h3>"""

new_saved_header = """<div class="saved-sec-head" style="margin-top:16px;">
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; width:100%; gap:8px;">
          <h3 style="margin:0;">Saved Cut Clips</h3>
          <div style="display:inline-flex; align-items:center; gap:6px;">
            <button type="button" class="btn mini primary" id="btn-backup-all-cuts" title="Backup all cuts to protected folder: krator-audio/saved_presets/cuts/">💾 Backup Cuts to Disk</button>
            <button type="button" class="btn mini" id="btn-restore-all-cuts" title="Restore cuts from protected folder: krator-audio/saved_presets/cuts/">📂 Restore from Disk</button>
            <button type="button" class="btn mini" id="btn-import-cuts-file" title="Import cuts JSON file from computer">📥 Import Cuts JSON</button>
            <input type="file" id="input-import-cuts-file" accept=".json" style="display:none">
          </div>
        </div>"""

if saved_header_marker in text:
    text = text.replace(saved_header_marker, new_saved_header)
    print("Added Saved Work disk backup buttons (LF)")
else:
    crlf_saved = saved_header_marker.replace('\n', '\r\n')
    if crlf_saved in text:
        text = text.replace(crlf_saved, new_saved_header.replace('\n', '\r\n'))
        print("Added Saved Work disk backup buttons (CRLF)")
    else:
        print("WARNING: Could not find saved_header_marker")

# 3. Add JavaScript handlers for disk save/load
js_disk_ops = """
/* ================================================================= PROTECTED DISK STORAGE BRIDGE */
async function savePresetToProtectedFolder(type, name, data) {
  const cleanFilename = (slug(name) || 'preset') + '.json';
  let serverSaved = false;
  try {
    const res = await fetch('/api/save-preset', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ type, filename: cleanFilename, name, data })
    });
    if (res.ok) {
      const json = await res.json();
      if (json.ok) serverSaved = true;
    }
  } catch (err) {
    console.warn('Local API server not reached for disk save:', err);
  }

  // Always trigger browser download backup as secondary guarantee
  try {
    const blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = cleanFilename;
    a.click();
    setTimeout(() => URL.revokeObjectURL(a.href), 15000);
  } catch (e) {}

  if (serverSaved) {
    return `Saved "${name}" directly to krator-audio/saved_presets/${type}/${cleanFilename} and downloaded backup file.`;
  } else {
    return `Downloaded "${cleanFilename}" to your computer. (Save to krator-audio/saved_presets/${type}/ to protect permanently).`;
  }
}

async function fetchDiskPresetsList(type) {
  try {
    const res = await fetch('/api/list-presets');
    if (!res.ok) return [];
    const json = await res.json();
    if (!json.ok || !Array.isArray(json.presets)) return [];
    return json.presets.filter(p => !type || p.type === type);
  } catch (e) {
    return [];
  }
}

async function loadDiskPreset(relativePath) {
  const res = await fetch('/api/load-preset?file=' + encodeURIComponent(relativePath));
  if (!res.ok) throw new Error('Could not load preset file: ' + relativePath);
  const json = await res.json();
  if (!json.ok) throw new Error(json.error || 'Failed to parse preset file');
  return json.data;
}

// Wire Soundtrack Save/Load Buttons
function wireProtectedDiskBridge() {
  const btnSave = $('stk-save-btn');
  if (btnSave) {
    btnSave.onclick = async () => {
      const defName = currentSoundtrack.name || 'Custom Soundtrack';
      const name = prompt('Name this regional/culture soundtrack:', defName);
      if (!name) return;
      currentSoundtrack.name = name;
      const id = 'custom-' + slug(name);
      currentSoundtrack.id = id;
      savedSoundtracks[id] = JSON.parse(JSON.stringify(currentSoundtrack));
      try { localStorage.setItem(LS_SOUNDTRACKS, JSON.stringify(savedSoundtracks)); } catch(e){}

      btnSave.disabled = true;
      btnSave.textContent = '💾 Saving...';
      const msg = await savePresetToProtectedFolder('soundtracks', name, currentSoundtrack);
      btnSave.disabled = false;
      btnSave.textContent = '💾 Save to Protected Folder';

      syncSoundtrackPresetOptions();
      if ($('stk-preset-sel')) $('stk-preset-sel').value = id;
      stkFeedback(msg);
    };
  }

  const btnLoadDisk = $('stk-load-disk-btn');
  if (btnLoadDisk) {
    btnLoadDisk.onclick = async () => {
      btnLoadDisk.textContent = '📂 Scanning...';
      const list = await fetchDiskPresetsList('soundtracks');
      btnLoadDisk.textContent = '📂 Load from Disk';
      if (!list.length) {
        alert('No saved presets found in krator-audio/saved_presets/soundtracks/. Save a preset first!');
        return;
      }
      const choices = list.map((p, idx) => `${idx + 1}: ${p.filename} (${(p.size/1024).toFixed(1)} KB)`).join('\\n');
      const pick = prompt('Select a preset to load from protected folder:\\n\\n' + choices + '\\n\\nEnter number (1-' + list.length + '):', '1');
      if (!pick) return;
      const selected = list[parseInt(pick, 10) - 1];
      if (!selected) { alert('Invalid selection'); return; }
      try {
        const data = await loadDiskPreset(selected.relativePath);
        if (data) {
          currentSoundtrack = JSON.parse(JSON.stringify(data));
          renderSoundtrackEditor();
          if (stkLive) playSoundtrack();
          stkFeedback('Successfully loaded protected preset: ' + selected.filename);
        }
      } catch (err) {
        alert('Error loading preset: ' + err.message);
      }
    };
  }

  const btnImport = $('stk-import-json-btn');
  const fileInput = $('stk-import-file-input');
  if (btnImport && fileInput) {
    btnImport.onclick = () => fileInput.click();
    fileInput.onchange = (e) => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;
      const reader = new FileReader();
      reader.onload = async (evt) => {
        try {
          const parsed = JSON.parse(evt.target.result);
          currentSoundtrack = JSON.parse(JSON.stringify(parsed));
          renderSoundtrackEditor();
          if (stkLive) playSoundtrack();
          // Also persist to disk folder immediately
          await savePresetToProtectedFolder('soundtracks', file.name.replace(/\\.json$/i, ''), currentSoundtrack);
          stkFeedback('Imported and protected soundtrack preset: ' + file.name);
        } catch (err) {
          alert('Invalid JSON file: ' + err.message);
        }
      };
      reader.readAsText(file);
      fileInput.value = '';
    };
  }

  // Wire Saved Work Cuts Backup / Restore
  const btnBackupCuts = $('btn-backup-all-cuts');
  if (btnBackupCuts) {
    btnBackupCuts.onclick = async () => {
      const cutsToSave = [...(localCuts || [])];
      if (!cutsToSave.length) {
        alert('No cuts currently saved to back up.');
        return;
      }
      const backupName = 'cuts_backup_' + new Date().toISOString().replace(/[:.]/g, '-').slice(0, 19);
      const payload = {
        timestamp: Date.now(),
        date: new Date().toISOString(),
        cutsCount: cutsToSave.length,
        cuts: cutsToSave
      };
      btnBackupCuts.disabled = true;
      btnBackupCuts.textContent = '💾 Saving...';
      const msg = await savePresetToProtectedFolder('cuts', backupName, payload);
      btnBackupCuts.disabled = false;
      btnBackupCuts.textContent = '💾 Backup Cuts to Disk';
      smsg(msg);
      if (typeof edMsg === 'function') edMsg(msg);
    };
  }

  const btnRestoreCuts = $('btn-restore-all-cuts');
  if (btnRestoreCuts) {
    btnRestoreCuts.onclick = async () => {
      btnRestoreCuts.textContent = '📂 Scanning...';
      const list = await fetchDiskPresetsList('cuts');
      btnRestoreCuts.textContent = '📂 Restore from Disk';
      if (!list.length) {
        alert('No cuts backups found in krator-audio/saved_presets/cuts/. Click "Backup Cuts to Disk" first!');
        return;
      }
      const choices = list.map((p, idx) => `${idx + 1}: ${p.filename} (${(p.size/1024).toFixed(1)} KB)`).join('\\n');
      const pick = prompt('Select a cuts backup to restore:\\n\\n' + choices + '\\n\\nEnter number (1-' + list.length + '):', '1');
      if (!pick) return;
      const selected = list[parseInt(pick, 10) - 1];
      if (!selected) { alert('Invalid selection'); return; }
      try {
        const data = await loadDiskPreset(selected.relativePath);
        const incomingCuts = Array.isArray(data) ? data : (data && Array.isArray(data.cuts) ? data.cuts : []);
        if (!incomingCuts.length) { alert('No cuts found in file.'); return; }
        let added = 0;
        incomingCuts.forEach(inc => {
          if (!localCuts.some(c => c.id === inc.id || c.name === inc.name)) {
            localCuts.unshift(inc);
            added++;
          }
        });
        persistLocal();
        renderCuts();
        smsg(`Restored ${added} cuts from ${selected.filename} (Total: ${localCuts.length} cuts).`);
      } catch (err) {
        alert('Error restoring cuts: ' + err.message);
      }
    };
  }

  const btnImportCuts = $('btn-import-cuts-file');
  const inputImportCuts = $('input-import-cuts-file');
  if (btnImportCuts && inputImportCuts) {
    btnImportCuts.onclick = () => inputImportCuts.click();
    inputImportCuts.onchange = (e) => {
      const file = e.target.files && e.target.files[0];
      if (!file) return;
      const reader = new FileReader();
      reader.onload = async (evt) => {
        try {
          const parsed = JSON.parse(evt.target.result);
          const incomingCuts = Array.isArray(parsed) ? parsed : (parsed && Array.isArray(parsed.cuts) ? parsed.cuts : []);
          if (!incomingCuts.length) { alert('No valid cuts found in JSON file.'); return; }
          let added = 0;
          incomingCuts.forEach(inc => {
            if (!localCuts.some(c => c.id === inc.id || c.name === inc.name)) {
              localCuts.unshift(inc);
              added++;
            }
          });
          persistLocal();
          renderCuts();
          // Also save backup to disk
          await savePresetToProtectedFolder('cuts', file.name.replace(/\\.json$/i, ''), { cuts: localCuts });
          smsg(`Imported ${added} cuts from ${file.name}.`);
        } catch (err) {
          alert('Invalid JSON file: ' + err.message);
        }
      };
      reader.readAsText(file);
      inputImportCuts.value = '';
    };
  }
}

// Call on startup
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', wireProtectedDiskBridge);
} else {
  wireProtectedDiskBridge();
}
"""

# Insert js_disk_ops before closing </script>
last_script_end = text.rfind("</script>")
if last_script_end != -1:
    text = text[:last_script_end] + "\n" + js_disk_ops + "\n" + text[last_script_end:]
    print("Inserted js_disk_ops before last </script>")
else:
    print("WARNING: Could not find last </script>")

with open(template_path, 'w', encoding='utf-8') as f:
    f.write(text)

print("Saved updated template.html successfully!")
