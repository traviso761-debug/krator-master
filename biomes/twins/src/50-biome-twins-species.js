// ================================================================= TWINS — the kit: its ground classes, its items, its materials
// The Twins (PLAN.md): a tall, cold, black range between Xanadu and the Catch with two small active volcanoes on it. Away from the vents
// and the tube mouths nothing grows (PLAN.md section 5, zone 5: "zero vascular plants"), so most of the kit is what lies on the ground:
// the titanium-basalt blocks and the frost-shattered scree, the obsidian coulees' black glass, the stones; the guides' cairns along the
// sprints; and where a tube breathes warm air out into the frost or a geothermal fissure melts an oasis in the scree, eighteen endemic
// species strictly gated to warm breath collars, H2S decoy vents, sinter aprons and subglacial fumarolic ice-tower margins.
// Engine-independent: everything through BIO (BIOME-API.md); placement in 60, the order in 70.
const TWINS={};
BIO.kit('twins');
TWINS.TAGS={climate:'cold',aridity:'semiarid',abyssal:false,riparian:'no',koppen:['ET','EF']};
const K=(clim,arid,rip,kp,o)=>Object.assign({climate:clim,aridity:arid,abyssal:false,riparian:rip,koppen:kp},o||{});
const HV=(w,e,m,n,f)=>{const o={wood:w,edible:e,medicinal:m,notes:n};if(f)o.fruit=f;return o;};
// ---------------------------------------------------------------- the 18 species (PLAN.md sections 5, 5.1, 5.2): warm-collar, H2S-indicator, oasis and ice-tower flora
TWINS.SPECIES=[
 {id:'fumarole-fern',key:'fumarole-fern',name:'Fumarole-fern',where:'the warm, humid collars round the tube openings and mouths (+12 to +16 C air in a -4 C scree)',habit:'a clump of bright green fronds 0.4-0.9 m',kin:'PLAN.md section 5.2',items:['fern'],
  tags:K('cold..polar','subhumid..humid','no',['ET','EF'],{zone:'collar',heat:'12-30 C',origin:'earth',harvest:HV('none: herbaceous rhizome and soft steam-fronds','fiddleheads boiled twice in sweet meltwater; bitter if gathered near sour vents','warm poultice of bruised fronds for frost-nipped fingers','caravan crews watch its green ring from afar to spot breathable tube mouths in whiteout')})},
 {id:'cinder-cushion',key:'cinder-cushion',name:'Cinder-cushion',where:'the warm collars and the periglacial ring of the oases: hemispheric cushions in the warm rock cracks',habit:'a dense dome 0.2-0.8 m across',kin:'PLAN.md sections 5 and 5.2',items:['cushion'],
  tags:K('cold..polar','semiarid..mild','no',['ET','EF'],{zone:'periglacial',heat:'3-15 C',origin:'earth',harvest:HV('dead woody taproot core dried as slow tinder','none: resinous, gritty cushion','boiled taproot astringent for altitude nosebleeds','packs tight windproof domes in warm scoria fissures; dry dead domes burn like peat')})},
 {id:'bobby-sock-sedge',key:'bobby-sock-sedge',name:'Bobby-sock sedge',where:'the oases\' warm turf on 15-35 C ground along the runoff rills: the mules\' and yaks\' night grazing',habit:'a tussock of grey-green blades 0.3-0.6 m, white silica cuffs at the root',kin:'biomes/geyser puna (PLAN.md section 5.1, 3)',items:['sedge'],
  tags:K('cold..polar','mild..subhumid','both',['ET','EF'],{zone:'turf',heat:'12-36 C',origin:'earth',harvest:HV('silica-stiffened culms braided into mule hobbles and boot insoles','sweetish basal white pith chewed raw; prime night-fodder for pack yaks and mules','ash of silica basal sheaths dusted on saddle sores','named for the chalk-white opaline silica crust precipitated round its lower stems')})},
 {id:'dwarf-agate-pine',key:'dwarf-agate-pine',name:'Dwarf agate-pine (krummholz)',where:'the drier warm-soil margins of the oases (8-18 C ground), wind-flagged',habit:'a twisted bole with banded agate bark under a flat flagged crown, 2-4 m',kin:'biomes/xanadu ranges, the agate tree (PLAN.md section 5.1, 2)',items:['kbole','kcrown'],
  tags:K('montane..cold','semiarid..mild','no',['ET','BSk'],{zone:'margin',heat:'8-18 C',origin:'krator',harvest:HV('dense silica-banded krummholz heartwood, prized for knife hafts and tally-sticks; Guild taboo forbids felling for fuel','roasted seeds from small serotinous cones in lean crossings','turpentine pitch melted with yak tallow as a wind-crack salve','creeping wind-sheared cousin of Xanadu\'s agate trees on warm fault benches')})},
 {id:'brimstone-needles',key:'brimstone-needles',name:'Brimstone needles',where:'the lips of the fumaroles and the sulphur vents (70 C and over)',habit:'yellow sulphur crystals in sprays 5-25 cm',kin:'mineral (PLAN.md section 4.2: the Brimstone-Tarn\'s yellow needles)',items:['needles'],
  tags:K('cold..polar','arid..semiarid','no',['ET','EF'],{zone:'fumarole',heat:'70-98 C',origin:'native',harvest:HV('mineral: brittle orthorhombic sulfur crystal sprays','inedible: acrid native sulfur','powdered sublimed sulfur compounded into mange and frost-rot ointments','scraped by caravan guides to daub yellow way-marks atop route cairns')})},
 {id:'sulfide-lichen',key:'sulfide-lichen',name:'Decoy-mouth sulfur lichen (Chrysothrix vulkanus)',where:'H2S-weeping decoy tube portals, poisoned sump rims and sour fumarole throats',habit:'vivid golden-chartreuse and pale verdigris matte crustose patches 0.12-0.55 m across',kin:'chemolithotrophic crust (PLAN.md sections 4.3 and 5.2)',items:['sulfidecrust'],
  tags:K('cold..polar','arid..mild','no',['ET','EF'],{zone:'decoy-vent',heat:'8-65 C',origin:'native',harvest:HV('none: friable matte sulfur-crust thallus','toxic: concentrated sulfites and arsenic salts','none: caustic dust irritates lungs','thrives on hydrogen sulfide gas; heavy golden-chartreuse crusts warn seasoned guides away from lethal decoy tubes')})},
 {id:'icicle-moss',key:'icicle-moss',name:'Tube-brow drip-moss',where:'warm lava-tube brows, steam-cave arches and lukewarm seep overhangs where breath condenses inside the frost rim',habit:'emerald pendant moss curtains 0.25-0.85 m hanging in tapered drip-strands',kin:'bryophyte (PLAN.md section 5.2)',items:['iciclemoss'],
  tags:K('cold..polar','humid','yes',['ET','EF'],{zone:'brow-drip',heat:'6-24 C',origin:'earth',harvest:HV('none: soft absorbent bryophyte strands','squeezed for sweet condensed meltwater when skins run dry','clean boiled moss pads packed as absorbent wound dressings','hangs where warm humid exhaust condenses against cold basalt arches just inside the rime line')})},
 {id:'brimstone-cup',key:'brimstone-cup',name:'Brimstone-cup chalice',where:'warm silica sinter and travertine runoff aprons (25-55 C) on the Brazier and Catch-Lookout',habit:'waxy ochre-and-crimson thermophilic cup fungoids 6-22 cm across in clustered troops',kin:'xeno-fungoid (PLAN.md section 5.1)',items:['brimcup'],
  tags:K('cold..polar','mild..humid','yes',['ET','EF'],{zone:'sinter-apron',heat:'25-55 C',origin:'krator',harvest:HV('none: rubbery thermophilic cup body','parboiled crimson rims eaten sour-pickled by Xanadui drovers; raw cups cause vertigo','dried spore-meal steeped in micro-doses to steady mountain sickness','cups flush vivid crimson inside ochre margins along 25-55 C sinter sheet-flow')})},
 {id:'erebus-lotus',key:'erebus-lotus',name:'Woolly steam-lotus',where:'warm subglacial vent collars, steam-cave thresholds and fumarolic ice-tower feet on the Rime Twin and Iron Shroud',habit:'dense white-felted rosette 0.2-0.55 m across wrapping a dark plum thermal capitulum',kin:'alpine lanate composite (PLAN.md sections 5 and 6)',items:['erebuslotus'],
  tags:K('polar','semiarid..subhumid','no',['EF','ET'],{zone:'ice-collar',heat:'4-16 C',origin:'earth',harvest:HV('felted dead leaf-bases twisted into slow stove wicks','none: intensely bitter sesquiterpene sap','steamed woolly bracts infused for snow-blindness compresses and chest chill','hollow fleece traps fumarolic warmth 12 C above the surrounding glacier air')})},
 {id:'sinter-stromatolite',key:'sinter-stromatolite',name:'Sinter stromatolite cushion',where:'38-68 C spring lips and shallow geyserite overflow benches on the Brazier and Catch-Lookout',habit:'living terraced orange-rust cyanobacterial and xeno-mat cushions 0.2-0.7 m wide',kin:'biomes/geyser thermophile mat (PLAN.md section 5)',items:['stromatolite'],
  tags:K('cold..polar','humid','yes',['ET','EF'],{zone:'spring-lip',heat:'38-68 C',origin:'krator',harvest:HV('calcified lower laminae ground as fine polishing grit','inedible: silicified microbial grit','warm mineral slime applied to cracked hooves','accretes millimetre-thin opaline and travertine terraces along hot spring rims')})},
 {id:'steam-liverwort',key:'steam-liverwort',name:'Steam-breath liverwort',where:'+10 to +26 C damp basalt thresholds round tube openings, seeps and sheltered oasis stones',habit:'glossy dark-jade dichotomous thallus mat 0.18-0.55 m across with gemma cups',kin:'marchantiophyte (PLAN.md section 5.2)',items:['liverwort'],
  tags:K('cold..polar','subhumid..humid','both',['ET','EF'],{zone:'breath-threshold',heat:'10-26 C',origin:'earth',harvest:HV('none: flat fleshy thallus','none: pungent oil-body taste','crushed jade thallus rubbed on sulfur-burned skin and chapped lips','sheets condensing basalt slabs where warm exhaust meets cold mist')})},
 {id:'mudpot-samphire',key:'mudpot-samphire',name:'Mudpot glasswort',where:'warm acid-altered kaolinite clay rings round bubbling mud pots and sour sump ash (18-56 C)',habit:'jointed grey-rose and rust succulent stems 0.15-0.42 m in low clumps',kin:'halophyte-acidophyte (PLAN.md section 5)',items:['samphire'],
  tags:K('cold..polar','semiarid..subhumid','no',['ET','EF'],{zone:'mudpot-ring',heat:'18-56 C',origin:'krator',harvest:HV('dried stems burned for soda-alum mordant ash','young crisp tips blanched in sweet water to leach alum, sour-salty trail greens','astringent alum-rich juice dabbed on blistered feet','sequesters aluminum and iron sulfates from acid kaolinite mud')})},
 {id:'obsidian-beard',key:'obsidian-beard',name:'Obsidian-crack beard-tuft',where:'warm steam-cracks in obsidian coulee fronts, fault scarps and heated basalt blocks (8-34 C)',habit:'silvery-pewter heat-curled filamentous tufts 0.12-0.35 m wedged in glass seams',kin:'fruticose steam-lichen (PLAN.md sections 3.1 and 5)',items:['obsbeard'],
  tags:K('cold..polar','arid..mild','no',['ET','EF'],{zone:'steam-crack',heat:'8-34 C',origin:'native',harvest:HV('wirier dry tufts stuffed into boot toes for thermal insulation','boiled thrice with ash to yield an emergency mucilage gruel','usnic decoction used to wash festering obsidian cuts','curls tight and black-silver in dry gales, uncurling pewter-grey when a crack vents steam')})},
 {id:'vent-tube-wormwort',key:'vent-tube-wormwort',name:'Silica chimney-wort',where:'45-75 C hot spring throats, cauldron aprons and geyserite splash margins',habit:'clustered pale opaline-sheathed chemoautotrophic tubes 0.14-0.45 m with rust-red crowns',kin:'xeno-chemotroph (PLAN.md section 5)',items:['wormwort'],
  tags:K('cold..polar','humid','yes',['ET','EF'],{zone:'hot-throat',heat:'45-75 C',origin:'krator',harvest:HV('hollow opaline tubes gathered as reed-pipes and sipping straws for hot springs','toxic: sulfide-fixing symbiont flesh','none','secretes rigid translucent geyserite sleeves around its soft crimson plume')})},
 {id:'pyroduct-bladder',key:'pyroduct-bladder',name:'Pyroduct bladder-wort',where:'sheltered warm collapse ledges and trench alcoves (+12 to +28 C) at pyroduct openings',habit:'rosette of translucent amber-olive inflated air-bladders 0.15-0.42 m',kin:'xeno-sac fern (PLAN.md section 5.2)',items:['pyrobladder'],
  tags:K('cold..polar','subhumid..humid','no',['ET','EF'],{zone:'collapse-ledge',heat:'12-28 C',origin:'krator',harvest:HV('dried parchment bladders oiled for windproof tinder pouches','mucilaginous inner gel sucked raw against high-altitude dry-throat','cooling gel laid over steam scalds','inflated double-walled sacs buffer sudden katabatic downdrafts at tube mouths')})},
 {id:'tarn-quillwort',key:'tarn-quillwort',name:'Geothermal tarn-quillwort',where:'warm shallow spring margins, soaking-basin rims and lukewarm seep rills (11-44 C)',habit:'stiff upright tuft of silica-ribbed olive-bronze awl quills 0.22-0.55 m',kin:'isoetid lycophyte (PLAN.md sections 3.2 and 5.1)',items:['quillwort'],
  tags:K('cold..polar','humid','yes',['ET','EF'],{zone:'tarn-margin',heat:'11-44 C',origin:'earth',harvest:HV('silica-ribbed dry quills bundled as pot-scourers','starchy basal corms roasted in hot sinter sand, nutty and filling','none','roots in warm submerged sinter grit where frost never penetrates')})},
 {id:'fumarole-crust',key:'fumarole-crust',name:'Iron-alum fumarole crust',where:'52-85 C acid steam vents, boiling cauldron rims and hot sump fissures',habit:'velvety crimson-violet and rust-plum thermophilic crust 0.16-0.6 m across',kin:'acidophilic archaeal-fungal crust (PLAN.md section 5)',items:['fumarolecrust'],
  tags:K('cold..polar','arid..subhumid','no',['ET','EF'],{zone:'acid-vent',heat:'52-85 C',origin:'krator',harvest:HV('scraped crust yields fast crimson-plum wool dye needing no extra mordant','inedible: harsh iron-alum salts','styptic alum-crust powder pressed onto deep cuts','marks scalding 55-85 C acid steam seams where boots will char')})},
 {id:'agate-heath',key:'agate-heath',name:'Copper agate-heath',where:'8-18 C dry warm oasis rims, fault benches and outer breath collars',habit:'low wind-clipped cushion-shrub of coppery-russet scale-leaves 0.2-0.55 m',kin:'ericoid dwarf shrub, companion to dwarf-agate-pine (PLAN.md section 5.1)',items:['agateheath'],
  tags:K('montane..cold','semiarid..mild','no',['ET','BSk'],{zone:'dry-rim',heat:'6-18 C',origin:'earth',harvest:HV('wiry resinous twigs bundled as aromatic kindling where gathering is lawful','tart russet snow-berries nibbled dried on the march','spiced leaf-tea brewed at oasis halts to warm chilled limbs','hugs dry 8-18 C warm rims alongside flagged agate-pines','tiny russet-red waxy berry, tart and resinous')})}];
