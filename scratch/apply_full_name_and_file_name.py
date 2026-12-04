import sys
sys.stdout.reconfigure(encoding='utf-8')

FILE_PATH = r'C:\Users\travi\Documents\krator-master\core\audio\lab\template.html'
with open(FILE_PATH, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Update CSS
old_css = """.meta { min-width: 0; display: flex; flex-direction: column; gap: 1px; }
.meta-line1 { display: flex; align-items: center; gap: 6px; min-width: 0; overflow: hidden; }
.meta-line1 .name { font-weight: 600; font-size: 13px; color: var(--fg); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.meta-line1 .cat-pill { font: 500 10px var(--mono); background: rgba(255,255,255,0.06); border: 1px solid var(--line); border-radius: 3px; padding: 1px 4px; color: var(--muted); white-space: nowrap; }
.meta-line1 .dur-pill { font: 500 11px var(--mono); color: var(--lit); white-space: nowrap; }
.meta-line2 { font-size: 11px; color: var(--muted); min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; line-height: 1.3; }
.meta-line2 a { color: inherit; text-decoration: underline; }
.meta-line2 .lic { font: 500 10px var(--mono); text-transform: uppercase; letter-spacing: 0.04em; color: #8ab4f8; }
.meta-line2 .tagline { color: var(--muted); }
.meta-line2 .note-snip { font-style: italic; color: #cbd5e1; }
.meta-line2 .usenote-snip { color: #f6ad55; }
.meta-line2 .origfile { color: #718096; font-size: 10px; }"""

new_css = """.meta { min-width: 0; display: flex; flex-direction: column; gap: 3px; }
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
.meta-line2 .meta-sep { color: var(--line); }"""

if old_css not in content:
    print("ERROR: old_css not found!")
    sys.exit(1)

content = content.replace(old_css, new_css, 1)
print("CSS updated successfully.")

# 2. Update JS in clipRow(c)
old_clip_js = """  const catName = (CAT[c.category] && CAT[c.category].name) || c.category;
  const noteSnippet = c.note ? '<span class="note-snip" title="' + esc(c.note) + '"> &middot; 📝 ' + esc(c.note) + '</span>' : '';
  const useSnippet = (n.use || n.text) ? '<span class="usenote-snip" title="' + esc(n.text || '') + '"> &middot; 💡 ' + (n.use ? '<b>' + esc(n.use) + ':</b> ' : '') + esc(n.text || '') + '</span>' : '';
  const origSnippet = c.origFile ? '<span class="origfile" title="Original: ' + esc(c.origFile) + '"> &middot; 📁 ' + esc(c.origFile) + '</span>' : '';
  const tagsSnippet = (c.tags && c.tags.length) ? ' &middot; <span class="tagline">' + c.tags.map(esc).join(', ') + '</span>' : '';

  const meta = el('div', 'meta',
    '<div class="meta-line1">' +
      '<strong class="name" title="' + esc(c.title) + '">' + esc(c.title) + '</strong>' +
      '<span class="dur-pill">' + fmt(c.duration) + '</span>' +
      '<span class="cat-pill">' + esc(catName) + '</span>' +
    '</div>' +
    '<div class="meta-line2">' +
      esc(c.user) + ' &middot; <a href="' + esc(c.page) + '" target="_blank" rel="noopener">' + esc(c.src) + '</a>' +
      ' &middot; <span class="lic">' + esc(c.lic) + '</span>' +
      tagsSnippet +
      noteSnippet +
      useSnippet +
      origSnippet +
    '</div>'
  );"""

new_clip_js = """  const catName = (CAT[c.category] && CAT[c.category].name) || c.category;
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

if old_clip_js not in content:
    print("ERROR: old_clip_js not found!")
    sys.exit(1)

content = content.replace(old_clip_js, new_clip_js, 1)
print("clipRow JS updated successfully.")

with open(FILE_PATH, 'w', encoding='utf-8') as f:
    f.write(content)

print("Applied full name & file name updates to template.html!")
