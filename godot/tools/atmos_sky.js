// The shared sky's Godot side, from core/atmos itself (SKY-PLAN.md, step S0): ATMOS.skyGLSL() (core/atmos/sky/89-atmos-g-sky.js)
// translated to Godot shading language as godot/shaders/atmos_sky.gdshaderinc, which godot/shaders/sky.gdshader (a
// shader_type sky) includes; and the golden vectors godot/tests/sky/golden.json the GDScript twin (krator/sky_model.gd) is
// tested against: skyState at a spread of sites, hours and days (sun, giant, its axis and libration, the ring, all six
// moons), skyLook (the colour script), siteAt, skyDate, the bright stars and a digest of the noise volume.
//   node godot/tools/atmos_sky.js            writes both (rerun after changing core/atmos/sky or its presets)
//   node godot/tools/atmos_sky.js --print    prints the include instead
// The chunk is GLSL ES 3 already close to Godot's language; the translation splits the comma lists of uniforms (Godot
// declares one a line), gives the samplers their hints and drops nothing else. Its uniforms stay ordinary material
// uniforms (krator/sky.gd sets them on the Sky's ShaderMaterial), not globals: one sky per world.
const fs = require('fs'), path = require('path'), crypto = require('crypto');
const ROOT = path.join(__dirname, '..', '..'), ATM = path.join(ROOT, 'core', 'atmos');
const OUT = path.join(__dirname, '..', 'shaders', 'atmos_sky.gdshaderinc');
const GOLD = path.join(__dirname, '..', 'tests', 'sky', 'golden.json');
const DATA = path.join(__dirname, '..', 'data', 'sky');   // what krator/sky.gd reads: the constants and presets, the noise volume

function load() {
  // THE WEATHER CELLS (W5) before the sky's chunk: the cells' data file sets ATMOS.wxOn, so the sky, the volumes and the cloud
  // shade compile with the coverage map's lines (atmWx, atmCloudCoverAt). With no host the box's w is 0 and they are the old sky
  const files = [path.join(ROOT, 'core', 'rand', '08-core-rand.js')].concat(['89-atmos-0-core.js', '89-atmos-0p-presets.js'].map(f => path.join(ATM, f)))
    .concat([path.join(ATM, 'wx', '89-atmos-wx-cells.js')])
    .concat(fs.readdirSync(path.join(ATM, 'sky')).filter(f => /^89-atmos-.*\.js$/.test(f)).sort().map(f => path.join(ATM, 'sky', f)));
  global.window = global;
  eval(files.map(f => fs.readFileSync(f, 'utf8')).join('\n') + ';global.ATMOS=ATMOS;');
  return global.ATMOS;
}

const HINTS = { uWxMap: 'filter_linear, repeat_disable', uNoise: 'repeat_enable, filter_linear', uRidgeTex: 'filter_nearest', uMoonMaps: 'repeat_enable, filter_linear_mipmap', uDetail: 'repeat_enable, filter_linear' };