TWINS.byKey={};TWINS.speciesOfItem={};TWINS.plantOfItem={};
for(const s of TWINS.SPECIES){TWINS.byKey[s.key]=s;for(const it of s.items){TWINS.speciesOfItem[it]=s.key;TWINS.plantOfItem[it]=s;}}
// ---------------------------------------------------------------- the ground classes (sRGB; PLAN.md sections 1, 3 and 5)
TWINS.GROUND={
 basalt:{col:0x252326,name:'Titanium basalt (black, an ilmenite sheen)'},
 scree:{col:0x3a3532,name:'Frost-shattered scree (cinder and blocks of the old flows)'},
 obsidian:{col:0x111114,name:'Obsidian rubble (the coulees\' black glass, frost-shattered)'},
 snow:{col:0xe9eef3,name:'Snow (lying in the hollows and on the shaded lee)'},
 rime:{col:0xd3dce4,name:'Rime feathers (the wind\'s fog frozen on the stones, grown into the wind)'},
 path:{col:0x5b544c,name:'The caravans\' trodden line (cinder ground to grit, dusted with the stones\' lichens)'},
 moss:{col:0x3e6a2c,name:'Steam-moss (the warm collar: green in the black scree, no snow on it)'},
 lichen:{col:0x6d5a2c,name:'Rock lichens (orange, ochre and black crusts on the stable stones)'},
 sinter:{col:0xd9d2c0,name:'Silica sinter (the oases\' white aprons, laid down by the hot water)'},
 mat:{col:0xc8762a,name:'Thermophile mats (orange, ochre and black cyanobacteria on the warm runoff: geyser puna kin)'},
 mud:{col:0x9a8580,name:'Kaolinite mud (grey-rose clay round the mud pots, acid-altered basalt)'},
 turf:{col:0x56803a,name:'Warm turf (bobby-sock sedge and emerald steam-moss on 15-35 C ground)'},
 ice:{col:0x9fbfd2,name:'Glacier ice (blue, rimed: the summit ice and the hanging snouts)'},
 sulph:{col:0xd6bd3a,name:'Sulphur (yellow crusts and needles round the fumaroles)'},
 crust:{col:0x2c2b30,name:'Lava crust (silvery-black pahoehoe: thin over the molten, it breaks underfoot)'},
 ash:{col:0x6e6a66,name:'Ash (grey, wind-laid: it hides what it lies on)'}};
