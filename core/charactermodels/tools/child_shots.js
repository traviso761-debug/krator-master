/* The children's shots page (tools/child_shots.py; CHILDREN.md, "Wired"). Not a kit fragment: evidence only.
   Per body a row: grown, then 12, 8 and 4, each KCHAR.child's record (rec.age) drawn by the kit's own figure (its
   stature, hips and head hooks; nothing patched), dressed alike from the children's wardrobe, the same clip at the same
   time. window.KIDS_SHOW({clip, t, body, yaw}) poses, frames and returns per figure its lowest skin point (the feet on
   the floor: 0) and its stature; window.KIDS_FEET({clip, body, n}) samples a clip's whole length for the feet. */
(function(){
  var D = KIDS, $lab = document.getElementById('lab');
  var V = function(){ return new THREE.Vector3(); };
  function seq(list, fn){ return list.reduce(function(p, x){ return p.then(function(){ return fn(x); }); }, Promise.resolve()); }
  function pose(f, clip, t){
    return f.play(clip).then(function(){
      var a = f.action; if(!a) return;
      a.time = Math.max(0, (t || 0) - 1);
      for(var k = 0; k < 30; k++) f.update(1 / 30 / f.cadence);
      a.time = t || 0; f.update(0);
    });
  }
  function baseSkin(fig){
    return Object.keys(fig.live).map(function(k){ return fig.live[k]; }).filter(function(m){
      return m.visible && m.userData.part.role === 'base' && m.userData.srcMaterial === fig.kit.base_material; })[0];
  }
  /* the base skin's lowest and highest points in the world (metres) */
  function extent(fig){
    var m = baseSkin(fig), lo = Infinity, hi = -Infinity; if(!m) return null;
    fig.group.updateMatrixWorld(true); m.skeleton.update();
    var P = m.geometry.attributes.position, v = V();
    for(var i = 0; i < P.count; i++){ v.fromBufferAttribute(P, i); m.boneTransform(i, v); v.applyMatrix4(m.matrixWorld); lo = Math.min(lo, v.y); hi = Math.max(hi, v.y); }
    return { feet:Math.round(lo * 1000) / 1000, top:Math.round(hi * 1000) / 1000 };
  }

  var renderer = new THREE.WebGLRenderer({ antialias:true, preserveDrawingBuffer:true });
  renderer.setPixelRatio(1); renderer.setSize(innerWidth, innerHeight); renderer.outputEncoding = THREE.sRGBEncoding;
  renderer.shadowMap.enabled = true;
  document.body.insertBefore(renderer.domElement, document.body.firstChild);
  var scene = new THREE.Scene(); scene.background = new THREE.Color(0xd9d4c8);
  var camera = new THREE.PerspectiveCamera(22, innerWidth / innerHeight, 0.05, 100);
  scene.add(new THREE.HemisphereLight(0xfff4e0, 0x3a4a3c, 0.6));
  var key = new THREE.DirectionalLight(0xffe2b8, 0.85); key.position.set(2.5, 5, 4); key.castShadow = true;
  key.shadow.mapSize.set(2048, 2048); key.shadow.camera.left = key.shadow.camera.bottom = -8; key.shadow.camera.right = key.shadow.camera.top = 8;
  scene.add(key);
  var rim = new THREE.DirectionalLight(0x9fc3ff, 0.4); rim.position.set(-3, 3, -4); scene.add(rim);
  var floor = new THREE.Mesh(new THREE.PlaneGeometry(40, 12), new THREE.MeshLambertMaterial({ color:0xbdb5a4 }));
  floor.rotation.x = -Math.PI / 2; floor.receiveShadow = true; scene.add(floor);
  var grid = new THREE.GridHelper(40, 40, 0x8a8170, 0xa29a88); grid.position.y = 0.001; scene.add(grid);
  [0.5, 1.0, 1.5].forEach(function(h){ var r = new THREE.Mesh(new THREE.BoxGeometry(0.04, 0.005, 0.04), new THREE.MeshBasicMaterial({ color:0x333333 })); r.position.set(-0.75, h, 0); r.name = 'rod'; scene.add(r); });

  function load(key){
    var raw = key.slice(-6) === '.morph';
    return fetch('pieces/' + (raw ? key.slice(0, -6) + '.morph.bin' : key + '.glb')).then(function(r){
      if(!r.ok) throw new Error(key + ': ' + r.status); return r.arrayBuffer(); }).then(function(buf){
      if(raw) return buf;
      return new Promise(function(ok, no){ new THREE.GLTFLoader().parse(buf, '', ok, no); });
    });
  }
  var cache = {};
  function loadC(key){ return cache[key] || (cache[key] = load(key)); }
  loadC.raw = function(key){ return loadC(key); };
  KCharFigure.posture = D.posture.bodies || {}; KCharFigure.postureClips = D.posture.clips || {};
  KCharFigure.postureFrame = D.posture.frame || 'figure'; KCharFigure.postureClipFrames = D.posture.clipFrames || {};
  KCharFigure.clipData = {}; (D.clips.clips || []).forEach(function(c){ KCharFigure.clipData[c.key] = c; });
  KCharFigure.faces = D.clips.faces || {}; KCharFigure.look = D.clips.look || null;

  function record(body, age){
    var kit = D.bodies[body].kit, o = D.outfit[body.replace('mpfb_', '')];
    var r = age == null ? KCHAR.blank(kit) : KCHAR.child(11, kit, null, age);
    r.armour = { torso:o.torso, legs:o.legs, feet:o.feet, head:null, back:null, implant:null, gloves:null };
    r.hair = o.hair; r.morph = {}; r.ancestry = null;
    r.skin = '#c99a7a'; r.hair_color = '#4a3324'; r.eye_color = '#5a4632';
    return r;
  }
  var CAST = [];
  ['mpfb_male', 'mpfb_female'].forEach(function(body){ [null, 12, 8, 4].forEach(function(a){ CAST.push({ body:body, age:a, label:a == null ? 'grown' : a + ' years' }); }); });
  var figs = CAST.map(function(c){
    var f = new KCharFigure(D.bodies[c.body], D.sliders, loadC); f.c = c;
    f.group.traverse(function(o){ o.castShadow = true; });
    scene.add(f.group); return f;
  });
  Promise.all(figs.map(function(f){ return f.apply(record(f.c.body, f.c.age)); })).then(function(){
    window.KIDS_READY = true;
  }).catch(function(e){ window.KIDS_ERROR = String(e && e.stack || e); });

  window.KIDS_FIGS = figs;
  function shown(s){ return figs.filter(function(f){ return s.body === 'both' || f.c.body === s.body; }); }
  window.KIDS_SHOW = function(s){
    var sh = shown(s), x = 0, gap = s.gap == null ? 0.9 : s.gap;
    figs.forEach(function(f){ f.group.visible = sh.indexOf(f) >= 0; });
    sh.forEach(function(f, i){
      if(i) x += gap * (f.c.body !== sh[i - 1].c.body ? 1.6 : 1);
      f.group.position.set(x, 0, 0); f.group.rotation.y = s.yaw || 0;
    });
    var mid = x / 2; sh.forEach(function(f){ f.group.position.x -= mid; });
    var out = {};
    return seq(sh, function(f){ return pose(f, s.clip, s.t).then(function(){
      var e = extent(f); out[f.c.body + ' ' + f.c.label] = { feet:e.feet, top:e.top, scale:+f.scale.toFixed(3), hips:+f.hipsScale.toFixed(3), head:+f.headScale.toFixed(3) };
    }); }).then(function(){
      scene.children.forEach(function(o){ if(o.name === 'rod') o.position.x = -mid - gap * 0.8; });
      var w = x + 2.2, h = s.height == null ? 2.1 : s.height;
      var dist = Math.max(w / 2 / Math.tan(THREE.MathUtils.degToRad(11)) / camera.aspect, h / 2 / Math.tan(THREE.MathUtils.degToRad(11)));
      var pitch = s.pitch == null ? 0.06 : s.pitch;
      camera.position.set(0, h / 2 + Math.sin(pitch) * dist, Math.cos(pitch) * dist); camera.lookAt(0, h / 2 - 0.05, 0);
      renderer.render(scene, camera);
      $lab.innerHTML = '';
      var title = document.createElement('div'); title.className = 'l'; title.style.left = '50%'; title.style.top = '8px';
      title.style.font = 'bold 15px sans-serif'; title.textContent = s.title || ''; $lab.appendChild(title);
      sh.forEach(function(f){
        var p = V().setFromMatrixPosition(f.group.matrixWorld); p.y = -0.02; p.project(camera);
        var d = document.createElement('div'); d.className = 'l';
        d.style.left = ((p.x + 1) / 2 * innerWidth) + 'px'; d.style.top = ((1 - p.y) / 2 * innerHeight + 4) + 'px';
        d.textContent = f.c.label; $lab.appendChild(d);
      });
      return out;
    });
  };
  /* the feet over a clip's whole length: per figure the lowest skin point's range (n samples) */
  window.KIDS_FEET = function(s){
    var out = {};
    return seq(shown(s), function(f){
      var lo = Infinity, hi = -Infinity, ts = [], dur = 0;
      return f.play(s.clip).then(function(){
        dur = f.action ? f.action.getClip().duration : 0;
        for(var i = 0; i < (s.n ?? 12); i++) ts.push(dur * i / (s.n ?? 12));
        return seq(ts, function(t){ return pose(f, s.clip, t).then(function(){ var e = extent(f); lo = Math.min(lo, e.feet); hi = Math.max(hi, e.feet); }); });
      }).then(function(){ out[f.c.body + ' ' + f.c.label] = { feet_min:+lo.toFixed(3), feet_max:+hi.toFixed(3), clip_s:+dur.toFixed(2) }; });
    }).then(function(){ return out; });
  };
})();
