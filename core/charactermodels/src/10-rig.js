/* ==== KCHAR: the character record and its pose. [G data]: no THREE, no DOM. Godot twin: godot/krator/character/kchar.gd ====
   A character is a record (the kit is data/<body>/kit.json, made by tools/make_kit.py):
     { body:'male',                                        which kit
       head:'styv', hair:'hair_m_long', beard:null,        a head; hair and a beard only on a bald or base head
       armour: { torso:'bronze', legs:null, feet:'bone' }, an outfit id per armour slot, or none: the base body shows
       sliders: { height:0.3, jaw:-0.5, ... },             -1..1, missing = 0 (data/sliders.json)
       dye: { torso:'#a04030', hair:'#c08040' } }          optional colour multiplied into an armour slot or the hair
   KCHAR.pose(skel, sliders, values, faceRest) turns the slider values into what the renderer sets on the shared skeleton:
     t[i]     the joint's rest offset from its parent (parent frame), replacing the bind one
     s[i]     the joint's skin scale (its own frame): the renderer folds it into that joint's inverse bind matrix, so it
              scales only the vertices the joint carries and is not passed down the hierarchy (no shear)
     root     a uniform scale for the whole figure
     lift     metres to raise the hips so the feet stay on the ground when the legs change length
   faceRest: { face_nose:[x,y,z], ... } the equipped head piece's face joints (outfits.json face, in mesh space); they are
   turned into offsets from Head here, since each head was made with its own face.
   KCHAR.parts(record, kit) the meshes to draw: the base body's regions, the head, hair and beard, the armour.
   KCHAR.hidden(record, kit) per base region, which triangles the worn armour covers (the renderer leaves them out).
   KCHAR.hiddenParts(record, kit) the base's small parts drawn over the skin (the nipples: 'Human.nipple') that a worn
   item covers whole (kit item hide_parts), as { material name: true }: the renderer leaves them out too.
   KCHAR.replacesHead(record, kit) a worn mod puts an animal head in place of the human one (kit item replaces_head:
   tools/mods.py lizard_head): no hair, beard or headgear is drawn, and the mod's hide and hide_parts leave out the head.
   KCHAR.replacesBody(record, kit) a worn mod is a machine frame in place of the whole body (kit item replaces_body:
   tools/robot.py): nothing is worn over it, and its hide and hide_parts leave out all of the base.
   KCHAR.random(seed, sliders, kit) a record drawn from KRAND (core/rand).
*/
var KCHAR = (function(){
  function qmul(a, b){ return [a[3]*b[0]+a[0]*b[3]+a[1]*b[2]-a[2]*b[1], a[3]*b[1]-a[0]*b[2]+a[1]*b[3]+a[2]*b[0],
                               a[3]*b[2]+a[0]*b[1]-a[1]*b[0]+a[2]*b[3], a[3]*b[3]-a[0]*b[0]-a[1]*b[1]-a[2]*b[2]]; }
  function qrot(q, v){ var x=q[0], y=q[1], z=q[2], w=q[3];
    var ix = w*v[0]+y*v[2]-z*v[1], iy = w*v[1]+z*v[0]-x*v[2], iz = w*v[2]+x*v[1]-y*v[0], iw = -x*v[0]-y*v[1]-z*v[2];
    return [ix*w+iw*-x+iy*-z-iz*-y, iy*w+iw*-y+iz*-x-ix*-z, iz*w+iw*-z+ix*-y-iy*-x]; }
  function qinv(q){ return [-q[0], -q[1], -q[2], q[3]]; }

  /* world (bind) rotation and position of every joint, from local offsets t and the bind rotations */
  function fk(skel, t){
    var J = skel.joints, R = [], P = [];
    for(var i=0;i<J.length;i++){
      var p = J[i].parent;
      if(p < 0){ R[i] = J[i].r.slice(); P[i] = t[i].slice(); continue; }
      var o = qrot(R[p], t[i]);
      R[i] = qmul(R[p], J[i].r); P[i] = [P[p][0]+o[0], P[p][1]+o[1], P[p][2]+o[2]];
    }
    return { R:R, P:P };
  }

  function index(skel){
    if(!skel._ix){ skel._ix = {}; skel.joints.forEach(function(j, i){ skel._ix[j.name] = i; }); }
    return skel._ix;
  }

  function faceOffsets(skel, faceRest){
    /* faceRest is in mesh space; the face joints hang from Head with Head's rotation, so offset = inv(R_head) (p - P_head) */
    var ix = index(skel), t = skel.joints.map(function(j){ return j.t.slice(); });
    if(!faceRest) return t;
    var w = fk(skel, t), h = ix.Head, qi = qinv(w.R[h]);
    Object.keys(faceRest).forEach(function(n){
      if(ix[n] === undefined) return;
      var p = faceRest[n], d = [p[0]-w.P[h][0], p[1]-w.P[h][1], p[2]-w.P[h][2]];
      t[ix[n]] = qrot(qi, d);
    });
    return t;
  }

  function pose(skel, sliders, values, faceRest){
    var J = skel.joints, ix = index(skel), n = J.length;
    var bind = faceOffsets(skel, faceRest), t = bind.map(function(v){ return v.slice(); });
    var s = J.map(function(){ return [1, 1, 1]; }), root = 1, kids = J.map(function(){ return []; });
    J.forEach(function(j, i){ if(j.parent >= 0) kids[j.parent].push(i); });
    function sub(i, out){ out.push(i); kids[i].forEach(function(c){ sub(c, out); }); return out; }
    values = values || {};
    sliders.sliders.forEach(function(sl){
      var v = +values[sl.id] || 0;
      if(!v) return;
      v = Math.max(-1, Math.min(1, v));
      sl.ops.forEach(function(op){
        if(op.op === 'root'){ root *= Math.pow(op.f, v); return; }
        (op.joints || []).forEach(function(name){
          var i = ix[name]; if(i === undefined) return;
          var k, a;
          if(op.op === 'scale'){ for(a=0;a<3;a++) s[i][a] *= Math.pow(op.s[a], v); }
          else if(op.op === 'girth'){ k = Math.pow(op.f, v); s[i][0] *= k; s[i][2] *= k; }
          else if(op.op === 'len'){ k = Math.pow(op.f, v); s[i][1] *= k;
            kids[i].forEach(function(c){ for(a=0;a<3;a++) t[c][a] *= k; }); }
          else if(op.op === 'grow'){ k = Math.pow(op.f, v);
            sub(i, []).forEach(function(c){ for(a=0;a<3;a++) s[c][a] *= k; if(c !== i) for(a=0;a<3;a++) t[c][a] *= k; }); }
          else if(op.op === 'move'){ for(a=0;a<3;a++) t[i][a] += v * op.d[a]; }
        });
      });
    });
    /* feet on the ground: the mean foot height in the bind pose minus the same with the new offsets */
    var feet = ['LeftFoot', 'RightFoot'].map(function(nm){ return ix[nm]; }).filter(function(i){ return i !== undefined; });
    var lift = 0;
    if(feet.length){
      var a0 = fk(skel, bind).P, a1 = fk(skel, t).P;
      feet.forEach(function(i){ lift += (a0[i][1] - a1[i][1]) / feet.length; });
    }
    return { t:t, s:s, root:root, lift:lift, n:n };
  }

  /* ---- the kit (data/<body>/kit.json): what to draw for a record, and what of the base body to leave out ---- */
  function key(glb){ return glb.replace(/^pieces\//, '').replace(/\.glb$/, ''); }
  function byId(list, id){ for(var i=0;i<list.length;i++) if(list[i].id === id) return list[i]; return null; }
  function headOf(rec, kit){
    if(kit.style === 'mpfb') return { id:'base', name:'Base', style:'base', face:null };   // the head is the base's
    return byId(kit.heads, rec.head) || byId(kit.heads, kit.base);
  }
  var MPFB_SLOTS = ['feet', 'legs', 'torso', 'hair', 'beard', 'head', 'back', 'implant', 'gloves'];   // head/back/implant/gloves last: older strangers draw the same
  function mpfbItem(rec, kit, slot){
    var id = (slot === 'hair' || slot === 'beard') ? rec[slot] : (rec.armour || {})[slot];
    var it = id && byId(kit.items, id);
    return it && it.slot === slot && fits(it, rec, kit) ? it : null;
  }
  /* body mods (tools/mods.py, kit items in slot 'mods'): record.mods lists the ids worn. One of a group at a time
     (one pair of arms); a mod that grants arms 4 gives the body four (the second pair's joints are on every skeleton) */
  function modsOf(rec, kit){
    var seen = {};
    return (rec.mods || []).map(function(id){ return byId(kit.items || [], id); }).filter(function(it){
      if(!it || it.slot !== 'mods' || seen[it.group]) return false;
      seen[it.group] = 1; return true;
    });
  }
  function replacesHead(rec, kit){
    return modsOf(rec, kit).some(function(m){ return !!m.replaces_head; });
  }
  function replacesFeet(rec, kit){
    return modsOf(rec, kit).some(function(m){ return !!m.replaces_feet; });
  }
  /* a machine frame in place of the whole body (kit item replaces_body: tools/robot.py, Hub 01's worker robot): its
     hide and hide_parts leave out all the skin, face and eyes, and it wears nothing (fits refuses every item) */
  function replacesBody(rec, kit){
    return modsOf(rec, kit).some(function(m){ return !!m.replaces_body; });
  }
  function arms(rec, kit){
    return modsOf(rec, kit).some(function(m){ return m.grants && m.grants.arms >= 4; }) ? 4 : 2;
  }
  /* a torso item is made for two arms or four (kit item arms, 2 by default); digitigrade and non-digitigrade characters
     cannot equip each others' boots/footwear (slot 'feet', kit item digitigrade vs replacesFeet); a digitigrade leg mod
     also leaves off fitted ankle-length human trousers while keeping kilts, skirts and loincloths */
  function fits(it, rec, kit){
    if(it.slot !== 'mods' && replacesBody(rec, kit)) return false;
    // a child (rec.age under ADULT, on a body with child targets) wears the children's wardrobe alone (kit item child)
    if(!it.child && youth(rec, kit)) return false;
    if(it.slot === 'torso') return (it.arms == null ? 2 : it.arms) === arms(rec, kit);
    if(it.slot === 'feet') return !!it.digitigrade === replacesFeet(rec, kit);
    if(it.slot === 'legs' && replacesFeet(rec, kit)){
      return !!(it.loose || it.digitigrade || (it.hides != null && it.hides < 900));
    }
    return true;
  }
  function takesHair(head){ return !!head && (head.style === 'bald' || head.style === 'base'); }
  function hairFor(kit, id, head, kind){
    for(var i=0;i<kit.hair.length;i++){ var h = kit.hair[i]; if(h.id === id && h.head === head && h.kind === kind) return h; }
    return null;
  }

  /* every mesh to draw: { key, mesh, role, slot } (key = the GLB's path under pieces/, without .glb) */
  function parts(rec, kit){
    var out = [], head = headOf(rec, kit);
    if(kit.style === 'mpfb'){
      /* a MakeHuman body: the base (skin, brows, lashes, nails), then each item; mesh '*' is every mesh in the GLB */
      out.push({ key:key(kit.base_glb), mesh:'*', role:'base', slot:'base' });
      // headgear that covers the hair (kit item covers_hair: a head wrap) leaves the hair out
      var hat = mpfbItem(rec, kit, 'head');
      // a four-armed top's lower sleeves are a piece of their own (kit item sleeves2), left off a cybernetic pair
      // (a mod with bare: tools/mods.py split_lower)
      var bare = modsOf(rec, kit).some(function(m){ return m.bare; });
      // an animal head in place of the human one (a mod with replaces_head: tools/mods.py lizard_head) wears no hair,
      // beard or headgear: they are fitted to the human head it hides
      var beast = replacesHead(rec, kit);
      MPFB_SLOTS.forEach(function(slot){
        var it = beast && (slot === 'hair' || slot === 'beard' || slot === 'implant') ? null : mpfbItem(rec, kit, slot);
        if(beast && slot === 'head' && it && !it.fits_beast) it = null;
        if(it && !(slot === 'hair' && hat && hat.covers_hair)) out.push({ key:key(it.glb), mesh:'*', role:(slot === 'hair' || slot === 'beard') ? slot : 'armour', slot:slot });
        if(it && it.sleeves2 && !bare) out.push({ key:key(it.sleeves2), mesh:'*', role:'armour', slot:slot });
      });
      modsOf(rec, kit).forEach(function(m){ out.push({ key:key(m.glb), mesh:'*', role:'mod', slot:'mods' }); });
      return out;
    }
    kit.regions.forEach(function(r){ out.push({ key:key('pieces/' + kit.body + '/base.glb'), mesh:'base_' + r, role:'base', slot:r }); });
    out.push({ key:key(head.glb), mesh:'head', role:'head', slot:'head' });
    if(takesHair(head)){
      ['hair', 'beard'].forEach(function(kind){
        var h = rec[kind] && hairFor(kit, rec[kind], head.id, kind);
        if(h) out.push({ key:key(h.glb), mesh:kind, role:kind, slot:kind });
      });
    }
    var arm = rec.armour || {};
    ['feet', 'legs', 'torso'].forEach(function(slot){
      var a = arm[slot] && byId(kit.armour, arm[slot]);
      if(a && a.slots[slot]) out.push({ key:key(a.glb), mesh:slot, role:'armour', slot:slot });
    });
    return out;
  }

  /* a base64 bitset (make_kit.bits) as an array of 0/1 per triangle */
  function unbits(b64, n){
    var bin = atob(b64), out = new Uint8Array(n);
    for(var i=0;i<n;i++) out[i] = (bin.charCodeAt(i >> 3) >> (i & 7)) & 1;
    return out;
  }

  /* per base region, 1 for each triangle some worn armour covers */
  function hidden(rec, kit){
    var out = {}, arm = rec.armour || {};
    if(kit.style === 'mpfb'){
      var o = new Uint8Array(kit.base_tris);
      var beast = replacesHead(rec, kit);
      MPFB_SLOTS.forEach(function(slot){
        var it = beast && (slot === 'hair' || slot === 'beard' || slot === 'implant') ? null : mpfbItem(rec, kit, slot);
        if(beast && slot === 'head' && it && !it.fits_beast) it = null;
        if(!it || !it.hide) return;
        var b = unbits(it.hide, kit.base_tris);
        for(var i=0;i<b.length;i++) o[i] |= b[i];
      });
      // a mod that replaces part of the body (cybernetic arms in place of the arms) hides the skin it replaces
      modsOf(rec, kit).forEach(function(it){
        if(!it.hide) return;
        var b = unbits(it.hide, kit.base_tris);
        for(var i=0;i<b.length;i++) o[i] |= b[i];
      });
      return { base:o };
    }
    kit.regions.forEach(function(r){ out[r] = new Uint8Array(kit.base_tris[r]); });
    Object.keys(arm).forEach(function(slot){
      var a = arm[slot] && byId(kit.armour, arm[slot]), s = a && a.slots[slot];
      if(!s) return;
      Object.keys(s.hide).forEach(function(r){
        var b = unbits(s.hide[r], kit.base_tris[r]), o = out[r];
        for(var i=0;i<b.length;i++) o[i] |= b[i];
      });
    });
    return out;
  }

  /* a part of the base drawn over the skin, not cut from it (the nipples), is never in a hide: an item that hides all the
     skin under it says so (kit item hide_parts, make_mpfb.py parts_under), and the man's nipple no longer shows through
     a T-shirt where the chest bends */
  function hiddenParts(rec, kit){
    var out = {};
    if(kit.style !== 'mpfb') return out;
    var beast = replacesHead(rec, kit);
    MPFB_SLOTS.forEach(function(slot){
      var it = beast && (slot === 'hair' || slot === 'beard' || slot === 'head' || slot === 'implant') ? null : mpfbItem(rec, kit, slot);
      ((it && it.hide_parts) || []).forEach(function(m){ out[m] = true; });
    });
    // and a mod's (an animal head leaves out the lips, ears, brows, lashes and eyes it covers)
    modsOf(rec, kit).forEach(function(it){ (it.hide_parts || []).forEach(function(m){ out[m] = true; }); });
    return out;
  }

  function blank(kit){
    if(kit.style === 'mpfb') return { body:kit.body, hair:null, beard:null, armour:{ torso:null, legs:null, feet:null, head:null, back:null, implant:null, gloves:null }, sliders:{},
                                      morph:{}, ancestry:null, skin:null, hair_color:null, eye_color:null, people:null, dye:{}, facepaint:null, makeup:null };
    return { body:kit.body, head:kit.base, hair:null, beard:null, armour:{ torso:null, legs:null, feet:null },
             sliders:{}, dye:{} };
  }

  function random(seed, sliders, kit, spread){
    var st = KRAND.stream(seed), r = st.next, rec = blank(kit);
    spread = spread === undefined ? 0.6 : spread;
    function pick(list){ return list[Math.floor(r() * list.length)]; }
    if(kit.style === 'mpfb') return stranger(seed, kit, null, spread);
    rec.head = pick(kit.heads).id;
    var hairs = kit.hair.filter(function(h){ return h.head === rec.head && h.kind === 'hair'; });
    var beards = kit.hair.filter(function(h){ return h.head === rec.head && h.kind === 'beard'; });
    rec.hair = hairs.length && r() < 0.85 ? pick(hairs).id : null;
    rec.beard = beards.length && r() < 0.5 ? pick(beards).id : null;
    ['torso', 'legs', 'feet'].forEach(function(slot){
      var have = kit.armour.filter(function(a){ return a.slots[slot]; });
      rec.armour[slot] = have.length && r() < 0.9 ? pick(have).id : null;
    });
    sliders.sliders.forEach(function(sl){ rec.sliders[sl.id] = Math.round((r() * 2 - 1) * spread * 100) / 100; });
    return rec;
  }

  /* ---- a MakeHuman body's morphs (kit.morph, tools/make_mpfb.py) ----
     rec.morph     { <slider id>: -1..1 }: a slider at v < 0 weighs its minus target by -v, at v > 0 its plus target by v
                   (times the slider's reach, when it has one)
     rec.ancestry  { african, asian, caucasian } shares (normalised here): each race target weighs (share - the base's)
     morphWeights(rec, kit) -> one weight per target (kit.morph.targets)
     morphJoints(skel, kit, w) -> { d: per joint, how far its rest moves (model space), t: the new rest offsets }
     The meshes move by the same weights (the figure blends each piece's deltas); the bones keep their bind
     rotations, so a vertex's skinned rest is exactly its morphed position */
  var RACES = ['african', 'asian', 'caucasian'];
  /* ---- children (CHILDREN.md; tools/children.py) ----
     rec.age   years; a record without one is grown. Under ADULT a MakeHuman body takes the child targets: kit.morph.child,
               per age [age, target, head, hips, scale], weighed piecewise between the knots by age (4 and under: the
               first); from the last knot to ADULT it fades out as the age slider's young end (MakeHuman 19.4 years) comes in.
     youth(rec, kit) -> null for a grown record, else { k: per knot its weight, young: the age slider's young end's,
               head, hips, scale }: the head's height, the hip joint's and the stature over the adult's, blended alike.
               The figure scales the whole body by scale, a clip's hips motion by hips, the face's points and mouth by head.
     A child's other sliders are the adult's deltas: the body's damped (cupsize and firmness off until the last knot),
     the face's and the ancestry's by the head's size, the age slider's ignored (rec.age is the age) */
  var ADULT = 19.4;
  function youth(rec, kit){
    var K = kit.morph && kit.morph.child, a = rec ? rec.age : null;
    if(!K || !K.length || a === null || a === undefined || !(+a < ADULT)) return null;
    a = +a;
    var n = K.length, k = K.map(function(){ return 0; }), young = 0, i;
    if(a <= K[0][0]) k[0] = 1;
    else if(a >= K[n - 1][0]){ young = Math.min(1, (a - K[n - 1][0]) / (ADULT - K[n - 1][0])); k[n - 1] = 1 - young; }
    else for(i = 0; i < n - 1; i++){ if(a < K[i + 1][0]){ var f = (a - K[i][0]) / (K[i + 1][0] - K[i][0]); k[i] = 1 - f; k[i + 1] = f; break; } }
    function mix(c){ var s = 0, t = 0; for(var j = 0; j < n; j++){ s += k[j] * K[j][c]; t += k[j]; } return s + (1 - t); }
    return { k:k, young:young, head:mix(2), hips:mix(3), scale:mix(4) };
  }
  function morphWeights(rec, kit){
    var M = kit.morph, w = new Float32Array(M.targets.length), mv = rec.morph || {};
    M.morphs.forEach(function(s){
      var v = (+mv[s.id] || 0) * (s.reach == null ? 1 : s.reach);
      if(v < 0 && s.minus !== undefined) w[s.minus] = -v;
      else if(v > 0 && s.plus !== undefined) w[s.plus] = v;
    });
    var a = rec.ancestry, A = M.ancestry;
    if(a){
      var sum = RACES.reduce(function(x, r){ return x + Math.max(0, +a[r] || 0); }, 0);
      var bsum = A.base[0] + A.base[1] + A.base[2];       // MakeHuman's own shares (0.33 each) need not sum to 1
      if(sum > 0) RACES.forEach(function(r, k){ if(A[r] !== undefined && A[r] !== null) w[A[r]] = Math.max(0, +a[r] || 0) / sum - A.base[k] / bsum; });
    }
    var y = youth(rec, kit);
    if(y){
      M.morphs.forEach(function(s){
        var f = s.id === 'age' ? 0 : s.group === 'Body' ? (s.id === 'cupsize' || s.id === 'firmness' ? y.young : 0.3 + 0.7 * y.young)
              : s.group === 'Face' ? y.head : 1;
        if(s.minus !== undefined) w[s.minus] *= f;
        if(s.plus !== undefined) w[s.plus] *= f;
      });
      RACES.forEach(function(r){ if(A[r] !== undefined && A[r] !== null) w[A[r]] *= y.head; });
      var ageS = M.morphs.filter(function(s){ return s.id === 'age'; })[0];
      if(ageS && ageS.minus !== undefined) w[ageS.minus] = y.young;
      M.child.forEach(function(kn, j){ w[kn[1]] = y.k[j]; });
    }
    return w;
  }
  function morphJoints(skel, kit, w){
    var M = kit.morph, J = skel.joints, d = J.map(function(){ return [0, 0, 0]; });
    Object.keys(M.morph_joints).forEach(function(t){
      var x = w[+t]; if(!x) return;
      M.morph_joints[t].forEach(function(r){ var v = d[r[0]]; v[0] += x * r[1]; v[1] += x * r[2]; v[2] += x * r[3]; });
    });
    M.follow.forEach(function(i){ if(J[i].parent >= 0) d[i] = d[J[i].parent].slice(); });
    var bind = J.map(function(j){ return j.t.slice(); }), R = fk(skel, bind).R;
    var t = J.map(function(j, i){
      var p = j.parent; if(p < 0) return [j.t[0] + d[i][0], j.t[1] + d[i][1], j.t[2] + d[i][2]];
      var o = qrot(qinv(R[p]), [d[i][0] - d[p][0], d[i][1] - d[p][1], d[i][2] - d[p][2]]);
      return [j.t[0] + o[0], j.t[1] + o[1], j.t[2] + o[2]];
    });
    return { d:d, t:t };
  }

  /* ---- peoples (data/peoples.json): the range a culture's strangers are drawn from ----
     people { id, name, ancestry:{ african:[lo,hi], asian:[lo,hi], caucasian:[lo,hi] }, skin:[stops], hair:[colours], eyes:[colours],
              grey: age above which hair greys, beard: odds (male), morph: { <id>:[lo,hi] }, styles: { male:[ids], female:[ids] },
              style_share: the share of strangers whose hair is one of `styles` (0.75; 1: only those) }
     skin is drawn along its stops (sRGB hex, light to dark), hair from its list; every slider not named in morph is
     drawn from -spread..spread (age from its own default range) */
  function hex(c){ return [parseInt(c.slice(1, 3), 16), parseInt(c.slice(3, 5), 16), parseInt(c.slice(5, 7), 16)]; }
  function tohex(v){ return '#' + v.map(function(x){ x = Math.max(0, Math.min(255, Math.round(x))); return (x < 16 ? '0' : '') + x.toString(16); }).join(''); }
  function along(stops, u){
    if(stops.length === 1) return stops[0];
    var f = u * (stops.length - 1), i = Math.min(stops.length - 2, Math.floor(f)), k = f - i, a = hex(stops[i]), b = hex(stops[i + 1]);
    return tohex([0, 1, 2].map(function(c){ return a[c] + (b[c] - a[c]) * k; }));
  }
  function mix(a, b, k){ var x = hex(a), y = hex(b); return tohex([0, 1, 2].map(function(c){ return x[c] + (y[c] - x[c]) * k; })); }
  var AGE = [-0.6, 0.9];
  function stranger(seed, kit, people, spread, region){
    var r = KRAND.stream(seed).next, rec = blank(kit), P = people || {};
    spread = spread === undefined ? 0.45 : spread;
    function pick(list){ return list[Math.floor(r() * list.length)]; }
    function range(lr){ return lr[0] + (lr[1] - lr[0]) * r(); }
    var styles = (P.styles || {})[kit.body.replace(/^mpfb_/, '')];
    // a people with its own clothes (data/peoples.json outfits, one per tier, and tiers' shares) dresses a stranger
    // in one tier's outfit; others draw each slot from the library. Optional `region` restricts to outfits[t].region
    var outfits = (P.outfits || {})[kit.body.replace(/^mpfb_/, '')], outfit = null;
    if(outfits && P.tiers){
      var tiers = P.tiers, tSum = 1;
      if(region){
        var regTiers = P.tiers.filter(function(tw){ var o = outfits[tw[0]]; return o && o.region === region && tw[1] > 0; });
        if(regTiers.length){
          tiers = regTiers;
          tSum = regTiers.reduce(function(s, tw){ return s + tw[1]; }, 0) || 1;
        }
      }
      var x = r() * tSum, acc = 0;
      for(var t = 0; t < tiers.length; t++){
        acc += tiers[t][1];
        if(x < acc || t === tiers.length - 1){ rec.tier = tiers[t][0]; outfit = outfits[rec.tier] || null; break; }
      }
    }
    // a people's mods (the Hykkousoi's rib gills) and its tier's (a temple guard's second pair of arms), where the
    // body has them; no draw of its own, so a people without mods draws as it always has
    var mods = (P.mods || []).concat((outfit && outfit.mods) || []).filter(function(id){ return kit.items.some(function(it){ return it.id === id && it.slot === 'mods'; }); });
    if(mods.length) rec.mods = mods;
    MPFB_SLOTS.forEach(function(slot){
      if(outfit && slot !== 'hair' && slot !== 'beard'){
        var want = outfit[slot] || null;
        rec.armour[slot] = want && kit.items.some(function(it){ return it.id === want && it.slot === slot && fits(it, rec, kit); }) ? want : null;
        return;
      }
      if(slot === 'head' || slot === 'back' || slot === 'implant' || slot === 'gloves'){ rec.armour[slot] = null; return; }     // headgear, backpacks, implants & gloves only come with a people's outfit
      // a culture's own clothes (kit item culture) go only to its people's strangers
      var sex = kit.body.replace(/^mpfb_/, '');
      var have = kit.items.filter(function(it){ return it.slot === slot && (!it.culture || it.culture === P.id) && (slot !== 'hair' || !it.gender || it.gender === sex) && fits(it, rec, kit); });
      if(slot === 'hair' && styles){ var pref = have.filter(function(it){ return styles.indexOf(it.id) >= 0; }); if(pref.length && r() < (P.style_share == null ? 0.75 : P.style_share)) have = pref; }
      var odds = slot === 'beard' ? (P.beard === undefined ? 0.4 : P.beard) : slot === 'hair' ? 0.92 : 0.9;
      var id = have.length && r() < odds ? pick(have).id : null;
      if(outfit && outfit[slot] !== undefined) id = outfit[slot] && kit.items.some(function(it){ return it.id === outfit[slot] && it.slot === slot && fits(it, rec, kit); }) ? outfit[slot] : null;
      if(slot === 'hair' || slot === 'beard') rec[slot] = id; else rec.armour[slot] = id;
    });
    rec.morph = {};
    var bias = P.morph || {};
    kit.morph.morphs.forEach(function(s){
      // an expression (the grin) is worn only when a people's or a record's morph names it: no draw, so no crowd changes
      if(s.group === 'Expression' && !bias[s.id]) return;
      var v = bias[s.id] ? range(bias[s.id]) : s.id === 'age' ? range(AGE) : (r() * 2 - 1) * spread * (s.group === 'Face' ? 1 : 0.8);
      v = Math.round(v * 100) / 100; if(v) rec.morph[s.id] = v;
    });
    var A = P.ancestry || { african:[0, 1], asian:[0, 1], caucasian:[0, 1] };
    rec.ancestry = {};
    RACES.forEach(function(k){ rec.ancestry[k] = Math.round(range(A[k] || [0, 0]) * 100) / 100; });
    rec.skin = along(P.skin || ['#f1d2bd', '#c58c63', '#5a3a26'], r());
    var hair = pick(P.hair || ['#2a1d15', '#5a3a22', '#8a6238', '#c9a35a']);
    var age = rec.morph.age || 0, grey = P.grey === undefined ? 0.45 : P.grey;
    if(age > grey) hair = mix(hair, '#b8b4ae', Math.min(1, (age - grey) / (1 - grey) * (0.6 + 0.6 * r())));
    rec.hair_color = hair;
    rec.eye_color = pick(P.eyes || ['#3b2414', '#5a3a22', '#6e5a2e', '#4a5a3a', '#4e6a80']);
    // a furred people's coat (data/fur.json coats): no draw of its own, so other peoples draw as they did
    if(P.coat) rec.coat = P.coat;
    if(outfit && outfit.hold) rec.hold = JSON.parse(JSON.stringify(outfit.hold));
    rec.people = P.id || null;
    return rec;
  }

  /* child(seed, kit, people, age): a people's child (CHILDREN.md). age in years (absent or negative: drawn from the
     people's children.ages, 3 to 12). people.children: { share (of the people's crowd: the crowd's own business), ages:[lo, hi],
     outfits:{ male:[{torso, legs, feet}], female:[...] } (one drawn; an item not in the children's wardrobe, kit item
     child, is left off), styles:{ male:[hair ids], female:[...] } (else the people's styles, where the wardrobe has
     them) }. Without outfits each slot is drawn from the wardrobe. No beard, headgear, pack, gloves or mods; the face
     sliders drawn at 0.6 of a grown stranger's spread and the people's face biases; the body sliders and the age slider
     left at 0 (rec.age is the age); hair never grey. Its own draw: a people's grown strangers do not change */
  function child(seed, kit, people, age){
    var r = KRAND.stream(seed).next, rec = blank(kit), P = people || {}, C = P.children || {}, sex = kit.body.replace(/^mpfb_/, '');
    function pick(list){ return list[Math.floor(r() * list.length)]; }
    function range(lr){ return lr[0] + (lr[1] - lr[0]) * r(); }
    var ages = C.ages || [3, 12];
    rec.age = Math.round((age === undefined || age === null || +age < 0 ? range(ages) : +age) * 10) / 10;
    rec.tier = 'child';
    var worn = function(id, slot){ return kit.items.some(function(it){ return it.id === id && it.slot === slot && it.child; }); };
    var outs = (C.outfits || {})[sex], o = outs && outs.length ? pick(outs) : null;
    ['torso', 'legs', 'feet'].forEach(function(slot){
      var id = null;
      if(o) id = o[slot] && worn(o[slot], slot) ? o[slot] : null;
      else {
        var have = kit.items.filter(function(it){ return it.child && it.slot === slot; });
        id = have.length && r() < (slot === 'feet' ? 0.8 : 1) ? pick(have).id : null;      /* always dressed, often barefoot */
      }
      rec.armour[slot] = id;
    });
    var hairs = kit.items.filter(function(it){ return it.child && it.slot === 'hair'; });
    var styles = (C.styles || {})[sex] || (P.styles || {})[sex];
    if(styles){ var pref = hairs.filter(function(it){ return styles.indexOf(it.id) >= 0; }); if(pref.length) hairs = pref; }
    rec.hair = hairs.length && r() < 0.95 ? pick(hairs).id : null;
    rec.morph = {};
    var bias = P.morph || {};
    kit.morph.morphs.forEach(function(s){
      if(s.group !== 'Face') return;
      var v = bias[s.id] ? range(bias[s.id]) : (r() * 2 - 1) * 0.45 * 0.6;
      v = Math.round(v * 100) / 100; if(v) rec.morph[s.id] = v;
    });
    var A = P.ancestry || { african:[0, 1], asian:[0, 1], caucasian:[0, 1] };
    rec.ancestry = {};
    RACES.forEach(function(k){ rec.ancestry[k] = Math.round(range(A[k] || [0, 0]) * 100) / 100; });
    rec.skin = along(P.skin || ['#f1d2bd', '#c58c63', '#5a3a26'], r());
    rec.hair_color = pick(P.hair || ['#2a1d15', '#5a3a22', '#8a6238', '#c9a35a']);
    rec.eye_color = pick(P.eyes || ['#3b2414', '#5a3a22', '#6e5a2e', '#4a5a3a', '#4e6a80']);
    if(P.coat) rec.coat = P.coat;
    rec.people = P.id || null;
    return rec;
  }

  /* colliders(skel, w, d): the capsules a garment's cloth chains are kept out of (skeleton.json colliders: per joint
     pair a base radius and its change per morph target), their radii under morph weights w. A capsule with pa and pb
     (the seat's) has its ends at those rest points (the body's model space), carried by joints a and b. d (morphJoints'
     d: each joint's move under w) moves them into the morphed body: each end goes with its joint, its offset from the
     joint scaled as the radius is. The figure binds the skin to the morphed rest, so an end left in the base's space
     stayed where the base's buttocks are: in a child of 8, at its shoulders, and the push stood a shirt's collar up */
  function colliders(skel, w, d){
    var P = d && (skel.colliders || []).some(function(c){ return c.pa; }) ? fk(skel, skel.joints.map(function(j){ return j.t; })).P : null;
    function moved(p, j, k){
      if(!p || !P) return p || null;
      return [0, 1, 2].map(function(x){ return Math.round((P[j][x] + d[j][x] + (p[x] - P[j][x]) * k) * 1e5) / 1e5; });
    }
    return (skel.colliders || []).map(function(c){
      var r = c.r;
      Object.keys(c.dr || {}).forEach(function(t){ r += (w[+t] || 0) * c.dr[t]; });
      var k = Math.max(0.01, r) / c.r;         // the push's end radii (ra, rb) scale with the capsule's
      return { a:c.a, b:c.b, r:Math.max(0.01, r), pa:moved(c.pa, c.a, k), pb:moved(c.pb, c.b, k),
               ra:(c.ra == null ? c.r : c.ra) * k, rb:(c.rb == null ? c.r : c.rb) * k };
    });
  }

  /* crowd(seed, n, kits, people): n strangers for a city's NPCs (the Cosmetic Lab's batch, tools/npcs.js). kits: the
     bodies to draw from ({ mpfb_male: kit, ... }); each stranger takes one of them at random, and its own seed from
     the crowd's stream, so the same seed gives the same crowd and stranger i does not depend on n.
     children (CHILDREN.md): a share of the crowd drawn as the people's children (KCHAR.child); true takes the people's
     children.share, a number that share; none, a crowd of grown strangers as before. A child's age is drawn in a band
     round one of the body's knots (4, 8, 12: kit.morph.child), within the people's ages, so the crowd shows each
     look; which strangers are children, and their bands, hang on each one's own seed (the crowd's draws are unchanged) */
  function crowd(seed, n, kits, people, region, children){
    var r = KRAND.stream(seed).next, bodies = Object.keys(kits).sort(), out = [];
    var share = children === true ? ((people && people.children && people.children.share) || 0) : +children || 0;
    for(var i = 0; i < n; i++){
      var b = bodies[Math.floor(r() * bodies.length)], s = Math.floor(r() * 2147483647);
      var K = kits[b].morph && kits[b].morph.child, rec;
      if(share > 0 && K && K.length && KRAND.unit(KRAND.hash(s, 0x6b1d)) < share){
        var ages = (people && people.children && people.children.ages) || [3, 12], kn = K[Math.floor(KRAND.unit(KRAND.hash(s, 0x6b1e)) * K.length)][0];
        var c = Math.min(ages[1] - 1.5, Math.max(ages[0] + 1.5, kn));             /* the band's middle, kept inside the ages */
        var age = Math.round(Math.min(ages[1], Math.max(ages[0], c - 1.5 + 3 * KRAND.unit(KRAND.hash(s, 0x6b1f)))) * 10) / 10;
        rec = child(s, kits[b], people, age);
      } else rec = stranger(s, kits[b], people, undefined, region);
      rec.seed = s;
      out.push(rec);
    }
    return out;
  }

  /* activity(table, act, ctx): what a simulated person doing act looks like (data/activities.json; ACTIVITIES-PLAN.md).
     ctx: { seed, furniture, trade, role, people }. Overrides cascade per field (by_furniture -> by_trade -> by_role ->
     by_people -> base entry); an override may be a clip key alone. One clip of the list per person: KRAND.hash(seed, salt
     of the id), so a crowd is not in step and the same person always does it the same way. Returns { act (the entry's
     own id, after aliases), clip, prop ({R, L} or null), enter, exit, gap, mapped (false: no entry, the fallback's) } */
  function actSalt(id){
    var h = 0;
    for(var i = 0; i < id.length; i++) h = (Math.imul(h, 31) + id.charCodeAt(i)) & 0x7fffffff;
    return h;
  }
  function activity(table, act, ctx){
    ctx = ctx || {};
    var A = (table && table.activities) || {}, id = act || '', e = A[id], n = 0;
    while(e && e.alias && n++ < 8){ id = e.alias; e = A[id]; }
    var mapped = !!e;
    if(!e){ id = (table && table.fallback) || 'IDLE'; e = A[id] || { clips:['idle'] }; }
    var pickO = function(m, k){ var o = k != null && m && m[k]; return typeof o === 'string' ? { clips:[o] } : o || null; };
    var layers = [pickO(e.by_furniture, ctx.furniture), pickO(e.by_trade, ctx.trade), pickO(e.by_role, ctx.role), pickO(e.by_people, ctx.people), e].filter(Boolean);
    var f = function(k){
      for(var i = 0; i < layers.length; i++){ if(k in layers[i]) return layers[i][k]; }
      return null;
    };
    var clips = f('clips') || ['idle'];
    var seed = ctx.seed == null ? 0 : ctx.seed;
    var clip = clips.length > 1 ? clips[Math.floor(KRAND.unit(KRAND.hash(seed, actSalt(id))) * clips.length)] : clips[0];
    return { act:id, clip:clip, prop:f('prop'), enter:f('enter'), exit:f('exit'), gap:e.gap || null, mapped:mapped };
  }

  /* speechPlan(text, opts): turns a dialogue line into a timed sequence of mouth & lip viseme beats with zero audio
     needed. Vowel/consonant classes: 0 open (a/ah), 1 round (o/u/w), 2 wide (e/i/y), 3 dent (f/v/s/t/d/n/l/r/k partial
     constriction), 4 press (m/b/p closed-lip press, open=0). Pauses on spaces, commas and sentence stops, and finishes
     with the mouth shut once the line is spoken. Twin of KChar.speech_plan in godot/krator/character/kchar.gd */
  function visemeClass(ch){
    if(ch === 'm' || ch === 'b' || ch === 'p') return 4;
    if(ch === 'o' || ch === 'u' || ch === 'w' || ch === 'q') return 1;
    if(ch === 'e' || ch === 'i' || ch === 'y') return 2;
    if(ch === 'a') return 0;
    return 3;
  }
  function isLetter(ch){
    var c = ch.charCodeAt(0);
    return (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || c >= 192;
  }
  function speechPlan(text, opts){
    var s = String(text == null ? '' : text).replace(/\[[^\]]*\]/g, ' ').trim();
    var rate = opts && opts.rate != null ? Math.max(0.4, opts.rate) : 1.0;
    var k = 1.0 / rate, steps = [], t = 0, i = 0, n = s.length, wordIdx = 0;
    while(i < n){
      var ch = s.charAt(i);
      if(ch === '.' || ch === '!' || ch === '?' || ch === '…'){
        var bang = ch === '!' || ch === '?';
        if(bang && steps.length > 0) steps[steps.length - 1].brow = Math.max(steps[steps.length - 1].brow, 0.65);
        while(i < n && (s.charAt(i) === '.' || s.charAt(i) === '!' || s.charAt(i) === '?' || s.charAt(i) === '…')) i++;
        var pd = 0.28 * k;
        steps.push({ t0:t, t1:t + pd, open:0, vowel:4, brow:0, blink:true });
        t += pd;
        continue;
      }
      if(ch === ',' || ch === ';' || ch === ':' || ch === '—' || ch === '–'){
        i++;
        var cd = 0.16 * k;
        steps.push({ t0:t, t1:t + cd, open:0, vowel:4, brow:0, blink:false });
        t += cd;
        continue;
      }
      if(!isLetter(ch)){
        var hadWord = steps.length > 0 && steps[steps.length - 1].open > 0.12;
        while(i < n && !isLetter(s.charAt(i)) && ',;:—–.!?…'.indexOf(s.charAt(i)) < 0) i++;
        if(hadWord && i < n){
          var wd = 0.042 * k, pv = steps[steps.length - 1].vowel;
          steps.push({ t0:t, t1:t + wd, open:0.08, vowel:pv, brow:0, blink:false });
          t += wd;
        }
        continue;
      }
      var w0 = i;
      while(i < n && (isLetter(s.charAt(i)) || s.charAt(i) === '\'')) i++;
      var word = s.slice(w0, i).toLowerCase().replace(/'/g, '');
      if(!word.length) continue;
      var sylInWord = 0, j = 0;
      while(j < word.length){
        var c0 = word.charAt(j), vc = visemeClass(c0), j0 = j;
        j++;
        while(j < word.length && visemeClass(word.charAt(j)) === vc) j++;
        /* trailing silent 'e' on words > 3 letters softens instead of opening wide */
        if(vc === 2 && c0 === 'e' && j === word.length && word.length > 3 && sylInWord > 0){
          continue;
        }
        var isVowel = vc <= 2;
        var stressed = isVowel && sylInWord === 0 && (word.length >= 4 || (wordIdx % 3) === 0);
        var dur = (vc === 4 ? 0.066 : vc === 3 ? 0.055 : (stressed ? 0.112 : 0.092)) * k;
        var op = vc === 4 ? 0 : vc === 3 ? 0.30 : (stressed ? 0.96 : 0.72);
        var br = stressed && (wordIdx % 2 === 0) ? 0.38 : 0;
        steps.push({ t0:t, t1:t + dur, open:op, vowel:vc, brow:br, blink:false });
        t += dur;
        if(isVowel) sylInWord++;
      }
      wordIdx++;
    }
    return { duration:t, steps:steps };
  }
  function speechSample(plan, t){
    if(!plan || !plan.steps || !plan.steps.length || t < 0 || t >= plan.duration){
      return { active:false, open:0, vowel:4, brow:0, blink:false };
    }
    var L = plan.steps, lo = 0, hi = L.length - 1;
    while(lo < hi){
      var mid = (lo + hi) >> 1;
      if(t >= L[mid].t1) lo = mid + 1; else hi = mid;
    }
    var st = L[lo], u = st.t1 > st.t0 ? (t - st.t0) / (st.t1 - st.t0) : 0.5;
    /* bell envelope on vowel openings so adjacent syllables articulate smoothly; press (4) holds shut */
    var env = st.vowel <= 2 ? (0.45 + 0.55 * Math.sin(Math.PI * Math.max(0, Math.min(1, u)))) : 1.0;
    return { active:true, open:st.open * env, vowel:st.vowel, brow:st.brow, blink:!!st.blink && u < 0.25 };
  }

  return { pose:pose, parts:parts, hidden:hidden, hiddenParts:hiddenParts, replacesHead:replacesHead, replacesFeet:replacesFeet, replacesBody:replacesBody, mods:modsOf, arms:arms, fits:fits, unbits:unbits, headOf:headOf, takesHair:takesHair, key:key,
           random:random, blank:blank, fk:fk, morphWeights:morphWeights, morphJoints:morphJoints, stranger:stranger,
           child:child, youth:youth, ADULT:ADULT,
           along:along, crowd:crowd, colliders:colliders, activity:activity, speechPlan:speechPlan, speechSample:speechSample };
})();
if(typeof module !== 'undefined') module.exports = KCHAR;