TWINS.KEYS=['scree','obsidian','snow','rime','path','moss','lichen','sinter','mat','mud','turf','ice','sulph','crust','ash'];
TWINS.XKEYS=['sinter','mat','mud','turf','ice','sulph','crust','ash'];
const _X={};
TWINS.groundAt=function(x,z,o){const F=BIO.host.fields,{smooth,clamp}=BIO.fn;o=o||{};
 const w=F.warm(x,z),p=F.path(x,z);
 o.obsidian=F.obsidian(x,z)*(1-.6*p);o.scree=F.scree(x,z)*(1-o.obsidian*.8);o.path=p;
 o.moss=clamp(smooth(.15,.7,w),0,1);o.snow=F.snow(x,z)*(1-.85*p);o.rime=F.rime(x,z)*(1-o.snow)*(1-.7*p)*.8;
 o.lichen=F.lichen(x,z)*(1-o.snow)*(1-o.moss);
 for(const k of TWINS.XKEYS)_X[k]=0;if(F.cls)F.cls(x,z,_X);for(const k of TWINS.XKEYS)o[k]=clamp(_X[k]==null?0:_X[k],0,1);
 const cover=Math.max(o.sinter,o.mat,o.mud,o.turf,o.ice,o.sulph,o.crust,o.ash),warmC=Math.max(o.sinter,o.mat,o.mud,o.turf,o.sulph,o.crust);
 if(cover>0){o.scree*=1-cover;o.obsidian*=1-cover;o.lichen*=1-cover;o.moss*=1-Math.max(o.sinter,o.mat,o.mud,o.ice,o.crust);o.snow*=1-warmC;o.rime*=1-cover;}
 return o;};
