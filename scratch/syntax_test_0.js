
// ================================================================= CORE — rand: one generator, one hash, one noise
// GODOT-PLAN.md Phase 2, item 1. Every number here is reproducible bit for bit in GDScript (krand.gd beside this
// file) because nothing in it calls Math.sin, Math.pow or any other library function whose last bits differ by
// engine: the stream and the hash are 32-bit integer arithmetic, and the noise is +, -, *, / and floor on doubles,
// in a fixed order. golden.json holds the vectors both engines are tested against (test-rand.js, test_rand.py).
//
//   KRAND.stream(seed)             a mulberry32 stream: the SAME numbers as the rng()/reseed() every Krator lineage
//                                  already uses (kits/ancients 10-core.js, core/biome 10-core-head.js), so a build
//                                  that moves its draws onto a stream moves no rubble
//     s.next()  [0,1)   s.u32()  integer   s.range(a,b)   s.int(a,b) inclusive   s.pick(arr)   s.chance(p)
//     s.state() / s.setState(u32)          for saving and resuming a stream
//   KRAND.hash(seed, a, b, c...)   u32 from a seed and any number of int32 values (floats are floored first)
//   KRAND.unit(u32)                [0,1)
//   KRAND.h3(x,y,z, seed)          [0,1) at an integer lattice point: the portable replacement for the lineages'
//                                  sin-based h3 (which a GDScript port cannot reproduce). Floats are floored.
//   KRAND.vnoise(x,y,z, seed)      value noise in [0,1]: the lineages' vnoise (smoothstep trilinear) on h3 above
//   KRAND.fbm(x,y,z, octaves, seed)  the lineages' fbm (octaves default 3, frequency x2.03, amplitude 1/f)
//   KRAND.cell(seed, ix, iz)       a seed for one placement cell, so a tile built alone draws what it draws in a
//                                  full build (biomes/WORLD.md: placement seeded by cell)
//   KRAND.child(seed, name)        a seed for a named sub-stream ('trees', 'rubble'...), no collisions to manage
//
// Ranges: lattice coordinates and hash inputs are int32 (|x| < 2^31). Seeds are taken as u32 (seed>>>0).
// The noise of a NEW seed is not the old sin-based noise: moving a build's terrain or textures onto it moves them
// (GODOT-PLAN.md section 7, "Moving rubble": one build at a time, with a screenshot set).
(function(root){
  'use strict';
  var imul=Math.imul;
  // murmur3's 32-bit finalizer: full avalanche
  function mix32(h){h^=h>>>16;h=imul(h,0x85ebca6b);h^=h>>>13;h=imul(h,0xc2b2ae35);h^=h>>>16;return h>>>0;}
  function step(h,v){h=imul(h^(v|0),0x9E3779B1);return (h<<13|h>>>19);}
  function hash(seed){var h=(seed>>>0)^0x2545F491,n=arguments.length-1;
    for(var i=1;i<=n;i++)h=step(h,Math.floor(arguments[i]));
    return mix32(h^n);}
  function hash3(seed,a,b,c){return mix32(step(step(step((seed>>>0)^0x2545F491,a),b),c)^3);}  // hash(seed,a,b,c), unrolled
  var INV=1/4294967296;
  function unit(u){return (u>>>0)*INV;}
  function h3(x,y,z,seed){return hash3(seed||0,Math.floor(x),Math.floor(y),Math.floor(z))*INV;}
  function vnoise(x,y,z,seed){seed=seed||0;
    var xi=Math.floor(x),yi=Math.floor(y),zi=Math.floor(z),xf=x-xi,yf=y-yi,zf=z-zi;
    var u=xf*xf*(3-2*xf),v=yf*yf*(3-2*yf),w=zf*zf*(3-2*zf);
    var a0=hash3(seed,xi,yi,zi)*INV,a1=hash3(seed,xi+1,yi,zi)*INV,b0=hash3(seed,xi,yi+1,zi)*INV,b1=hash3(seed,xi+1,yi+1,zi)*INV,
        c0=hash3(seed,xi,yi,zi+1)*INV,c1=hash3(seed,xi+1,yi,zi+1)*INV,d0=hash3(seed,xi,yi+1,zi+1)*INV,d1=hash3(seed,xi+1,yi+1,zi+1)*INV;
    var a=a0+(a1-a0)*u,b=b0+(b1-b0)*u,c=c0+(c1-c0)*u,d=d0+(d1-d0)*u;
    var e=a+(b-a)*v,f=c+(d-c)*v;return e+(f-e)*w;}
  function fbm(x,y,z,o,seed){o=o||3;var a=0,f=1,s=0;for(var i=0;i<o;i++){a+=vnoise(x*f,y*f,z*f,seed)/f;s+=1/f;f*=2.03;}return a/s;}
  function cell(seed,ix,iz){return hash3(seed,ix,iz,0x51ED);}
  function child(seed,name){var h=0x811C9DC5;name=String(name);   // FNV-1a over UTF-16 code units, then mixed with the seed
    for(var i=0;i<name.length;i++)h=imul(h^name.charCodeAt(i),0x01000193);
    return hash(seed,h|0);}
  function stream(seed){
    var s=seed>>>0;
    function u32(){s|=0;s=s+0x6D2B79F5|0;var t=imul(s^s>>>15,1|s);t=t+imul(t^t>>>7,61|t)^t;return (t^t>>>14)>>>0;}
    function next(){return u32()*INV;}
    return {next:next,u32:u32,
      range:function(a,b){return a+(b-a)*next();},
      int:function(a,b){return a+Math.floor(next()*(b-a+1));},
      pick:function(arr){return arr[Math.floor(next()*arr.length)%arr.length];},
      chance:function(p){return next()<p;},
      state:function(){return s>>>0;},setState:function(v){s=v>>>0;}};
  }
  root.KRAND={version:1,stream:stream,hash:hash,unit:unit,h3:h3,vnoise:vnoise,fbm:fbm,cell:cell,child:child,mix32:mix32};
})(typeof window!=='undefined'?window:globalThis);

