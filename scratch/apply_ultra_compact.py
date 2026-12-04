import sys
sys.stdout.reconfigure(encoding='utf-8')

FILE_PATH = r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html'
with open(FILE_PATH, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Update CSS
old_css = """.strips { display: grid; gap: 4px; }
.strip { background: var(--panel); border: 1px solid var(--line); border-radius: 6px; padding: 5px 8px;
  display: grid; grid-template-columns: 28px minmax(0, 1fr) auto; gap: 2px 8px; align-items: center; }
.strip.on { border-color: var(--lit); }
.play { width: 28px; height: 28px; border-radius: 50%; border: 0; background: var(--accent); color: var(--accent-ink);
  cursor: pointer; display: grid; place-items: center; grid-row: span 2; }
.play svg { width: 12px; height: 12px; fill: currentColor; }
.meta { min-width: 0; display: flex; flex-direction: column; gap: 3px; }
.meta-line1 { display: flex; flex-wrap: wrap; align-items: baseline; gap: 6px; min-width: 0; }
.meta-line1 .name { font-weight: 600; font-size: 13px; color: var(--fg); overflow-wrap: anywhere; word-break: break-word; }
.meta-line1 .dur-pill { font: 500 11px var(--mono); color: var(--lit); white-space: nowrap; flex-shrink: 0; }
.meta-line1 .cat-pill { font: 500 10px var(--mono); background: rgba(255,255,255,0.06); border: 1px solid var(--line); border-radius: 3px; padding: 1px 5px; color: var(--muted); white-space: nowrap; flex-shrink: 0; }
.meta-line2 { font-size: 11px; color: var(--muted); min-width: 0; display: flex; flex-wrap: wrap; align-items: center; gap: 4px 6px; line-height: 1.35; }
.meta-line2 a { color: inherit; text-decoration: underline; }
.meta-line2 .lic { font: 500 10px var(--mono); text-transform: uppercase; letter-spacing: 0.04em; color: #8ab4f8; }
.meta-line2 .tagline { color: var(--muted); }
.meta-line2 .note-snip { font-style: italic; color: #cbd5e1; }
.meta-line2 .usenote-snip { color: #f6ad55; }
.meta-line2 .origfile { font: 500 11px var(--mono); color: #79b8ff; background: rgba(121, 184, 255, 0.08); border: 1px solid rgba(121, 184, 255, 0.25); border-radius: 4px; padding: 1px 6px; white-space: nowrap; flex-shrink: 0; display: inline-flex; align-items: center; gap: 4px; }
.meta-line2 .origfile code { font-family: inherit; font-size: inherit; color: inherit; background: none; }
.meta-line2 .meta-sep { color: var(--line); }
.ctl { display: flex; flex-wrap: nowrap; align-items: center; justify-content: flex-end; gap: 4px; }
.ctl .btn.mini { font-size: 11px; padding: 2px 5px; height: 21px; line-height: 17px; }
.ctl .pill { font-size: 10px; padding: 1px 5px; height: 18px; line-height: 16px; }"""

new_css = """.strips { display: grid; gap: 2px; }
.strip { background: var(--panel); border: 1px solid var(--line); border-radius: 4px; padding: 2px 6px;
  display: grid; grid-template-columns: 22px minmax(0, 1fr) auto; gap: 1px 6px; align-items: center; }
.strip.on { border-color: var(--lit); background: rgba(82, 199, 125, 0.03); }
.play { width: 22px; height: 22px; border-radius: 50%; border: 0; background: var(--accent); color: var(--accent-ink);
  cursor: pointer; display: grid; place-items: center; grid-row: span 2; flex-shrink: 0; }
.play svg { width: 9px; height: 9px; fill: currentColor; }
.meta { min-width: 0; display: flex; flex-direction: column; gap: 1px; justify-content: center; }
.meta-line1 { display: flex; align-items: center; gap: 5px; min-width: 0; white-space: nowrap; overflow: hidden; line-height: 1.25; }
.meta-line1 .name { font-weight: 600; font-size: 12px; color: var(--fg); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 44vw; flex-shrink: 0; }
.meta-line1 .origfile { font: 500 10px var(--mono); color: #79b8ff; background: rgba(121, 184, 255, 0.08); border: 1px solid rgba(121, 184, 255, 0.22); border-radius: 3px; padding: 0 4px; white-space: nowrap; flex-shrink: 0; display: inline-flex; align-items: center; gap: 3px; line-height: 15px; }
.meta-line1 .origfile code { font-family: inherit; font-size: inherit; color: inherit; background: none; }
.meta-line1 .dur-pill { font: 500 10px var(--mono); color: var(--lit); white-space: nowrap; flex-shrink: 0; }
.meta-line1 .cat-pill { font: 500 9px var(--mono); background: rgba(255, 255, 255, 0.06); border: 1px solid var(--line); border-radius: 2px; padding: 0 3px; color: var(--muted); white-space: nowrap; flex-shrink: 0; line-height: 14px; }
.meta-line2 { font-size: 10.5px; color: var(--muted); min-width: 0; display: flex; align-items: center; gap: 4px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; line-height: 1.2; }
.meta-line2 a { color: inherit; text-decoration: underline; }
.meta-line2 .lic { font: 600 9px var(--mono); text-transform: uppercase; letter-spacing: 0.03em; color: #8ab4f8; background: rgba(138, 180, 248, 0.1); border: 1px solid rgba(138, 180, 248, 0.22); border-radius: 2px; padding: 0 3px; white-space: nowrap; flex-shrink: 0; line-height: 14px; }
.meta-line2 .tagline { color: #94a3b8; font: 400 10px var(--mono); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 42vw; }
.meta-line2 .user-src { color: var(--muted); font-size: 10px; white-space: nowrap; flex-shrink: 0; }
.meta-line2 .note-snip { font-style: italic; color: #cbd5e1; font-size: 10px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 250px; }
.meta-line2 .usenote-snip { color: #f6ad55; font-size: 10px; white-space: nowrap; }
.meta-line2 .meta-sep { color: var(--line); font-size: 9px; }
.ctl { display: flex; flex-wrap: nowrap; align-items: center; justify-content: flex-end; gap: 2px; flex-shrink: 0; }
.ctl .btn.mini { font-size: 10px; padding: 1px 4px; height: 18px; line-height: 15px; border-radius: 3px; }
.ctl .pill { font-size: 9px; padding: 0 4px; height: 16px; line-height: 14px; border-radius: 3px; }"""

if old_css not in content:
    print("ERROR: old_css not found!")
    sys.exit(1)

content = content.replace(old_css, new_css, 1)
print("CSS updated successfully.")

# 2. Update .track CSS to stay hidden unless playing (.strip.on)
old_track_css = """.track { grid-column: 2 / -1; display: flex; align-items: center; gap: 8px; height: 4px; margin-top: 1px; }
.prog { flex: 1; height: 3px; background: rgba(255,255,255,0.08); border-radius: 2px; cursor: pointer; position: relative; }
.strip.on .prog { height: 4px; }
.prog i { position: absolute; inset: 0 auto 0 0; width: 0; background: var(--accent); border-radius: 2px; }
.track .time { font: 400 10px var(--mono); color: var(--muted); font-variant-numeric: tabular-nums; white-space: nowrap; }"""

new_track_css = """.track { grid-column: 2 / -1; display: none; align-items: center; gap: 6px; height: 2px; margin: 0; padding: 0; }
.strip.on .track { display: flex; }
.prog { flex: 1; height: 2px; background: rgba(255,255,255,0.08); border-radius: 1px; cursor: pointer; position: relative; }
.prog i { position: absolute; inset: 0 auto 0 0; width: 0; background: var(--accent); border-radius: 1px; }
.track .time { font: 400 9px var(--mono); color: var(--muted); font-variant-numeric: tabular-nums; white-space: nowrap; }"""

if old_track_css not in content:
    print("ERROR: old_track_css not found!")
    sys.exit(1)

content = content.replace(old_track_css, new_track_css, 1)
print("track CSS updated successfully.")

# 3. Update clipRow JS
old_clip_js = """  const catName = (CAT[c.category] && CAT[c.category].name) || c.category;
  const fileName = c.origFile || (c.file ? c.file.split('/').pop() : '') || (c.id + '.mp3');
  const origSnippet = '<span class="origfile" title="Audio file: ' + esc(fileName) + '">📁 <code>' + esc(fileName) + '</code></span>';
  const noteSnippet = c.note ? '<span class="note-snip" title="' + esc(c.note) + '">📝 ' + esc(c.note) + '</span>' : '';
  const useSnippet = (n.use || n.text) ? '<span class="usenote-snip" title="' + esc(n.text || '') + '">💡 ' + (n.use ? '<b>' + esc(n.use) + ':</b> ' : '') + esc(n.text || '') + '</span>' : '';
  const tagsSnippet = (c.tags && c.tags.length) ? '<span class="tagline">' + c.tags.map(esc).join(', ') + '</span>' : '';

  const meta = el('div', 'meta',
    '<div class="meta-line1">' +
      '<strong class="name" title="' + esc(c.title) + '">' + esc(c.title) + '</strong>' +
      '<span class="dur-pill">' + fmt(c.duration) + '</span>' +
      '<span class="cat-pill">' + esc(catName) + '</span>' +
    '</div>' +
    '<div class="meta-line2">' +
      origSnippet +
      '<span class="meta-sep">&middot;</span>' +
      esc(c.user) + ' <span class="meta-sep">&middot;</span> <a href="' + esc(c.page) + '" target="_blank" rel="noopener">' + esc(c.src) + '</a>' +
      ' <span class="meta-sep">&middot;</span> <span class="lic">' + esc(c.lic) + '</span>' +
      (tagsSnippet ? ' <span class="meta-sep">&middot;</span> ' + tagsSnippet : '') +
      (noteSnippet ? ' <span class="meta-sep">&middot;</span> ' + noteSnippet : '') +
      (useSnippet ? ' <span class="meta-sep">&middot;</span> ' + useSnippet : '') +
    '</div>'
  );"""

new_clip_js = """  const catName = (CAT[c.category] && CAT[c.category].name) || c.category;
  const fileName = c.origFile || (c.file ? c.file.split('/').pop() : '') || (c.id + '.mp3');
  const tagsStr = (c.tags && c.tags.length) ? c.tags.join(', ') : '';
  const noteSnippet = c.note ? '<span class="meta-sep">&middot;</span><span class="note-snip" title="' + esc(c.note) + '">📝 ' + esc(c.note) + '</span>' : '';
  const useSnippet = (n.use || n.text) ? '<span class="meta-sep">&middot;</span><span class="usenote-snip" title="' + esc(n.text || '') + '">💡 ' + (n.use ? '<b>' + esc(n.use) + ':</b> ' : '') + esc(n.text || '') + '</span>' : '';

  const meta = el('div', 'meta',
    '<div class="meta-line1">' +
      '<strong class="name" title="' + esc(c.title) + '">' + esc(c.title) + '</strong>' +
      '<span class="origfile" title="File: ' + esc(fileName) + '">📁 <code>' + esc(fileName) + '</code></span>' +
      '<span class="dur-pill">' + fmt(c.duration) + '</span>' +
      '<span class="cat-pill">' + esc(catName) + '</span>' +
    '</div>' +
    '<div class="meta-line2">' +
      '<span class="lic" title="Usage rights: ' + esc(c.license) + '">' + esc(c.lic) + '</span>' +
      (tagsStr ? '<span class="meta-sep">&middot;</span><span class="tagline" title="Tags: ' + esc(tagsStr) + '">🏷️ ' + esc(tagsStr) + '</span>' : '') +
      '<span class="meta-sep">&middot;</span><span class="user-src">' + esc(c.user) + ' &middot; <a href="' + esc(c.page) + '" target="_blank" rel="noopener">' + esc(c.src) + '</a></span>' +
      noteSnippet +
      useSnippet +
    '</div>'
  );"""

if old_clip_js not in content:
    print("ERROR: old_clip_js not found!")
    sys.exit(1)

content = content.replace(old_clip_js, new_clip_js, 1)
print("clipRow JS updated successfully.")

with open(FILE_PATH, 'w', encoding='utf-8') as f:
    f.write(content)

print("ULTRA-COMPACT DISPLAY SUCCESSFULLY APPLIED!")