// ---------------------------------------------------------------- the items and palettes
TWINS.PAL={basalt:[0x4a4744,0x403e40,0x3a3839,0x524c48],rubble:[0x5e5650,0x534d48,0x665c52],oxid:[0x6e3a2a,0x7a4230],
 obsidian:[0x17171c,0x1d1c22,0x222028,0x1a1920],sulphur:[0xd8b928,0xe2c534,0xc9a81e],rime:[0xc9d3dc,0xb8c4ce],
 fern:[0x5f9a3a,0x6aa63e,0x4e8a32,0x78b048],cushion:[0x3c6a2a,0x4a7a30,0x58843a,0x2f5a24,0x6e8e3c],
 sedge:[0x8aa86a,0x9ab478,0x7a9a5c,0xa4b884],agate:[0xa0522d,0xc8843c,0x7a5a8a,0x8a3a2a,0xd0a050],needle:[0x2f4a26,0x3a5a2c,0x445e30],
 brim:[0xe8cf3a,0xf2dc50,0xd4b62a],sinter:[0xe2dccc,0xd8d0bc,0xcfc6b0],ice:[0xb8d4e4,0xa6c6da,0xc8dee8],wood:[0x5a4a3a,0x6a5844,0x4a3c30],iron:[0x3a3634,0x2e2a28],
 sulfide:[0xd8dc2e,0xc4d438,0x9ec46a,0xe4d032],iciclemoss:[0x2e8a46,0x3aa052,0x28783c,0x48b05c],
 brimcup:[0xd86a28,0xc84a24,0xe08232,0xb83c22],lotus:[0xeae6dc,0xf2efe6,0xded8cc],
 stromatolite:[0xc86424,0xd4782e,0xa84c1e,0xb85a22],liverwort:[0x266838,0x2e7840,0x1f5830,0x388448],
 samphire:[0x9e6a68,0xb07a72,0x8a5c5e,0xa88278],obsbeard:[0x62666e,0x70757e,0x585c64,0x7c828c],
 wormwort:[0xdcd6c8,0xe6e0d2,0xcac2b2],bladder:[0x7e8c38,0x8e9a42,0x6c7c30,0x9ca44c],
 quill:[0x5e7840,0x6e884a,0x506a38,0x7c8e52],fumarolecrust:[0x8e2e4a,0xa43852,0x782644,0x9c4238],
 heath:[0x9a5432,0xac623a,0x86482c,0xb87042]};
