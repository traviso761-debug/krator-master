#!/usr/bin/env python3
"""Concatenate src/* (filename order) into dist/<target>.html.

  00-head.html      page shell, opens <script>
  10..49            BIOME CORE  (biome-core: engine-independent kit)
  50..79            BIOME LEAVES (n semiarid species, trees, floor)
  45-host-scene     HOST page (renderer, scene, lights, ticks, registry)
  45b-host-stage    HOST stage (terrain, water, fields, BIO.init) -- must run before 50; an overlay's own replaces it
  45c-host-ground   HOST painted ground, for any stage
  80..98            HOST (sky, tower, build, camera, probe)
  99-tail.html      closes <script>

The core and the biome leaf never reference a host global except through
BIO.host (see BIOME-API.md); build.py greps for the forbidden names so a
biome fragment cannot quietly grow a dependency on one world's engine.
"""
import os, re, subprocess, sys

# Port lint (GODOT-PLAN.md, Phase 0): a fragment PORT.md tags [G data] must not touch the browser.
# tools/check_port.py checks this build before anything else; --no-checks skips it like the other checks.
import os as _os, subprocess as _sp, sys as _sys
_cp = _os.path.join(_os.path.dirname(_os.path.dirname(_os.path.dirname(_os.path.abspath(__file__)))), 'tools', 'check_port.py')
if _os.path.isfile(_cp) and '--no-checks' not in _sys.argv and \
        _sp.call([_sys.executable, _cp, '--quiet', _os.path.dirname(_os.path.abspath(__file__))]) != 0:
    _sys.exit('build.py: the port lint failed (tools/check_port.py); fix the fragment or retag it in PORT.md')


def find_node():
    """node for the syntax check: $NODE, then PATH, then the usual install places
    (/opt/node*/bin, /usr/local/bin, ~/.nvm, ~/.volta; the newest first). None when
    there is none: the build then says plainly that the syntax was NOT checked.
    Every build.py carries this same function; a fix belongs in all of them."""
    import glob as _g, shutil as _sh
    env = os.environ.get('NODE')
    if env:
        hit = _sh.which(env) or (env if os.path.isfile(env) else None)
        if hit:
            return hit
        print('NOTE: $NODE=%s is not a node binary; looking elsewhere' % env)
    hit = _sh.which('node')
    if hit:
        return hit
    ver = lambda p: [int(x) for x in re.findall(r'\d+', p)]
    for pat in ('/opt/node*/bin/node', '/usr/local/bin/node',
                os.path.expanduser('~/.nvm/versions/node/*/bin/node'),
                os.path.expanduser('~/.volta/bin/node')):
        hits = [h for h in sorted(_g.glob(pat), key=ver, reverse=True) if os.access(h, os.X_OK)]
        if hits:
            return hits[0]
    return None

