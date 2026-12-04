// ================================================================= CLIFF LUNGS — 20 native breath-coupled fungoid species, harvest & placement  [G data]
// Plain data and pure functions on KRAND records: no THREE, no DOM, no canvas, no Math.random, no Math.sin hash, no || numeric defaults.
// Extends LUNG (41-biome-lung-data.js) from 10 -> 20 unique native xeno forms across all three vertical breath guilds:
//   - Colonial flue & breath-meadow core (10): lung, ring, bell, mouth, comb, husk, fringe, fallout, dewcoil, rimecap
//   - Intake-bell & cloud-foot guild (4, bells & stair): holdclaw, mistfunnel, sumpfilter, ribwalk
//   - Stair & mid-flue pressure-seam guild (3, stair, mouths, bells): ventvalve, gutterskin, huskmoss
//   - Exhale-mouth & high paramo breath-meadow guild (3, mouths & stair): sporesail, warmcup, frostlip
// HARD OWNER CANON (PLAN.md sections 2, 7, 10, 17):
//   1. Every form answers LUNG.breath (intake draft, bore lining, pressure ring-seams, collapsed husks, or warm exhale condensate plume).
//   2. Fungoid body plan (fleshy/chitinous/cartilaginous plates, coils, funnels, ribs, skins; leafless, woodless).
//   3. Right-handed spiral rule: every elongated/helical form spirals right-handed (hand: 1; mirror < 1/30 only on taboo Levtobređos).
//   4. Strictly zero bioluminescence / zero emissive (emissive: 0, emissiveIntensity: 0).
(function(){
 'use strict';
 if(typeof LUNG==='undefined')throw new Error('50-biome-lung-species: load 41-biome-lung-data.js first');
 const L=LUNG,TAU=Math.PI*2;
 const cl=(v,a,b)=>v<a?a:v>b?b:v,sm=(a,b,x)=>{const t=cl((x-a)/(b-a),0,1);return t*t*(3-2*t);};
 const KR=()=>{const K=typeof KRAND!=='undefined'?KRAND:null;if(!K)throw new Error('LUNG.flora: load core/rand (08-core-rand.js) first');return K;};
 const U=(w,a,b,c)=>{const K=KR();return K.unit(K.hash(w>>>0,a|0,b|0,c|0));};
 const HV=(wood,edible,med,note)=>({wood,edible,medicinal:!!med,fruit:null,note,notes:note});
 const T=(o)=>Object.assign({},L.TAGS,{alien:true,breath:true,emissive:0,emissiveIntensity:0},o);

 L.GUILDS={
  colony:'Colonial flue & breath-meadow core',
  bells:'Intake-bell & cloud-foot guild',
  stair:'Stair & mid-flue pressure-seam guild',
  mouths:'Exhale-mouth & high paramo breath-meadow guild'
 };

 // ---------------------------------------------------------------- complete 20-species harvest table (0 bioluminescence, 0 wood)
 Object.assign(L.HARVEST,{
  ring:HV('none',[],false,'Sloughed ring-skin sheets twisted into Scinropos cliff-rope, impervious to cloud-sea rot.'),
  bell:HV('none',[],false,'Weathered basal rim chitin boiled for tough hide-glue and waterproof pack covers (Andemouthos).'),
  mouth:HV('none',['warm distilled collar condensate (Clivodeuos)'],false,'Every live mouth weeps 4-20 m3 a day into its hamlet well (uelos).'),
  fringe:HV('none',[],false,'Supple strainer filaments (Siltovilos) braided into mist-nets, sieve-cloth and bowstrings.'),
  holdclaw:HV('none',[],false,'Boiled talons yield horn-glue adhesive and rot-proof crag-line cordage (Garbocingos) for Talovolci cliff rigging.'),
  mistfunnel:HV('none',['sweet cloud-water pooled in basal cistern'],false,'Cured horn makes a Talovolci fog-horn instrument and drinking canteen (Nantocornos) holding water.'),
  sumpfilter:HV('none',[],true,'Pressed mat mucilage yields a cooling poultice balm and sponge cleanser (Lutosagros) for straining turbid sump water.'),
  ribwalk:HV('none',['young tender shelf margin, pickled'],false,'Cured shelf leather (Costovijos) tanned into boot soles, harness pads and turned knife hafts.'),
  ventvalve:HV('none',[],false,'Supple valve flaps cured with tannin into waterproof bellows leather and pipe-joint caulk (Anatlovos).'),
  gutterskin:HV('none',[],false,'Split dry troughs serve as rot-proof roof thatch guttering and terrace irrigation channels (Rinolinos).'),
  huskmoss:HV('none',[],true,'Dried felt is sure flint-tinder, styptic wound powder, and boiled for warm ochre wool dye (Marvosamos).'),
  sporesail:HV('none',[],false,'Split chitinous vane ribs woven into windproof pack-baskets (Venosaglos); trapped spore-meal used as alchemical reagent flux.'),
  warmcup:HV('none',['fleshy sweet chalice rim, stewed or roasted (Tepekrateros)'],true,'Steeped cup broth drunk by Talovolci climbers as a warming physic remedy against high-pass chill.'),
  frostlip:HV('none',[],false,'Peeled silver-white chitinous inner skin pressed into tally parchment scrolls (Argantolavos) marking the frost boundary.')
 });

 // ---------------------------------------------------------------- audited 20-species botanical table (scanned by tools/check_botany.py)
 L.BOTANY_SPECIES=[
  {key:'lung',name:'Cliff lung (Clivobrethos)',talovolci:'Clivobrethos',guild:'colony',hand:1,emissive:0,emissiveIntensity:0,
   how:'A 3 km coral-like colony of rings confining a moist-convection updraught from the 1.54 atm cloud sea to the 1.06 atm paramo lip.',
   harvest:HV('none',[],false,'Water: 4-20 m3 a day a mouth; rope from the sloughed skin (Scinropos), which does not rot in the Ring Sea\'s air.'),
   tags:T({spiral:'twist',guild:'colony',stations:['mouths','bells','stair'],koppen:['Cfb','Cfa','Af','Dfb']})},
  {key:'ring',name:'Lung ring (ringos)',talovolci:'ringos',guild:'colony',hand:1,emissive:0,emissiveIntensity:0,
   how:'One clonal pipe module 20-60 m long, fixed to its birth air pressure; its sun-skin carries the pressure band and right-handed ribs.',
   harvest:HV('none',[],false,'Sloughed ring-skin sheets twisted into Scinropos cliff-rope, impervious to cloud-sea rot.'),
   tags:T({spiral:'twist',guild:'colony',stations:['mouths','bells','stair'],koppen:['Cfb','Cfa','Af','Dfb']})},
  {key:'bell',name:'Intake bell (Andemouthos)',talovolci:'Andemouthos',guild:'colony',hand:1,emissive:0,emissiveIntensity:0,
   how:'Flared root-end funnel 8-20 m across gaping north into the hyperjungle cloud sea, hung with strainer filaments.',
   harvest:HV('none',[],false,'Weathered basal rim chitin boiled for tough hide-glue and waterproof pack covers (Andemouthos).'),
   tags:T({spiral:'twist',guild:'colony',stations:['bells','stair','mouths'],koppen:['Af','Cfa']})},
  {key:'mouth',name:'Mouth (Uxomouthos)',talovolci:'Uxomouthos',guild:'colony',hand:1,emissive:0,emissiveIntensity:0,
   how:'Growing crest lip leaning downwind on the paramo rim, ringed by a dark weeping condensate collar under a noon cap cloud.',
   harvest:HV('none',['warm distilled collar condensate (Clivodeuos)'],false,'Every live mouth weeps 4-20 m3 a day into its hamlet well (uelos).'),
   tags:T({spiral:'twist',guild:'colony',stations:['mouths','stair'],koppen:['Dfb','Dfc']})},
  {key:'comb',name:'Throat comb (combos)',talovolci:'combos',guild:'colony',hand:1,emissive:0,emissiveIntensity:0,
   how:'Wet dark baleen-like bore lining below the condensation rung, holding distilled water film and filtered jungle spores.',
   harvest:HV('none',['comb cake (Combocacos): the catch pressed; a different poison each month'],true,'Every poison the jungle\'s spores carry: a Talovolci knows which month\'s cake is safe.'),
   tags:T({spiral:'none',guild:'colony',stations:['mouths','bells','stair'],koppen:['Cfb','Cfa','Af','Dfb']})},
  {key:'husk',name:'Husk (huscos)',talovolci:'huscos',guild:'colony',hand:1,emissive:0,emissiveIntensity:0,
   how:'Dead papery split lung tube, still pressure-banded; serves as a dry hollow cliff road and ravine bridge.',
   harvest:HV('none',[],false,'A dry road and a shelter; its papery skin is tinder.'),
   tags:T({spiral:'twist',guild:'colony',stations:['mouths','bells','stair'],koppen:['Cfb','Cfa','Af','Dfb','Dfc']})},
  {key:'fringe',name:'Strainer fringe (Siltovilos)',talovolci:'Siltovilos',guild:'colony',hand:1,emissive:0,emissiveIntensity:0,
   how:'Long violet-plum cartilaginous filaments across an intake bell, streaming inward on the noon draw and outward on the winter reversal.',
   harvest:HV('none',[],false,'Supple strainer filaments (Siltovilos) braided into mist-nets, sieve-cloth and bowstrings.'),
   tags:T({spiral:'twist',guild:'colony',stations:['bells','stair','mouths'],koppen:['Af','Cfa']})},
  {key:'fallout',name:'Fall-out lawn (Gunglomagos)',talovolci:'Gunglomagos',guild:'colony',hand:1,emissive:0,emissiveIntensity:0,
   how:'Ephemeral carpet of hyperjungle spores and cotyledons sprouted in the warm wet exhale plume downwind of live mouths.',
   harvest:HV('none',[],false,'The hyperjungle\'s seedlings, dead within weeks: the breath\'s reach drawn on the ground.'),
   tags:T({spiral:'none',guild:'colony',stations:['mouths','stair'],koppen:['Dfb','Dfc']})},
  {key:'dewcoil',name:'Dew coil (Deuocoilos)',talovolci:'Deuocoilos',guild:'colony',hand:1,emissive:0,emissiveIntensity:0,
   how:'Right-handed fleshy crozier 30-80 cm high that beads plume condensate along its spiral into a drinking cup.',
   harvest:HV('none',['the coil\'s cup, eaten raw (Deuocoilos)','the water it holds'],false,'The paramo\'s drink, for animals and the Talovolci.'),
   tags:T({spiral:'coil',guild:'colony',stations:['mouths','stair'],koppen:['Dfb','Dfc']})},
  {key:'rimecap',name:'Rime cap (Argantocapos)',talovolci:'Argantocapos',guild:'colony',hand:1,emissive:0,emissiveIntensity:0,
   how:'Whorled grey cushion fungus crusted white with frost each night and thawed each noon along the breath meadow\'s outer border.',
   harvest:HV('none',[],false,'Crusted white every night, wet every noon.'),
   tags:T({spiral:'whorl',guild:'colony',stations:['mouths','stair'],koppen:['Dfb','Dfc']})},
  {key:'holdclaw',name:'Crag-claw holdfast (Garbocingos)',talovolci:'Garbocingos',guild:'bells',hand:1,emissive:0,emissiveIntensity:0,
   how:'Right-handed twisted chitinous root-tendons anchoring intake bells and lower flue rings into wet megabreccia rock.',
   harvest:HV('none',[],false,'Boiled talons yield horn-glue adhesive and rot-proof crag-line cordage (Garbocingos) for Talovolci cliff rigging.'),
   tags:T({spiral:'twist',guild:'bells',stations:['bells','stair','mouths'],koppen:['Af','Cfa','Cfb']})},
  {key:'mistfunnel',name:'Draft-horn (Nantocornos)',talovolci:'Nantocornos',guild:'bells',hand:1,emissive:0,emissiveIntensity:0,
   how:'Right-handed fluted intake-draft trumpet leaning into the cloud-foot draw to centrifuge mist droplets into its basal cistern.',
   harvest:HV('none',['sweet cloud-water pooled in basal cistern'],false,'Cured horn makes a Talovolci fog-horn instrument and drinking canteen (Nantocornos) holding water.'),
   tags:T({spiral:'twist',guild:'bells',stations:['bells','stair'],koppen:['Af','Cfa']})},
  {key:'sumpfilter',name:'Sump-sieve mat (Lutosagros)',talovolci:'Lutosagros',guild:'bells',hand:1,emissive:0,emissiveIntensity:0,
   how:'Radially pleated fleshy floor mat in a right-handed whorl round intake drip-aprons, straining leaf litter from sump runoff.',
   harvest:HV('none',[],true,'Pressed mat mucilage yields a cooling poultice balm and sponge cleanser (Lutosagros) for straining turbid sump water.'),
   tags:T({spiral:'whorl',guild:'bells',stations:['bells','stair'],koppen:['Af','Cfa']})},
  {key:'ribwalk',name:'Rib-shelf bracket (Costovijos)',talovolci:'Costovijos',guild:'bells',hand:1,emissive:0,emissiveIntensity:0,
   how:'Tiered cartilaginous shelf fungus stepping in a right-handed spiral staircase up outer lung ring-seams in the cloud belt.',
   harvest:HV('none',['young tender shelf margin, pickled'],false,'Cured shelf leather (Costovijos) tanned into boot soles, harness pads and turned knife hafts.'),
   tags:T({spiral:'twist',guild:'bells',stations:['bells','stair','mouths'],koppen:['Af','Cfa','Cfb']})},
  {key:'ventvalve',name:'Breath-flap (Anatlovos)',talovolci:'Anatlovos',guild:'stair',hand:1,emissive:0,emissiveIntensity:0,
   how:'Imbricated cartilaginous pressure-relief valve pads along mid-cliff sphincter and ring joints, flexing with the slack breath.',
   harvest:HV('none',[],false,'Supple valve flaps cured with tannin into waterproof bellows leather and pipe-joint caulk (Anatlovos).'),
   tags:T({spiral:'whorl',guild:'stair',stations:['stair','mouths','bells'],koppen:['Cfa','Cfb','Af','Dfb']})},
  {key:'gutterskin',name:'Condensate-gutter (Rinolinos)',talovolci:'Rinolinos',guild:'stair',hand:1,emissive:0,emissiveIntensity:0,
   how:'Right-handed spiral cartilaginous U-trough channelling warm outer flue condensate smoothly down steep cliff flanks.',
   harvest:HV('none',[],false,'Split dry troughs serve as rot-proof roof thatch guttering and terrace irrigation channels (Rinolinos).'),
   tags:T({spiral:'twist',guild:'stair',stations:['stair','mouths','bells'],koppen:['Cfa','Cfb','Af','Dfb']})},
  {key:'huskmoss',name:'Husk-velvet (Marvosamos)',talovolci:'Marvosamos',guild:'stair',hand:1,emissive:0,emissiveIntensity:0,
   how:'Grey-ochre decomposer fungoid felt studded with right-handed coiled sporocarp clubs digesting collapsed old huscos rings.',
   harvest:HV('none',[],true,'Dried felt is sure flint-tinder, styptic wound powder, and boiled for warm ochre wool dye (Marvosamos).'),
   tags:T({spiral:'coil',guild:'stair',stations:['stair','mouths','bells'],koppen:['Cfa','Cfb','Af','Dfb','Dfc']})},
  {key:'sporesail',name:'Plume-vane (Venosaglos)',talovolci:'Venosaglos',guild:'mouths',hand:1,emissive:0,emissiveIntensity:0,
   how:'Tall right-handed helical chitinous fin leaning into the warm updraft rim round live mouths to comb noon spore plumes.',
   harvest:HV('none',[],false,'Split chitinous vane ribs woven into windproof pack-baskets (Venosaglos); trapped spore-meal used as alchemical reagent flux.'),
   tags:T({spiral:'twist',guild:'mouths',stations:['mouths','stair'],koppen:['Dfb','Dfc','Cfb']})},
  {key:'warmcup',name:'Plume-chalice (Tepekrateros)',talovolci:'Tepekrateros',guild:'mouths',hand:1,emissive:0,emissiveIntensity:0,
   how:'Clustered rosy-cream steam-condensate goblets with right-handed fluted rims in the warm thaw ring beyond live mouths.',
   harvest:HV('none',['fleshy sweet chalice rim, stewed or roasted (Tepekrateros)'],true,'Steeped cup broth drunk by Talovolci climbers as a warming physic remedy against high-pass chill.'),
   tags:T({spiral:'whorl',guild:'mouths',stations:['mouths','stair'],koppen:['Dfb','Dfc','Cfb']})},
  {key:'frostlip',name:'Rime-scroll (Argantolavos)',talovolci:'Argantolavos',guild:'mouths',hand:1,emissive:0,emissiveIntensity:0,
   how:'Tightly curled right-handed frost-rimmed chitinous scroll marking the outer cold edge where the warm breath dies.',
   harvest:HV('none',[],false,'Peeled silver-white chitinous inner skin pressed into tally parchment scrolls (Argantolavos) marking the frost boundary.'),
   tags:T({spiral:'coil',guild:'mouths',stations:['mouths','stair'],koppen:['Dfb','Dfc']})}
 ];

 // ---------------------------------------------------------------- register the 10 new forms in LUNG.PLANTS & LUNG.byKey (keeping LUNG.SPECIES intact)
 const NEW_ITEMS={
  holdclaw:['lholdclaw'],
  mistfunnel:['lmistfunnel'],
  sumpfilter:['lsumpfilter'],
  ribwalk:['lribwalk'],
  ventvalve:['lventvalve'],
  gutterskin:['lgutterskin'],
  huskmoss:['lhuskmoss'],
  sporesail:['lsporesail'],
  warmcup:['lwarmcup'],
  frostlip:['lfrostlip']
 };
 L.BOTANY_SPECIES.forEach(S=>{
  if(S.harvest&&S.tags&&!S.tags.harvest)S.tags.harvest=S.harvest;
  if(NEW_ITEMS[S.key]){
   L.PLANTS[S.key]={
    key:S.key,
    name:S.name,
    talovolci:S.talovolci,
    guild:S.guild,
    hand:1,
    how:S.how,
    items:NEW_ITEMS[S.key],
    tags:T({spiral:S.tags.spiral,guild:S.guild,stations:S.tags.stations,koppen:S.tags.koppen,harvest:L.HARVEST[S.key]})
   };
  }
  if(!L.byKey[S.key])L.byKey[S.key]=S;
 });
 L.allSpecies=()=>L.BOTANY_SPECIES.slice();

 // ---------------------------------------------------------------- deterministic breath-coupled placement records [G data]
 // Computes exact placement records for all 10 new forms (plus weathered shed huscos ring drums digested by huskmoss) from a LUNG.layout record G.
 L.flora=function(G,o){
  o=o||{};
  if(!G||!Array.isArray(G.lungs))throw new Error('LUNG.flora: G is a LUNG.layout record');
  const ground=typeof o.ground==='function'?o.ground:()=>0;
  const waterH=typeof o.waterH==='function'?o.waterH:() => -1e9;
  const normal=typeof o.normal==='function'?o.normal:()=>[0,1,0];
  const world=(G.world==null?0x1A6:G.world)>>>0;
  const deckY=o.deckY==null?-1e9:o.deckY;
  const clip=o.clip==null?2540:o.clip;
  const q=cl(o.quality==null?1:+o.quality,0.1,1.5);
  const st=o.station||(G.mouths.length===0?'bells':(G.bells.length<=2&&G.sphincters.length>=70?'stair':'mouths'));
  const hasFoot=(st==='bells'||st==='stair');
  const hasCrest=(st==='mouths'||st==='stair');
  const inBox=(x,z)=>Math.abs(x)<clip&&Math.abs(z)<clip;
  const dryAt=(x,z)=>ground(x,z)-waterH(x,z)>0.18;

  const out={
   station:st,
   holdclaw:[],
   mistfunnel:[],
   sumpfilter:[],
   ribwalk:[],
   ventvalve:[],
   gutterskin:[],
   huskmoss:[],
   sporesail:[],
   warmcup:[],
   frostlip:[],
   shedHusks:[]
  };

  /* 1. INTAKE BELLS & DRIP-APRONS: holdclaw (all visible bells), mistfunnel & sumpfilter (bells & stair) */
  G.bells.forEach((B,bi)=>{
   if(B.y<deckY-60)return;
   const lung=G.lungs.find(l=>l.id===B.lung);
   const hand=lung?lung.hand:1;
   const s=B.r/2.6;
   for(let k=0;k<6;k++){
    const u=c=>U(world,bi*31+k,c,0x501);
    const a=k/6*TAU+0.25+0.18*(u(1)-0.5);
    const rx=s*(1.18+0.28*u(2));
    const x=B.x+Math.cos(a)*rx,z=B.z+Math.sin(a)*rx;
    if(!inBox(x,z)||!dryAt(x,z))continue;
    const y=ground(x,z);
    if(B.y-y<-1.5||B.y-y>B.r*3.5)continue;
    out.holdclaw.push({x,y:y-0.04,z,yaw:a+Math.PI,s:s*(0.52+0.24*u(3)),hand,lung:B.lung,on:'bell'});
   }
   if(hasFoot&&B.live){
    const fx=B.face[0],fz=B.face[1],fa=Math.atan2(fz,fx);
    const nF=Math.max(4,Math.round((st==='bells'?12:10)*q));
    for(let k=0;k<nF;k++){
     const u=c=>U(world,bi*47+k,c,0x502);
     const ang=fa+(u(1)-0.5)*2.1,rr=B.r*(1.05+1.45*u(2));
     const x=B.x+Math.cos(ang)*rr,z=B.z+Math.sin(ang)*rr;
     if(!inBox(x,z)||!dryAt(x,z))continue;
     const y=ground(x,z);
     out.mistfunnel.push({x,y:y-0.03,z,yaw:Math.atan2(B.z-z,B.x-x)+(u(3)-0.5)*0.4,s:0.55+0.65*u(4),hand:1,lag:0.25*u(5),lung:B.lung});
    }
    const nS=Math.max(4,Math.round((st==='bells'?10:8)*q));
    for(let k=0;k<nS;k++){
     const u=c=>U(world,bi*53+k,c,0x503);
     const ang=fa+(u(1)-0.5)*2.5,rr=B.r*(0.88+1.25*u(2));
     const x=B.x+Math.cos(ang)*rr,z=B.z+Math.sin(ang)*rr;
     if(!inBox(x,z)||!dryAt(x,z))continue;
     const y=ground(x,z);
     out.sumpfilter.push({x,y:y-0.02,z,yaw:u(3)*TAU,s:0.65+0.85*u(4),hand:1,lung:B.lung});
    }
   }
  });

  /* 2. RINGS, SEAMS, GUTTERSKINS, VALVES & HUSKS along each lung */
  G.lungs.forEach((l,li)=>{
   const nr=l.rings.length;
   l.rings.forEach((R,ri)=>{
    const top=Math.max(R.a[1],R.b[1]);
    if(top<deckY-30)return;
    const dx=R.b[0]-R.a[0],dy=R.b[1]-R.a[1],dz=R.b[2]-R.a[2];
    const dlen=Math.hypot(dx,dy,dz);
    if(dlen<1)return;
    const invD=1/dlen,dir=[dx*invD,dy*invD,dz*invD];
    const mx=(R.a[0]+R.b[0])*0.5,my=(R.a[1]+R.b[1])*0.5,mz=(R.a[2]+R.b[2])*0.5;
    if(!inBox(mx,mz))return;
    const nn=normal(mx,mz);
    /* outward vector perpendicular to tube axis */
    const dot=nn[0]*dir[0]+nn[1]*dir[1]+nn[2]*dir[2];
    let ox=nn[0]-dir[0]*dot,oy=nn[1]-dir[1]*dot,oz=nn[2]-dir[2]*dot;
    const ol=Math.hypot(ox,oy,oz);
    if(ol>1e-5){ox/=ol;oy/=ol;oz/=ol;}else{ox=0;oy=1;oz=0;}
    /* lateral vector = dir x out (right-handed around +dir) */
    const sx=dir[1]*oz-dir[2]*oy,sy=dir[2]*ox-dir[0]*oz,sz=dir[0]*oy-dir[1]*ox;
    const u=c=>U(world,li*197+ri,c,0x504);
    const lag=0.85*cl((ri+0.5)/Math.max(1,nr),0,1);

    if(l.dead){
     /* huskmoss cushions along split dead husk rings and at their ground margin */
     if(ri%2===0){
      for(let k=0;k<2;k++){
       const side=k===0?1:-1,ca=0.55*side;
       const rx=ox*Math.cos(ca)+sx*Math.sin(ca),ry=oy*Math.cos(ca)+sy*Math.sin(ca),rz=oz*Math.cos(ca)+sz*Math.sin(ca);
       const px=mx+rx*R.r*0.98,py=my+ry*R.r*0.98,pz=mz+rz*R.r*0.98;
       out.huskmoss.push({x:px,y:py,z:pz,nx:rx,ny:ry,nz:rz,yaw:u(1+k)*TAU,s:0.48+0.42*u(3+k),hand:1,lung:l.id,on:'husk'});
      }
      const gx=mx+sx*R.r*(1.15+0.4*u(6)),gz=mz+sz*R.r*(1.15+0.4*u(6));
      if(inBox(gx,gz)&&dryAt(gx,gz)){
       const gy=ground(gx,gz);
       if(Math.abs(my-gy)<R.r*2.2)out.huskmoss.push({x:gx,y:gy-0.02,z:gz,nx:0,ny:1,nz:0,yaw:u(7)*TAU,s:0.55+0.5*u(8),hand:1,lung:l.id,on:'ground'});
      }
     }
     return;
    }

    /* holdclaw on lower wet cliff-anchoring rings */
    if(R.atm>=1.18&&ri%3===0){
     for(const sd of[-1,1]){
      const px=R.a[0]+sx*sd*R.r*0.88-ox*R.r*0.22,pz=R.a[2]+sz*sd*R.r*0.88-oz*R.r*0.22;
      const py=Math.max(ground(px,pz)-0.04,R.a[1]-R.r*0.65);
      out.holdclaw.push({x:px,y:py,z:pz,yaw:Math.atan2(sz*sd,sx*sd),s:R.r*(0.28+0.12*u(10+(sd>0?1:0))),hand:l.hand,lung:l.id,on:'ring'});
     }
    }

    /* cloud-belt ravine flank mistfunnel & sumpfilter on stair and bells */
    if(hasFoot&&R.atm>=1.20&&R.a[1]>=deckY+6&&R.a[1]<=deckY+900&&ri%2===0){
     for(const sd of[-1,1]){
      const off=R.r+(2.2+3.2*u(12+(sd>0?2:0)));
      const gx=mx+sx*sd*off,gz=mz+sz*sd*off;
      if(!inBox(gx,gz)||!dryAt(gx,gz))continue;
      const gy=ground(gx,gz);
      if(Math.abs(gy-my)>18)continue;
      out.mistfunnel.push({x:gx,y:gy-0.03,z:gz,yaw:Math.atan2(-l.n[1],-l.n[0])+(u(15)-0.5)*0.6,s:0.5+0.55*u(16),hand:1,lag,lung:l.id});
      if(sd>0){
       const sx2=mx+sx*(R.r+1.8+2.0*u(17)),sz2=mz+sz*(R.r+1.8+2.0*u(18));
       if(inBox(sx2,sz2)&&dryAt(sx2,sz2))out.sumpfilter.push({x:sx2,y:ground(sx2,sz2)-0.02,z:sz2,yaw:u(19)*TAU,s:0.58+0.68*u(20),hand:1,lung:l.id});
      }
     }
    }

    /* ribwalk: stepped shelf brackets ascending in a right-handed helix up outer lung seams */
    if(R.atm>=1.11&&ri%2===0){
     for(let k=0;k<2;k++){
      const t=(k+0.28)/2,ang=(ri*0.65+k*0.52)*l.hand;
      const ca=Math.cos(ang*0.55),sa=Math.sin(ang*0.55);
      const rx=ox*ca+sx*sa,ry=oy*ca+sy*sa,rz=oz*ca+sz*sa;
      const bx=R.a[0]+dx*t+rx*R.r*0.97,by=R.a[1]+dy*t+ry*R.r*0.97,bz=R.a[2]+dz*t+rz*R.r*0.97;
      out.ribwalk.push({x:bx,y:by,z:bz,dir,out:[rx,ry,rz],s:R.r*(0.26+0.12*u(21+k)),hand:l.hand,lung:l.id,atm:R.atm});
     }
    }

    /* ventvalve: overlapping pressure-relief flaps at ring joints */
    if(ri>0&&ri%3===0){
     const nV=ri%9===0?3:2;
     for(let k=0;k<nV;k++){
      const ang=((k/(nV)-0.5)*1.35+0.18*(u(24+k)-0.5))*l.hand;
      const ca=Math.cos(ang),sa=Math.sin(ang);
      const rx=ox*ca+sx*sa,ry=oy*ca+sy*sa,rz=oz*ca+sz*sa;
      out.ventvalve.push({x:R.a[0]+rx*R.r*1.01,y:R.a[1]+ry*R.r*1.01,z:R.a[2]+rz*R.r*1.01,dir,out:[rx,ry,rz],s:R.r*(0.24+0.1*u(28+k)),hand:l.hand,lag,lung:l.id});
     }
    }

    /* gutterskin: right-handed spiral condensate-drainage troughs down outer flanks */
    if(ri%3===1){
     for(const sd of[-1,1]){
      if(sd<0&&u(32)>0.55)continue;
      const ang=0.68*sd*l.hand,ca=Math.cos(ang),sa=Math.sin(ang);
      const rx=ox*ca+sx*sa,ry=oy*ca+sy*sa,rz=oz*ca+sz*sa;
      const glen=Math.min(dlen*0.55,2.4+1.4*u(33+(sd>0?1:0)));
      out.gutterskin.push({x:R.a[0]+dx*0.2+rx*R.r*0.99,y:R.a[1]+dy*0.2+ry*R.r*0.99,z:R.a[2]+dz*0.2+rz*R.r*0.99,dir,out:[rx,ry,rz],w:R.r*0.22,len:glen,hand:l.hand,lung:l.id});
     }
    }
   });

   /* 3. SHED COLLAPSED HUSCOS RING DRUMS beside live lungs (colonised by huskmoss across stair, mouths, and bells) */
   if(l.live&&li<6){
    const pickIdx=Math.min(l.rings.length-1,Math.max(0,Math.floor(l.rings.length*(st==='bells'?0.18:st==='stair'?0.45:0.72))));
    const R0=l.rings[pickIdx];
    if(R0&&R0.a[1]>=deckY+14){
     const u=c=>U(world,li*89+7,c,0x505);
     const tx=-l.n[1],tz=l.n[0],sd=u(1)<0.5?-1:1;
     const hx=R0.a[0]+tx*sd*(R0.r*2.6+4+5*u(2)),hz=R0.a[2]+tz*sd*(R0.r*2.6+4+5*u(3));
     if(inBox(hx,hz)&&dryAt(hx,hz)){
      const hy=ground(hx,hz),hr=R0.r*0.82,hlen=5.5+3.5*u(4),hyaw=u(5)*TAU;
      const band=L.bandAt(L.atmAt(Math.max(0,hy))).col;
      out.shedHusks.push({x:hx,y:hy+hr*0.35,z:hz,yaw:hyaw,r:hr,len:hlen,col:band,lung:l.id});
      for(let k=0;k<5;k++){
       const ku=c=>U(world,li*113+k,c,0x506);
       const along=(ku(1)-0.5)*hlen*0.85,ca=(ku(2)-0.5)*1.1;
       const dx2=Math.sin(hyaw)*along+Math.cos(hyaw)*Math.sin(ca)*hr*0.92;
       const dz2=Math.cos(hyaw)*along-Math.sin(hyaw)*Math.sin(ca)*hr*0.92;
       const py=hy+hr*0.35+Math.cos(ca)*hr*0.92;
       out.huskmoss.push({x:hx+dx2,y:py,z:hz+dz2,nx:0,ny:1,nz:0,yaw:ku(3)*TAU,s:0.45+0.4*ku(4),hand:1,lung:l.id,on:'shed'});
      }
      for(let k=0;k<3;k++){
       const ku=c=>U(world,li*127+k,c,0x507),ang=ku(1)*TAU,rr=hr+0.8+1.8*ku(2);
       const gx=hx+Math.cos(ang)*rr,gz=hz+Math.sin(ang)*rr;
       if(inBox(gx,gz)&&dryAt(gx,gz))out.huskmoss.push({x:gx,y:ground(gx,gz)-0.02,z:gz,nx:0,ny:1,nz:0,yaw:ku(3)*TAU,s:0.42+0.42*ku(4),hand:1,lung:l.id,on:'ground'});
      }
     }
    }
   }
  });

  /* 4. EXHALE MOUTHS & PARAMO BREATH MEADOWS (mouths & stair): sporesail, warmcup, frostlip */
  if(hasCrest){
   G.mouths.forEach((M,mi)=>{
    if(!M.live)return;
    const lx=M.lean[0],lz=M.lean[1],la=Math.atan2(lz,lx);
    const nSail=Math.max(5,Math.round(11*q));
    for(let k=0;k<nSail;k++){
     const u=c=>U(world,mi*61+k,c,0x508);
     const ang=la+(u(1)-0.5)*2.6,rr=M.collar*(1.24+1.05*u(2));
     const x=M.x+Math.cos(ang)*rr,z=M.z+Math.sin(ang)*rr;
     if(!inBox(x,z)||!dryAt(x,z))continue;
     const y=ground(x,z);
     out.sporesail.push({x,y:y-0.03,z,yaw:Math.atan2(lz,lx)+(u(3)-0.5)*0.5,s:0.75+0.72*u(4),hand:1,lag:0.15+0.25*u(5),lung:M.lung});
    }
    const nCup=Math.max(5,Math.round(12*q));
    for(let k=0;k<nCup;k++){
     const u=c=>U(world,mi*71+k,c,0x509);
     const ang=u(1)*TAU,rr=M.collar*(1.42+1.65*u(2));
     const x=M.x+Math.cos(ang)*rr,z=M.z+Math.sin(ang)*rr;
     if(!inBox(x,z)||!dryAt(x,z))continue;
     out.warmcup.push({x,y:ground(x,z)-0.02,z,yaw:u(3)*TAU,s:0.32+0.28*u(4),hand:1,lung:M.lung});
    }
   });

   G.lawns.forEach((W,wi)=>{
    const nCup=Math.max(6,Math.round(W.len*W.w/320*q));
    for(let k=0;k<nCup;k++){
     const u=c=>U(world,wi*83+k,c,0x50A);
     const a=(u(1)*2-1)*0.68,b=(u(2)*2-1)*0.68;
     if(Math.hypot(a,b)>0.72)continue;
     const x=W.x+W.ax*a*W.len*0.5-W.az*b*W.w*0.5,z=W.z+W.az*a*W.len*0.5+W.ax*b*W.w*0.5;
     if(!inBox(x,z)||!dryAt(x,z))continue;
     out.warmcup.push({x,y:ground(x,z)-0.02,z,yaw:u(3)*TAU,s:0.28+0.26*u(4),hand:1,lung:W.lung});
    }
    const nFrost=Math.max(10,Math.round((W.len+W.w)*0.22*q));
    for(let k=0;k<nFrost;k++){
     const u=c=>U(world,wi*97+k,c,0x50B);
     const ang=k/nFrost*TAU+0.2*(u(1)-0.5),rad=0.94+0.24*u(2);
     const a=Math.cos(ang)*rad,b=Math.sin(ang)*rad;
     const x=W.x+W.ax*a*W.len*0.5-W.az*b*W.w*0.5,z=W.z+W.az*a*W.len*0.5+W.ax*b*W.w*0.5;
     if(!inBox(x,z)||!dryAt(x,z))continue;
     out.frostlip.push({x,y:ground(x,z)-0.02,z,yaw:Math.atan2(z-W.z,x-W.x)+(u(3)-0.5)*0.5,s:0.26+0.24*u(4),hand:1,lung:W.lung});
    }
   });
  }

  return out;
 };
})();