// ================================================================= CORE — audio cues: what the game asks for by name
// A cue is a named sound ('sfx.combat.hit.metal') with several variants and how to vary them each time it plays
// (core/audio/PLAN.md section 4.1, step A3). Plain records and pure functions: no Web Audio, no DOM. Every random draw
// comes from KRAND.hash(seed, cue, play number, salt), so a seed replays the same picks in the lab and in Godot.
// Needs core/rand (KRAND). One shared object, KCUE.
//
//   KCUE.clean(rec)                 a cue with every field present and in range (records from a db are untrusted)
//   KCUE.validate(cue, clips)       problems, [] when the cue is usable (clips: catalogue records by id)
//   KCUE.state()                    a fresh play state: {n, recent, last, voices}
//   KCUE.fire(cue, st, t, seed)     one play at time t (seconds), or null while cooling down or at the voice cap.
//                                   -> {variant, clip, start, end, fx, pitch (semitones), gain (linear)}; updates st
//   KCUE.done(st)                   a voice ended (the host calls it), freeing a slot for maxVoices
//   KCUE.falloff(cue, dist)         gain for a listener dist metres away: 1 inside min, 0 beyond max
//
// A cue never plays the same variant as any of its last `noRepeat` plays (capped at variants - 1), so with two or more
// variants it never repeats back to back.
(function(root){
  var R=root.KRAND;
  var ID=/^[a-z0-9]+(\.[a-z0-9-]+)+$/;
  var BUSES=['sfx','ui','amb','voice','music'];
  var FX={vol:[0,1.5],pan:[-1,1],speed:[0.25,2],pitch:[-24,24],lowcut:[20,5000],highcut:[200,20000],q:[0,20],grit:[0,1],verb:[0,1],fadeIn:[0,30],fadeOut:[0,30]};
  function num(v,lo,hi,d){v=+v;return isFinite(v)?Math.min(hi,Math.max(lo,v)):d;}
  function pair(a,lo,hi,d){a=Array.isArray(a)?a:d;var x=num(a[0],lo,hi,d[0]),y=num(a[1],lo,hi,d[1]);return x<=y?[x,y]:[y,x];}
  function cleanFx(f){var o={};f=f||{};for(var k in FX)if(f[k]!=null&&isFinite(+f[k]))o[k]=num(f[k],FX[k][0],FX[k][1],0);if(f.reverse)o.reverse=true;return o;}
  function clean(r){
    r=r||{};
    var c={id:String(r.id||'').toLowerCase().slice(0,80),name:String(r.name||'').slice(0,80),category:String(r.category||'sfx.combat').slice(0,40),
      bus:BUSES.indexOf(r.bus)>=0?r.bus:'sfx',variants:[],pitch:pair(r.pitch,-12,12,[-1,1]),gainDb:pair(r.gainDb,-24,6,[-2,0]),
      noRepeat:Math.round(num(r.noRepeat,0,8,1)),cooldown:num(r.cooldown,0,10,0),maxVoices:Math.round(num(r.maxVoices,1,32,4)),
      priority:Math.round(num(r.priority,0,10,5)),distance:{min:num((r.distance||{}).min,0.1,100,2),max:num((r.distance||{}).max,1,500,40)},
      notes:String(r.notes||'').slice(0,1000)};
    if(c.distance.max<=c.distance.min)c.distance.max=c.distance.min+1;
    (Array.isArray(r.variants)?r.variants:[]).slice(0,32).forEach(function(v){
      v=v||{};var s=num(v.start,0,7200,0),e=num(v.end,0,7200,0);
      c.variants.push({clip:String(v.clip||'').slice(0,80),start:s,end:e>s?e:0,weight:num(v.weight,0.1,10,1),fx:cleanFx(v.fx),name:String(v.name||'').slice(0,80)});
    });
    return c;
  }
  function validate(c,clips){
    var p=[];clips=clips||{};
    if(!ID.test(c.id))p.push('id: dotted lower-case words, like sfx.combat.hit.metal');
    if(!c.variants.length)p.push('variants: a cue needs at least one');
    c.variants.forEach(function(v,i){
      var k=clips[v.clip];
      if(!k)p.push('variant '+(i+1)+': clip '+v.clip+' is not in the catalogue');
      else if(v.end&&k.duration&&v.start>=k.duration)p.push('variant '+(i+1)+': starts after the clip ends');
    });
    return p;
  }
  function idHash(s){var h=2166136261;for(var i=0;i<s.length;i++){h^=s.charCodeAt(i);h=Math.imul(h,16777619);}return h|0;}
  function state(){return{n:0,recent:[],last:-1e9,voices:0};}
  function fire(c,st,t,seed){
    var V=c.variants,len=V.length;
    if(!len)return null;
    if(t-st.last<c.cooldown)return null;
    if(st.voices>=c.maxVoices)return null;
    var h=idHash(c.id),u=function(salt){return R.unit(R.hash(seed>>>0,h,st.n,salt));};
    var avoid=Math.min(c.noRepeat,len-1),blocked=st.recent.slice(-avoid||len);
    if(!avoid)blocked=[];
    var total=0,i;
    for(i=0;i<len;i++)if(blocked.indexOf(i)<0)total+=V[i].weight;
    var r=u(1)*total,pick=-1;
    for(i=0;i<len;i++){if(blocked.indexOf(i)>=0)continue;r-=V[i].weight;if(r<0){pick=i;break;}}
    if(pick<0)for(i=len-1;i>=0;i--)if(blocked.indexOf(i)<0){pick=i;break;}
    var v=V[pick],pitch=c.pitch[0]+u(2)*(c.pitch[1]-c.pitch[0]),db=c.gainDb[0]+u(3)*(c.gainDb[1]-c.gainDb[0]);
    st.n++;st.last=t;st.voices++;st.recent.push(pick);if(st.recent.length>8)st.recent.shift();
    return{variant:pick,clip:v.clip,start:v.start,end:v.end,fx:v.fx,pitch:pitch+(v.fx.pitch||0),gain:Math.pow(10,db/20)*(v.fx.vol!=null?v.fx.vol:1)};
  }
  function done(st){if(st.voices>0)st.voices--;}
  function falloff(c,d){
    var a=c.distance.min,b=c.distance.max;
    if(!(d>a))return 1;if(d>=b)return 0;
    var inv=a/d,edge=(b-d)/(b-a);
    return inv*Math.min(1,edge*4);
  }
  root.KCUE={clean:clean,validate:validate,state:state,fire:fire,done:done,falloff:falloff,BUSES:BUSES,FX:FX};
})(typeof window!=='undefined'?window:globalThis);

