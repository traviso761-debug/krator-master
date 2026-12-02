// ================================================================= OUTLANDS — the colony types, their forms and solitary decomposers
// biomes/outlands/PLAN.md section 4 (the owner, 2026-11-09): the native flora is COLONIAL, the Outlands only. A buried mycelium
// raises three or four FORMS, each serving the colony in one ROLE: collector (carries the light partner), drinker (catches and
// stores water), breeder (spores and pods), and a fourth fixed by the colony's TYPE (runner, warden, miner, nurse or pump). Three
// solitary saprophytes (logcrust, bonebloom, glowtubes) form the non-colonial decay layer. The lineage is fungoid (PLAN.md section 2):
// fleshy bodies, a photosynthetic or chemotrophic partner in caps, fringes, drums and pads; no leaves, no flowers, no wood.
// Every form is drawn on core/biome's fungoid parts (BIO.fung, 33-core-fungoid.js; PLAN.md section 12, C2).
BIO.kit('outl');
var OUTL={};
(function(){const {TAU,clamp,lerp,mix,smooth,rng,rr,ri,pick}=BIO.fn;
const T3=BIO.host.THREE,C=h=>new T3.Color(h);OUTL.C=C;
OUTL.TAGS={climate:'montane',aridity:'humid..arid',abyssal:false,riparian:'both',koppen:['Dfb','Cfa','BWk','BSk','BSh','ET']};
OUTL.KOPPEN={Dfb:.32,Cfa:.18,BWk:.24,BSk:.14,BSh:.06,ET:.06};
OUTL.ROLES=['collector','drinker','breeder','runner','warden','miner','nurse','pump'];
OUTL.ALL_ROLES=OUTL.ROLES.concat(['decomposer']);

// ---------------------------------------------------------------- the nine colony types (PLAN.md section 4, "The colony types")
const TY=(key,name,zone,forms,fourth,reach,how,station)=>({key,name,zone,forms,fourth,reach,how,station:!!station});
OUTL.TYPES=[
 TY('veil','Veil colony','Z3, cords to Z2/Z5',{collector:'fogpelt',drinker:'veilcap',breeder:'lantern',runner:'pleatcol'},'runner',[70,620],
  'One organism from the fog wall down to the dry ledges below it: its caps comb the fog, its cords carry the water down to the pleat columns, its cisterns on ground no fog reaches.',true),
 TY('mast','Mast colony','Z2, seeps',{collector:'deckcap',drinker:'curtain',breeder:'capshrub',warden:'combmast'},'warden',[60,460],
  'The wet valleys\' woodland. Its comb masts stand in lines on its seams, bleeding a gum that seals its cords against the neighbour\'s.',true),
 TY('copper','Copper colony','S4 gem hills',{collector:'greenfan',drinker:'drums',breeder:'tqshelf',miner:'lacecrust'},'miner',[45,400],
  'Copper is a cofactor its partner needs: the lace crust draws it from the rock, and the green bands are where it has fed. The Peak tribe follow it to the ore.',true),
 TY('nursery','Nursery colony','N2, Z5',{collector:'rosette',drinker:'gallstack',breeder:'podtower',nurse:'broodpad'},'nurse',[50,420],
  'Pays the nursery-tender hexapods in food; they spread its spores and crop its rivals.',true),
 TY('steppe','Steppe colony','Z4',{collector:'needlefur',drinker:'greycush',breeder:'sacbrush',warden:'ember'},'warden',[60,520],
  'Scarlet ember hedges along its seams; the red is a warning, and the tribes\' red dye.',true),
 TY('wadi','Wadi colony','Z7',{collector:'ribbon',drinker:'bellpool',runner:'stilt'},'runner',[40,240],
  'Lives on the floods: its ribbons take the runoff and shed their spores into it; its cords cross the live gravel on the stilt mounds\' roots.',true),
 TY('salt','Salt colony','Z6',{collector:'brinefilm',drinker:'glasstube',breeder:'saltfan',pump:'saltfan'},'pump',[80,700],
  'A desalinating organism; the pans\' pink is the colony.',true),
 TY('river','River colony','Z1, the 705 m lake',{collector:'mirepad',drinker:'pipereed',breeder:'glowbell'},null,[60,500],
  'Three forms; the warm valley needs no specialist.',true),
 TY('rim','Rim colony','Z8',{collector:'icecrust',drinker:'frostpuff',runner:'pebblemat'},'runner',[80,700],
  'Slow and old; living pebble plates carry its cords across the fellfield.',true),
];
OUTL.byType={};OUTL.TYPES.forEach(T=>OUTL.byType[T.key]=T);

// ---------------------------------------------------------------- all 35 native xeno species (32 colonial forms + 3 solitary decomposers)
const HV=(use,edible,notes)=>({wood:'none',use:use||'none',edible:edible||[],medicinal:/medicinal|physic|balm|remedy/i.test(notes||''),notes:notes||'',fruit:null});
const RAW_SPECIES=[
 {key:'fogpelt',name:'Fog pelt',type:'veil',role:'collector',c:'montane',a:'humid',r:'no',kp:['Dfb'],items:['crust'],
  how:'The damp crust carpet of the fog woods: violet and teal lobes, the veil colony\'s skin, feeding it in the cloud\'s weak light.',
  hv:HV('none',[],'Damp violet-teal biocrust skin feeding the veil colony under the cloud band.')},
 {key:'veilcap',name:'Veil cap',type:'veil',role:'drinker',c:'montane',a:'humid',r:'no',kp:['Dfb'],items:['stalk','vcap','fringe','crust'],
  how:'A smooth pale pillar under a flat disc cap 4-7 m across, hung with a fringe of fine threads that comb the fog; the drip falls into a ring at its foot. 10-16 m.',
  hv:HV('fibre (the threads)',[],'The threads are cut for cord; the drip ring is a drinking water cistern the colony keeps full.')},
 {key:'lantern',name:'Lantern stalk',type:'veil',role:'breeder',c:'montane',a:'humid',r:'no',kp:['Dfb'],items:['stalk','pod'],
  how:'A pale stalk topped by a cluster of pods that glow gold at dusk: the hexapods eat the pods and carry the spores.',
  hv:HV('none',[],'Bioluminescent dusk lantern pods; fog hexapods eat the pods and carry the spores.')},
 {key:'pleatcol',name:'Pleat column',type:'veil',role:'runner',c:'montane',a:'semiarid',r:'no',kp:['Dfb','Cfa','BWk'],items:['pleat'],
  how:'A ribbed sealed column at the far end of the veil colony\'s cords, on ledges the fog never reaches; it swells with the water the cords bring down. 3-8 m.',
  hv:HV('drinking water cistern',[],'The tribes\' wells: where no spring runs, a pleat column reservoir is tapped. Its water is the colony\'s.')},
 {key:'deckcap',name:'Deck cap',type:'mast',role:'collector',c:'montane',a:'humid',r:'both',kp:['Cfa','Dfb'],items:['stalk','dcap'],
  how:'Three or four decks of small caps up one stalk: the wet slope\'s canopy. 6-10 m.',
  hv:HV('fibre, fodder',[],'Stacked green-teal canopy decks spun into coarse cordage and cut for herd fodder.')},
 {key:'curtain',name:'Curtain weed',type:'mast',role:'drinker',c:'montane',a:'humid',r:'yes',kp:['Cfa','Dfb'],items:['fringe'],
  how:'A trailing veil of dark threads over the wet rock of a seep: the mast colony\'s drinker.',
  hv:HV('fibre',[],'Trailing seep-veil threads twisted into damp-proof twine and basketry.')},
 {key:'capshrub',name:'Cap-shrub',type:'mast',role:'breeder',c:'montane',a:'subhumid',r:'no',kp:['Cfa','Dfb'],items:['capsm'],
  how:'Small ochre and gold caps on short stalks in clumps: its spores ride the up-slope wind into the fog. 0.5-1.2 m.',
  hv:HV('fodder',[],'Ochre and gold cap clumps browsed by goats and ostriches on the wet band.')},
 {key:'combmast',name:'Comb mast',type:'mast',role:'warden',c:'montane',a:'humid',r:'no',kp:['Cfa','Dfb'],items:['stalk','comb'],
  how:'An unbranched tapering mast with paired comb-plates up its windward side; the mast colony\'s warden, standing in lines on its seams and bleeding the gum that seals them. 8-14 m.',
  hv:HV('gum (incense and resin sealant)',[],'The gum is cut on the seam side only for caravan incense, caulking resin and boundary markers.')},
 {key:'greenfan',name:'Green fan',type:'copper',role:'collector',c:'montane',a:'arid',r:'no',kp:['BWk'],items:['bracket'],
  how:'Upright copper-green fans on the shoulder\'s gravel and the spoil heaps: the copper colony\'s collectors.',
  hv:HV('none',[],'Copper hyperaccumulator collector fans thriving on weathered copper gravel and mine spoil.')},
 {key:'drums',name:'Drum cluster',type:'copper',role:'drinker',c:'montane',a:'arid',r:'no',kp:['BWk','BSk'],items:['drum','crust'],
  how:'Fat sealed drums budding off a root mat; they swell after rain and shrink in drought. 0.5-1.5 m.',
  hv:HV('drinking water reservoir',['the flesh (roasted, proposed)'],'Tapped like the pleat columns, a drum gives a day\'s drinking water and roasted flesh.')},
 {key:'tqshelf',name:'Turquoise shelf',type:'copper',role:'breeder',c:'montane',a:'arid',r:'no',kp:['BWk'],items:['bracket'],
  how:'Turquoise brackets with rust undersides, the first life on new rock and spoil: the copper colony\'s breeder, its spores carried to the next ore.',
  hv:HV('ore tell indicator',[],'Prospecting indicator bracket: Peak tribe miners follow the shelves to the copper (proposed).')},
 {key:'lacecrust',name:'Lace crust',type:'copper',role:'miner',c:'montane',a:'arid',r:'no',kp:['BWk'],items:['crust'],
  how:'Root-lace sheets on weathered copper rock, blue-green: the miner, drawing the metal its partner needs out of the copper and turquoise beds.',
  hv:HV('dye (blue-green pigment)',[],'Copper bio-ore stain scraped from rock faces for fast turquoise-green dyestuff.')},
 {key:'ribbon',name:'Ribbon mat',type:'wadi',role:'collector',c:'montane',a:'arid',r:'yes',kp:['BWk','BSk'],items:['crust'],
  how:'Green ribbons streaming on the wadi\'s floor after a flood: the wadi colony\'s collector and its breeder (the spores ride the runoff).',
  hv:HV('fodder',[],'Green flood-channel ribbon mats gathered after rains as sweet herd fodder.')},
 {key:'bellpool',name:'Bell pool',type:'wadi',role:'drinker',c:'montane',a:'arid',r:'yes',kp:['BWk','BSk'],items:['bell'],
  how:'Hanging bell bladders on the lip of a pool the flood left: they fill, and hold the water when the pool is gone.',
  hv:HV('rainwater cup',[],'Hanging bladder bells on wadi-pool lips holding clean drinking water after floods recede.')},
 {key:'stilt',name:'Stilt mound',type:'wadi',role:'runner',c:'montane',a:'arid',r:'yes',kp:['BWk'],items:['sdome','stalk'],
  how:'A mound on rock-gripping stilts straddling the moving gravel at the wadi\'s edge: the cords cross the live channel on its roots. 1-2 m.',
  hv:HV('none',[],'Rock-gripping stilt dome bridging wadi cords across live braided gravel.')},
 {key:'rosette',name:'Crust rosette',type:'nursery',role:'collector',c:'temperate',a:'arid',r:'no',kp:['BWk','BSk'],items:['rosette'],
  how:'A flat spiral teal-grey crust that opens in night dew across the nursery pavement. 0.2-0.6 m.',
  hv:HV('none',[],'Flat spiral collector crust drinking night dew across the dry nursery bench.')},
 {key:'gallstack',name:'Gall stack',type:'nursery',role:'drinker',c:'temperate',a:'arid',r:'no',kp:['BWk'],items:['gall'],
  how:'Stacked bone-and-violet bladder galls grown over a buried hexapod nest, storing water above the dry pavement. 1-2.5 m.',
  hv:HV('tannin galls',[],'Sealed water-holding gall bladders over buried hexapod nests; dried rinds yield hide-tanning galls.')},
 {key:'podtower',name:'Pod tower',type:'nursery',role:'breeder',c:'temperate',a:'arid',r:'no',kp:['BWk','BSk'],items:['ptower','pchamber'],
  how:'A spongy tapering ochre-orange tower riddled with dark brood and spore chambers tended by nursery hexapods. 3-6 m.',
  hv:HV('wax and sealants',['grub-bread (proposed)'],'Spongy brood-chamber tower tended by nurser hexapods; yields chamber wax and roasted grub-bread.')},
 {key:'broodpad',name:'Brood pad',type:'nursery',role:'nurse',c:'temperate',a:'arid',r:'no',kp:['BWk'],items:['bpad','begg'],
  how:'A broad flat orange pad studded with white hexapod egg clusters where nursery-tenders lay and feed their young. 1-3 m across.',
  hv:HV('none',[],'Sacred taboo nurse pad feeding hexapod young that spread nursery spores and crop rival seams.')},
 {key:'needlefur',name:'Needle fur',type:'steppe',role:'collector',c:'temperate',a:'semiarid',r:'no',kp:['BSk'],items:['nfur'],
  how:'A fine dense fur of rust-and-straw photosynthetic tubes: the cold steppe\'s turf. 0.25-0.6 m.',
  hv:HV('fodder, thatch',[],'Rust-straw tube turf of the cold steppe cut for winter thatch, matting and herd fodder.')},
 {key:'greycush',name:'Grey cushion',type:'steppe',role:'drinker',c:'temperate',a:'semiarid',r:'no',kp:['BSk','ET'],items:['gcush'],
  how:'A dense ash-grey dome of fused stems with a warm rust heart, trapping dew across the cold plains. 0.3-1 m.',
  hv:HV('fodder, tinder',[],'Moisture-trapping grey cushion dome grazed by goats and ostriches; dry cores burned as tinder.')},
 {key:'sacbrush',name:'Sac brush',type:'steppe',role:'breeder',c:'temperate',a:'semiarid',r:'no',kp:['BSk','BWk'],items:['sbrush','sbsac'],
  how:'A low bristle of dusty-teal sealed spore sacs on wiry stems that burst under grazing hooves and ostrich feet. 0.6-1.2 m.',
  hv:HV('fodder',[],'Wiry steppe breeder shrub whose dusty-teal spore sacs burst under hooves.')},
 {key:'ember',name:'Ember scrub',type:'steppe',role:'warden',c:'temperate',a:'semiarid',r:'no',kp:['BSk','BWk'],items:['ember'],
  how:'A bristling rust-to-scarlet shrub of hard bitter tubes standing in vivid red hedges along the steppe colony\'s seams. 0.8-1.5 m.',
  hv:HV('dye (scarlet pigment)',[],'Bitter scarlet seam-warden shrub boiled by plains tribes for fast red wool and feather dye.')},
 {key:'brinefilm',name:'Brine film',type:'salt',role:'collector',c:'temperate',a:'arid',r:'yes',kp:['BSk','BWk'],items:['bfilm'],
  how:'The salt colony\'s collector: a rose-pink halophilic film across the brine rim and salt crust.',
  hv:HV('none',[],'Halophilic rose-pink collector film colouring the salt pan rim and shallow brine.')},
 {key:'glasstube',name:'Glass tube',type:'salt',role:'drinker',c:'temperate',a:'arid',r:'no',kp:['BSk','BWk'],items:['gtube'],
  how:'Glassy crystal-crusted tube clusters holding desalinated fresh water behind an efflorescent skin on the salt pan. 0.8-1.8 m.',
  hv:HV('drinking water canteen',[],'Crystal-skinned desalinating tubes holding fresh drinking water above the brine pan.')},
 {key:'saltfan',name:'Salt fan',type:'salt',role:'pump',c:'temperate',a:'arid',r:'yes',kp:['BSk','BWk'],items:['sfan'],
  how:'Pale rose-and-white fans standing at the brine\'s edge, pumping brine and shedding dry salt crust laced with spores.',
  hv:HV('reagent salt crust',['scraped culinary salt'],'Desalinating pump-and-breeder fan scraped for clean table salt and curing reagent.')},
 {key:'mirepad',name:'Mire pad',type:'river',role:'collector',c:'warm',a:'humid',r:'yes',kp:['BSh','Cfa'],items:['mpad'],
  how:'Broad floating olive-green collector discs with warm rust rims resting on warm valley shallows and seep pools. 1-2.4 m.',
  hv:HV('none',['boiled pad pith (proposed)'],'Floating olive-and-rust collector pads harvested on warm shallows as boiled pith.')},
 {key:'pipereed',name:'Pipe reed',type:'river',role:'drinker',c:'warm',a:'humid',r:'yes',kp:['BSh','Cfa'],items:['preed'],
  how:'Stands of tall hollow burnt-orange intake tubes with soot-black rims along shallow water margins. 2-4 m.',
  hv:HV('fibre, roofing and thatch',[],'Hollow orange intake tubes split for woven matting, screens, basketry and valley roofing.')},
 {key:'glowbell',name:'Glow bell',type:'river',role:'breeder',c:'warm',a:'humid',r:'yes',kp:['BSh','Cfa'],items:['gbell'],
  how:'A cluster of bell-mouthed tubes glowing blue-green at dusk over warm shallows, luring fog moths to carry its spores.',
  hv:HV('bioluminescent night marker',[],'Blue-green glowing bell-tubes over warm shallows; Valley fishermen read their dusk glow.')},
 {key:'icecrust',name:'Ice crust',type:'rim',role:'collector',c:'cold',a:'semiarid',r:'no',kp:['ET','Dfb'],items:['icrust'],
  how:'Dark black-green heat-absorbing collector plaques hugging wind-scoured basalt boulders along the high rim.',
  hv:HV('none',[],'Dark heat-absorbing collector crust on wind-scoured basalt of the high rim.')},
 {key:'frostpuff',name:'Frost puff',type:'rim',role:'drinker',c:'cold',a:'semiarid',r:'no',kp:['ET','Dfb'],items:['fpuff'],
  how:'Fleecy snow-white woolly spheres nestled in high fellfield hollows, combing rime and shedding wind-borne spores. 0.12-0.42 m.',
  hv:HV('insulation stuffing and tinder',[],'Fleecy white fellfield spheres gathered on the rim for boot insulation padding and dry tinder.')},
 {key:'pebblemat',name:'Pebble mat',type:'rim',role:'runner',c:'cold',a:'arid',r:'no',kp:['ET','BWk'],items:['pmat'],
  how:'Clusters of smooth grey-violet stone-mimic runner plates carrying the rim colony\'s cords across frost-shattered scree.',
  hv:HV('none',[],'Living pebble-mimic runner plates carrying rim cords across barren fellfield gravel.')},
 {key:'logcrust',name:'Log crust',type:null,role:'decomposer',c:'montane',a:'humid',r:'no',kp:['Dfb','Cfa'],items:['lcrust'],
  how:'Solitary golden-ochre saprophytic plates and bracket fans smothering fallen fog-comber stalks in the damp woods.',
  hv:HV('medicinal styptic powder',[],'Solitary golden saprophyte on fallen veil-cap trunks; dried spore-plates ground as a wound-staunching physic balm.')},
 {key:'bonebloom',name:'Bone bloom',type:null,role:'decomposer',c:'temperate',a:'arid',r:'no',kp:['BWk','BSk'],items:['bbloom'],
  how:'Solitary pale ivory funnel-caps erupting in small rings over carrion and old kills across the dry steppe and shoulder.',
  hv:HV('reagent alkaloid extract',[],'Solitary carrion-feeding pale cap of the dry plains; yields a bitter alchemical reagent.')},
 {key:'glowtubes',name:'Glow tubes',type:null,role:'decomposer',c:'montane',a:'humid',r:'no',kp:['Dfb','Cfa'],items:['gtubes'],
  how:'Solitary clusters of ash-grey saprophytic tubes lit ember-orange at their rims, tucked in shaded ravine hollows and burrows.',
  hv:HV('bioluminescent cave lamp marker',[],'Solitary orange-tipped saprophytic tubes glowing in dark ravine undercuts, nests and Trickster\'s House.')},
];
OUTL.SPECIES=RAW_SPECIES.map((S,i)=>({
 i,key:S.key,name:S.name,type:S.type,role:S.role,items:S.items,how:S.how,harvest:S.hv,
 tags:{climate:S.c,aridity:S.a,abyssal:false,riparian:S.r,koppen:S.kp,colony:S.type,role:S.role,
  lineage:S.type?'colonial fungoid':'solitary fungoid',harvest:S.hv}
}));
OUTL.PLANTS=OUTL.SPECIES;
OUTL.FORMS=OUTL.SPECIES.filter(S=>S.type!=null);
OUTL.DECOMPOSERS=OUTL.SPECIES.filter(S=>S.type==null);
OUTL.byKey={};OUTL.HARVEST={};
OUTL.SPECIES.forEach(S=>{OUTL.byKey[S.key]=S;OUTL.HARVEST[S.key]=S.harvest;});
OUTL.SEAM={key:'seam',name:'A seam',how:'The strip where two colonies wall each other off: bare, or crusted dark (a zone line, as rival mycelia draw in wood). Wardens stand on their own side of it.',
 tags:{climate:'montane',aridity:'humid..arid',abyssal:false,riparian:'no',koppen:['Dfb','Cfa','BWk','BSk','ET'],colony:null,role:'seam',lineage:'colonial fungoid',harvest:HV()}};
OUTL.formOfItem=(item,label)=>{const L=label||'';
 for(const S of OUTL.SPECIES)if(S.items.indexOf(item)>=0&&L.indexOf(S.name)>=0)return S;
 for(const S of OUTL.SPECIES)if(S.items[0]===item||(S.items.indexOf(item)>=0&&S.items.length===1))return S;
 return null;};
OUTL.plantOfItem=OUTL.formOfItem;

// ---------------------------------------------------------------- palettes (PLAN.md section 2)
OUTL.PAL={
 flesh:[0xe4ddd0,0xd8d0c4,0xece4d6,0xcfc6b8],fleshWarm:[0xdcc8b0,0xd2bca2],
 veil:[0x6a4a8a,0x5a4a86,0x4a6a86,0x3e7a80,0x7a5094],veilUnder:[0xe6dccc,0xd8ccbc],thread:[0xd8dce4,0xc8ccd8,0xe4e8ee],
 pelt:[0x5a4a72,0x4a5a72,0x3e6670,0x6a4e7a,0x445e6a],lantern:[0xffc04a,0xffb03a,0xf8d070],
 pleat:[0x7a90a0,0x6a8a96,0x5e8a8a,0x84a0a8],deck:[0x4a8a76,0x3e7e70,0x5a9a7e,0x4a8068],deckStalk:[0x9a9a92,0x8a8a84],
 curtain:[0x2e4a3a,0x3a3a52,0x2a4a44],capshrub:[0xc8962e,0xd8a83a,0xb8862a,0xe0b44a],
 mast:[0x7a4a32,0x6e4430,0x86523a],comb:[0x3e8a86,0x4a9a90,0x2e7a7a],
 green:[0x4a9a6a,0x5aa874,0x3e8a5e,0x62b07a],drum:[0x7a8a72,0x6e806a,0x86947a],drumBand:[0x9a5a3a],
 tq:[0x4fa8a0,0x5ab4ac,0x3e9a96,0x62bcb0],lace:[0x48a094,0x56aa9a,0x3e9488,0x5ab0a0],
 ribbon:[0x5a9a3a,0x6aa842,0x4e8a34],bell:[0x5aa0a0,0x8ab8b0,0x4e9494],stilt:[0x7a5e44,0x6e5440],stiltLeg:[0xe8e0d0,0xd8d0c0],
 rosette:[0x6e8c88,0x789690,0x5f7e7c,0x849c96],gall:[0xd8cedc,0xc4b0d0,0xdfd8cf,0xb098c2],
 ptower:[0xd88838,0xc87a2e,0xe29844,0xba6c28],pchamber:[0x5a3824,0x4e3020,0x68422c],
 bpad:[0xe87c2c,0xd86e24,0xf08c38],begg:[0xf6f2ea,0xeee8dc,0xfaf6f0],
 nfur:[0xa85e34,0xb8743e,0x98522e,0xc48c4c],gcush:[0xa4a09c,0x96928e,0xb0aca6],
 sbrush:[0x6c7a74,0x5e6e68],sbsac:[0x568c88,0x629892,0x4c807c],
 ember:[0xc83224,0xd83c28,0xb42a1e,0xe24a2e],
 bfilm:[0xe498a8,0xdc889a,0xeca8b6,0xd47c90],gtube:[0xe8f0f4,0xdce8ee,0xf2f6f8],sfan:[0xf4eaee,0xfaeef2,0xece2e6],
 mpad:[0x9aa474,0x8e9a68,0xa6ae80],preed:[0xd86824,0xc85c1e,0xe4782e],gbell:[0x48c8c0,0x5ad6cc,0x3cb8b4],
 icrust:[0x3a4a40,0x34423a,0x44564a],fpuff:[0xf2f4f6,0xe8ecef,0xf8fafb],pmat:[0x8c8496,0x7e788a,0x9a92a2,0x86828e],
 lcrust:[0xd8a848,0xe4b858,0xc8963c],dlog:[0x7a6e64,0x6e6258],bbloom:[0xeee8dc,0xe4ddd0,0xf4efe4],gtubes:[0x787470,0x88827c,0x6c6864],
 seam:[0x2a2228,0x302630,0x26222a],
};

// ---------------------------------------------------------------- the library (materials.json; tools/textures/pack.py writes tex/)
const LIBP=n=>(typeof KMAT!=='undefined'&&KMAT.mode==='lib'&&KMAT.packed)?KMAT.packed('outl',n):null;
OUTL.LIB={has:n=>!!LIBP(n)};
function libMap(n){const L=LIBP(n);if(!L)return null;const t=KMAT.textures(L,{aniso:4}).map;t.wrapS=t.wrapT=T3.RepeatWrapping;return t;}
function libCell(n,box,W,H){const L=LIBP(n);if(!L)return null;if(L.cell)box=L.cell;
 if(typeof KMAT!=='undefined')(KMAT.imaged||(KMAT.imaged=[])).push(L.map);
 const c=document.createElement('canvas');c.width=W;c.height=H;
 const t=new T3.CanvasTexture(c);t.flipY=false;t.encoding=T3.sRGBEncoding;t.wrapS=t.wrapT=T3.ClampToEdgeWrapping;t.anisotropy=4;
 const img=new Image();window._texPending=(window._texPending==null?0:window._texPending)+1;
 img.onload=()=>{const w=img.width,h=img.height,g=c.getContext('2d');g.drawImage(img,box[0]*w,box[1]*h,(box[2]-box[0])*w,(box[3]-box[1])*h,0,0,W,H);t.needsUpdate=true;window._texPending--;};
 img.onerror=()=>{window._texPending--;BIO.err('outl: a library card failed to decode: '+n);};
 img.src=L.map;return t;}
const TX={};
TX.thread=BIO.alphaTex(256,(g,S)=>{const s=KRAND.stream(5501),sr=(a,b)=>a+(b-a)*s.next(),G2=BIO.tex.grey;g.lineCap='round';
 for(let k=0;k<70;k++){const x=sr(4,S-4),L=S*sr(.45,.98),lum=sr(170,250);g.strokeStyle=G2(lum);g.lineWidth=sr(.8,1.8);g.beginPath();g.moveTo(x,0);
  g.quadraticCurveTo(x+sr(-5,5),L*.5,x+sr(-8,8),L);g.stroke();if(s.next()<.6){g.fillStyle=G2(255);g.beginPath();g.arc(x+sr(-3,3),L*sr(.3,1),sr(1.2,2.4),0,TAU);g.fill();}}},[210,210,210]);
OUTL.TEX=TX;

// ---------------------------------------------------------------- materials
const M=OUTL.MAT={
 flesh:BIO.barkMat(null),
 podSkin:BIO.barkMat(null),
 gallSkin:BIO.barkMat(null),
 sway:BIO.leafMat(null,'fsway',{swayW:'(position.y)',swayA:.02,alphaTest:0,vertexColors:true}),
 cap:BIO.leafMat(null,'vcap',{swayW:'0.0',swayA:0,alphaTest:0,vertexColors:true}),
 capOrange:BIO.leafMat(null,'capOrange',{swayW:'0.0',swayA:0,alphaTest:0,vertexColors:true}),
 pleat:BIO.leafMat(null,'pleat',{swayW:'0.0',swayA:0,alphaTest:0,vertexColors:true}),
 plate:BIO.leafMat(null,'plate',{swayW:'0.0',swayA:0,alphaTest:0,vertexColors:true}),
 wool:BIO.leafMat(null,'wool',{swayW:'0.0',swayA:0,alphaTest:0,vertexColors:true}),
 saltSkin:BIO.leafMat(null,'saltSkin',{swayW:'0.0',swayA:0,alphaTest:0,vertexColors:true}),
 iceSkin:BIO.leafMat(null,'iceSkin',{swayW:'0.0',swayA:0,alphaTest:0,vertexColors:true}),
 thread:BIO.hangMat(BIO.leafMat(TX.thread,'thread',{swayW:'0.0',swayA:0,alphaTest:.35}),'thread',{swayA:.035}),
 crust:BIO.leafMat(null,'crust',{swayW:'0.0',swayA:0,alphaTest:0,vertexColors:true}),
 glow:BIO.leafMat(null,'glow',{swayW:'(position.y)',swayA:.02,alphaTest:0,vertexColors:true}),
 glowCyan:BIO.leafMat(null,'glowCyan',{swayW:'(position.y)',swayA:.02,alphaTest:0,vertexColors:true}),
 glowOrange:BIO.leafMat(null,'glowOrange',{swayW:'(position.y)',swayA:.01,alphaTest:0,vertexColors:true}),
};
M.glow.emissive=new T3.Color(0x6a3a08);M.glow.userData.bio.night=[.4,1];
M.glowCyan.emissive=new T3.Color(0x0c5854);M.glowCyan.userData.bio.night=[.4,1];
M.glowOrange.emissive=new T3.Color(0x6e2806);M.glowOrange.userData.bio.night=[.4,1];
{const bind=(mat,slot)=>{const t=libMap(slot);if(t)mat.map=t;};
 bind(M.cap,'cap.violet');
 bind(M.pleat,'pleat.skin');
 bind(M.podSkin,'pod.honeycomb');
 bind(M.capOrange,'cap.orange');
 bind(M.gallSkin,'flesh.cells');
 bind(M.wool,'mossball');
 bind(M.plate,'lichen.plates');
 bind(M.saltSkin,'efflorescence');
 bind(M.iceSkin,'lichen.crust');
 const wTex=BIO.canvasTex(2,2,(g,w,h)=>{g.fillStyle='#ffffff';g.fillRect(0,0,w,h);});
 [M.flesh,M.crust,M.sway].forEach(mt=>{if(mt&&!mt.map)mt.map=wTex;});
 const th=libCell('fogcomber',[0,0,1/3,1/3],128,256);if(th){M.thread.map=th;M.thread.alphaTest=.35;}}

// ---------------------------------------------------------------- the items: unit geometry from BIO.fung (origin at the base, +y up)
const FG=BIO.fung;
BIO.def('stalk',FG.stalk({r0:.08,r1:.055,ribs:6,ribA:.08,seg:6,rings:4,seed:5511}),M.flesh,{label:'Stalks and masts'});
BIO.def('vcap',FG.cap({form:'disc',h:.13,seg:14,rings:3,wav:7,wavA:.035,under:'gills',gillN:20,gillD:.12,uv:'planar',lump:.03,seed:5513}),M.cap,{label:'Veil caps'});
BIO.def('fringe',FG.fringe({n:5,r:.9,w:.42}),M.thread,{label:'Thread fringes and curtain weed'});
BIO.def('dcap',FG.cap({form:'dome',h:.32,seg:9,rings:2,under:'pores',wav:5,wavA:.05,lump:.05,seed:5515}),M.sway,{label:'Deck caps'});
BIO.def('capsm',FG.cap({form:'dome',h:.45,seg:7,rings:2,under:'none',stem:{h:1.6,r:.14,seg:4},lump:.06,seed:5517}),M.sway,{label:'Cap-shrubs'});
BIO.def('pod',FG.pod({tip:.4,h:1.5,seg:6,rings:3,seed:5519}),M.glow,{label:'Lantern pods'});
BIO.def('pleat',FG.bladder({swell:.35,neck:.3,pleats:11,pleatA:.09,seg:22,rings:8,h:1.4,seed:5521}),M.pleat,{label:'Pleat columns'});
BIO.def('comb',FG.comb({w:1,d:.5,tilt:.3,lobes:4,seg:6,seed:5523}),M.sway,{label:'Comb plates'});
BIO.def('crust',FG.crust({lobes:5,lobeA:.32,seg:10,rings:1,seed:5525}),M.crust,{label:'Crusts: fog pelt, lace crust, ribbon mats, root mats, seams',cliff:true});
BIO.def('bracket',FG.bracket({arc:Math.PI*1.1,seg:6,thick:.22,droop:.12,wav:3,wavA:.08,lump:.06,seed:5527}),M.sway,{label:'Turquoise shelves and green fans',cliff:true});
BIO.def('drum',FG.bladder({swell:.85,neck:.42,pleats:7,pleatA:.06,seg:8,rings:3,h:1.1,seed:5529}),M.flesh,{label:'Drums'});
BIO.def('bell',FG.pod({tip:.25,h:1.2,seg:7,rings:4,hang:true,seed:5531}),M.sway,{label:'Bell pools\' bells'});
BIO.def('sdome',FG.cap({form:'dome',h:.55,seg:12,rings:3,under:'none',lump:.08,seed:5533}),M.flesh,{label:'Stilt mounds'});
BIO.def('rosette',FG.crust({lobes:8,lobeA:.22,seg:14,rings:3,crustK:.72,seed:5601}),M.plate,{label:'Crust rosettes',cliff:true});
BIO.def('gall',FG.bladder({swell:.88,neck:.52,pleats:6,pleatA:.05,seg:10,rings:4,h:1.0,lump:.06,seed:5603}),M.gallSkin,{label:'Gall stacks'});
BIO.def('ptower',FG.bladder({swell:.28,neck:.22,pleats:9,pleatA:.07,seg:14,rings:6,h:1.6,lump:.05,seed:5605}),M.podSkin,{label:'Pod towers'});
BIO.def('pchamber',FG.tube({n:3,r:.11,hMin:.5,spread:.24,seg:5,rimK:1.15,inK:.35,seed:5607}),M.flesh,{label:'Pod tower chambers'});
BIO.def('bpad',FG.cap({form:'disc',h:.14,seg:12,rings:3,wav:6,wavA:.04,under:'pores',uv:'planar',lump:.04,seed:5609}),M.capOrange,{label:'Brood pads'});
BIO.def('begg',FG.pod({tip:.2,h:1.1,seg:6,rings:3,seed:5611}),M.flesh,{label:'Brood pad egg clusters'});
BIO.def('nfur',FG.tube({n:6,r:.045,hMin:.45,spread:.38,seg:5,rimK:1.15,inK:.55,seed:5613}),M.sway,{label:'Needle fur'});
BIO.def('gcush',FG.cap({form:'dome',h:.58,seg:10,rings:3,ribs:8,ribK:.82,under:'none',lump:.09,ringCol:[[0,[.62,.34,.24]],[.42,[.56,.54,.52]],[1,[.64,.64,.62]]],seed:5615}),M.gallSkin,{label:'Grey cushions'});
BIO.def('sbrush',FG.tube({n:5,r:.04,hMin:.55,spread:.32,seg:5,rimK:1.0,inK:.6,seed:5617}),M.flesh,{label:'Sac brush stems'});
BIO.def('sbsac',FG.pod({tip:.3,h:1.25,seg:6,rings:3,seed:5619}),M.sway,{label:'Sac brush spore sacs'});
BIO.def('ember',FG.tube({n:7,r:.065,hMin:.48,spread:.36,seg:6,rimK:1.45,inK:.4,seed:5621}),M.sway,{label:'Ember scrub'});
BIO.def('bfilm',FG.crust({lobes:7,lobeA:.26,seg:12,rings:2,crustK:.88,seed:5623}),M.saltSkin,{label:'Brine film'});
BIO.def('gtube',FG.tube({n:5,r:.085,hMin:.5,spread:.28,seg:6,rimK:1.35,inK:.65,seed:5625}),M.saltSkin,{label:'Glass tubes'});
BIO.def('sfan',FG.bracket({arc:Math.PI*1.15,seg:7,thick:.18,droop:.08,wav:5,wavA:.06,lump:.05,ringCol:[[0,[.92,.72,.76]],[.55,[.95,.92,.93]],[1,[.99,.99,1.0]]],seed:5627}),M.saltSkin,{label:'Salt fans',cliff:true});
BIO.def('mpad',FG.cap({form:'disc',h:.06,seg:12,rings:2,wav:5,wavA:.025,under:'none',uv:'planar',ringCol:[[0,[.42,.52,.28]],[.78,[.48,.56,.30]],[1,[.68,.38,.24]]],seed:5629}),M.capOrange,{label:'Mire pads',free:true});
BIO.def('preed',FG.tube({n:5,r:.07,hMin:.55,spread:.30,seg:6,rimK:.35,inK:.25,seed:5631}),M.sway,{label:'Pipe reeds'});
BIO.def('gbell',FG.tube({n:5,r:.09,hMin:.5,spread:.26,seg:6,rimK:1.65,inK:.5,seed:5633}),M.glowCyan,{label:'Glow bells'});
BIO.def('icrust',FG.crust({lobes:6,lobeA:.28,seg:10,rings:2,crustK:.78,seed:5635}),M.iceSkin,{label:'Ice crusts',cliff:true});
BIO.def('fpuff',FG.bladder({swell:.96,neck:.58,pleats:12,pleatA:.03,seg:10,rings:4,h:1.05,lump:.07,seed:5637}),M.wool,{label:'Frost puffs'});
BIO.def('pmat',FG.cap({form:'dome',h:.38,seg:8,rings:2,under:'none',lump:.12,seed:5639}),M.plate,{label:'Pebble mats'});
BIO.def('lcrust',FG.bracket({arc:Math.PI*1.2,seg:6,thick:.24,droop:.10,wav:4,wavA:.07,lump:.06,ringCol:[[0,[.78,.56,.18]],[.6,[.88,.72,.30]],[1,[.95,.88,.62]]],seed:5641}),M.plate,{label:'Log crusts',cliff:true});
BIO.def('bbloom',FG.cap({form:'funnel',h:.52,seg:8,rings:2,wav:6,wavA:.05,under:'gills',gillN:12,gillD:.1,stem:{h:1.3,r:.13,seg:5},lump:.05,seed:5643}),M.sway,{label:'Bone blooms'});
BIO.def('gtubes',FG.tube({n:5,r:.06,hMin:.42,spread:.25,seg:6,rimK:1.8,inK:.35,seed:5645}),M.glowOrange,{label:'Glow tubes',cliff:true});
})();
