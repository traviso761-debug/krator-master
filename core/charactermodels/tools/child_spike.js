/* The child-bodies spike's page (tools/child_spike.py page; CHILDREN.md). Not a kit fragment: evidence only.
   Per body, a row: the adult, then per age (12, 8, 4) approach A (the adult made small, its head, legs, arms and
   shoulders rescaled at run time) and approach B (MPFB2's own age: the kit's targets child:<age>, packed by
   child_spike.py, blended by age). Each is dressed alike (SPIKE.outfit) and plays the same clip at the same time.
   window.SPIKE_MEASURE() -> proportions as drawn; window.SPIKE_SHOW({clip, t, body, yaw, ...}) poses and frames. */
(function(){
  var D = SPIKE, $lab = document.getElementById('lab');
  var V = function(){ return new THREE.Vector3(); };

  /* ---- approach B: the child targets weighed by age (piecewise linear between the knots, the adult at 25) ---- */
  function childWeights(kit, age){
    var K = (kit.morph.child || []).concat([[25, -1]]), out = [];
    if(age == null || age >= 25 || !K.length) return out;
    if(age <= K[0][0]) return [[K[0][1], 1]];
    for(var i = 0; i + 1 < K.length; i++){
      var a = K[i], b = K[i + 1];
      if(age >= a[0] && age <= b[0]){
        var f = (age - a[0]) / (b[0] - a[0]);
        out.push([a[1], 1 - f]);
        if(b[1] >= 0) out.push([b[1], f]);
        return out;
      }
    }
    return out;
  }
  var mw0 = KCHAR.morphWeights;
  KCHAR.morphWeights = function(rec, kit){
    var w = mw0(rec, kit);
    childWeights(kit, rec.child_age).forEach(function(p){ w[p[0]] += p[1]; });
    return w;
  };

  /* ---- approach A: the adult rescaled at run time ----
     P: { head, leg, arm, shoulder } factors on top of the figure's uniform scale. Each joint of a part's subtree has its
     skin scaled about itself, in its own frame (boneInverses[i] = S(f) * IBM[i], as the kit's first rig did its
     sliders), and its children's offsets by the same factor; the hips are lowered so the feet stand on the floor, and
     a clip's hips motion is scaled by the legs (fig.hipsScale, fig.hipsDrop: hooks patched into the page's figure). */
  function subtree(fig, name){
    var out = [], root = fig.bones.filter(function(b){ return b.name === name; })[0];
    if(root) root.traverse(function(o){ if(o.isBone) out.push(o); });
    return out;
  }
  // a clip at time t, its fades settled (the bind pose when clip is null)
  function pose(f, clip, t){
    return f.play(clip).then(function(){
      var a = f.action; if(!a) return;
      a.time = Math.max(0, (t || 0) - 1);
      for(var k = 0; k < 30; k++) f.update(1 / 30 / (f.cadence == null ? 1 : f.cadence));
      a.time = t || 0; f.update(0);
    });
  }
  function scaleHead(fig, P){
    var f = new Map();
    function part(names, k){ names.forEach(function(n){ subtree(fig, n).forEach(function(b){ f.set(b, k); }); }); }
    part(['LeftUpLeg', 'RightUpLeg'], P.leg);
    part(['LeftArm', 'RightArm'], P.arm);
    part(['Head'], P.head);
    ['LeftShoulder', 'RightShoulder'].forEach(function(n){ var b = subtree(fig, n)[0]; if(b) f.set(b, P.shoulder); });
    f.forEach(function(k, b){ b.children.forEach(function(c){ if(c.isBone) c.position.multiplyScalar(k); }); });
    // the shoulder's child (the arm) moved by the shoulder's factor; its own subtree factor is the arm's
    Object.keys(fig.live).forEach(function(id){
      var m = fig.live[id], sk = m.skeleton;
      sk.bones.forEach(function(b, i){
        var k = f.get(b); if(k == null || k === 1) return;
        sk.boneInverses[i].premultiply(new THREE.Matrix4().makeScale(k, k, k));
      });
    });
    fig.hipsScale = P.leg;
    fig.hipsDrop = 0;
    // the feet back on the floor: the idle's lowest skin point at its start
    return pose(fig, 'idle', 0).then(function(){ fig.hipsDrop = lowestSkin(fig) / fig.inner.scale.y; });
  }

  /* skinned points of the base skin (the kit's base material), in the figure's group frame */
  function baseSkin(fig){
    return Object.keys(fig.live).map(function(k){ return fig.live[k]; }).filter(function(m){
      return m.visible && m.userData.part.role === 'base' && m.userData.srcMaterial === fig.kit.base_material; })[0];
  }
  function skinPoints(fig, filter){
    var m = baseSkin(fig); if(!m) return [];
    fig.group.updateMatrixWorld(true); m.skeleton.update();
    var inv = new THREE.Matrix4().copy(fig.group.matrixWorld).invert(), M = new THREE.Matrix4().multiplyMatrices(inv, m.matrixWorld);
    var P = m.geometry.attributes.position, vid = m.geometry.attributes._vidx || m.geometry.attributes._VIDX, out = [];
    for(var i = 0; i < P.count; i++){
      var id = vid ? Math.round(vid.getX(i)) : i;
      if(filter && !filter(id)) continue;
      var v = V().fromBufferAttribute(P, i); m.boneTransform(i, v); v.applyMatrix4(M); v.id = id; out.push(v);
    }
    return out;
  }
  function lowestSkin(fig){ return skinPoints(fig).reduce(function(y, v){ return Math.min(y, v.y); }, Infinity); }
  function jointAt(fig, n){
    var b = fig.bones.filter(function(x){ return x.name === n; })[0]; fig.group.updateMatrixWorld(true);
    var inv = new THREE.Matrix4().copy(fig.group.matrixWorld).invert();
    return b.getWorldPosition(V()).applyMatrix4(inv).multiplyScalar(fig.group.scale.x);
  }
  // proportions as drawn (the bind pose), in metres: what CHILDREN.md compares
  function measure(fig){ return pose(fig, 'idle', 0).then(function(){ return measureNow(fig); }); }
  function measureNow(fig){
    var pts = skinPoints(fig), s = fig.group.scale.x, top = -Infinity, low = Infinity, chin = null;
    pts.forEach(function(v){ top = Math.max(top, v.y); low = Math.min(low, v.y); if(v.id === 732) chin = v.y; });
    var d = function(a, b){ return jointAt(fig, a).distanceTo(jointAt(fig, b)); };
    return { stature:(top - low) * s, head:(top - chin) * s, heads_tall:(top - low) / (top - chin), feet:low * s,
             hip_height:jointAt(fig, 'LeftUpLeg').y - low * s, thigh:d('LeftUpLeg', 'LeftLeg'), shin:d('LeftLeg', 'LeftFoot'),
             upper_arm:d('LeftArm', 'LeftForeArm'), forearm:d('LeftForeArm', 'LeftHand'), shoulders:d('LeftArm', 'RightArm') };
  }

  /* ---- approach A's table: shares of the adult it is made from, from rough anthropometric medians (WHO stature:
     boys 103, 128, 149 cm of an adult 176; girls 102, 128, 151 of 163. Head height crown to chin about 18, 20, 21.5 cm
     of an adult's 23; the hip joint's height and the shoulder span as shares of stature, over the adult's share).
     Approximate by design: the owner's idea taken at face value, with numbers a person would look up ---- */
  var TABLE = { 4:{ stature:{ mpfb_male:0.585, mpfb_female:0.626 }, head:0.78, hip:0.90, shoulder:0.96 },
                8:{ stature:{ mpfb_male:0.727, mpfb_female:0.785 }, head:0.86, hip:0.945, shoulder:0.96 },
                12:{ stature:{ mpfb_male:0.847, mpfb_female:0.926 }, head:0.92, hip:0.975, shoulder:0.97 } };

  /* ---- the stage ---- */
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
  // a 1 m and 1.5 m height rod beside each row
  [0.5, 1.0, 1.5].forEach(function(h){ var r = new THREE.Mesh(new THREE.BoxGeometry(0.04, 0.005, 0.04), new THREE.MeshBasicMaterial({ color:0x333333 })); r.position.set(-0.75, h, 0); r.name = 'rod'; scene.add(r); });

  function load(key){
    var raw = key.slice(-6) === '.morph';
    return fetch('pieces/' + (raw ? key.slice(0, -6) + '.morph.bin' : key + '.glb')).then(function(r){
      if(!r.ok) throw new Error(key + ': ' + r.status); return r.arrayBuffer(); }).then(function(buf){
      if(raw) return buf;
      return new Promise(function(ok, no){ new THREE.GLTFLoader().parse(buf, '', ok, no); });
    });
  }
  load.raw = function(key){ return load(key); };
  var cache = {};
  function loadC(key){ return cache[key] || (cache[key] = load(key)); }
  loadC.raw = function(key){ return loadC(key); };

  var OPT = window.SPIKE_OPTS || {};
  if(OPT.noPosture) D.posture = {};
  KCharFigure.posture = D.posture.bodies || {}; KCharFigure.postureClips = D.posture.clips || {};
  KCharFigure.postureFrame = D.posture.frame || 'figure'; KCharFigure.postureClipFrames = D.posture.clipFrames || {};
  KCharFigure.clipData = {}; (D.clips.clips || []).forEach(function(c){ KCharFigure.clipData[c.key] = c; });
  KCharFigure.faces = D.clips.faces || {}; KCharFigure.look = D.clips.look || null;

  function record(body, age){
    var kit = D.bodies[body].kit, r = KCHAR.blank(kit), o = D.outfit[body.replace('mpfb_', '')];
    r.armour.torso = OPT.bareTop ? null : o.torso; r.armour.legs = o.legs; r.armour.feet = o.feet; r.hair = o.hair;
    r.skin = '#c99a7a'; r.hair_color = '#4a3324'; r.eye_color = '#5a4632';
    if(age != null) r.child_age = age;
    return r;
  }
  var CAST = [];
  ['mpfb_male', 'mpfb_female'].forEach(function(body){
    CAST.push({ body:body, kind:'adult', label:'Adult' });
    [12, 8, 4].forEach(function(a){
      CAST.push({ body:body, kind:'A', age:a, label:a + ' A: scale+head' });
      CAST.push({ body:body, kind:'B', age:a, label:a + ' B: MPFB age' });
    });
  });
  var figs = CAST.map(function(c){
    var f = new KCharFigure(D.bodies[c.body], D.sliders, loadC); f.c = c;
    f.group.traverse(function(o){ o.castShadow = true; });
    scene.add(f.group); return f;
  });
  var adultM = {};
  function setupA(f){
    var c = f.c, T = TABLE[c.age], m0 = adultM[c.body];
    var stat = T.stature[c.body] * m0.stature, s = T.stature[c.body];
    var P = { head:T.head / s, leg:T.hip, shoulder:T.shoulder };
    P.arm = (1 + P.leg) / 2;
    f.group.scale.setScalar(1);
    return scaleHead(f, P).then(function(){ return measure(f); }).then(function(m){
      f.group.scale.setScalar(stat / m.stature);
      f.paramsA = { uniform:stat / m.stature, head:P.head, leg:P.leg, arm:P.arm, shoulder:P.shoulder };
      f.headScale = P.head;
    });
  }
  function seq(list, fn){ return list.reduce(function(p, x){ return p.then(function(){ return fn(x); }); }, Promise.resolve()); }
  var ready = Promise.all(figs.map(function(f){ return f.apply(record(f.c.body, f.c.kind === 'B' ? f.c.age : null)); })).then(function(){
    return seq(figs.filter(function(f){ return f.c.kind === 'adult'; }), function(f){ return measure(f).then(function(m){ adultM[f.c.body] = m; }); });
  }).then(function(){
    return seq(figs.filter(function(f){ return f.c.kind === 'A'; }), setupA);
  }).then(function(){
    // the clip's hips motion by the legs: the child's hip height over the adult's
    return seq(figs.filter(function(f){ return f.c.kind === 'B'; }), function(f){ return measure(f).then(function(m){
      var a = adultM[f.c.body];
      f.hipsScale = m.hip_height / a.hip_height; f.headScale = m.head / a.head;
    }); });
  }).then(function(){
    // the mouth (a ball, teeth and tongue behind the lips, metres in the head's frame) to the head's size
    figs.forEach(function(f){ var m = f.headBone.getObjectByName('mouth'); if(m && f.headScale) m.scale.setScalar(f.headScale); });
    if(OPT.noHipsScale) figs.forEach(function(f){ f.hipsScale = 1; });
    window.SPIKE_READY = true;
  }).catch(function(e){ window.SPIKE_ERROR = String(e && e.stack || e); });

  window.SPIKE_FIGS = figs;
  window.SPIKE_MEASURE = function(){
    var out = {};
    return seq(figs, function(f){ return measure(f).then(function(m){
      m.hipsScale = f.hipsScale == null ? 1 : f.hipsScale; m.headScale = f.headScale == null ? 1 : f.headScale; if(f.paramsA) m.paramsA = f.paramsA;
      Object.keys(m).forEach(function(k){ if(typeof m[k] === 'number') m[k] = Math.round(m[k] * 1000) / 1000; });
      out[f.c.body + ' ' + f.c.label] = m;
    }); }).then(function(){ return out; });
  };

  /* s: { clip, t, body: 'mpfb_male'|'mpfb_female'|'both', yaw, gap, kinds: ['adult','A','B'], ages: [..], close: age } */
  window.SPIKE_SHOW = function(s){
    var shown = figs.filter(function(f){
      return (s.body === 'both' || f.c.body === s.body) && (!s.kinds || s.kinds.indexOf(f.c.kind) >= 0) && (f.c.kind === 'adult' || !s.ages || s.ages.indexOf(f.c.age) >= 0); });
    figs.forEach(function(f){ f.group.visible = shown.indexOf(f) >= 0; });
    var x = 0, gap = s.gap == null ? 0.95 : s.gap, rows = {};
    shown.forEach(function(f, i){
      if(i) x += gap * (f.c.body !== shown[i - 1].c.body ? 1.6 : 1);
      f.group.position.set(x, 0, 0); f.group.rotation.y = s.yaw || 0;
    });
    return seq(shown, function(f){ return pose(f, s.clip, s.t); }).then(function(){ frameShot(s, shown, x, gap); return true; });
  };
  function frameShot(s, shown, x, gap){
    var mid = x / 2; shown.forEach(function(f){ f.group.position.x -= mid; });
    scene.children.forEach(function(o){ if(o.name === 'rod') o.position.x = -mid - gap * 0.8; });
    var w = x + 2.2, h = s.height == null ? 2.1 : s.height, dist = Math.max(w / 2 / Math.tan(THREE.MathUtils.degToRad(11)) / camera.aspect, h / 2 / Math.tan(THREE.MathUtils.degToRad(11)));
    var pitch = s.pitch == null ? 0.06 : s.pitch;
    camera.position.set(0, h / 2 + Math.sin(pitch) * dist, Math.cos(pitch) * dist); camera.lookAt(0, h / 2 - 0.05, 0);
    renderer.render(scene, camera);
    // labels under each figure
    $lab.innerHTML = '';
    var title = document.createElement('div'); title.className = 'l'; title.style.left = '50%'; title.style.top = '8px';
    title.style.font = 'bold 15px sans-serif'; title.textContent = s.title || ''; $lab.appendChild(title);
    shown.forEach(function(f){
      var p = V().setFromMatrixPosition(f.group.matrixWorld); p.y = -0.02; p.project(camera);
      var d = document.createElement('div'); d.className = 'l';
      d.style.left = ((p.x + 1) / 2 * innerWidth) + 'px'; d.style.top = ((1 - p.y) / 2 * innerHeight + 4) + 'px';
      d.textContent = f.c.label; $lab.appendChild(d);
    });
  }
})();