// ================================================================= CORE — soundscapes and biome blending
// A soundscape is a biome's or region's acoustic background (core/audio/PLAN.md section 4.3, step A4).
// Plain records and pure functions: no Web Audio, no DOM.
//
// Features:
//   - Curves over the 24-hour day (dawn chorus, midday heat, night cicadas) with cyclic interpolation.
//   - Weather curves over rain, wind, and fog (rain beds swell with downpours; insects mute during storms).
//   - Biome blending: mixes multiple active biomes by their blend weights (e.g. hyperjungle crossfading into savannah).
//   - Deterministic call scheduling using KRAND: reproducible seeded playback for the lab, simulation, and game engines.
//
// Needs core/rand (KRAND). One shared object, KSOUNDSCAPE.

(function(root) {
  var R = root.KRAND;

  function num(v, lo, hi, d) {
    v = +v;
    return isFinite(v) ? Math.min(hi, Math.max(lo, v)) : d;
  }

  function clamp(v, lo, hi) {
    return Math.min(hi, Math.max(lo, v));
  }

  // Linear interpolation on a sorted 2D curve [[x, y], ...], with optional cyclic wrapping for hours (x in 0..24)
  function evalCurve(points, x, cyclicMax) {
    if (!Array.isArray(points) || !points.length) return 1.0;
    if (points.length === 1) return clamp(num(points[0][1], 0, 1, 1), 0, 1);

    var pts = points.slice().sort(function(a, b) { return a[0] - b[0]; });

    if (cyclicMax > 0) {
      x = ((x % cyclicMax) + cyclicMax) % cyclicMax;
      // If x is before first point or after last point, interpolate across the cyclic boundary
      var first = pts[0], last = pts[pts.length - 1];
      if (x < first[0]) {
        var span = (first[0] + (cyclicMax - last[0]));
        var t = (x + (cyclicMax - last[0])) / span;
        return clamp(last[1] + t * (first[1] - last[1]), 0, 1);
      }
      if (x > last[0]) {
        var span2 = (first[0] + (cyclicMax - last[0]));
        var t2 = (x - last[0]) / span2;
        return clamp(last[1] + t2 * (first[1] - last[1]), 0, 1);
      }
    } else {
      if (x <= pts[0][0]) return clamp(pts[0][1], 0, 1);
      if (x >= pts[pts.length - 1][0]) return clamp(pts[pts.length - 1][1], 0, 1);
    }

    // Standard linear interpolation between bounding points
    for (var i = 0; i < pts.length - 1; i++) {
      var p0 = pts[i], p1 = pts[i + 1];
      if (x >= p0[0] && x <= p1[0]) {
        var range = p1[0] - p0[0];
        if (range <= 0) return clamp(p0[1], 0, 1);
        var f = (x - p0[0]) / range;
        return clamp(p0[1] + f * (p1[1] - p0[1]), 0, 1);
      }
    }
    return 1.0;
  }

  // Evaluates hour weight [0..1] cyclically over 24 hours
  function evalHour(curve, hour) {
    return evalCurve(curve, hour, 24);
  }

  // Evaluates weather weight [0..1] against atmos state { rain, wind, fog }
  function evalWeather(curves, atmos) {
    if (!curves || typeof curves !== 'object') return 1.0;
    atmos = atmos || {};
    var w = 1.0;
    if (curves.rain) w *= evalCurve(curves.rain, num(atmos.rain, 0, 1, 0), 0);
    if (curves.wind) w *= evalCurve(curves.wind, num(atmos.wind, 0, 3, 1), 0);
    if (curves.fog)  w *= evalCurve(curves.fog,  num(atmos.fog,  0, 1, 0), 0);
    return clamp(w, 0, 1);
  }

  function cleanTrack(t) {
    t = t || {};
    return {
      id: String(t.id || '').slice(0, 80),
      name: String(t.name || '').slice(0, 80),
      clip: String(t.clip || '').slice(0, 80),
      mode: t.mode === 'bed' ? 'bed' : 'events',
      vol: num(t.vol, 0, 2, 0.8),
      pan: num(t.pan, -1, 1, 0),
      speed: num(t.speed, 0.25, 2, 1),
      pitch: num(t.pitch, -24, 24, 0),
      loopXf: num(t.loopXf, 0, 10, 0),
      reverse: !!t.reverse,
      start: num(t.start, 0, 7200, 0),
      end: num(t.end, 0, 7200, 0),
      fadeIn: num(t.fadeIn, 0, 30, 0.05),
      fadeOut: num(t.fadeOut, 0, 30, 0.05),
      // Timed calls parameters
      first: num(t.first, 0, 300, 1),
      every: num(t.every, 0.5, 300, 8),
      jitter: num(t.jitter, 0, 150, 3),
      chance: num(t.chance, 0, 1, 1),
      maxLen: num(t.maxLen, 0, 600, 0),
      rPitch: num(t.rPitch, 0, 12, 0),
      rVol: num(t.rVol, 0, 1, 0),
      rPan: num(t.rPan, 0, 1, 0),
      // Modulation curves
      biome: String(t.biome || '').toLowerCase().slice(0, 80),
      hourCurve: Array.isArray(t.hourCurve) ? t.hourCurve.slice() : null,
      weatherCurve: t.weatherCurve && typeof t.weatherCurve === 'object' ? JSON.parse(JSON.stringify(t.weatherCurve)) : null
    };
  }

  function clean(s) {
    s = s || {};
    var out = {
      id: String(s.id || '').toLowerCase().slice(0, 80),
      name: String(s.name || '').slice(0, 80),
      biome: String(s.biome || '').toLowerCase().slice(0, 80),
      space: num(s.space, 0.5, 6, 2.5),
      tracks: []
    };
    (Array.isArray(s.tracks) ? s.tracks : []).forEach(function(t) {
      out.tracks.push(cleanTrack(t));
    });
    return out;
  }

  function validate(s, clips) {
    var errs = [];
    clips = clips || {};
    if (!s.id) errs.push('id: missing soundscape id');
    if (!s.tracks.length) errs.push('tracks: soundscape must have at least one track');
    s.tracks.forEach(function(t, idx) {
      if (!t.clip) errs.push('track ' + (idx + 1) + ': missing clip id');
      else if (clips && Object.keys(clips).length && !clips[t.clip]) {
        errs.push('track ' + (idx + 1) + ': clip "' + t.clip + '" not found in catalogue');
      }
    });
    return errs;
  }

  // Blends multiple soundscapes by weights, hour of day, and weather conditions
  // soundscapeMap: { [biomeKey]: soundscape }
  // blendWeights:  { [biomeKey]: weight }
  // hour: 0..24
  // atmos: { rain: 0..1, wind: 0..3, fog: 0..1 }
  function blend(soundscapeMap, blendWeights, hour, atmos) {
    soundscapeMap = soundscapeMap || {};
    blendWeights = blendWeights || {};
    hour = num(hour, 0, 24, 12);
    atmos = atmos || {};

    var activeBiomes = Object.keys(soundscapeMap).filter(function(b) {
      return (blendWeights[b] || 0) > 0.001;
    });

    // Normalize weights
    var totalWeight = 0;
    activeBiomes.forEach(function(b) { totalWeight += blendWeights[b]; });
    if (totalWeight <= 0) totalWeight = 1;

    var activeTracks = [];

    activeBiomes.forEach(function(biomeKey) {
      var s = soundscapeMap[biomeKey];
      if (!s) return;
      var biomeW = (blendWeights[biomeKey] || 0) / totalWeight;

      (s.tracks || []).forEach(function(t) {
        var hW = evalHour(t.hourCurve, hour);
        var wW = evalWeather(t.weatherCurve, atmos);
        var effectiveWeight = biomeW * hW * wW;

        if (effectiveWeight > 0.001) {
          activeTracks.push({
            biome: biomeKey,
            track: t,
            effectiveGain: t.vol * effectiveWeight,
            effectiveChance: clamp(t.chance * effectiveWeight, 0, 1),
            hourWeight: hW,
            weatherWeight: wW,
            biomeWeight: biomeW
          });
        }
      });
    });

    return {
      hour: hour,
      atmos: atmos,
      activeBiomes: activeBiomes,
      tracks: activeTracks
    };
  }

  // Deterministic calculation of next event time and randomized params using KRAND
  function nextCall(track, lastTime, seed, callIndex) {
    seed = (seed >>> 0);
    callIndex = (callIndex >>> 0);
    var h0 = R ? R.hash(seed, 0x5055, callIndex, 1) : Math.random() * 0xffffffff;
    var h1 = R ? R.hash(seed, 0x5055, callIndex, 2) : Math.random() * 0xffffffff;
    var h2 = R ? R.hash(seed, 0x5055, callIndex, 3) : Math.random() * 0xffffffff;
    var h3 = R ? R.hash(seed, 0x5055, callIndex, 4) : Math.random() * 0xffffffff;

    var u0 = R ? R.unit(h0) : Math.random();
    var u1 = R ? R.unit(h1) : Math.random();
    var u2 = R ? R.unit(h2) : Math.random();
    var u3 = R ? R.unit(h3) : Math.random();

    // Check chance
    var skip = u0 > (track.chance != null ? track.chance : 1.0);

    // Jittered interval
    var interval = track.every + (u1 - 0.5) * 2 * track.jitter;
    interval = Math.max(0.1, interval);
    var time = (lastTime < 0 ? track.first : lastTime + interval);

    // Random variation
    var dPitch = (u2 - 0.5) * 2 * (track.rPitch || 0);
    var dVol = 1.0 + (u3 - 0.5) * 2 * (track.rVol || 0);
    var dPan = (u0 - 0.5) * 2 * (track.rPan || 0);

    return {
      time: Math.round(time * 1000) / 1000,
      skip: skip,
      pitch: clamp(track.pitch + dPitch, -24, 24),
      vol: clamp(track.vol * dVol, 0, 2),
      pan: clamp(track.pan + dPan, -1, 1)
    };
  }

  var mod = {
    clean: clean,
    validate: validate,
    cleanTrack: cleanTrack,
    evalCurve: evalCurve,
    evalHour: evalHour,
    evalWeather: evalWeather,
    blend: blend,
    nextCall: nextCall
  };

  root.KSOUNDSCAPE = mod;
  if (typeof module !== 'undefined' && module.exports) module.exports = mod;
})(typeof window !== 'undefined' ? window : global);

