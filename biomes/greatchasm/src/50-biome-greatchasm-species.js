// ================================================================= THE GREAT CHASM — the ground cover & native trench flora (data + kit items)
// PLAN.md section 4: an extreme corridor from the 1.86 atm furnace floor (-1,180 m) through the 1.3 atm basalt-dike benches,
// headwall chaos, and south sill up to the thin-air colonnade walls. All 10 original keys and item names are preserved
// (biomes/loom-chasms reads this fragment in place) and upgraded to bespoke Great Chasm flora, plus 8 new furnace-trench,
// dike-shade, sill, and headwall species (18 total). Everything here is DATA and kit definitions; 60 places them.
BIO.kit('greatchasm');   // this kit's own registry of items and buckets (core/biome: kits)
var GCH={};
(function(){const {TAU,clamp,lerp,mix,smooth,reseed,rng,rr,ri,pick,fbm,qEuler,qFacing,qUp}=BIO.fn;
const T3=BIO.host.THREE;
const WHITE2=(function(){const d=new Uint8Array(16);for(let i=0;i<16;i++)d[i]=255;const t=new T3.DataTexture(d,2,2);t.colorSpace=T3.SRGBColorSpace;t.needsUpdate=true;return t;})();
GCH.TAGS={climate:'hypertropic..polar',aridity:'arid',abyssal:true,riparian:'no',koppen:['X','BWk','ET','EF','HF']};
// the classes of the polygon (scale model 5.1, PLAN.md section 3, by area) and the ones nothing grows in
GCH.KOPPEN={BWk:.72,XW:.15,ET:.05,HF:.025,EF:.023,HT:.015,O:.011};
GCH.BARREN=['EF','HF','O'];
GCH.SPECIES=[];GCH.byKey={};GCH.TREES=[];GCH.COUNTS=[];   /* no trees of its own: the kin are the neighbours' (87) */

// ---------------------------------------------------------------- palettes (the cards keep their own colour: keep 1; these tint the fallback)
const PAL=GCH.PAL={
 needle:[0xb8603a,0xa85432,0xc87048],sac:[0x7aa8a0,0x6a988e,0x8ab4aa],cush:[0x9a9488,0x8a8478,0xaaa496],ember:[0xb03a24,0xc44a2a,0x9a3220],
 pebble:[0x8a8296,0x7a7488,0x9a92a4],rosette:[0x6a8a86,0x5e7e7a,0x789894],salt:[0x8aa25a,0x7a9450,0x9aae68],grass:[0xb8a46a,0xa8945a,0xc4b07a],
 lichen:[0xd88a2a,0xc8b440,0x9aaa7a,0xe0a030],puff:[0xeeeae2,0xe4e0d8,0xf4f0ea],
 pleatcol:[0x587862,0x4a6a56,0x66846e],fscale:[0x6e4e38,0x7e5a40,0x5c4230],sillspin:[0x8c867c,0x9a948a,0x7a746c],
 hwthorn:[0x7a6852,0x8a765e,0x685846],dikesilk:[0xd4c496,0xe2d2a6,0xc2b284],bbottle:[0x6e5e4e,0x7c6a58,0x5c4e40],
 tspear:[0x688284,0x789294,0x587274],obsmoss:[0x384236,0x465042,0x2e362c],
 rock:[0x3a3634,0x2e2b2a,0x45403d,0x4e4844],rockRed:[0x5a3a2c,0x6a4232,0x4e3428],rockPale:[0x7a746a,0x847c70,0x6e6a62],
 salty:[0xd8d0c0,0xe2dccc,0xccc2b0]};

// ---------------------------------------------------------------- the 18 bespoke Great Chasm species (10 original keys preserved + 8 new)
const HV=(wood,edible,med,notes,fruit)=>({wood:wood||'none',edible:edible||[],medicinal:!!med,fruit:fruit||null,notes:notes||'',note:notes||''});
const K=(c,a,r,kp,ab)=>({climate:c,aridity:a,abyssal:!!ab,riparian:r,koppen:kp,native:true});
GCH.PLANTS={
 needlefur:{key:'needlefur',name:'Chasm needle-fur',items:['needle'],
  tags:Object.assign(K('cold..temperate','arid','no',['BWk','BSk'],false),{harvest:HV('thatch (caravan bedding)',[],false,'Fine fur of rusty silica-stiffened tubes grazed by Coyote riding-ostriches and cut for serai thatch.')})},
 sacbrush:{key:'sacbrush',name:'Trench sac-brush',items:['sac'],
  tags:Object.assign(K('cold..temperate','arid','no',['BWk','BSk'],false),{harvest:HV('none',['sac'],true,'Wax-sealed water sacs on wiry stems chewed by bench-road travellers and riding birds; sap cools heat blisters.')})},
 greycush:{key:'greycush',name:'Bench grey-cushion',items:['cush'],
  tags:Object.assign(K('cold','arid','no',['BWk','BSk','ET'],false),{harvest:HV('fuel (resin-rich dry kindling)',[],false,'Dense ash-grey dome of fused stems with a rust heart; grazed by goats and burned as smokeless watch-fire fuel.')})},
 ember:{key:'ember',name:'Furnace ember-scrub',items:['ember'],
  tags:Object.assign(K('temperate','arid','no',['BWk','BWh'],false),{harvest:HV('fuel (charcoal twigs)',[],false,'Hard red-brown tubular scrub that flushes scarlet above 35 C; boiled for scarlet textile dye and burned for hot charcoal.')})},
 pebblemat:{key:'pebblemat',name:'Komatiite pebble-mat',items:['pebble'],
  tags:Object.assign(K('cold..temperate','arid','no',['BWk','ET'],false),{harvest:HV('none',['leaf'],false,'Cryptic grey-violet stone-mimic plates flush with basalt desert pavement; crushed for emergency moisture on the dry sill.')})},
 rosette:{key:'rosette',name:'Chasm crust-rosette',items:['rosette'],
  tags:Object.assign(K('cold..temperate','arid','no',['BWk'],false),{harvest:HV('none',[],true,'Flat spiral grey-teal resurrection crust that uncurls after rare cloudbursts; steeped for heat-exhaustion tonic.')})},
 salttuft:{key:'salttuft',name:'Abyssal salt-tuft',items:['salt'],
  tags:Object.assign(K('hypertropic','arid','no',['X','BWh'],true),{harvest:HV('none',['shoot'],false,'Jointed halophytic shoots thriving at 1.86 atm in the Deep\'s komatiite salt hollows; gathered for trail salt and potash flux.','reagent')})},
 bunchgrass:{key:'bunchgrass',name:'Wadi bunch-grass',items:['grass'],
  tags:Object.assign(K('cold..temperate','arid','no',['BWk','BSk'],false),{harvest:HV('thatch (and rope)',['seed'],false,'Deep-rooted ochre tussocks in flash-flood wadi floors; cut for pack-frame lashing and parched seed pounded into meal.')})},
 walllichen:{key:'walllichen',name:'Colonnade wall-lichen',items:['lichen'],
  tags:Object.assign(K('polar..cold','arid','no',['ET','BWk'],false),{harvest:HV('none',[],false,'Ochre, amber and sage rosettes crusting shaded basalt colonnades and fallen talus blocks; scraped for fast mineral dyes.')})},
 frostpuff:{key:'frostpuff',name:'Rim frost-puff',items:['puff'],
  tags:Object.assign(K('polar','arid','no',['ET'],false),{harvest:HV('fibre (insulating wool)',[],false,'White woolly insulation spheres in the thin-air fellfield of the high chasm walls; plucked to stuff winter boots and saddle pads.')})},
 pleatcolumn:{key:'pleatcolumn',name:'Dike pleat-column',items:['pleatcol'],
  tags:Object.assign(K('temperate','arid','no',['BWk','BSk'],false),{harvest:HV('none',['pulp'],true,'Fluted accordion-ribbed water-reservoir column in basalt dike shade; tapped by Coyote and Yuni caravans for sweet drinking water.')})},
 furnacescale:{key:'furnacescale',name:'Furnace scale-crust',items:['fscale'],
  tags:Object.assign(K('hypertropic','arid','no',['X','BWh'],true),{harvest:HV('none',[],false,'Dark bronze overlapping heat-shielding plates hugging the blistering komatiite floor; dried as sun-visor scales and mineral flux.','reagent')})},
 sillspindle:{key:'sillspindle',name:'Sill wind-spindle',items:['sillspin'],
  tags:Object.assign(K('temperate','arid','no',['BWk','BSk'],false),{harvest:HV('woodcraft (carved pegs, waymarks)',[],false,'Twisted silver-barked dwarf shrub leaning into thermal updrafts across the south sill; carved into milestones and pack-toggles.')})},
 headwallthorn:{key:'headwallthorn',name:'Headwall chaos-thorn',items:['hwthorn'],
  tags:Object.assign(K('cold..temperate','arid','no',['BWk','BSk'],false),{harvest:HV('fuel (hot thorn-wood)',['gum'],true,'Interlocking spine-domes on fractured mesa talus of the north headwall chaos; amber gum chewed for stamina and used as adhesive.')})},
 dikesilk:{key:'dikesilk',name:'Dike-rib silk-tuft',items:['dikesilk'],
  tags:Object.assign(K('temperate','arid','no',['BWk','BSk'],false),{harvest:HV('fibre (fine tinder and cordage)',[],false,'Plumed pale-gold wind-catching seed tufts wedged into vertical dike-rib fissures; gathered as instant flint-tinder and snare twine.')})},
 basaltbottle:{key:'basaltbottle',name:'Basalt bottle-root',items:['bbottle'],
  tags:Object.assign(K('temperate','arid','no',['BWk','BWh'],false),{harvest:HV('none',['tuber'],true,'Swollen cork-barked caudex bulbs wedged in colonnade scree; roasted as caravan staple, bitter outer bark used as antiseptic poultice.')})},
 thermalspear:{key:'thermalspear',name:'Thermal lance-leaf',items:['tspear'],
  tags:Object.assign(K('subtropic..hypertropic','arid','no',['X','BWh','BWk'],true),{harvest:HV('fibre (waxed bowstring)',[],false,'Narrow vertical waxy blue-grey blades edge-on to midday sun along hot lower ramps; retted for heat-proof bowstrings and leaf wax.')})},
 obsidianmoss:{key:'obsidianmoss',name:'Obsidian glass-moss',items:['obsmoss'],
  tags:Object.assign(K('subtropic..hypertropic','arid','no',['X','BWk'],true),{harvest:HV('none',[],true,'Desiccation-tolerant dark velvet mats in micro-cracks of floor obsidian reviving on night dew; used to pack trade glass and as respiratory balm.')})},
};
GCH.plantOfItem=item=>{for(const k in GCH.PLANTS)if(GCH.PLANTS[k].items.indexOf(item)>=0)return GCH.PLANTS[k];return null;};
GCH.FRUIT_KEYS=[];

// ---------------------------------------------------------------- zones from the fields (the host's: biomes/WORLD.md, BIO.field)
// hot 0 at +26 degC, 1 at +40 (the Deep); cold 0 at +16, 1 at -14 (the walls' frost belt); salt (a crust in the hollows), wash (a wadi's
// cobble floor), road (the bench road's worn track), barren (over 8.8 km: no air for a plant; the ice), slope and rock (the cliffs).
//   floor   the abyssal desert (XW, under -250 m): bare pavement, salt tufts in the hollows only
//   desert  the cold desert (BWk, the benches, the sill, the headwall): the bench and sill set, thin
//   wadi    the dry channels (Z7): bunch grass and sac brush where the runoff soaks in
//   wall    ET and up: lichen on the rock, grey cushions, frost puffs over 5 km
function zones(x,z){const F=n=>BIO.field(n,x,z);
 const slope=F('slope'),rock=F('rock'),cold=F('cold'),hot=F('hot'),salt=F('salt'),wash=F('wash'),road=F('road'),barren=F('barren'),abyss=F('abyss');
 const cliff=smooth(.75,.92,slope)*smooth(.3,.6,rock),live=(1-barren)*(1-cliff)*(1-smooth(.4,.8,road)),gentle=smooth(.55,.25,slope);
 return{slope,rock,cold,hot,salt,wash,road,barren,abyss,cliff,live,gentle,
  floor:live*Math.max(abyss,smooth(.45,.75,hot)),
  desert:live*smooth(.6,.35,hot)*smooth(.45,.25,cold)*(1-abyss),
  wadi:live*wash,
  wall:live*smooth(.3,.5,cold),
  high:live*smooth(.6,.8,cold)};}
GCH.zones=zones;
GCH.blocked=()=>false;   /* no trees of its own to keep clear of (the kin keep their own space: 87) */

// ---------------------------------------------------------------- procedural cards (the fallback when the page carries no pack)
reseed(942011);
const G2=BIO.tex.grey,TX={};
TX.tuft=BIO.alphaTex(256,(g,S)=>{g.lineCap='round';for(let k=0;k<70;k++){const x0=S/2+rr(-40,40),a=-Math.PI/2+rr(-.7,.7),L=S*rr(.35,.85);g.strokeStyle=G2(lerp(110,235,rng()));g.lineWidth=rr(2,4);
 g.beginPath();g.moveTo(x0,S);g.quadraticCurveTo(x0+Math.cos(a)*L*.5,S+Math.sin(a)*L*.6,x0+Math.cos(a)*L,S+Math.sin(a)*L);g.stroke();}},[150,150,150]);
TX.blob=BIO.alphaTex(128,(g,S)=>{for(let i=0;i<160;i++){const x=S/2+(rng()-.5)*S*.9,y=S/2+(rng()-.5)*S*.9;if(Math.hypot(x-S/2,y-S/2)>S*.45)continue;g.fillStyle=G2(lerp(120,235,rng()));g.beginPath();g.arc(x,y,rr(3,9),0,TAU);g.fill();}},[160,160,160]);
TX.spear=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<11;k++){const a=-.42+k*.085,x0=S*(.44+.12*((k*17)%7)/7),L=S*(.66+.28*((k*29)%5)/5);g.fillStyle=G2(lerp(130,225,rng()));
 g.beginPath();g.moveTo(x0-6,S);g.lineTo(x0+Math.sin(a)*L,S-Math.cos(a)*L);g.lineTo(x0+6,S);g.closePath();g.fill();}},[135,160,165]);