// GLSL ES 3 to Godot shading language: one uniform a line with its sampler hints (the rest of the chunk is the same language)
function translate(src) {
  const out = [];
  for (const ln of src.split('\n')) {
    if (/^\s*'?uniform /.test(ln) || /^uniform /.test(ln)) {
      for (const st of ln.split(';').map(s => s.trim()).filter(Boolean)) {
        const m = st.match(/^uniform\s+(?:highp\s+|mediump\s+|lowp\s+)?(\w+)\s+(.+)$/);
        if (!m) throw new Error('cannot read the uniform line: ' + st);
        for (const name of m[2].split(',').map(s => s.trim())) {
          const base = name.replace(/\[.*$/, '');
          out.push('uniform ' + m[1] + ' ' + name + (HINTS[base] ? ' : ' + HINTS[base] : '') + ';');
        }
      }
    } else out.push(ln);
  }
  return out.join('\n');
}

// the volumetric clouds (core/atmos/sky/89-atmos-m-volclouds.js, W6) as the sky's own quarter-res pass: ATMOS.volGLSL.sky(), the
// same march as the pages' with the footprint computed in place from the sky's field; included after atmos_sky.gdshaderinc
function volinc(A) {
  if (!A.volGLSL) return null;
  let body = translate(A.volGLSL.sky()).replace(/\bpow\(/g, 'atmSkyPow(');
  // THE WEATHER CELLS in the volumes: the sky's own footprint (atmVSM) is the pages' mask pass computed in place, and the
  // pages' mask reads the cells' map (volGLSL.mask, with ATMOS.wxOn); volGLSL.sky() does not yet, so its one line is replaced
  // here by the mask's arithmetic (cover from atmCloudCoverAt, the storm's darkness in g, the precipitation in b). Done in
  // the generator so core/atmos's file, which every page with the volumes embeds, keeps its bytes; with no host it is the old line
  if (A.wxOn) {
    const VSM = 'vec4 atmVSM(vec2 xz){float n=atmCloudField(xz,3);return vec4(atmCloudCover(n)*uCloud.y,0.0,0.0,clamp((n-(1.0-uCloud.x))/0.45,0.0,1.0));}';
    if (body.split(VSM).length !== 2) throw new Error('the volumes chunk no longer holds exactly one atmVSM as known');
    body = body.replace(VSM, 'vec4 atmVSM(vec2 xz){float n=atmCloudField(xz,3);vec4 wm;float m=atmCloudCoverAt(n,xz,wm);float c=clamp(uCloud.x+wm.r*(1.0-uCloud.x),0.0,1.0);n+=0.15*wm.g;'
      + 'return vec4(m*uCloud.y,wm.g,wm.b,clamp((n-(1.0-c))/0.45,0.0,1.0));}');
  }
  // THE MARCH REFINED FOR GODOT (the owner, 2026-12-01: "those clouds still look sort of pixelated"). The pages march 56 coarse
  // steps from a jittered start and average the grain away over frames (their history blend); Godot's sky pass keeps no history,
  // so a coarse step of up to 1 km decided hit or miss a pixel at a time and every edge drew as speckle. Here a ray seen from
  // outside the layer marches coarse only through empty air: at its first sample inside a cloud's column (the footprint, within
  // that column's own thickness: a wide, smooth test no coarse step misses) it steps back to the last sample before it and goes
  // on in eighths of a step until nine samples running are out of every column. The fine samples sit on shells shared by every
  // pixel (multiples of the fine step from the eye, a third of a step of jitter), so neighbours sample a thin lobe at the same
  // depth and agree on it. The loop's budget grows 2.3x (128 at most). Done in the generator, as the cells' line above, so
  // core/atmos's file keeps its bytes.
  {
    const R = [
      [' float t=t0+ds*jit,T=1.0,K=0.0,Am=0.0,F=0.0,Zs=0.0;',
        ' float t=t0+ds*jit,T=1.0,K=0.0,Am=0.0,F=0.0,Zs=0.0;float dsc=ds,dsf=max(0.12*du,30.0);int gap=9;if(!ins)N=min(N*2.3,128.0);'],
      ['if(M.r>0.003){float sg=atmVDens(p,M,true);if(sg>0.0){float tau=atmVTau(p,L);',
        'bool hit=M.r>0.003&&p.y>hb&&p.y-hb<atmVTh(M);if(hit&&!ins&&ds>dsf*1.5){t=(floor((t-ds)/dsf)+1.0+0.3*jit)*dsf;ds=dsf;gap=0;continue;}'
        + 'if(M.r>0.003){float sg=atmVDens(p,M,true);if(sg>0.0){float tau=atmVTau(p,L);'],
      ['  t+=ds;}', '  if(!ins){if(hit)gap=0;else{gap++;if(gap>8)ds=dsc;}}t+=ds;}']];
    for (const [a, b] of R) {
      if (body.split(a).length !== 2) throw new Error('the volumes march no longer holds exactly one: ' + a);
      body = body.replace(a, b);
    }
  }
  // THE CLOUD TYPES AND THE RADIANCE MAP'S CLOUDS (Godot only, 2026-12-16; after Godot's demo sky_volumetric_clouds.gdshader,
  // the Horizon Zero Dawn method). Done here, as the two passes above, so core/atmos's file keeps its bytes (the HTML pages
  // are retired; this is the one source of the Godot include).
  //  - THE TYPE: atmVSM's b, the cells' precipitation, which the march never read, carries the cloud type instead (1 cumulus,
  //    0.5 stratocumulus, 0 stratus): cumulus in fair weather, flattening as the cover closes (the preset's and the cells')
  //    and under rain, back to towers in a storm's darkest cells. atmVDens blends three height profiles by it (the demo's
  //    density_height_gradient) where it had the one cumulus profile, which the type 1 keeps exactly; a stratus deck also
  //    fills in the noise's holes and is twice as dense, so overcast and rain draw a flat, thick grey deck (a thin one let
  //    the sun through and read as a white veil, brighter than the clear sky) and fair weather heaped cumulus.
  //  - THE CHEAP MARCH: atmVMarch takes lo, for the sky's radiance cubemap (sky.gdshader's AT_CUBEMAP_PASS): 20 coarse steps
  //    with no refinement, no detail erosion, two light steps. atmVolSkyQ(d, o, jitter, lo); atmVolSky(d, o, jitter) is the
  //    full march, as before.
  {
    const TY = 'float ty=clamp(1.0-smoothstep(0.45,1.0,c)-0.7*wm.b,0.0,1.0);ty=max(ty,smoothstep(0.6,0.9,wm.g));';
    const R = A.wxOn
      ? [['return vec4(m*uCloud.y,wm.g,wm.b,clamp((n-(1.0-c))/0.45,0.0,1.0));}', TY + 'return vec4(m*uCloud.y,wm.g,ty,clamp((n-(1.0-c))/0.45,0.0,1.0));}']]
      : [['return vec4(atmCloudCover(n)*uCloud.y,0.0,0.0,', 'return vec4(atmCloudCover(n)*uCloud.y,0.0,1.0-smoothstep(0.45,1.0,uCloud.x),']];
    R.push(
      ['float dp=M.r*smoothstep(0.0,0.06,h)*(1.0-smoothstep(0.42,1.0,h));',
        'vec4 gs=vec4(0.0,0.05,0.45,0.65),gc=vec4(0.0,0.07,0.45,0.8),gu=vec4(0.0,0.06,0.42,1.0);vec4 gr=M.b<0.5?mix(gs,gc,M.b*2.0):mix(gc,gu,M.b*2.0-1.0);'
        + 'float dp=M.r*smoothstep(gr.x,gr.y,h)*(1.0-smoothstep(gr.z,gr.w,h));'],
      ['b=clamp((b-0.22)/0.56,0.0,1.0);', 'b=clamp((b-0.22)/0.56,0.0,1.0);b=mix(0.4+0.6*b,b,smoothstep(0.0,0.6,M.b));'],
      ['return d*uVolT.w;}', 'return d*uVolT.w*mix(2.0,1.0,M.b);}'],
      ['float atmVTau(vec3 p,vec3 L){', 'float atmVTau(vec3 p,vec3 L,int n){'],
      ['if(i>=int(uVolS.w/100.0))break;', 'if(i>=n)break;'],
      ['float tau=atmVTau(p,L);', 'float tau=atmVTau(p,L,lo?2:int(uVolS.w/100.0));'],
      ['vec4 atmVMarch(vec3 o,vec3 d,float jit,out float Z){', 'vec4 atmVMarch(vec3 o,vec3 d,float jit,bool lo,out float Z){'],
      ['float N=mod(uVolS.w,100.0);', 'float N=mod(uVolS.w,100.0);if(lo)N=min(N,20.0);'],
      ['if(!ins)N=min(N*2.3,128.0);', 'if(!ins&&!lo)N=min(N*2.3,128.0);'],
      ['if(hit&&!ins&&ds>dsf*1.5)', 'if(hit&&!ins&&!lo&&ds>dsf*1.5)'],
      ['float sg=atmVDens(p,M,true);', 'float sg=atmVDens(p,M,!lo);'],
      ['vec4 atmVolSky(vec3 d,vec3 o,float jit){float z;vec4 v=atmVMarch(o,d,jit,z);', 'vec4 atmVolSkyQ(vec3 d,vec3 o,float jit,bool lo){float z;vec4 v=atmVMarch(o,d,jit,lo,z);']);
    for (const [a, b] of R) {
      if (body.split(a).length !== 2) throw new Error('the volumes chunk no longer holds exactly one: ' + a);
      body = body.replace(a, b);
    }
  }
  // THE MARCH TO A DEPTH (Godot only, 2026-12-17; the idea borrowed from SunshineClouds2, MIT, our own code): atmVMarch takes
  // the far end of the march, tm, where it took uVolP.x, so krator/sky_screen_clouds.gd can march the clouds in front of the
  // scene up to its depth (shaders/sky_clouds_front.gdshader) and keep the march's depth for its history
  // (shaders/sky_clouds_ta.gdshader). atmVolSkyZ(d, o, jit, lo, tm, out z) is the march and its colour with the depth out;
  // atmVolSkyQ and atmVolSky are it to uVolP.x, as before.
  {
    const R = [
      ['vec4 atmVMarch(vec3 o,vec3 d,float jit,bool lo,out float Z){', 'vec4 atmVMarch(vec3 o,vec3 d,float jit,bool lo,float tm,out float Z){'],
      ['t0=0.0;t1=uVolP.x;}', 't0=0.0;t1=tm;}'],
      ['t1=min(max(a,b),uVolP.x);}', 't1=min(max(a,b),tm);}'],
      ['vec4 atmVolSkyQ(vec3 d,vec3 o,float jit,bool lo){float z;vec4 v=atmVMarch(o,d,jit,lo,z);',
        'vec4 atmVolSkyZ(vec3 d,vec3 o,float jit,bool lo,float tm,out float z){vec4 v=atmVMarch(o,d,jit,lo,tm,z);']];
    for (const [a, b] of R) {
      if (body.split(a).length !== 2) throw new Error('the volumes chunk no longer holds exactly one: ' + a);
      body = body.replace(a, b);
    }
    body += '\nvec4 atmVolSkyQ(vec3 d,vec3 o,float jit,bool lo){float z;return atmVolSkyZ(d,o,jit,lo,uVolP.x,z);}';
    body += '\nvec4 atmVolSky(vec3 d,vec3 o,float jit){return atmVolSkyQ(d,o,jit,false);}';
  }
  for (const bad of [/\bprecision\b/, /\bgl_\w+/, /#include/, /\bhighp\b/, /\btexture2D\b/, /\btexture\(/])
    if (bad.test(body)) throw new Error('untranslated GLSL in the volumes chunk: ' + bad);
  return ['// GENERATED by godot/tools/atmos_sky.js from core/atmos/sky/89-atmos-m-volclouds.js (ATMOS.volGLSL.sky()) and the generator\'s',
    '// Godot-only passes (the weather cells, the refined march, the cloud types, the cheap cubemap march). Do not edit.',
    '// vec4 atmVolSky(vec3 dir, vec3 eye, float jitter): the volumetric clouds toward dir, premultiplied colour and opacity, the',
    "// march of the pages' clouds with the footprint computed from the sky's own field (no mask pass, no history). sky.gdshader",
    '// draws it in the quarter-res pass and lays it over atmSky(); krator/sky.gd sets uVolOn, uVolT, uVolS, uVolP, uVolC, uDetail.',
    '// vec4 atmVolSkyQ(dir, eye, jitter, lo): the same, lo the cheap march the radiance cubemap takes (AT_CUBEMAP_PASS).',
    '// vec4 atmVolSkyZ(dir, eye, jitter, lo, tm, out z): the same to the distance tm, with the clouds\' mean depth out (the',
    '// screen clouds: krator/sky_screen_clouds.gd).',
    '#ifndef ATMOS_VOLCLOUDS_INC', '#define ATMOS_VOLCLOUDS_INC', body, '#endif', ''].join('\n');
}

function gdshaderinc(A) {
  const lines = A.skyGLSL().split('\n'), out = [];
  for (const ln of lines) {
    // a line of uniform declarations, possibly several statements: 'uniform vec3 a,b[4];uniform float c;'
    if (/^\s*'?uniform /.test(ln) || /^uniform /.test(ln)) {
      for (const st of ln.split(';').map(s => s.trim()).filter(Boolean)) {
        const m = st.match(/^uniform\s+(?:highp\s+|mediump\s+|lowp\s+)?(\w+)\s+(.+)$/);
        if (!m) throw new Error('cannot read the uniform line: ' + st);
        for (const name of m[2].split(',').map(s => s.trim())) {
          const base = name.replace(/\[.*$/, '');
          out.push('uniform ' + m[1] + ' ' + name + (HINTS[base] ? ' : ' + HINTS[base] : '') + ';');
        }
      }
    } else out.push(ln);
  }
  let body = 'float atmSkyPow(float x,float y){return y==2.0?x*x:(x<=0.0?(y==0.0?1.0:0.0):pow(x,y));}\n'
    + out.join('\n')
      .replace(/\bpow\(/g, 'atmSkyPow(')
      .replace('fwidth(rr)', '(uPixAng*t/(0.25881905*max(abs(dn),0.06)))')
      .replace('vec3 ob=mix(bc*T,air,hz);col=mix(col,ob,op);', 'vec3 ob=air*(1.0-0.85*uEclipse)+bc*T*(1.0-hz*0.55);col=mix(col,ob,op);');
  // THE RING, THINNER THAN A PIXEL (Godot only, 2026-12-24; done here, as the volumes' passes below, so core/atmos's file keeps its bytes).
  // Krator goes round in the plane of the giant's ring, so the ring is always seen nearly edge on: at 720p a pixel spans a seventh of its
  // width, and its bands, its gap and its outer ringlet, a fiftieth of that, drew as rows of white dots over the horizon. Only the finest
  // grain gave way with the pixel's size. Where a pixel spans more than the thinnest band, it is now the mean of what lies across it (as many as
  // 24 places); seen closer, as through a telescope, it is as it was
  for (const [a, b] of [
    ['if(rr<1.3||rr>2.12)return vec4(0.0);', 'float fp=uPixAng*t/(0.25881905*max(abs(dn),1e-3));if(rr<1.3-0.5*fp||rr>2.12+0.5*fp)return vec4(0.0);'],
    ['if(tau<=0.0)return vec4(0.0);\n float a=1.0-exp(-tau/max(abs(dn),0.10));', '\n float a=1.0-exp(-tau/max(abs(dn),0.10));'
      + 'if(fp>0.006){int n=int(clamp(ceil(fp/0.005),2.0,24.0));vec3 u=normalize(d-uRingN*dn)*fp;float sa=0.0,st=0.0;'
      + 'for(int i=0;i<n;i++){float ti=atmSkyRingTau(length(q+u*((float(i)+0.5)/float(n)-0.5)),fine);sa+=1.0-exp(-ti/max(abs(dn),0.10));st+=ti;}'
      + 'a=sa/float(n);tau=st/float(n);}\n if(a<=0.0)return vec4(0.0);']]) {
    if (body.split(a).length !== 2) throw new Error('the sky chunk no longer holds exactly one: ' + a);
    body = body.replace(a, b);
  }
  for (const bad of [/\bprecision\b/, /\bgl_\w+/, /#include/, /\bhighp\b/, /\btexture2D\b/])
    if (bad.test(body)) throw new Error('untranslated GLSL in the sky chunk: ' + bad);
  return [HEAD_LINES, '#ifndef ATMOS_SKY_INC', '#define ATMOS_SKY_INC', cloudsIn(body), '#endif', ''].join('\n');
}

// atmSky with the clouds handed in: atmSkyC(d, clouds, true) composites a cloud colour and cover computed elsewhere
// (shaders/sky_half.gdshader: the cloud layers in Godot's half-resolution sky pass, GODOT-LOOK-PLAN.md C9) where
// atmSky calls atmSkyClouds itself. One function body, so the two cannot drift; atmSky(d) is atmSkyC(d, 0, false).
function cloudsIn(body) {
  const head = 'vec3 atmSky(vec3 d){d=normalize(d);', call = 'vec4 cl=atmSkyClouds(d,air);col=mix(col,cl.rgb,cl.a);';
  for (const t of [head, call]) if (body.split(t).length !== 2) throw new Error('the sky chunk no longer holds exactly one: ' + t);
  if (!/return col;\}\s*$/.test(body)) throw new Error('the sky chunk no longer ends with atmSky');
  return body.replace(head, 'vec3 atmSkyC(vec3 d,vec4 atmClIn,bool atmClUse){d=normalize(d);')
    .replace(call, 'vec4 cl;if(atmClUse){cl=atmClIn;}else{cl=atmSkyClouds(d,air);}col=mix(col,cl.rgb,cl.a);')
    + '\nvec3 atmSky(vec3 d){return atmSkyC(d,vec4(0.0),false);}';
}

const HEAD_LINES = ['// GENERATED by godot/tools/atmos_sky.js from core/atmos/sky/89-atmos-g-sky.js (ATMOS.skyGLSL()).',
    '// Do not edit: rerun   node godot/tools/atmos_sky.js   after changing core/atmos/sky. core/atmos/SKY-PLAN.md, section 4.',
    '// vec3 atmSky(vec3 d): the sky\'s display colour toward world direction d, every layer composited back to front (deep',
    '// sky, sun, moons, giant, ring, air, clouds, ridges). Its uniforms are set each frame by krator/sky.gd from the sky model',
    '// (krator/sky_model.gd, the twin of 89-atmos-e-skymodel.js and 89-atmos-f-skypresets.js).',
    '// vec3 atmSkyC(vec3 d, vec4 clouds, bool use): the same with the cloud layers handed in (sky_half.gdshader).'].join('\n');

const r = (v, n) => Array.isArray(v) ? v.map(x => r(x, n)) : (typeof v === 'number' ? +v.toFixed(n == null ? 12 : n) : v);

function golden(A) {
  const S = A.SKY, sites = [A.siteAt(446, 690), A.siteAt(755, 351), A.siteAt(450, 1040), A.siteAt(814, 189)];
  const state = [];
  for (const site of sites) for (const [h, d] of [[6, 0], [12, 0], [19.5, 3], [0, -88], [23.25, 91], [9.4, 140.6]]) {
    const s = A.skyState(site, h, d);
    state.push({ px: site.px, py: site.py, hour: h, day: d, latitude: site.latitude, subGiantLon: site.subGiantLon,
      lib: A.libration(s.t), sunHidden: A.sunHidden(s.t, site), sunDir: s.sunDir, giantDir: s.giantDir, giantAxis: s.giantAxis, pole: s.pole, ringOpen: s.ringOpen, ringLine: s.ringLine,
      ringNormal: A.skyRingNormal(s), eclipse: s.eclipse, giantLit: s.giantLit, spin: s.spin, lst: s.lst, clusterDir: s.clusterDir,
      eq: s.eq, moons: s.moons.map(m => ({ name: m.name, dir: m.dir, light: m.light, lead: m.lead, toGiant: m.toGiant,
        radiusDeg: m.radiusDeg, distKm: m.distKm, lit: m.lit, front: m.front })),
      station: { dir: s.station.dir, dist: s.station.dist, axis: s.station.axis, vel: s.station.vel, radiusDeg: s.station.radiusDeg, lit: s.station.lit, up: s.station.up } });
  }
  const P = A.skyPreset('standard', { site: { px: 446, py: 690 } }), look = [];
  for (const [h, d, w] of [[6, 0, null], [12, 0, null], [19.2, 0, null], [0, -88, null], [14, 30, { cover: .45, grey: .8 }], [10, 5, { fog: 1, grey: .4 }]]) {
    const s = A.skyState(A.siteAt(446, 690), h, d), L = A.skyLook(P, s, w);
    look.push({ hour: h, day: d, weather: w, sunAlt: s.sunAlt, eclipse: s.eclipse, giantLit: s.giantLit, look: L });
  }
  const dates = [[0, 6], [-1, 12], [91, 12], [-200, 3], [365, 0]].map(([d, h]) => ({ day: d, hour: h, date: A.skyDate(d, h) }));
  const LMI = [{ kind: 'plume', from: [180, 5], via: [175, 12], to: [160, 15], width: [1, 5], alpha: .6, lit: [.9, .88, .85], belly: [.4, .37, .35], drift: .03 },
    { kind: 'ceiling', el: 6, soft: 10, gap: [225, 53, 26], lit: [.6, .55, .5] }, { kind: 'sea', top: -2, win: [0, 360] }, { kind: 'band', win: [90, 20, 2], el: [-.5, .5], noise: .5 }];
  const LMO = A.skyLandmarks(LMI);
  const vol = A.skyNoiseVolume(64);
  return r({ sky: S, preset: P, state, look, dates, stars: S.stars, landmarks: { input: LMI, n: LMO.n, kind: Array.from(LMO.kind), v: Array.from(LMO.v) },
    noise: { n: 64, sha1: crypto.createHash('sha1').update(Buffer.from(vol)).digest('hex'), sample: Array.from(vol.slice(0, 64)),
      n8: Array.from(A.skyNoiseVolume(8)) },
    gdshaderinc_sha1: crypto.createHash('sha1').update(gdshaderinc(A)).digest('hex'),
    volclouds: A.skyDetailVolume ? { sha1: crypto.createHash('sha1').update(volinc(A)).digest('hex'),
      detail: { n: 32, sha1: crypto.createHash('sha1').update(Buffer.from(A.skyDetailVolume(32))).digest('hex'), n8: Array.from(A.skyDetailVolume(8)) } } : null });
}

// the cloud shade (SKY-PLAN.md 11.1) for Godot's ground and plant shaders: the same chunk, its uniforms renamed to global
// shader parameters (project.godot) that krator/sky.gd sets each frame. In a spatial shader's light():
//   ATTENUATION *= atmCloudShade((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, normalize((INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).xyz));
// and the wet: ALBEDO *= 1.0 - 0.38 * atm_wet * porosity; ROUGHNESS *= 1.0 - 0.55 * atm_wet (fragment()).
const CS_GLOBALS = { uNoise: 'atm_sky_noise', uCloud: 'atm_cloud', uCloudH: 'atm_cloud_h', uWind: 'atm_cloud_wind', uTime: 'atm_time', uWet: 'atm_wet', uVolMidH: 'atm_vol_mid_h',
  uWxMap: 'atm_wx_map', uWxBox: 'atm_wx_box', uWxMean: 'atm_wx_mean' };   /* the weather cells' map: the globals krator/atmos_wx_host.gd sets */
function cloudshadeinc(A) {
  let body = A.cloudShadeGLSL().split('\n').filter(l => !/^uniform /.test(l)).join('\n');
  for (const [k, v] of Object.entries(CS_GLOBALS)) body = body.replace(new RegExp('\\b' + k + '\\b', 'g'), v);
  const types = { atm_sky_noise: 'sampler3D', atm_cloud: 'vec4', atm_cloud_h: 'vec4', atm_cloud_wind: 'vec2', atm_time: 'float', atm_wet: 'float', atm_vol_mid_h: 'float',
    atm_wx_map: 'sampler2D', atm_wx_box: 'vec4', atm_wx_mean: 'vec4' };
  const hints = { atm_sky_noise: ' : repeat_enable, filter_linear', atm_wx_map: ' : filter_linear, repeat_disable' };
  const used = Object.values(CS_GLOBALS).filter(v => new RegExp('\\b' + v + '\\b').test(body));   /* atm_vol_mid_h only with the volumes */
  return ['// GENERATED by godot/tools/atmos_sky.js from core/atmos/sky/89-atmos-g-sky.js (ATMOS.cloudShadeGLSL()). Do not edit.',
    "// float atmCloudShade(vec3 worldPos, vec3 worldLightDir): the sky's clouds shading a ground or plant point (1 in the open).",
    '#ifndef ATMOS_CLOUDSHADE_INC', '#define ATMOS_CLOUDSHADE_INC']
    .concat(used.map(v => v === 'atm_time'   /* atmos.gdshaderinc declares it too: one declaration, whichever comes first */
      ? '#ifndef K_ATM_TIME\n#define K_ATM_TIME\nglobal uniform float atm_time;\n#endif'
      : 'global uniform ' + types[v] + ' ' + v + (hints[v] || '') + ';'), [body, '#endif', '']).join('\n');
}

module.exports = { load, gdshaderinc, golden, cloudshadeinc, volinc };

if (require.main === module) {
  const A = load(), s = gdshaderinc(A);
  if (process.argv.includes('--print')) { process.stdout.write(s); return; }
  fs.writeFileSync(OUT, s); console.log('wrote godot/shaders/atmos_sky.gdshaderinc:', s.length, 'bytes');
  fs.writeFileSync(path.join(path.dirname(OUT), 'atmos_cloudshade.gdshaderinc'), cloudshadeinc(A)); console.log('wrote godot/shaders/atmos_cloudshade.gdshaderinc');
  const vi = volinc(A);
  if (vi) { fs.writeFileSync(path.join(path.dirname(OUT), 'atmos_volclouds.gdshaderinc'), vi); console.log('wrote godot/shaders/atmos_volclouds.gdshaderinc'); }
  fs.mkdirSync(path.dirname(GOLD), { recursive: true });
  fs.writeFileSync(GOLD, JSON.stringify(golden(A), null, 0) + '\n'); console.log('wrote godot/tests/sky/golden.json');
  fs.mkdirSync(DATA, { recursive: true });
  fs.writeFileSync(path.join(DATA, 'sky.json'), JSON.stringify({ sky: A.SKY, presets: A.PRESETS.sky, volclouds: A.PRESETS.volclouds || null, maxRidges: A.SKY_MAX_RIDGES, maxLandmarks: A.SKY_MAX_LANDMARKS }, null, 1) + '\n');
  fs.writeFileSync(path.join(DATA, 'noise64.bin'), Buffer.from(A.skyNoiseVolume(64)));
  if (A.skyDetailVolume) fs.writeFileSync(path.join(DATA, 'detail32.bin'), Buffer.from(A.skyDetailVolume(32)));
  console.log('wrote godot/data/sky/sky.json, noise64.bin and detail32.bin');
}