HERE=os.path.dirname(os.path.abspath(__file__)); SRC=os.path.join(HERE,'src'); DIST=os.path.join(HERE,'dist')
sys.path.insert(0,os.path.join(os.path.dirname(os.path.dirname(HERE)),'tools')); import build_sources as BSRC   # --list-sources (tools/dep_graph.py)
FORBID=['kdef(','kput(','kbake(','BUCKET[','MBK[','FAMMAT[','PLATS','BRIDGES','TOWERS','RIVER','PALISADE','KOFF']
# shared fragments from core/terrain, opt-in by name (core/README.md): '36-core-carve.js' gives
# BIO.carve, overhangs on the heightfield. A local src/ copy with the same name wins.
# the final rebuild (2026-11-03, pair 9; PLAN.md "Core adoption"): 43 KGROUND (the library layers, the soda crust's polygons, the desert's pavement),
# 44 KFAR (the basin past the map), 45 KHORIZON (the ground's and the flora's horizon), with their host halves below
CORE_TERRAIN=['40-core-basin.js','43-core-ground.js','44-core-farfield.js','45-core-horizon.js']   # 40 KBASIN: the old lake bed's marks on the showcase
CORE_T=os.path.normpath(os.path.join(HERE,'..','..','core','terrain'))
# the biome core from core/biome, the same way (core/README.md): one copy for every kit. The final rebuild: 31j a limb's joint to its parent
# (BIO.flareJoin), 34 the octahedral impostors (the variants' far level), 41 the environmental fields (BIO.env)
CORE_BIOME=['10-core-head.js','20-core-kit.js','30-core-foliage.js','31j-core-joint.js','34-core-impostor.js','40-core-place.js','41-core-env.js','42-core-export.js','43-core-export-host.js']
CORE_B=os.path.normpath(os.path.join(HERE,'..','..','core','biome'))
# core/space (KSPACE: the spatial index the core's keep-clear and scatter read; core/README.md), listed the same way
CORE_SPACE=['20-core-space.js']
CORE_S=os.path.normpath(os.path.join(HERE,'..','..','core','space'))
ROOT=os.path.normpath(os.path.join(HERE,'..','..'))
# THE STATIONS (PLAN-STATIONS.md; nhighlands' and oidong's form): `python3 build.py --station <name>` builds dist/nsemiarid-<name>.html from src/ with
# stations/<name>/'s numbered fragments over it (a name in both is the station's: its 45b is its stage, its 99 its views and checks), as an overlay is
# (build(overlay=...)). Its station.json may name: "core" ({"<fragment name>": "<path from the repo root>"}: more core), "families" (pack families that
# go into that station's page only: every other page, the scablands' included, leaves them out), "kin" ({"<kit>": [[fragments], "<API>", [pack
# families]]}: a neighbour kit read in place, its fragments after the stage (47) and before this kit (50), in its own registry closed by a one-line
# kitEnd, with the named families of its own pack), "packSkip" (its own families it no longer draws: kept off every page, its own too; station 2's
# slickrock since its rock became basalt, 2026-11-29). Station 1, the page as built, is the kit with no --station
import json as _json
def station_json(name):
    p=os.path.join(HERE,'stations',name,'station.json')
    if not os.path.isfile(p): return {}
    with open(p,encoding='utf-8') as fh: return _json.load(fh)
def station_families():
    """Every family a station names in its station.json: packed into that station's page only."""
    out=set();d=os.path.join(HERE,'stations')
    if os.path.isdir(d):
        for s in sorted(os.listdir(d)): out.update(station_json(s).get('families',[]))
    return out