// ================================================================= CORE — music director (ambient & combat)
// Pure functional music state machine and scheduler (core/audio/PLAN.md section 4.4, step A5).
// Plain records and pure functions: no Web Audio, no DOM.
//
// Key mechanics (Kenshi-style sparse adaptive music):
//   - Pure functional director: step(state, inputs, dt) -> { state, commands }
//   - Sparse ambient music: pieces composed of combinable stems (pad, melody, texture)
//   - Regional arrival triggers & long randomized silences (min..max min, scaled by player frequency)
//   - Evaluates hour & weather curves; strict no-repeat window
//   - Ambient soundscape ducking (-4 dB to -6 dB) during music
//   - Adaptive synchronized combat beats (intensity 1 skirmish -> intensity 2 battle)
//   - Instant ambient fade-out on combat entry; hold tail on combat disengagement
//   - Deterministic 24-hour simulation helper: simulateDay()
//
// Needs core/rand (KRAND). One shared object, KMUSIC.

(function(root) {
  var R = root.KRAND;

  function num(v, lo, hi, d) {
    v = +v;
    return isFinite(v) ? Math.min(hi, Math.max(lo, v)) : d;
  }

  function clamp(v, lo, hi) {
    return Math.min(hi, Math.max(lo, v));
  }

  // Linear curve evaluation with optional cyclic wrapping for hour (0..24)
  function evalCurve(points, x, cyclicMax) {
    if (!Array.isArray(points) || !points.length) return 1.0;
    if (points.length === 1) return clamp(num(points[0][1], 0, 1, 1), 0, 1);

    var pts = points.slice().sort(function(a, b) { return a[0] - b[0]; });

    if (cyclicMax > 0) {
      x = ((x % cyclicMax) + cyclicMax) % cyclicMax;
      var first = pts[0], last = pts[pts.length - 1];
      if (x < first[0]) {
        var span = (first[0] + (cyclicMax - last[0]));
        var t = (x + (cyclicMax - last[0])) / span;
        return clamp(last[1] + t * (first[1] - last[1]), 0, 1);
      }
      if (x > last[0]) {
        var span2 = (first[0] + (cyclicMax - last[0]));
        var t2 = (x - last[0]) / span2;
        return clamp(last[1] + t2 * (first[1] - last[1]), 0, 1);
      }
    } else {
      if (x <= pts[0][0]) return clamp(pts[0][1], 0, 1);
      if (x >= pts[pts.length - 1][0]) return clamp(pts[pts.length - 1][1], 0, 1);
    }

    for (var i = 0; i < pts.length - 1; i++) {
      var p0 = pts[i], p1 = pts[i + 1];
      if (x >= p0[0] && x <= p1[0]) {
        var range = p1[0] - p0[0];
        if (range <= 0) return clamp(p0[1], 0, 1);
        var f = (x - p0[0]) / range;
        return clamp(p0[1] + f * (p1[1] - p0[1]), 0, 1);
      }
    }
    return 1.0;
  }

  function evalHour(curve, hour) {
    return evalCurve(curve, hour, 24);
  }

  function evalWeather(curves, atmos) {
    if (!curves || typeof curves !== 'object') return 1.0;
    atmos = atmos || {};
    var w = 1.0;
    if (curves.rain) w *= evalCurve(curves.rain, num(atmos.rain, 0, 1, 0), 0);
    if (curves.wind) w *= evalCurve(curves.wind, num(atmos.wind, 0, 3, 1), 0);
    if (curves.fog)  w *= evalCurve(curves.fog,  num(atmos.fog,  0, 1, 0), 0);
    return clamp(w, 0, 1);
  }

  // Deterministic PRNG helper
  function nextRand(seed, stepIndex, salt) {
    seed = (seed >>> 0);
    stepIndex = (stepIndex >>> 0);
    salt = (salt >>> 0);
    if (R && R.hash && R.unit) {
      return R.unit(R.hash(seed, 0x4d55, stepIndex, salt));
    }
    // Fallback Mulberry32 PRNG
    var t = (seed + stepIndex * 0x6d2b79f5 + salt * 0x9e3779b9) >>> 0;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  }

  function cleanStem(s) {
    s = s || {};
    return {
      id: String(s.id || 'stem').slice(0, 80),
      name: String(s.name || s.id || '').slice(0, 80),
      clip: String(s.clip || '').slice(0, 80),
      role: ['pad', 'melody', 'texture', 'percussion', 'bass', 'lead'].indexOf(s.role) >= 0 ? s.role : 'pad',
      vol: num(s.vol, 0, 2, 0.8),
      chance: num(s.chance, 0, 1, 1.0)
    };
  }

  function cleanPiece(p) {
    p = p || {};
    return {
      id: String(p.id || '').slice(0, 80),
      name: String(p.name || p.id || '').slice(0, 80),
      biome: String(p.biome || 'hyperjungle').slice(0, 80),
      biomes: Array.isArray(p.biomes) ? p.biomes.map(function(b) { return String(b).slice(0, 80); }) : [String(p.biome || 'hyperjungle')],
      stems: Array.isArray(p.stems) ? p.stems.map(cleanStem) : [],
      dur: num(p.dur, 10, 300, 60),
      fadeIn: num(p.fadeIn, 0.5, 15, 4.0),
      fadeOut: num(p.fadeOut, 0.5, 15, 3.0),
      hourWeight: Array.isArray(p.hourWeight) ? p.hourWeight : null,
      weatherWeight: p.weatherWeight && typeof p.weatherWeight === 'object' ? p.weatherWeight : null,
      isArrivalStinger: !!p.isArrivalStinger,
      tags: Array.isArray(p.tags) ? p.tags.slice() : []
    };
  }

  function cleanCombatBeat(b) {
    b = b || {};
    return {
      id: String(b.id || '').slice(0, 80),
      name: String(b.name || b.id || '').slice(0, 80),
      biome: String(b.biome || 'hyperjungle').slice(0, 80),
      bpm: num(b.bpm, 60, 200, 120),
      barLen: num(b.barLen, 1, 8, 4),
      stems: {
        percussion: String(b.stems && b.stems.percussion ? b.stems.percussion : '').slice(0, 80),
        bass: String(b.stems && b.stems.bass ? b.stems.bass : '').slice(0, 80),
        lead: String(b.stems && b.stems.lead ? b.stems.lead : '').slice(0, 80)
      },
      tailClip: String(b.tailClip || '').slice(0, 80),
      holdTime: num(b.holdTime, 1, 20, 5.0)
    };
  }

  function cleanConfig(c) {
    c = c || {};
    return {
      minSilence: num(c.minSilence, 10, 3600, 180),  // 3 minutes min silence
      maxSilence: num(c.maxSilence, 30, 7200, 600),  // 10 minutes max silence
      arrivalChance: num(c.arrivalChance, 0, 1, 0.5),// 50% chance on new region arrival
      arrivalCooldown: num(c.arrivalCooldown, 10, 1800, 180), // 3 min between arrival stingers
      noRepeatMemory: num(c.noRepeatMemory, 1, 10, 3), // remember last N pieces
      ambienceDuckAmbient: num(c.ambienceDuckAmbient, 0, 1, 0.60), // -4.4 dB while ambient plays
      ambienceDuckCombat: num(c.ambienceDuckCombat, 0, 1, 0.50)   // -6.0 dB during combat
    };
  }

  function createState(seed, config) {
    seed = (seed >>> 0) || 12345;
    var cfg = cleanConfig(config);
    var firstSilence = cfg.minSilence + nextRand(seed, 0, 1) * (cfg.maxSilence - cfg.minSilence);
    return {
      seed: seed,
      stepCount: 0,
      time: 0,
      config: cfg,
      silenceTimer: firstSilence,
      activeAmbient: null, // { pieceId, stems, elapsed, dur, fadeIn, fadeOut }
      recentPieces: [],   // ring buffer of piece IDs
      combat: {
        active: false,
        intensity: 0,
        currentBeatId: null,
        activeStems: [],
        holdTimer: 0
      },
      lastRegion: null,
      arrivalCooldownTimer: 0,
      indoors: false,
      busDuck: 1.0
    };
  }

  // Evaluates how suitable an ambient piece is given hour, weather, and active biomes
  function pieceScore(p, biomes, hour, weather) {
    var bWeight = 0;
    if (typeof biomes === 'string') {
      bWeight = p.biomes.indexOf(biomes) >= 0 ? 1.0 : 0.0;
    } else if (biomes && typeof biomes === 'object') {
      for (var k in biomes) {
        if (p.biomes.indexOf(k) >= 0) {
          bWeight = Math.max(bWeight, +biomes[k] || 0);
        }
      }
    } else {
      bWeight = 1.0;
    }
    if (bWeight <= 0.001) return 0;

    var hWeight = p.hourWeight ? evalHour(p.hourWeight, hour) : 1.0;
    var wWeight = p.weatherWeight ? evalWeather(p.weatherWeight, weather) : 1.0;

    return bWeight * hWeight * wWeight;
  }

  // Pure director step function
  // step(state, inputs, dt) -> { state: nextState, commands: [] }
  function step(state, inputs, dt) {
    inputs = inputs || {};
    dt = Math.max(0, +dt || 0);

    // Deep clone state to ensure pure immutability
    var s = {
      seed: state.seed,
      stepCount: state.stepCount + 1,
      time: state.time + dt,
      config: state.config,
      silenceTimer: state.silenceTimer,
      activeAmbient: state.activeAmbient ? Object.assign({}, state.activeAmbient) : null,
      recentPieces: state.recentPieces.slice(),
      combat: {
        active: state.combat.active,
        intensity: state.combat.intensity,
        currentBeatId: state.combat.currentBeatId,
        activeStems: state.combat.activeStems.slice(),
        holdTimer: state.combat.holdTimer
      },
      lastRegion: state.lastRegion,
      arrivalCooldownTimer: Math.max(0, state.arrivalCooldownTimer - dt),
      indoors: state.indoors,
      busDuck: state.busDuck
    };

    var commands = [];
    var pieces = Array.isArray(inputs.pieces) ? inputs.pieces : [];
    var combatBeats = inputs.combatBeats || {};
    var combatIntensity = clamp(Math.round(+inputs.combatIntensity || 0), 0, 2);
    var biomes = inputs.biomes || 'hyperjungle';
    var hour = num(inputs.hour, 0, 24, 12);
    var weather = inputs.weather || { rain: 0, wind: 0.5, fog: 0 };
    var frequency = clamp(num(inputs.frequency, 0.1, 4.0, 1.0), 0.1, 4.0);
    var region = inputs.region ? String(inputs.region) : null;
    var isIndoors = !!inputs.indoors;

    // 1. Snapshot changes (indoors / outdoors)
    if (isIndoors !== s.indoors) {
      s.indoors = isIndoors;
      commands.push({
        type: 'set_snapshot',
        snapshot: isIndoors ? 'indoors' : 'default',
        fadeTime: 1.5
      });
    }

    // 2. Combat handling (highest priority)
    var primaryBiome = typeof biomes === 'string' ? biomes : Object.keys(biomes)[0] || 'hyperjungle';
    var beat = null;
    if (Array.isArray(combatBeats)) {
      beat = combatBeats.find(function(b) { return b.biome === primaryBiome; }) || combatBeats[0];
    } else {
      beat = combatBeats[primaryBiome] || combatBeats[Object.keys(combatBeats)[0]];
    }

    if (combatIntensity > 0) {
      // If ambient music is playing, interrupt it immediately
      if (s.activeAmbient) {
        commands.push({
          type: 'fade_ambient',
          pieceId: s.activeAmbient.pieceId,
          fadeOut: 1.0
        });
        s.activeAmbient = null;
      }

      // Determine required stems for intensity level
      var targetStems = [];
      if (combatIntensity >= 1) targetStems.push('percussion');
      if (combatIntensity >= 2) {
        targetStems.push('bass');
        targetStems.push('lead');
      }

      if (!s.combat.active) {
        // Entering combat
        s.combat.active = true;
        s.combat.intensity = combatIntensity;
        s.combat.currentBeatId = beat ? beat.id : 'combat.default';
        s.combat.activeStems = targetStems;
        s.combat.holdTimer = 0;

        commands.push({
          type: 'start_combat_beat',
          beatId: s.combat.currentBeatId,
          intensity: combatIntensity,
          stems: targetStems.map(function(role) {
            return { role: role, clip: beat && beat.stems ? beat.stems[role] : '' };
          }),
          bpm: beat ? beat.bpm : 120
        });

        // Duck ambience bus for combat
        s.busDuck = s.config.ambienceDuckCombat;
        commands.push({
          type: 'duck_bus',
          bus: 'ambience',
          targetGain: s.busDuck,
          fadeTime: 0.5
        });
      } else if (s.combat.intensity !== combatIntensity) {
        // Combat intensity transition (skirmish <-> battle)
        var addStems = targetStems.filter(function(st) { return s.combat.activeStems.indexOf(st) < 0; });
        var removeStems = s.combat.activeStems.filter(function(st) { return targetStems.indexOf(st) < 0; });

        s.combat.intensity = combatIntensity;
        s.combat.activeStems = targetStems;
        s.combat.holdTimer = 0;

        commands.push({
          type: 'update_combat_stems',
          beatId: s.combat.currentBeatId,
          intensity: combatIntensity,
          addStems: addStems.map(function(role) {
            return { role: role, clip: beat && beat.stems ? beat.stems[role] : '' };
          }),
          removeStems: removeStems
        });
      }
    } else {
      // combatIntensity is 0
      if (s.combat.active) {
        if (s.combat.holdTimer <= 0) {
          // Begin combat hold tail
          s.combat.holdTimer = (beat ? beat.holdTime : 4.0);
        } else {
          s.combat.holdTimer -= dt;
          if (s.combat.holdTimer <= 0) {
            // Combat beat finishes on hold tail
            commands.push({
              type: 'stop_combat_beat',
              beatId: s.combat.currentBeatId,
              tailClip: beat ? beat.tailClip : null,
              fadeOut: 2.0
            });

            s.combat.active = false;
            s.combat.intensity = 0;
            s.combat.currentBeatId = null;
            s.combat.activeStems = [];
            s.combat.holdTimer = 0;

            // Restore ambience bus
            s.busDuck = 1.0;
            commands.push({
              type: 'duck_bus',
              bus: 'ambience',
              targetGain: 1.0,
              fadeTime: 2.0
            });

            // Set silence pause so music doesn't jump in immediately after combat ends
            var postCombatPause = (s.config.minSilence * 0.5) / frequency;
            s.silenceTimer = Math.max(s.silenceTimer, postCombatPause);
          }
        }
      }
    }

    // 3. Ambient music handling (only when combat is completely inactive)
    if (!s.combat.active) {
      if (s.activeAmbient) {
        // Advance current playing ambient piece
        s.activeAmbient.elapsed += dt;
        if (s.activeAmbient.elapsed >= s.activeAmbient.dur) {
          // Ambient piece finished naturally
          commands.push({
            type: 'stop_ambient',
            pieceId: s.activeAmbient.pieceId
          });

          s.activeAmbient = null;

          // Restore ambience bus
          s.busDuck = 1.0;
          commands.push({
            type: 'duck_bus',
            bus: 'ambience',
            targetGain: 1.0,
            fadeTime: 3.0
          });

          // Roll fresh silence timer
          var rNext = nextRand(s.seed, s.stepCount, 11);
          var nextSil = (s.config.minSilence + rNext * (s.config.maxSilence - s.config.minSilence)) / frequency;
          s.silenceTimer = nextSil;
        }
      } else {
        // No ambient piece currently playing
        var triggerPiece = false;

        // Check regional arrival
        if (region && s.lastRegion && region !== s.lastRegion) {
          if (s.arrivalCooldownTimer <= 0) {
            var rArrival = nextRand(s.seed, s.stepCount, 21);
            if (rArrival < s.config.arrivalChance) {
              triggerPiece = true;
              s.arrivalCooldownTimer = s.config.arrivalCooldown;
            }
          }
        }
        s.lastRegion = region;

        if (!triggerPiece) {
          s.silenceTimer -= dt;
          if (s.silenceTimer <= 0) {
            triggerPiece = true;
          }
        }

        if (triggerPiece && pieces.length > 0) {
          // Filter candidate pieces matching biome suitability
          var scored = [];
          for (var i = 0; i < pieces.length; i++) {
            var p = pieces[i];
            var score = pieceScore(p, biomes, hour, weather);
            if (score > 0.01) {
              var isRecent = s.recentPieces.indexOf(p.id) >= 0;
              scored.push({ piece: p, score: score, isRecent: isRecent });
            }
          }

          // Strict no-repeat window: prefer non-recent candidates
          var pool = scored.filter(function(x) { return !x.isRecent; });
          if (!pool.length) pool = scored; // If all pieces exhausted, reset pool

          if (pool.length > 0) {
            // Weighted selection
            var totalScore = pool.reduce(function(sum, x) { return sum + x.score; }, 0);
            var rPick = nextRand(s.seed, s.stepCount, 33) * totalScore;
            var picked = pool[0].piece;
            var acc = 0;
            for (var j = 0; j < pool.length; j++) {
              acc += pool[j].score;
              if (rPick <= acc) { picked = pool[j].piece; break; }
            }

            // Roll active stems for the piece
            var activeStems = [];
            for (var k = 0; k < picked.stems.length; k++) {
              var stem = picked.stems[k];
              var rStem = nextRand(s.seed, s.stepCount, 100 + k);
              if (stem.role === 'pad' || rStem <= stem.chance) {
                activeStems.push({
                  id: stem.id,
                  clip: stem.clip,
                  role: stem.role,
                  vol: stem.vol
                });
              }
            }
            if (!activeStems.length && picked.stems.length > 0) {
              activeStems.push(picked.stems[0]); // Always at least one stem
            }

            s.activeAmbient = {
              pieceId: picked.id,
              stems: activeStems,
              elapsed: 0,
              dur: picked.dur,
              fadeIn: picked.fadeIn,
              fadeOut: picked.fadeOut
            };

            // Update recent pieces FIFO
            s.recentPieces.push(picked.id);
            while (s.recentPieces.length > s.config.noRepeatMemory) {
              s.recentPieces.shift();
            }

            commands.push({
              type: 'start_ambient',
              pieceId: picked.id,
              name: picked.name,
              stems: activeStems,
              fadeIn: picked.fadeIn,
              dur: picked.dur
            });

            // Duck ambience bus while ambient music plays
            s.busDuck = s.config.ambienceDuckAmbient;
            commands.push({
              type: 'duck_bus',
              bus: 'ambience',
              targetGain: s.busDuck,
              fadeTime: picked.fadeIn
            });
          }
        }
      }
    }

    return {
      state: s,
      commands: commands
    };
  }

  // Fast deterministic 24-hour simulation helper
  // simulateDay(config, scenario) -> { timeline, stats }
  function simulateDay(seed, pieces, combatBeats, scenario, config) {
    scenario = scenario || {};
    var dt = num(scenario.dt, 1, 60, 5); // 5-second steps by default
    var totalSeconds = 24 * 3600;        // 24 game hours = 86400s
    var state = createState(seed, config);

    var timeline = [];
    var totalAmbientCount = 0;
    var totalCombatCount = 0;
    var totalAmbienceDuckedTime = 0;
    var noRepeatViolations = 0;
    var silenceDurations = [];
    var lastSilenceStart = 0;

    var events = Array.isArray(scenario.events) ? scenario.events.slice().sort(function(a, b) { return a.t - b.t; }) : [];
    var currentCombat = 0;
    var currentRegion = scenario.startRegion || 'hyperjungle.canopy';
    var currentBiomes = scenario.startBiomes || { hyperjungle: 1.0 };
    var currentHour = num(scenario.startHour, 0, 24, 6.0);
    var currentWeather = scenario.startWeather || { rain: 0, wind: 0.3, fog: 0 };

    var eventIdx = 0;

    for (var t = 0; t < totalSeconds; t += dt) {
      // Check scheduled scenario events
      while (eventIdx < events.length && events[eventIdx].t <= t) {
        var ev = events[eventIdx++];
        if (ev.combat != null) currentCombat = ev.combat;
        if (ev.region) currentRegion = ev.region;
        if (ev.biomes) currentBiomes = ev.biomes;
        if (ev.weather) currentWeather = ev.weather;
      }

      // Time progression: 24h wraps cyclically
      var gameHour = ((currentHour + (t / 3600)) % 24);

      var inputs = {
        biomes: currentBiomes,
        hour: gameHour,
        weather: currentWeather,
        indoors: !!scenario.indoors,
        combatIntensity: currentCombat,
        region: currentRegion,
        frequency: scenario.frequency || 1.0,
        pieces: pieces,
        combatBeats: combatBeats
      };

      var res = step(state, inputs, dt);
      state = res.state;

      if (state.busDuck < 1.0) totalAmbienceDuckedTime += dt;

      // Log commands and key milestones
      if (res.commands.length > 0) {
        for (var c = 0; c < res.commands.length; c++) {
          var cmd = res.commands[c];
          if (cmd.type === 'start_ambient') {
            totalAmbientCount++;
            var sil = t - lastSilenceStart;
            if (lastSilenceStart > 0) silenceDurations.push(sil);
          } else if (cmd.type === 'stop_ambient') {
            lastSilenceStart = t;
          } else if (cmd.type === 'start_combat_beat') {
            totalCombatCount++;
          }
        }

        timeline.push({
          t: t,
          hour: Math.round(gameHour * 100) / 100,
          region: currentRegion,
          combat: currentCombat,
          commands: res.commands,
          activeAmbient: state.activeAmbient ? state.activeAmbient.pieceId : null,
          activeCombat: state.combat.active,
          busDuck: state.busDuck
        });
      }
    }

    var avgSilence = silenceDurations.length > 0 ?
      silenceDurations.reduce(function(a, b) { return a + b; }, 0) / silenceDurations.length : 0;

    return {
      timeline: timeline,
      finalState: state,
      stats: {
        totalAmbientPieces: totalAmbientCount,
        totalCombatEngagements: totalCombatCount,
        avgSilenceSeconds: Math.round(avgSilence),
        totalAmbienceDuckedSeconds: Math.round(totalAmbienceDuckedTime),
        noRepeatViolations: noRepeatViolations
      }
    };
  }

  var mod = {
    evalCurve: evalCurve,
    evalHour: evalHour,
    evalWeather: evalWeather,
    cleanStem: cleanStem,
    cleanPiece: cleanPiece,
    cleanCombatBeat: cleanCombatBeat,
    cleanConfig: cleanConfig,
    createState: createState,
    step: step,
    simulateDay: simulateDay
  };

  root.KMUSIC = mod;
  if (typeof module !== 'undefined' && module.exports) module.exports = mod;
})(typeof window !== 'undefined' ? window : global);

