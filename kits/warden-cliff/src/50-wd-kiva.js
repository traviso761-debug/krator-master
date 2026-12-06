// prefix: wd
// ================================================================= wd_cliff_kiva: the Hall of Heroes' round kiva, on a Warden ledge
// The kiva is the Hall's own shape, drawn by kits/kimr/src/45-km-kiva.js (kmKiva, the JS twin of godot/kimr/km_arch.gd
// round_kiva), read in place: the stone drum on its plinth, the bench ring, the lintel ring, the hearth and its deflector, the dome
// corbelled to its hatch, the ladder out of it. The Wardens build it in carved sandstone with the dome plastered in yellow ochre
// (no glyptodont shell on the South Rim), its back half in a niche cut into the riser, a paved forecourt with a low parapet before
// it and the ventilator shaft beside its door.
// Def: wd-kiva (v 0 a clan's kiva, radius 4.2; v 1 the town's great kiva, 6.2).
const WD_KIVA_KEYS={wall:'sand',bench:'plaster',lintel:'sand',dome:'plaster',floor:'floor',ember:'glow'};
function wdKivaBuild(D){const S={niche:0,beds:0,kiva:0},K=D.K,r=K.rad,oz=D.off[1];wdRegister(D.parts,0,oz);
 W(0,0,oz,0,()=>{const C=D.cliff,Q=D.niche+2,hw=D.Wc/2,zb=-D.niche-4;
  /* the riser either side and behind the niche */
  S.beds+=wdBeds(C,-hw,-Q,zb,0,0,C.y1)+wdBeds(C,Q,hw,zb,0,0,C.y1)+wdBeds(C,-Q,Q,zb,-Q,0,C.y1);
  /* the niche: sixteen quads from its arc out to the square round it, bed by bed (the square's corners fall on segment ends) */
  for(let i=0;i<16;i++){const a0=Math.PI+i*Math.PI/16,a1=a0+Math.PI/16,io=a=>[Math.cos(a)*D.niche,Math.sin(a)*D.niche],
    ou=a=>{const c=Math.cos(a),s=Math.sin(a),t=Math.min(Math.abs(c)>1e-6?Q/Math.abs(c):1e9,Math.abs(s)>1e-6?Q/Math.abs(s):1e9);return [c*t,s*t];};
   const q=wdCCW([io(a0),io(a1),ou(a1),ou(a0)]);for(const b of C.beds)prism('cliff',q,b.y0,b.y1,wdPal(b.dark?'cliffD':'cliff'));S.niche++;}
  /* the forecourt: its paving, the low parapet with the gap for the path */
  const fw=hw-1;box('floor',0,-.1,D.fore.z1/2,2*fw,.15,D.fore.z1,wdPal('floor'));
  for(const s of [-1,1])box('sand',s*(fw+.8)/2,0,D.fore.z1-.2,fw-.8,D.fore.parapet,.36,wdPal('sand'));
  /* the kiva itself, the Hall's shape */
  kmKiva(K,WD_KIVA_KEYS);S.kiva++;
  /* the ventilator shaft beside the door, its mouth dark */
  const V=D.vent;box('sand',V.x,0,V.z,V.w,V.h,V.w,wdPal('sand'));box('plain',V.x,V.h,V.z,V.w-.24,.02,V.w-.24,wdPal('dark'));
  /* the way in: the drum's door */
  door(0,0,r+.4,0,2*r*Math.sin(K.gap),2.1);});
 wdSet('radius',r);wdSet('top',K.top);for(const k in S)wdSet(k,S[k]);return S;}
const WD_KIVA_BOX=[0,1].map(v=>wdKiva(v).box).reduce((a,b)=>({w:Math.max(a.w,b.w),d:Math.max(a.d,b.d),h:Math.max(a.h,b.h)}));
defBuilding({key:'wd-kiva',name:'Warden: a cliff kiva (the Hall\'s round kiva)',seed:9904,cut:false,w:WD_KIVA_BOX.w,d:WD_KIVA_BOX.d,h:WD_KIVA_BOX.h,budget:40000,
 tags:{types:['religious'],wealth:'middle',style:'warden',role:'meeting'},
 note:'the Warden kiva: the Hall of Heroes\' round kiva (kits/kimr/src/45-km-kiva.js, round_kiva\'s shape) in carved sandstone, its corbelled dome plastered in yellow ochre, its back half in a niche cut into the riser, a paved forecourt and parapet before it, the ventilator shaft by its door. v 0 a clan\'s kiva, v 1 the town\'s great kiva',
 build(o){wdKivaBuild(wdKiva(o.v|0));}});
