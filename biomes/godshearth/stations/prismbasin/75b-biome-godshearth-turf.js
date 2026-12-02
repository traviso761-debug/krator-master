// ================================================================= GODSHEARTH — the floor's frost turf (station 1; PLAN.md section 4, "Outside the discs"), a registry of its own
// The caldera floor between the warm discs is cool high meadow that takes a night frost: a short tufted sward of sedge and grass, Earth's analogue the
// Kobresia pastures of the Tibetan plateau at Lhasa's height (the plan's climate twin). One plant, TURF, drawn as short tufts (the geyser kit's tuft:
// three crossed quads) on the library's grass set (the geyser pack's `grass` slot, a neutral grey the instance colour tints: summer green-olive, cured
// straw where the noise says), over the ground's own turf paint (44s). Earth's (origin earth): what the Xanadui herders' beasts graze (proposed).
// GHTURF.place(o): every tuft from KRAND.cell(seed + salt, ix, iz) over its cell lattice: nothing hangs on how many draws came before. o: {at [x, z], R, cell,
// accept(x, z) 0..1, q, seed}. Each patch is a core/tags record (BIO.register) before it is drawn.
const GHTURF=(function(){BIO.kit('godshearth');const {TAU,clamp,mix,smooth,qEuler}=BIO.fn,T3=BIO.host.THREE,C=h=>new T3.Color(h);
 const G2=BIO.tex.grey;
 const TX=BIO.alphaTex(256,(g,S)=>{g.lineCap='round';for(let i=0;i<110;i++){const u=KRAND.unit(KRAND.hash(8150,i,1)),v=KRAND.unit(KRAND.hash(8150,i,2)),w=KRAND.unit(KRAND.hash(8150,i,3));
  const x=S/2+(u-.5)*.5*S,a=-Math.PI/2+(v-.5)*.9,L=S*(.4+.5*w);g.strokeStyle=G2(140+100*w);g.lineWidth=1.6;g.beginPath();g.moveTo(x,S);g.quadraticCurveTo(x+Math.cos(a)*L*.5,S+Math.sin(a)*L*.5,x+Math.cos(a)*L,S+Math.sin(a)*L);g.stroke();}},[120,130,80]);
 const WHITE2=BIO.canvasTex(2,2,g=>{g.fillStyle='#fff';g.fillRect(0,0,2,2);});
 const M={grass:BIO.leafMat(TX,'grass',{swayW:'(position.y)',swayA:.08,alphaTest:.4}),solid:BIO.solidMat(WHITE2,0xffffff)};
 const LIB=BIO.libSwap('geyser',M);
 const mound=(f)=>{const g=new T3.IcosahedronGeometry(.5,1);g.scale(1,f,1);g.translate(0,f*.35,0);return g;};
 const spike=()=>{const g=new T3.ConeGeometry(.18,1,7,2);g.translate(0,.5,0);return g;};
 const culm=()=>{const g=new T3.CylinderGeometry(.045,.065,1,6,3);g.translate(0,.5,0);return g;};
 BIO.def('gturf',GEYSER.G.tuft(),M.grass,{label:'Frost turf (sedge and grass)'});
 BIO.def('ghgentian',spike(),M.solid,{label:'Prism gentian'});
 BIO.def('ghcushion',mound(.45),M.solid,{label:'Caldera silica-cushion'});
 BIO.def('ghrush',culm(),M.solid,{label:'Hot-lake rush'});
 BIO.def('ghbuttercup',mound(.32),M.solid,{label:'Warm-disc buttercup'});
 BIO.def('ghthyme',mound(.22),M.solid,{label:'Herders\' frost-thyme'});
 BIO.def('ghmoss',mound(.36),M.solid,{label:'Steam-rim velvet moss'});
 BIO.def('ghlichen',mound(.12),M.solid,{label:'Banded sinter-lichen'});
 BIO.def('ghprimrose',spike(),M.solid,{label:'Caldera-wall primrose'});
 BIO.def('ghclover',mound(.25),M.solid,{label:'Disc-edge trefoil'});
 BIO.def('ghsamphire',culm(),M.solid,{label:'Borax shore-samphire'});
 BIO.def('ghwillow',mound(.48),M.solid,{label:'Dwarf caldera-willow'});
 BIO.def('ghfern',GEYSER.G.tuft(),M.grass,{label:'Condensate spleenwort'});
 BIO.def('ghfescue',GEYSER.G.tuft(),M.grass,{label:'Rim bunch-fescue'});
 BIO.def('ghedelweiss',mound(.3),M.solid,{label:'Godshearth wool-star'});
 BIO.def('ghpuffball',mound(.75),M.solid,{label:'Pasture sinter-puffball'});
 const PLANTS=GODSHEARTH_FLORA.PLANTS;
 const byKey={};
 const PAL={ghgentian:C(0x3a64cc),ghcushion:C(0xb6a882),ghrush:C(0x4c6838),ghbuttercup:C(0xe6be32),ghthyme:C(0x986488),ghmoss:C(0x568232),
  ghlichen:C(0xd29c5c),ghprimrose:C(0xc85488),ghclover:C(0x7ca23e),ghsamphire:C(0x8c5a44),ghwillow:C(0x6e7e5c),ghfern:C(0x4c7a34),
  ghfescue:C(0xb29e62),ghedelweiss:C(0xd8dcd6),ghpuffball:C(0xd8ceb4)};
 const SUBS=['ghgentian','ghcushion','ghrush','ghbuttercup','ghthyme','ghmoss','ghlichen','ghprimrose','ghclover','ghsamphire','ghwillow','ghfern','ghfescue','ghedelweiss','ghpuffball'];
 function place(o){const q=o.q==null?1:o.q,at=o.at||[0,0],R=o.R==null?1250:o.R,cell=o.cell==null?3.2:o.cell,seed=o.seed==null?8150:o.seed,N=Math.ceil(R*2/cell),st={tufts:0,flora:0};
  const GREEN=C(0x5e7034),OLIVE=C(0x7a7c3e),STRAW=C(0xa0925a);
  for(let iz=0;iz<N;iz++)for(let ix=0;ix<N;ix++){const s=KRAND.stream(KRAND.cell(seed,ix,iz)),x=at[0]-R+(ix+s.next())*cell,z=at[1]-R+(iz+s.next())*cell;
   if(Math.hypot(x-at[0],z-at[1])>R||BIO.mask(x,z)<=0)continue;const a=o.accept(x,z);if(a<=0||s.next()>a*q)continue;
   const h=s.range(.18,.38),y=BIO.terrainH(x,z),cure=clamp(KRAND.fbm(x*.012,.5,z*.012,2,8151)*1.4-.35,0,1),c=GREEN.clone().lerp(OLIVE,s.next()).lerp(STRAW,cure*.8);
   BIO.put('gturf',[x,y-.03,z],qEuler((s.next()-.5)*.2,s.next()*TAU,(s.next()-.5)*.2),[h*2.2,h,h*2.2],LIB.grass?C(0xffffff).lerp(c,.85):c);st.tufts++;
   if(s.next()<.22){const it=SUBS[Math.floor(s.next()*SUBS.length)%SUBS.length],sc=s.range(.22,.58),col=PAL[it].clone().offsetHSL((s.next()-.5)*.04,(s.next()-.5)*.08,(s.next()-.5)*.08);
    BIO.put(it,[x+s.range(-.8,.8),y-.02,z+s.range(-.8,.8)],qEuler((s.next()-.5)*.14,s.next()*TAU,(s.next()-.5)*.14),[sc,sc*(it==='ghrush'||it==='ghsamphire'?1.4:1),sc],col);st.flora++;}}
  if(st.tufts)BIO.register({name:'Frost turf and caldera flora on the caldera floor',key:'turf',kit:'godshearth',x:at[0],z:at[1],y:BIO.terrainH(at[0],at[1])-30,r:R,h:80});
  return st;}
 return BIO.kitEnd({SPECIES:[],PLANTS,byKey,place,plantOfItem:it=>{for(const k in PLANTS)if(PLANTS[k].items.indexOf(it)>=0)return PLANTS[k];return null;}});})();