def build(OUT='nsemiarid.html',overlay=None,station=None):
    """Assemble the page. overlay (an overlay build reading this kit in place: biomes/scablands): {'src': its src/
    (shadows the kit's fragments by name, adds its own), 'core': {name: path} more core files, 'dist': where the page
    goes, 'here': its folder (the syntax scratch file and its KNOWN_ISSUES.md), and optionally 'tex' and 'pack': its own
    library pack, from its tex/ (tools/textures/pack.py on its materials.json), as KMAT.pack(pack, ...)}. station: a
    station's name (stations/<name>/, built as an overlay of this kit; its station.json's core, families and kin). Returns
    the syntax check's code."""
    SJ={}
    if station:
        _sd=os.path.join(HERE,'stations',station)
        if not os.path.isdir(_sd): sys.exit('build.py: no station '+station+' (stations/'+station+'/)')
        SJ=station_json(station)
        overlay={'src':_sd,'core':{f:os.path.normpath(os.path.join(ROOT,p)) for f,p in SJ.get('core',{}).items()},'dist':DIST,'here':HERE,
                 'title':SJ.get('title'),'srcFilter':lambda f:bool(re.match(r'\d',f))}
    PATH={f:os.path.join(SRC,f) for f in os.listdir(SRC) if not f.startswith('.')}
    # an OVERLAY (biomes/scablands): its src/ shadows the kit's by name and adds its own; its core files join the lists
    if overlay:
        # 'srcs': more folders after 'src', each shadowing the ones before (an overlay's station over the overlay's own src/); 'drop': names left out
        for _od in [overlay['src']]+list(overlay.get('srcs',[])):
            for f in os.listdir(_od):
                if not f.startswith('.') and overlay.get('srcFilter',lambda f:bool(re.match(r'\d',f)) if _od!=overlay['src'] else True)(f): PATH[f]=os.path.join(_od,f)
        for f in overlay.get('drop',[]): PATH.pop(f,None)
        for f,p in overlay.get('core',{}).items():
            if f not in PATH: PATH[f]=p
    for f in CORE_TERRAIN:
        if f not in PATH: PATH[f]=os.path.join(CORE_T,f)
    PATH.setdefault('44-core-farfield-draw.js',os.path.join(CORE_T,'host','44-core-farfield-draw.js'))
    PATH.setdefault('45-core-horizon-shade.js',os.path.join(CORE_T,'host','45-core-horizon-shade.js'))
    # core/shadow (KSHADOW): the sun's shadows, attached always on core's switch, off at load (88-host-build.js: the button or ?shadow=1; the owner, 2026-11-03)
    PATH.setdefault('10-core-shadow.js',os.path.normpath(os.path.join(HERE,'..','..','core','shadow','10-core-shadow.js')))
    PATH.setdefault('12-core-shadow-host.js',os.path.normpath(os.path.join(HERE,'..','..','core','shadow','host','12-core-shadow-host.js')))
    # core/hazard (KHAZ): the air's dust reaches the walker through it (89b-host-atmos.js); KTRAPS.cycle, the clock its export reads
    PATH.setdefault('20-core-hazard.js',os.path.normpath(os.path.join(HERE,'..','..','core','hazard','20-core-hazard.js')))
    PATH.setdefault('37-core-traps.js',os.path.normpath(os.path.join(HERE,'..','..','core','biome','37-core-traps.js')))
    for f in CORE_BIOME:
        if f not in PATH: PATH[f]=os.path.join(CORE_B,f)
    # core/rand and core/tags (core/tags/README.md), the way the core/furnish builds take them: with BIO.init({tags}) every item
    # set, instance and registered volume the kit places is a core/tags record (core/biome/20-core-kit.js). A src/ copy wins.
    CORE_TAGS={'08-core-rand.js':'rand','50-core-tags.js':'tags','52-core-tags-vocab.js':'tags','53-core-tags-host.js':'tags'}
    for f,d in CORE_TAGS.items():
        if f not in PATH: PATH[f]=os.path.normpath(os.path.join(HERE,'..','..','core',d,f))
    # core/export (core/export/README.md): the krator-world container (EXPORT.world); the biome core fills its items, buckets,
    # materials, textures and terrain (42-core-export.js), 43 its stage, the adapters its registry. A src/ copy wins.
    CORE_EXPORT=['07-core-export.js','09-core-export-adapters.js']
    for f in CORE_EXPORT:
        if f not in PATH: PATH[f]=os.path.normpath(os.path.join(HERE,'..','..','core','export',f))
    for f in CORE_SPACE:
        if f not in PATH: PATH[f]=os.path.join(CORE_S,f)
    # core/water (core/water/README.md): the remnant salt lake and the spring pool are still water, the stream a flow, made as
    # records in 45b-host-stage.js (waterH reads them) and drawn by core/water in 89b-host-atmos.js. A src/ copy wins.
    CORE_WATER=['20-core-water.js','21-core-water-shore.js','22-core-water-flow.js','50-core-water-draw.js','51-core-water-kinds.js']
    for f in CORE_WATER:
        if f not in PATH: PATH[f]=os.path.normpath(os.path.join(HERE,'..','..','core','water',f))
    # the final rebuild's water ext, by path (tools/fragment_needs.json has their order): the looks (54: the salt lake's brine), breakup (56),
    # the audit (57), the reflections switch (58), the shore's fields (60)
    for f in ['54-core-water-kinds-ext.js','54b-core-water-kinds-ext-draw.js','56-core-water-breakup.js','57-core-water-audit.js','58-core-water-mirror.js','60-core-water-fields.js']:
        PATH.setdefault(f,os.path.normpath(os.path.join(HERE,'..','..','core','water','ext',f)))
    # core/atmos (core/atmos/README.md): the clock and the wind every moving thing here rides (the trumpets' spin, the seed
    # weather, the seeds the wind tears loose; the wind setting scales ATMOS.windScale), the wave chunk and the sky's light
    # the water needs, and the export. Bound in 89b-host-atmos.js.
    CORE_ATMOS=['89-atmos-0-core.js','89-atmos-0p-presets.js','89-atmos-3d-dust.js','89-atmos-8-export.js','89-atmos-a-waves.js','89-atmos-b-skylight.js','89-atmos-4-weather.js','89-atmos-9-host.js']
    for f in CORE_ATMOS:
        if f not in PATH: PATH[f]=os.path.normpath(os.path.join(HERE,'..','..','core','atmos',f))
    PATH['89-atmos-c-hostbind.js']=os.path.normpath(os.path.join(HERE,'..','..','core','atmos','host','89-atmos-c-hostbind.js'))   # ATMOS.bindHost (src/89b-host-atmos.js)
    # the host shell from core/host (core/host/README.md): the camera, the frame loop and its clock (core/clock), the panel and
    # the probe. src/99-host-take.js hands it the page (KHOST.take). A local src/ copy with the same name wins (KNOWN_ISSUES.md).
    sys.path.insert(0,os.path.normpath(os.path.join(HERE,'..','..','core','host')))
    import host as khost
    CORE_HOST=khost.FULL+['94-host-polytool.js']   # the whole interface (the final rebuild); the authoring tools (inspect, polygon, path), once the kit's 93-host-polytool.js
    khost.resolve(PATH,CORE_HOST)
    # the shared sky (core/atmos/SKY-PLAN.md section 9, 2026-10-26): core/atmos's core where the kit had none, the sky's model,
    # presets and shader, its host and the biome call (src/89-host-sky.js: ATMOS.skyBiome); they replace the painted dome
    for f in ['89-atmos-0-core.js','89-atmos-0p-presets.js']:
        if f not in PATH: PATH[f]=os.path.normpath(os.path.join(HERE,'..','..','core','atmos',f))
    for f in ['89-atmos-e-skymodel.js','89-atmos-f-skypresets.js','89-atmos-g-sky.js']:
        PATH[f]=os.path.normpath(os.path.join(HERE,'..','..','core','atmos','sky',f))
    for f in ['89-atmos-h-skyhost.js','89-atmos-i-skybiome.js','89-atmos-e-weatherhost.js','89-atmos-j-heightfog.js']:   # e-weatherhost: ATMOS.bindWeather, with the weather (4) and its selector (9) in CORE_ATMOS (2026-10-26)
        PATH[f]=os.path.normpath(os.path.join(HERE,'..','..','core','atmos','host',f))
    # the final rebuild's air (89b-host-atmos.js): height fog (R1), the rain occlusion map (R10), lightning, the air's load (the dust's visibility)
    PATH['89-atmos-j-fog.js']=os.path.normpath(os.path.join(HERE,'..','..','core','atmos','sky','89-atmos-j-fog.js'))
    PATH['89-atmos-3-particles.js']=os.path.normpath(os.path.join(HERE,'..','..','core','atmos','89-atmos-3-particles.js'))
    for f in ['89-atmos-fx-raincover.js','89-atmos-fx-lightning.js','89-atmos-fx-airload.js']:
        PATH[f]=os.path.normpath(os.path.join(HERE,'..','..','core','atmos','fx',f))
    # the syntax check cannot see a core fragment that is simply absent
    miss=[f for f in ('10-core-head.js','20-core-kit.js','30-core-foliage.js','40-core-place.js') if f not in PATH]
    if miss: print('NO BIOME CORE: '+', '.join(miss)+' (list them in CORE_BIOME or keep a src/ copy)'); sys.exit(1)
    # the material library (core/materials/record, PLAN.md): the record and its browser half, and the pack of the library
    # textures materials.json names, generated from the committed tex/ (tools/textures/pack.py). Without tex/pack.json the
    # pack is empty and the kit keeps its procedural textures (as it does in the open world, which carries no pack).
    CORE_MAT=['23-mat-record.js','25-matlib-host.js']
    CORE_M=os.path.normpath(os.path.join(HERE,'..','..','core','materials','record'))
    for f in CORE_MAT:
        if f not in PATH: PATH[f]=os.path.join(CORE_M,f)
    TEX_DIR=os.path.join(HERE,'tex')
    def matlib_pack(TEX_DIR=TEX_DIR,KEY='nsemiarid',exclude=()):
        """GENERATED fragment: the library textures materials.json names, as data URLs (KMAT.pack). It reads the committed
        tex/ files only, never the library or an image encoder, so the build stays deterministic (Girder's, the same).
        exclude: families left out (another station's own; a kin kit's families this page does not keep)."""
        import base64, json
        pj=os.path.join(TEX_DIR,'pack.json')
        if not os.path.isfile(pj): return "/* no tex/pack.json: the kit runs on its procedural textures */\nKMAT.pack(%s, {});\n"%json.dumps(KEY)
        pack=json.load(open(pj,encoding='utf-8'));out=[]
        sys.path.insert(0,os.path.join(ROOT,'tools','textures'))
        import matlib_pack as _mp   # page-packs.json (page_pack.py record-drawn): what this page draws, the rest left out
        exclude=set(exclude)|set(_mp.page_exclude(os.path.dirname(TEX_DIR),KEY))
        for fam in sorted(pack['families']):
            if fam in exclude: continue
            e=pack['families'][fam]
            f={'lib':e['lib'],'scale':e['scale'],'metal':e['metal'],'normalScale':e['normalScale'],'specular':e.get('specular',.5),
               'breakup':e.get('breakup'),'tint':e['tint']['keep'],'mean':e['tint']['mean'] if e['tint']['mean'] is not None else e['tint'].get('sourceMean')}
            if e.get('cell'): f['cell']=e['cell']   # one cell of a card sheet: the page shows that cell only (libCard; 2026-10-23: it was dropped, and every card showed its whole sheet)
            for k,name in sorted(e['files'].items()):
                f[k]='data:image/webp;base64,'+base64.b64encode(open(os.path.join(TEX_DIR,name),'rb').read()).decode()
            out.append(' %s: %s'%(json.dumps(fam),json.dumps(f,sort_keys=True)))
        return ('/* ============================== LIBRARY PACK (generated) ==============================\n'
                '   build.py writes this from tex/ (tools/textures/pack.py from materials.json). Do not edit. */\n'
                "KMAT.pack(%s, {\n"%json.dumps(KEY) + ',\n'.join(out) + '\n});\n')
    # named -host- (the FORBID scan skips it: base64 may spell a forbidden word) and numbered 44: the host stage (45) reads it
    VIRTUAL={'44-host-matlib-pack.js':matlib_pack(exclude=(station_families()-set(SJ.get('families',[])))|set(SJ.get('packSkip',[]))),   # a station's own families on its page only; "packSkip" its own it no longer draws
             khost.EDITS_JS:khost.edits_js(overlay['here'] if overlay else HERE,os.path.basename(overlay['here']) if overlay else 'nsemiarid')}   # the host's edit layer (core/host FULL)
    # an overlay's own library pack (its materials.json and tex/: KMAT.packed(overlay['pack'], family)), beside the kit's
    if overlay and overlay.get('tex'): VIRTUAL['44b-host-matlib-pack.js']=matlib_pack(overlay['tex'],overlay['pack'],exclude=overlay.get('packExclude',()))   # its other stations' own families left out
    # THE NEIGHBOURS' KITS, read in place (a station's station.json "kin"; nhighlands' form): each kit's fragments after the stage (45b) and before this
    # kit (50), in their own registry, closed by a one-line kitEnd; its pack's named families only (KMAT.packed('<kit>', family))
    for _i,(_k,(_fs,_api,_keep)) in enumerate(sorted(SJ.get('kin',{}).items())):
        _d=os.path.join(ROOT,'biomes',_k);_c='abcdefgh'[_i]
        for _j,_f in enumerate(_fs): PATH['47%s%d-%s'%(_c,_j,os.path.basename(_f))]=os.path.join(_d,_f)
        VIRTUAL['47%s-%s-open.js'%(_c,_k)]="\nBIO.kit('%s');   // its own registry\n"%_k
        VIRTUAL['47%s9-%s-end.js'%(_c,_k)]="\nBIO.kit('%s');BIO.kitEnd(%s);   // its registry closed (its own page does it in a later fragment)\n"%(_k,_api)
        _pj=os.path.join(_d,'tex','pack.json');_fam=[]
        if os.path.isfile(_pj):
            with open(_pj,encoding='utf-8') as _fh: _fam=sorted(_json.load(_fh).get('families',{}))
        VIRTUAL['44%s-host-matlib-pack-%s.js'%(chr(ord(_c)+2),_k)]=matlib_pack(os.path.join(_d,'tex'),_k,exclude=[f for f in _fam if f not in _keep])
    for f in VIRTUAL: PATH[f]=None
    frags=sorted(PATH)
    out=[]; bad=[]
    for f in frags:
        s=VIRTUAL[f] if PATH[f] is None else open(PATH[f],encoding='utf8').read()
        n=int(re.match(r'(\d+)',f).group(1))
        if 10<=n<80 and '-host-' not in f and not re.match(r'47[a-h]',f):   # the neighbours' kits are their own builds' to lint
            for w in FORBID:
                if w in s: bad.append(f'{f}: uses {w}')
        out.append(f'\n// ==================== {f}\n' if f.endswith('.js') else ''); out.append(s)
    if bad: print('BIOME FRAGMENT DEPENDS ON A HOST ENGINE:\n  '+'\n  '.join(bad)); sys.exit(1)
    dist=overlay['dist'] if overlay else DIST
    BSRC.report(PATH)   # --list-sources: what the page is made of (an overlay's too), then exit
    os.makedirs(dist,exist_ok=True)
    html=''.join(out)
    if overlay and overlay.get('title'):   # an overlay's own page title (the gallery lists a page by it)
        html=re.sub(r'<title>.*?</title>',lambda _:'<title>%s</title>'%overlay['title'],html,count=1)
    open(os.path.join(dist,OUT),'w',encoding='utf-8',newline='\n').write(html)
    # syntax check on the script body
    m=re.search(r'<script>\n(?!document)(.*)</script>\s*</body>',html,re.S)
    js=m.group(1) if m else ''
    chk=os.path.join(overlay['here'] if overlay else HERE,'.syntax.js'); open(chk,'w',encoding='utf8').write(js)
    node=find_node()
    r=subprocess.run([node,'--check',chk],capture_output=True,text=True) if node else None
    print(f'built {os.path.relpath(os.path.join(dist,OUT),overlay["here"] if overlay else HERE)}  ({len(frags)} fragments, {len(html)//1024} KB)  '+('syntax NOT CHECKED (no node: set NODE=/path/to/node)' if r is None else 'syntax OK' if r.returncode==0 else 'SYNTAX ERROR\n'+r.stderr[:800]))
    ki=os.path.join(overlay['here'] if overlay else HERE,'KNOWN_ISSUES.md')
    if os.path.exists(ki):
        op=[l for l in open(ki,encoding='utf8') if l.startswith('- [ ]')]
        if op: print(f'KNOWN_ISSUES.md: {len(op)} open item(s) -- read it before changing this kit')
    return r.returncode if r else 0


if __name__=='__main__':
    _a=sys.argv[1:];_st=_a[_a.index('--station')+1] if '--station' in _a and _a.index('--station')+1<len(_a) else None
    _pos=[a for i,a in enumerate(_a) if not a.startswith('--') and not (i>0 and _a[i-1]=='--station')]
    sys.exit(build(_pos[0] if _pos else ('nsemiarid-%s.html'%_st if _st else 'nsemiarid.html'),station=_st))