TX.silk=BIO.alphaTex(256,(g,S)=>{for(let k=0;k<48;k++){const x0=S*(.38+.24*rng()),a=-Math.PI/2+rr(-.55,.55),L=S*rr(.45,.92);g.strokeStyle=G2(lerp(170,245,rng()));g.lineWidth=rr(1.5,3);
 g.beginPath();g.moveTo(x0,S);g.quadraticCurveTo(x0+Math.cos(a)*L*.45,S+Math.sin(a)*L*.55,x0+Math.cos(a)*L,S+Math.sin(a)*L);g.stroke();}},[215,200,155]);
GCH.TEX=TX;

// ---------------------------------------------------------------- geometries
const G={};
G.tuft=function(){const pos=[],uv=[],nor=[];
 for(let k=0;k<3;k++){const a=k/3*Math.PI+.2,ca=Math.cos(a),sa=Math.sin(a);const P=[[-.5,0],[.5,0],[.5,1],[-.5,1]].map(q=>[ca*q[0],q[1],sa*q[0],q[0]+.5,1-q[1]]);
  [0,1,2,0,2,3].forEach(i=>{pos.push(P[i][0],P[i][1],P[i][2]);uv.push(P[i][3],P[i][4]);nor.push(-sa,0,ca);});}
 return BIO.geo._make(pos,nor,uv);};