(function(){const T3=BIO.host.THREE,K=KRAND,FG=BIO.fung,S=0x7A15;
 const cardTex=()=>{const t=new T3.DataTexture(new Uint8Array([196,208,192,255]),1,1,T3.RGBAFormat);t.needsUpdate=true;return t;};
 const block=(det,seed,flat)=>{const g=new T3.IcosahedronGeometry(1,det),p=g.attributes.position,key=new Map();
  for(let i=0;i<p.count;i++){const x=p.getX(i),y=p.getY(i),z=p.getZ(i),k=Math.round(x*1e3)+','+Math.round(y*1e3)+','+Math.round(z*1e3);
   let f=key.get(k);if(f==null){f=.72+.5*K.unit(K.hash(seed,key.size,0xB10C));key.set(k,f);}
   p.setXYZ(i,x*f,y*f*(flat==null?.78:flat),z*f);}
  g.computeVertexNormals();return g;};
 const glassBlock=seed=>{const g=block(0,seed,.82).toNonIndexed();g.computeVertexNormals();return g;};
 const merge=geos=>{const pos=[],uv=[],col=[],hasCol=geos.some(g=>!!g.attributes.color);
  geos.forEach(g=>{const G=g.index?g.toNonIndexed():g,P=G.attributes.position,U=G.attributes.uv,C=G.attributes.color;
   for(let i=0;i<P.count;i++){const x=P.getX(i),y=P.getY(i),z=P.getZ(i);pos.push(x,y,z);
    if(U)uv.push(U.getX(i),U.getY(i));else uv.push(x*.5+.5,y*.5+z*.5+.5);
    if(hasCol){if(C)col.push(C.getX(i),C.getY(i),C.getZ(i));else col.push(1,1,1);}}});
  const g=new T3.BufferGeometry();g.setAttribute('position',new T3.Float32BufferAttribute(pos,3));g.setAttribute('uv',new T3.Float32BufferAttribute(uv,2));
  if(hasCol)g.setAttribute('color',new T3.Float32BufferAttribute(col,3));g.computeVertexNormals();return g;};
 const tintGeo=(g,rgb)=>{const n=g.attributes.position.count,c=new Float32Array(n*3);for(let i=0;i<n;i++){c[i*3]=rgb[0];c[i*3+1]=rgb[1];c[i*3+2]=rgb[2];}g.setAttribute('color',new T3.Float32BufferAttribute(c,3));return g;};
 const vcolMat=()=>{const m=BIO.solidMat(null);m.vertexColors=true;return m;};
 const M=TWINS.MAT={
  rock:BIO.solidMat(null),obsidian:BIO.solidMat(null),cushion:BIO.solidMat(null),lichenCrust:BIO.solidMat(null),
  fern:BIO.leafMat(cardTex(),'twins-fern',{}),sedge:BIO.leafMat(cardTex(),'twins-sedge',{}),
  mossSurf:BIO.solidMat(null),chaliceSurf:vcolMat(),fleeceSurf:vcolMat(),thermalMat:BIO.solidMat(null),
  liverwort:BIO.leafMat(cardTex(),'twins-liverwort',{}),waxySurf:BIO.solidMat(null),opalineSurf:vcolMat(),alumSurf:BIO.solidMat(null),
  quill:BIO.leafMat(cardTex(),'twins-quill',{}),heath:BIO.leafMat(cardTex(),'twins-heath',{}),
  wood:BIO.solidMat(null),ice:BIO.solidMat(null),sinter:BIO.solidMat(null)};
 for(const k in M)M[k].userData.twins=k;
 const tg=it=>TWINS.plantOfItem[it].tags;
 // ---- non-flora ground, cairn and trap-wreck features
 BIO.def('boulder',block(1,S+1),M.rock,{label:'Scree blocks (titanium basalt, frost-shattered from the old flows)',cls:'feature',kind:'rock',sward:false});
 BIO.def('stone',block(0,S+2,.7),M.rock,{label:'Stones (frost-shattered basalt and cinder)',cls:'feature',kind:'rock',sward:false});
 BIO.def('block',block(0,S+5,.8),M.rock,{label:'A boulder field (frost-shattered basalt blocks)',cls:'feature',kind:'rock',sward:false});
 BIO.def('obsidian',glassBlock(S+3),M.obsidian,{label:'Obsidian blocks (black volcanic glass, shed by the coulee\'s front)',cls:'feature',kind:'glass',sward:false});
 BIO.def('cairnstone',block(0,S+4,.62),M.rock,{label:'A guide\'s cairn (stacked basalt, its cap daubed with sulphur: the Dark-Tube Road\'s marks)',cls:'landmark',kind:'cairn',sward:false});
 BIO.def('cone',new T3.LatheGeometry([[1,0],[.86,.22],[.5,.8],[.38,1],[.22,.96],[.1,.8],[0,.76]].map(q=>new T3.Vector2(q[0],q[1])),14),M.sinter,{label:'A sinter cone (geyserite laid down by a spouting spring)',cls:'feature',kind:'sinter',sward:false});
 BIO.def('plank',new T3.BoxGeometry(1,.09,.2),M.wood,{label:'Wreckage of a betrayed caravan (a wagon\'s frame, rimed)',cls:'feature',kind:'wreck',sward:false});
 BIO.def('wheel',(function(){const g=new T3.CylinderGeometry(.5,.5,.09,12,1,true);g.rotateX(Math.PI/2);const h=new T3.CylinderGeometry(.1,.1,.2,6);h.rotateX(Math.PI/2);return merge([g,h]);})(),M.wood,{label:'Wreckage of a betrayed caravan (a wagon wheel)',cls:'feature',kind:'wreck',sward:false});
 BIO.def('strongbox',(function(){const b=new T3.BoxGeometry(1,.62,.64);b.translate(0,.31,0);const l=new T3.BoxGeometry(1.04,.12,.68);l.translate(0,.66,0);return merge([b,l]);})(),M.wood,{label:'A merchant\'s strongbox (iron-bound, abandoned)',cls:'feature',kind:'wreck',sward:false});
 BIO.def('iceblock',block(0,S+8,.85),M.ice,{label:'Ice blocks (spall of the hanging seracs, rimed)',cls:'feature',kind:'ice',sward:false});
 // ---- 1..5: existing 5 species (with complete HV tags)
 const cushionGeo=(function(){const g=new T3.SphereGeometry(1,9,5,0,Math.PI*2,0,Math.PI*.5),p=g.attributes.position;
  for(let i=0;i<p.count;i++){const x=p.getX(i),y=p.getY(i),z=p.getZ(i),b=1+.08*Math.sin(x*9+z*7)*Math.sin(z*8-x*5);p.setXYZ(i,x*b,y*.6*b,z*b);}
  g.computeVertexNormals();return g;})();
 const kboleGeo=(function(){const g=new T3.CylinderGeometry(.09,.2,1,6,4),p=g.attributes.position;
  for(let i=0;i<p.count;i++){const y=p.getY(i)+.5;p.setX(i,p.getX(i)+.18*Math.sin(y*2.6)*y);p.setZ(i,p.getZ(i)+.08*Math.sin(y*4.1));p.setY(i,y);}
  g.computeVertexNormals();return g;})();
 const kcrownGeo=(function(){const L=[];[[0,0,0,1,.42],[.55,.05,.1,.8,.36],[1.0,-.02,-.08,.6,.3],[-.35,.04,-.12,.6,.3]].forEach((c,i)=>{const g=new T3.IcosahedronGeometry(1,1),p=g.attributes.position;
  for(let k=0;k<p.count;k++){const b=1+.14*K.unit(K.hash(S+60+i,k,0x9C1));p.setXYZ(k,c[0]+p.getX(k)*c[3]*b,c[1]+p.getY(k)*c[4]*b,c[2]+p.getZ(k)*c[3]*.8*b);}L.push(g);});return merge(L);})();
 const needlesGeo=(function(){const L=[];for(let i=0;i<7;i++){const g=new T3.ConeGeometry(.07,1,4);g.translate(0,.5,0);const a=K.unit(K.hash(S+70,i,1))*Math.PI*2,t=.25+.5*K.unit(K.hash(S+70,i,2)),h=.5+.5*K.unit(K.hash(S+70,i,3));
  g.scale(1,h,1);g.rotateZ(t);g.rotateY(a);L.push(g);}return merge(L);})();
 BIO.def('fern',BIO.geo.clump(),M.fern,{label:'Fumarole-ferns (bright green in the skylight\'s warm breath)',cls:'flora',kind:'fern',sward:false,tags:tg('fern')});
 BIO.def('cushion',cushionGeo,M.cushion,{label:'Cinder-cushions (dense green domes in the warm rock cracks)',cls:'flora',kind:'cushion',sward:false,tags:tg('cushion')});
 BIO.def('sedge',BIO.geo.clump(),M.sedge,{label:'Bobby-sock sedge (grey-green tussocks on the warm turf, white silica at the root)',cls:'flora',kind:'sedge',sward:false,tags:tg('sedge')});
 BIO.def('kbole',kboleGeo,M.rock,{label:'Dwarf agate-pine (krummholz: its bole banded like agate)',cls:'flora',kind:'tree',sward:false,tags:tg('kbole')});
 BIO.def('kcrown',kcrownGeo,M.cushion,{label:'Dwarf agate-pine (its flat crown flagged downwind)',cls:'flora',kind:'tree',sward:false,tags:tg('kcrown')});
 BIO.def('needles',needlesGeo,M.cushion,{label:'Brimstone needles (sulphur crystals on a fumarole\'s lip)',cls:'feature',kind:'mineral',sward:false,tags:tg('needles')});
 // ---- 6..18: the 13 new pyroduct, H2S-indicator, oasis and ice-tower species
 const sulfideGeo=FG.crust({lobes:7,lobeA:.32,seg:18,rings:3,crustK:.88,seed:S+101});
 const icicleMossGeo=(function(){const L=[];for(let i=0;i<7;i++){const a=i/7*Math.PI*2+.3*K.unit(K.hash(S+110,i,1)),r=i===0?0:.18+.22*K.unit(K.hash(S+110,i,2)),len=.55+.45*K.unit(K.hash(S+110,i,3)),w=.09+.05*K.unit(K.hash(S+110,i,4));
  const g=FG.pod({hang:true,h:len,tip:.55,seg:6,rings:4});g.scale(w,1,w);g.translate(Math.cos(a)*r,.04,Math.sin(a)*r);L.push(g);}
  const cap=new T3.SphereGeometry(.34,8,4,0,Math.PI*2,0,Math.PI*.55);cap.scale(1,.35,1);L.push(cap);return merge(L);})();
 const brimCupGeo=(function(){const L=[];[[0,0,1],[.42,.18,.68],[-.36,.24,.58]].forEach((q,i)=>{const g=FG.cap({form:'funnel',h:.52,seg:12,rings:4,wav:5,wavA:.08,under:'pores',stem:{h:.26,r:.16,r1:.22,seg:6,k:1.15},
  ringCol:[[0,[.62,.12,.10]],[.55,[.88,.26,.14]],[.85,[.96,.62,.18]],[1,[.98,.78,.28]]],seed:S+120+i});g.scale(q[2],q[2],q[2]);g.translate(q[0],0,q[1]);L.push(g);});return merge(L);})();
 const erebusLotusGeo=(function(){const L=[];for(let r=0;r<2;r++){const n=r===0?7:10,rad=r===0?.24:.44,lift=r===0?.22:.08,sc=r===0?.30:.38;
  for(let i=0;i<n;i++){const a=(i+(r*.5))/n*Math.PI*2,g=new T3.SphereGeometry(1,6,5);g.scale(.42*sc,.18*sc,sc);g.rotateX(-.48-r*.22);g.rotateY(a);
   g.translate(Math.cos(a)*rad,lift,Math.sin(a)*rad);tintGeo(g,r===0?[1,.98,.94]:[.92,.90,.86]);L.push(g);}}
  const head=new T3.SphereGeometry(.22,8,6,0,Math.PI*2,0,Math.PI*.6);head.scale(1,.85,1);head.translate(0,.12,0);tintGeo(head,[.38,.18,.28]);L.push(head);return merge(L);})();
 const stromatoliteGeo=(function(){const a=FG.crust({lobes:6,lobeA:.22,seg:18,rings:3,crustK:.9,seed:S+140});a.scale(1,1,1);
  const b=new T3.CylinderGeometry(.72,.92,.14,14,1);b.translate(0,.07,0);const c=new T3.CylinderGeometry(.44,.64,.12,12,1);c.translate(.05,.18,-.03);return merge([a,b,c]);})();
 const samphireGeo=(function(){const L=[];for(let i=0;i<6;i++){const a=i/6*Math.PI*2+.4*K.unit(K.hash(S+150,i,1)),lean=.18+.24*K.unit(K.hash(S+150,i,2)),segs=3+(i%2);
  for(let k=0;k<segs;k++){const g=new T3.SphereGeometry(.095*(1-k*.12),6,5);g.scale(1,1.85,1);const d=(k+.5)*.16;
   g.rotateZ(-lean);g.rotateY(a);g.translate(Math.cos(a)*d*Math.sin(lean+.25),(k+.5)*.22,Math.sin(a)*d*Math.sin(lean+.25));L.push(g);}}return merge(L);})();
 const obsBeardGeo=(function(){const L=[];for(let i=0;i<9;i++){const a=i/9*Math.PI*2+.35*K.unit(K.hash(S+160,i,1)),h=.55+.45*K.unit(K.hash(S+160,i,2));
  const g=FG.stalk({r0:.055,r1:.018,bend:.28+.18*K.unit(K.hash(S+160,i,3)),seg:5,rings:5});g.scale(1,h,1);g.rotateZ(.22);g.rotateY(a);L.push(g);}return merge(L);})();
 const wormwortGeo=FG.tube({n:7,r:.11,hMin:.45,spread:.28,seg:7,rimK:1.25,inK:.42,seed:S+170});
 const pyroBladderGeo=(function(){const L=[];[[0,0,1,0],[.34,.14,.76,.22],[-.30,.22,.70,-.24],[.08,-.32,.64,.18]].forEach((q,i)=>{const g=FG.bladder({swell:.68,neck:.22,pleats:7,pleatA:.07,h:1.15,seg:10,rings:5});
  g.scale(q[2]*.42,q[2]*.62,q[2]*.42);g.rotateZ(q[3]);g.rotateY(i*1.7);g.translate(q[0],0,q[1]);L.push(g);});return merge(L);})();
 const fumaroleCrustGeo=FG.crust({lobes:8,lobeA:.36,seg:20,rings:3,crustK:.82,seed:S+190});
 BIO.def('sulfidecrust',sulfideGeo,M.lichenCrust,{label:'Decoy-mouth sulfur lichen (matte golden-chartreuse crust where H2S weeps from poisoned tubes)',cls:'flora',kind:'lichen',sward:false,tags:tg('sulfidecrust')});
 BIO.def('iciclemoss',icicleMossGeo,M.mossSurf,{label:'Tube-brow drip-moss (emerald pendant moss curtains where warm breath condenses)',cls:'flora',kind:'moss',sward:false,tags:tg('iciclemoss')});
 BIO.def('brimcup',brimCupGeo,M.chaliceSurf,{label:'Brimstone-cup chalice (waxy crimson-and-ochre thermophilic cups on 25-55 C sinter)',cls:'flora',kind:'fungoid',sward:false,tags:tg('brimcup')});
 BIO.def('erebuslotus',erebusLotusGeo,M.fleeceSurf,{label:'Woolly steam-lotus (white-felted thermal rosette at subglacial vent and ice-tower collars)',cls:'flora',kind:'rosette',sward:false,tags:tg('erebuslotus')});
 BIO.def('stromatolite',stromatoliteGeo,M.thermalMat,{label:'Sinter stromatolite cushion (living terraced orange-rust mat building hot spring lips)',cls:'flora',kind:'mat',sward:false,tags:tg('stromatolite')});
 BIO.def('liverwort',BIO.geo.mat(),M.liverwort,{label:'Steam-breath liverwort (glossy dark-jade thallose mat on +12..+22 C breath thresholds)',cls:'flora',kind:'moss',sward:false,tags:tg('liverwort')});
 BIO.def('samphire',samphireGeo,M.waxySurf,{label:'Mudpot glasswort (jointed grey-rose acid-tolerant succulent ringing warm kaolinite mud pots)',cls:'flora',kind:'succulent',sward:false,tags:tg('samphire')});
 BIO.def('obsbeard',obsBeardGeo,M.lichenCrust,{label:'Obsidian-crack beard-tuft (silvery-pewter heat-curled filaments in warm glass and basalt cracks)',cls:'flora',kind:'lichen',sward:false,tags:tg('obsbeard')});
 BIO.def('wormwort',wormwortGeo,M.opalineSurf,{label:'Silica chimney-wort (clustered opaline-sheathed chemoautotrophic tubes in 45-70 C hot throats)',cls:'flora',kind:'tubewort',sward:false,tags:tg('wormwort')});
 BIO.def('pyrobladder',pyroBladderGeo,M.waxySurf,{label:'Pyroduct bladder-wort (warm-air insulating sac-fern on sheltered collapse ledges)',cls:'flora',kind:'fern',sward:false,tags:tg('pyrobladder')});
 BIO.def('quillwort',BIO.geo.clump(),M.quill,{label:'Geothermal tarn-quillwort (stiff silica-ribbed quills in warm tarn and basin margins)',cls:'flora',kind:'sedge',sward:false,tags:tg('quillwort')});
 BIO.def('fumarolecrust',fumaroleCrustGeo,M.alumSurf,{label:'Iron-alum fumarole crust (crimson-violet thermophilic crust bordering 55-85 C acid steam vents)',cls:'flora',kind:'crust',sward:false,tags:tg('fumarolecrust')});
 BIO.def('agateheath',BIO.geo.clump(),M.heath,{label:'Copper agate-heath (low wind-clipped russet heath on 8-18 C dry warm oasis rims)',cls:'flora',kind:'shrub',sward:false,tags:tg('agateheath')});
 for(const k in BIO.defs)BIO.defs[k].sward=false;
 TWINS.LIB=BIO.libSwap('twins',M);
 M.glass=M.obsidian;
})();
