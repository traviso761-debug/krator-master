// prefix: km
// ================================================================= THE KIVA AND THE LADDER: the Hall of Heroes' shapes, shared (2026-12-05)
// The round kiva of the Hall of Heroes' people, the JS twin of godot/kimr/km_arch.gd draw_round_kiva (the same numbers: the
// radius clamped 3.2..7, the wall 2.2..4 m, the stone drum on its plinth with the door gap to the front, the bench ring inside,
// the lintel ring, the hearth with its deflector, the dome corbelled in four tiers to a hatch 0.95 m across, the ladder out of
// the hatch). The Kimr kit's own round room (46-km-draw.js kmRound) is the shell-roofed one below the rock; this is the
// round_kiva shape every kit of the Hall's lineage draws from: kits/warden-cliff (the Warden Tribe's cliff kiva, LORE and
// openworld/SOUTH-RIM-CLIFF-PEOPLE-SCOPE.md 3.3) reads this fragment in place, never a copy.
//   kmPal(k)               the kit's palette (P, each kit's 26k-kit.js) under a name a plan's parameter P does not shadow
//   kmRails(y0,y1,z0,z1,hw) two rails and rungs from (y0, z0) to (y1, z1) in the current frame, half-width hw: poles lashed
//                          with sinew, a horn cap on each pole's top (keys pole, horn, sinew)
//   kmKivaRec(o)           the kiva's record (plain data, [G data] in spirit: no three.js): round_kiva's clamps and its dome tiers
//   kmKiva(K, keys)        draws it at the current origin (y 0 the plinth's top, +z the door); keys maps the parts onto a kit's
//                          material and palette keys: {wall, bench, lintel, dome, floor, ember} (defaults: the Kimr's)
function kmPal(k){return P(k);}
function kmRails(y0,y1,z0,z1,hw){for(const s of [-1,1]){beam('pole',[s*hw,y0,z0],[s*hw,y1,z1],.06,kmPal('pole'),true,6,.045);cone('horn',s*hw,y1,z1,.07,.24,kmPal('hornTip'),7);}
 for(let y=y0+.35;y<y1-.4;y+=.34){const t=(y-y0)/(y1-y0),z=z0+(z1-z0)*t;box('pole',0,y,z,2*hw+.08,.06,.06,kmPal('pole'));box('sinew',hw,y-.02,z,.06,.1,.08,kmPal('sinew'));box('sinew',-hw,y-.02,z,.06,.1,.08,kmPal('sinew'));}}
/* the record: o {radius, wall_h, gap (the door gap's half-angle), sink (how deep the floor lies under the plinth's top)} */
function kmKivaRec(o){o=o||{};const cl=(v,a,b)=>Math.max(a,Math.min(b,v));
 const rad=cl(o.radius==null?4.5:o.radius,3.2,7),wallH=cl(o.wall_h==null?2.8:o.wall_h,2.2,4),gap=o.gap==null?.26:o.gap;
 const domeBase=wallH+.45,domeH=2.25,steps=4,tiers=[];
 for(let i=0;i<steps;i++){const f0=i/steps,f1=(i+1)/steps,ro0=rad+.12+(1.35-rad-.12)*Math.pow(f0,.85),ro1=rad+.12+(1.18-rad-.12)*Math.pow(f1,.85);
  tiers.push({y0:domeBase+f0*domeH,y1:domeBase+f1*domeH,ro0,ro1,ri0:Math.max(.95,ro0-.48),ri1:Math.max(.9,ro1-.42)});}
 return {rad,wallH,gap,domeBase,domeH,tiers,hatch:.95,top:domeBase+domeH,sink:o.sink==null?0:o.sink};}
/* a ring wall from y0 to y1, its outer radius ro0 -> ro1 and inner ri0 -> ri1 (a corbelled tier when they close in), with a gap
   of half-angle gap round +z (the door) */
function kmRingT(mk,y0,y1,ro0,ro1,ri0,ri1,col,gap,seg){const a0=gap?Math.PI/2+gap:0,a1=gap?Math.PI/2-gap+2*Math.PI:2*Math.PI;
 lathe(mk,0,0,[[ri0,y0],[ro0,y0],[ro1,y1],[ri1,y1],[ri0,y0]],seg||20,col,{a0,a1,uv:'arc'});}
function kmKiva(K,keys){const k=Object.assign({wall:'stone',bench:'adobe',lintel:'adobe',dome:'shell',floor:'roofE',ember:'glow'},keys||{});
 const pal=n=>kmPal(n),r=K.rad;
 /* the plinth drum and the packed floor */
 cyl(k.wall,0,-.6,0,r+.65,.68,pal(k.wall),24,r+.45);cyl(k.floor,0,.06,0,r-.4,.03,pal(k.floor),20);
 /* the drum wall, the bench ring inside, the lintel ring over the door */
 kmRingT(k.wall,.05,K.wallH,r+.35,r+.25,r-.42,r-.42,pal(k.wall),K.gap);
 kmRingT(k.bench,.05,.52,r-.42,r-.42,r-.96,r-.92,pal(k.bench),K.gap+.04);
 kmRingT(k.lintel,K.wallH,K.domeBase,r+.28,r+.12,r-.44,r-.44,pal(k.lintel),0);
 /* the jambs closing the drum's cut ends either side of the door */
 for(const s of [-1,1]){const a=Math.PI/2+s*K.gap,rm=r-.04;W(Math.cos(a)*rm,0,Math.sin(a)*rm,Math.atan2(Math.cos(a),Math.sin(a)),()=>box(k.wall,0,.05,0,.32,K.wallH-.05,.82,pal(k.wall)));}
 /* the hearth: its stone collar, the embers, the deflector slab between it and the door */
 kmRingT(k.wall,.05,.32,.68,.64,.42,.42,pal(k.wall),0,12);cone(k.ember,0,.08,0,.4,.18,hc(0xff7a2a),10);
 box(k.wall,0,.05,1.08,.92,.66,.22,pal(k.wall));
 /* the dome, corbelled in tiers to the hatch */
 for(const T of K.tiers)kmRingT(k.dome,T.y0,T.y1,T.ro0,T.ro1,T.ri0,T.ri1,pal(k.dome),0);
 /* the ladder out of the hatch, its poles 1.15 m over the dome */
 /* (its foot clear of the hearth's collar, its top inside the hatch) */
 W(.5,0,.45,0,()=>kmRails(.08,K.top+1.15,.25,-.2,.24));}