G.flat=function(){const pos=[],uv=[],nor=[];const P=[[-.5,-.5],[.5,-.5],[.5,.5],[-.5,.5]].map(q=>[q[0],0,q[1],q[0]+.5,q[1]+.5]);
 [0,2,1,0,3,2].forEach(i=>{pos.push(P[i][0],P[i][1],P[i][2]);uv.push(P[i][3],P[i][4]);nor.push(0,1,0);});return BIO.geo._make(pos,nor,uv);};
/* a basalt column's broken piece: a hexagonal prism, unit across and tall (the talus under the colonnade) */
G.column=function(){return new T3.CylinderGeometry(.5,.5,1,6,1,false).translate(0,.5,0);};
GCH.G=G;

// ---------------------------------------------------------------- materials (the slots are materials.json's families: BIO.libSwap)
const lf=(tex,key,o)=>BIO.leafMat(tex,key,o);
const vcolM=(r)=>new T3.MeshStandardMaterial({color:0xffffff,map:WHITE2,roughness:r==null?.78:r,metalness:0,vertexColors:true});
GCH.ROCKTEX=null;
GCH.MAT={
 needle:lf(TX.tuft,'needle',{swayW:'(position.y)',swayA:.06}),
 sac:lf(TX.tuft,'sac',{swayW:'(position.y)',swayA:.04}),
 cush:lf(TX.tuft,'cush',{swayW:'0.0',swayA:0}),
 ember:lf(TX.tuft,'ember',{swayW:'(position.y)',swayA:.03}),
 pebble:lf(TX.blob,'pebble',{swayW:'0.0',swayA:0,alphaTest:.3}),
 rosette:lf(TX.blob,'rosette',{swayW:'0.0',swayA:0,alphaTest:.3}),
 samph:lf(TX.tuft,'samph',{swayW:'(position.y)',swayA:.05}),
 grass:lf(TX.tuft,'grass',{swayW:'(position.y)',swayA:.12}),
 lichen:lf(TX.blob,'lichen',{swayW:'0.0',swayA:0,alphaTest:.3}),
 puff:lf(TX.tuft,'puff',{swayW:'0.0',swayA:0}),
 tspear:lf(TX.spear,'tspear',{swayW:'(position.y)',swayA:.03}),
 dikesilk:lf(TX.silk,'dikesilk',{swayW:'(position.y)',swayA:.1}),
 vcol:vcolM(.8),
 waxy:vcolM(.48),
 solid:BIO.solidMat(WHITE2,0xffffff),
 rock:BIO.solidMat(GCH.ROCKTEX),
};
const M=GCH.MAT;
GCH.LIB=BIO.libSwap('greatchasm',M);   /* every slot materials.json names takes its library map; no pack, no change */

