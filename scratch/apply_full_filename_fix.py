import sys
sys.stdout.reconfigure(encoding='utf-8')

FILE_PATH = r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html'
with open(FILE_PATH, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Update CSS
old_css = """.strip { background: var(--panel); border: 1px solid var(--line); border-radius: 4px; padding: 2px 6px;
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
.ctl { display: flex; flex-wrap: nowrap; align-items: center; justify-content: flex-end; gap: 2px; flex-shrink: 0; }"""

new_css = """.strip { background: var(--panel); border: 1px solid var(--line); border-radius: 4px; padding: 2px 6px;
  display: grid; grid-template-columns: 22px minmax(0, 1fr) auto; gap: 1px 6px; align-items: center; }
.strip.on { border-color: var(--lit); background: rgba(82, 199, 125, 0.03); }
.play { grid-column: 1; grid-row: 1; width: 22px; height: 22px; border-radius: 50%; border: 0; background: var(--accent); color: var(--accent-ink);
  cursor: pointer; display: grid; place-items: center; flex-shrink: 0; }
.play svg { width: 9px; height: 9px; fill: currentColor; }
.meta-line1 { grid-column: 2; grid-row: 1; display: flex; align-items: center; gap: 5px; min-width: 0; white-space: nowrap; overflow: hidden; line-height: 1.25; }
.meta-line1 .name { font-weight: 600; font-size: 12px; color: var(--fg); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; flex-shrink: 1; }
.meta-line1 .dur-pill { font: 500 10px var(--mono); color: var(--lit); white-space: nowrap; flex-shrink: 0; }
.meta-line1 .cat-pill { font: 500 9px var(--mono); background: rgba(255, 255, 255, 0.06); border: 1px solid var(--line); border-radius: 2px; padding: 0 4px; color: var(--muted); white-space: nowrap; flex-shrink: 0; line-height: 14px; }
.ctl { grid-column: 3; grid-row: 1; display: flex; flex-wrap: nowrap; align-items: center; justify-content: flex-end; gap: 2px; flex-shrink: 0; }
.meta-line2 { grid-column: 2 / -1; grid-row: 2; font-size: 10.5px; color: var(--muted); min-width: 0; display: flex; align-items: center; gap: 5px; white-space: nowrap; overflow: hidden; line-height: 1.2; }
.meta-line2 .origfile { font: 500 10px var(--mono); color: #79b8ff; background: rgba(121, 184, 255, 0.08); border: 1px solid rgba(121, 184, 255, 0.25); border-radius: 3px; padding: 0 4px; white-space: nowrap; flex-shrink: 0; display: inline-flex; align-items: center; gap: 3px; line-height: 14px; }
.meta-line2 .origfile code { font-family: inherit; font-size: inherit; color: inherit; background: none; }
.meta-line2 a { color: inherit; text-decoration: underline; }
.meta-line2 .lic { font: 600 9px var(--mono); text-transform: uppercase; letter-spacing: 0.03em; color: #8ab4f8; background: rgba(138, 180, 248, 0.1); border: 1px solid rgba(138, 180, 248, 0.22); border-radius: 2px; padding: 0 3px; white-space: nowrap; flex-shrink: 0; line-height: 14px; }
.meta-line2 .tagline { color: #94a3b8; font: 400 10px var(--mono); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; flex-shrink: 1; }
.meta-line2 .user-src { color: var(--muted); font-size: 10px; white-space: nowrap; flex-shrink: 0; }
.meta-line2 .note-snip { font-style: italic; color: #cbd5e1; font-size: 10px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 250px; }
.meta-line2 .usenote-snip { color: #f6ad55; font-size: 10px; white-space: nowrap; }
.meta-line2 .meta-sep { color: var(--line); font-size: 9px; flex-shrink: 0; }"""

if old_css not in content:
    print("ERROR: old_css not found!")
    sys.exit(1)

content = content.replace(old_css, new_css, 1)
print("CSS updated successfully.")

# 2. Update track, extra, editor grid positions
old_track = """.track { grid-column: 2 / -1; display: none; align-items: center; gap: 6px; height: 2px; margin: 0; padding: 0; }"""
new_track = """.track { grid-column: 2 / -1; grid-row: 3; display: none; align-items: center; gap: 6px; height: 2px; margin: 0; padding: 0; }
.extra { grid-column: 1 / -1; grid-row: 4; }
.noteed { grid-column: 1 / -1; grid-row: 5; }"""

if old_track not in content:
    print("ERROR: old_track not found!")
    sys.exit(1)

content = content.replace(old_track, new_track, 1)
print("track & extra grid CSS updated successfully.")

# 3. Update clipRow JS: create line1 & line2 directly and append s.append(btn, line1, ctl, line2, track, extra, editor)
old_meta_js = """  const meta = el('div', 'meta',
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

new_meta_js = """  const line1 = el('div', 'meta-line1',
    '<strong class="name" title="' + esc(c.title) + '">' + esc(c.title) + '</strong>' +
    '<span class="dur-pill">' + fmt(c.duration) + '</span>' +
    '<span class="cat-pill">' + esc(catName) + '</span>'
  );
  const line2 = el('div', 'meta-line2',
    '<span class="origfile" title="File: ' + esc(fileName) + '">📁 <code>' + esc(fileName) + '</code></span>' +
    '<span class="meta-sep">&middot;</span>' +
    '<span class="lic" title="Usage rights: ' + esc(c.license) + '">' + esc(c.lic) + '</span>' +
    (tagsStr ? '<span class="meta-sep">&middot;</span><span class="tagline" title="Tags: ' + esc(tagsStr) + '">🏷️ ' + esc(tagsStr) + '</span>' : '') +
    '<span class="meta-sep">&middot;</span><span class="user-src">' + esc(c.user) + ' &middot; <a href="' + esc(c.page) + '" target="_blank" rel="noopener">' + esc(c.src) + '</a></span>' +
    noteSnippet +
    useSnippet
  );"""

if old_meta_js not in content:
    print("ERROR: old_meta_js not found!")
    sys.exit(1)

content = content.replace(old_meta_js, new_meta_js, 1)

old_append = """s.append(btn, meta, ctl, track, extra, editor);"""
new_append = """s.append(btn, line1, ctl, line2, track, extra, editor);"""

if old_append not in content:
    print("ERROR: old_append not found!")
    sys.exit(1)

content = content.replace(old_append, new_append, 1)
print("s.append JS updated successfully.")

with open(FILE_PATH, 'w', encoding='utf-8') as f:
    f.write(content)

print("ALL UPDATES SUCCESSFULLY APPLIED!")