// ---------------------------------------------------------------- instanced items (10 preserved + 8 new bespoke furnace-trench species)
BIO.def('needle',G.tuft(),M.needle,{label:'Chasm needle-fur'});
BIO.def('sac',G.tuft(),M.sac,{label:'Trench sac-brush'});
BIO.def('cush',G.tuft(),M.cush,{label:'Bench grey-cushion'});
BIO.def('ember',G.tuft(),M.ember,{label:'Furnace ember-scrub'});
BIO.def('pebble',G.flat(),M.pebble,{label:'Komatiite pebble-mat'});
BIO.def('rosette',G.flat(),M.rosette,{label:'Chasm crust-rosette'});
BIO.def('salt',G.tuft(),M.samph,{label:'Abyssal salt-tuft'});
BIO.def('grass',G.tuft(),M.grass,{label:'Wadi bunch-grass'});
BIO.def('lichen',G.flat(),M.lichen,{label:'Colonnade wall-lichen'});
BIO.def('puff',G.tuft(),M.puff,{label:'Rim frost-puff'});
// 8 new bespoke furnace-trench, dike-shade, sill, and headwall species
BIO.def('pleatcol',BIO.fung.bladder({swell:.42,neck:.68,pleats:12,pleatA:.16,seg:12,rings:6,h:2.1}),M.waxy,{label:'Dike pleat-column'});
BIO.def('fscale',BIO.fung.cap({form:'disc',h:.14,seg:9,rings:3,wav:5,wavA:.18,lump:.2,under:'none',seed:94211}),M.waxy,{label:'Furnace scale-crust'});
BIO.def('sillspin',BIO.fung.stalk({r0:.1,r1:.022,bend:.28,ribs:5,ribA:.15,seg:6,rings:5}),M.vcol,{label:'Sill wind-spindle'});
BIO.def('hwthorn',BIO.fung.cap({form:'dome',h:.58,seg:10,rings:4,ribs:8,lump:.38,under:'none',seed:94214}),M.vcol,{label:'Headwall chaos-thorn'});
BIO.def('dikesilk',G.tuft(),M.dikesilk,{label:'Dike-rib silk-tuft'});
BIO.def('bbottle',BIO.fung.bladder({swell:.85,neck:.28,pleats:6,pleatA:.08,seg:10,rings:5,h:1.25}),M.vcol,{label:'Basalt bottle-root'});
BIO.def('tspear',G.tuft(),M.tspear,{label:'Thermal lance-leaf'});
BIO.def('obsmoss',BIO.fung.cap({form:'dome',h:.24,seg:9,rings:3,lump:.3,under:'none',seed:94218}),M.vcol,{label:'Obsidian glass-moss'});
BIO.def('boulder',new T3.IcosahedronGeometry(1,1),M.rock,{label:'Boulders (basalt)'});
BIO.def('stone',new T3.IcosahedronGeometry(1,0),M.rock,{label:'Stones (desert pavement\'s cobbles)'});
BIO.def('column',G.column(),M.rock,{label:'Fallen basalt columns'});
})();
