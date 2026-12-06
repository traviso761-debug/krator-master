// prefix: res
// ================================================================= NATURAL GEOLOGICAL SOURCES: per-kind deposit varieties ([G data])
// Every resource in RES_ORE.kinds occurs in 2-3 distinct natural geological formations (unworked outcrops, strata, river
// placers, hydrothermal chimneys, sinters, laterite pans, evaporite polygons, bog hags, kimberlites, geodes, amber banks).
// Engine-neutral plain data and pure functions (no three.js, no DOM):
//   RES_SOURCES[kind]             ordered list of natural source records {id, name, provinces?, placer?, ruin?, note}
//   resSourcesOf(kind)            that list (or a single default entry if unknown)
//   resSourceVariant(kind, ctx)   deterministic variant index (0..N-1) from explicit ctx.v / ctx.source, or from world
//                                 geology context {placer, province, ruin, x, z, seed} via KRAND.hash
const RES_SOURCES={
 iron:[
  {id:'gossan-lode',name:'Gossan-capped magnetite lode',provinces:['crystalline','granite','impact','volcanic'],note:'Fractured dark magnetite-hematite crag under a rust-red oxidized gossan cap'},
  {id:'banded-iron',name:'Banded iron formation',provinces:['sedimentary','quartzite','rift'],note:'Tilted sedimentary benches of alternating crimson jasper and steel-grey hematite'},
  {id:'bog-laterite',name:'Bog-iron and laterite pan',provinces:['basalt','carbonate'],note:'Nodular pisolitic ferricrete and limonite hummocks around iron-stained seep pools'}
 ],
 copper:[
  {id:'malachite-porphyry',name:'Malachite-azurite porphyry gossan',provinces:['volcanic','granite','crystalline','carbonate'],note:'Shattered porphyry tor encrusted with green botryoidal malachite and deep-blue azurite'},
  {id:'native-basalt',name:'Native copper in flood basalt',provinces:['basalt','impact'],note:'Polygonal and amygdaloidal basalt ribs carrying sheets and dendrites of metallic copper'},
  {id:'sulfide-chimney',name:'Massive sulfide vent mound',provinces:['rift','ultramafic'],note:'Weathered hydrothermal sulfide chimney spires with iridescent chalcopyrite-bornite tarnish'}
 ],
 gold:[
  {id:'quartz-reef',name:'Auriferous milky-quartz reef',provinces:['crystalline','granite','impact','rift'],note:'Jagged white bull-quartz hogback reef laced with native gold stringers and rusty boxwork'},
  {id:'alluvial-placer',name:'Alluvial river placer bar',placer:true,provinces:['sedimentary'],note:'Imbricated river-cobble and black magnetite pay-streak bar trapping gold flakes in bedrock riffles'},
  {id:'epithermal-sinter',name:'Hot-spring silica sinter breccia',provinces:['volcanic'],note:'Banded vuggy geothermal sinter terrace veined with electrum and dark ginguro bands'}
 ],
 tin:[
  {id:'greisen-granite',name:'Greisen granite cassiterite vein',provinces:['granite','crystalline'],note:'Exfoliated pale granite tor cut by quartz-mica greisen stockwork and dark cassiterite crystals'},
  {id:'stream-placer',name:'Stream-tin alluvial placer',placer:true,provinces:['sedimentary'],note:'Scoured gravel bar concentrating heavy water-worn black cassiterite pebbles in riffle pockets'},
  {id:'pegmatite-shoad',name:'Pegmatite dyke and eluvial shoad',provinces:['rift','impact','volcanic'],note:'Coarse feldspar-quartz pegmatite rib shedding dense cassiterite cobbles down a grus slope'}
 ],
 silver:[
  {id:'galena-lode',name:'Argentiferous galena-quartz lode',provinces:['crystalline','granite','impact'],note:'Banded gneiss crag crossed by white quartz ribs packed with bright cubic galena cleavages'},
  {id:'wire-gossan',name:'Wire-silver vuggy gossan',provinces:['sedimentary','carbonate','rift'],note:'Manganese-black oxidized gossan cavities bristling with curled native silver wires and calcite'},
  {id:'epithermal-rhodo',name:'Epithermal rhodochrosite-silver reef',provinces:['volcanic'],note:'Crustiform rose-pink carbonate and milky-quartz vein banded with dark ruby-silver sulfosalts'}
 ],
 'rare-earth':[
  {id:'monazite-pegmatite',name:'Monazite-bastnaesite pegmatite',provinces:['granite','crystalline','impact'],note:'Coarse pink feldspar and smoky-quartz pegmatite studded with resinous monazite and allanite'},
  {id:'rift-carbonatite',name:'Rift ferrocarbonatite plug',provinces:['rift','volcanic'],note:'Flow-banded buff-ochre igneous carbonatite ring-ledge rich in bastnaesite and magnetite'},
  {id:'ferromanganese-crust',name:'Ferromanganese and regolith crust',provinces:['ultramafic','sedimentary','basalt'],note:'Botryoidal dark ferromanganese and weathered rose-ochre ion-adsorption clay hummocks'}
 ],
 coal:[
  {id:'bituminous-bluff',name:'Bituminous sandstone bluff',provinces:['sedimentary'],note:'Natural eroded sandstone ledges interlayered with glossy cleated black bituminous coal seams'},
  {id:'anthracite-hogback',name:'Tilted anthracite hogback',provinces:['crystalline','rift','impact'],note:'Steeply dipping tectonic hogback of dark shale and sub-metallic conchoidal anthracite ribs'},
  {id:'petrified-lignite',name:'Lignite and fossil-trunk bank',provinces:['volcanic','carbonate'],note:'Wet floodplain mudstone bank exposing brown-black woody lignite and compressed petrified trunks'}
 ],
 sulfur:[
  {id:'fumarole-cone',name:'Volcanic fumarole solfatara',provinces:['volcanic','rift'],note:'Steaming yellow sublimate cone crowned by acicular sulfur needles round an active fumarole'},
  {id:'acid-brimstone-pool',name:'Boiling acid-sulfate brimstone pool',provinces:['basalt','impact'],note:'Encrusted chartreuse-yellow sinter terrace rimming a steaming milky-grey acid pool'},
  {id:'caprock-dome',name:'Evaporite cap-rock sulfur dome',provinces:['evaporite','sedimentary','carbonate'],note:'Fractured bedded gypsum-limestone blister dome exposing pockets of bright native sulfur crystals'}
 ],
 saltpeter:[
  {id:'caliche-hardpan',name:'Arid caliche nitratine hardpan',provinces:['sedimentary','evaporite'],note:'Blistered desert pavement heaved open by snow-white crystalline nitratine caliche crusts'},
  {id:'overhang-guano',name:'Rock-shelter nitre overhang',provinces:['carbonate','quartzite','basalt','volcanic'],note:'Dry weathered cliff overhang draped with botryoidal white nitrocalcite and amber guano strata'},
  {id:'badland-efflorescence',name:'Badland capillary bloom hummocks',provinces:['crystalline','granite','rift'],note:'Crumbling dark siltstone hummocks furred across dry faces with delicate white saltpeter needles'}
 ],
 potash:[
  {id:'sylvite-polygons',name:'Sylvite-carnallite salt polygons',provinces:['evaporite'],note:'Buckled polygonal halite thrust-plates exposing salmon-red sylvite and carnallite beds by brine'},
  {id:'bittern-diapir',name:'Potash diapir and bittern spring',provinces:['sedimentary','rift'],note:'Domed pink-orange carnallite evaporite blister oozing dense crimson-tinted bittern brine'}
 ],
 alkali:[
  {id:'trona-teepees',name:'Soda-lake trona teepee crust',provinces:['evaporite'],note:'Curled peach-white natron and trona thrust-plates around a pink-teal alkaline brine pool'},
  {id:'borate-tufa',name:'Alkaline tufa and borate mounds',provinces:['volcanic','rift','sedimentary'],note:'Porous calcareous-alkaline tufa spring chimneys surrounded by nodular white ulexite concretions'}
 ],
 oil:[
  {id:'asphaltic-seep',name:'Bubbling asphaltic crude seep',provinces:['sedimentary','rift'],note:'Natural iridescent black crude-oil pools bubbling gas through weathered ropy asphaltic aprons'},
  {id:'mud-volcano',name:'Oil-gas mud-volcano gryphons',provinces:['volcanic','carbonate'],note:'Low grey mud-volcano cones venting gas and weeping dark crude streaks down cracked flanks'},
  {id:'oil-sand-bluff',name:'Bleeding tar-sandstone bluff',provinces:['quartzite','crystalline'],note:'Eroded porous reservoir sandstone saturated with bitumen and bleeding viscous crude into a seep'}
 ],
 gypsum:[
  {id:'bedded-gypsum',name:'Bedded basin-rim gypsum ledges',provinces:['evaporite','sedimentary'],note:'Tilted weathered alabastrine gypsum beds laced with silky white fibrous satin-spar seams'},
  {id:'selenite-pocket',name:'Giant selenite and desert-rose pocket',provinces:['carbonate','rift','volcanic'],note:'Fractured evaporite hollow bristling with translucent selenite crystal swords and sandy rosettes'}
 ],
 halite:[
  {id:'pressure-polygons',name:'Halite pressure-ridge polygons',provinces:['evaporite','sedimentary'],note:'Thick white-pink salt-pan crust buckled into polygonal pressure ridges with hoppered salt cubes'},
  {id:'salt-karst',name:'Dissolution-fluted salt-dome spires',provinces:['rift','carbonate'],note:'Jagged rain-fluted crystalline rock-salt diapir pinnacles rising from an evaporite apron'}
 ],
 nickel:[
  {id:'norite-sulfide',name:'Melt-sheet norite pentlandite',provinces:['impact','crystalline','granite'],note:'Dark green-black norite tors under rust gossan with net-textured brassy pentlandite blebs'},
  {id:'garnierite-laterite',name:'Garnierite tropical nickel-laterite',provinces:['sedimentary','volcanic'],note:'Deep brick-red limonite caprock eroded open to vivid apple-green garnierite saprolite veins'},
  {id:'komatiite-flow',name:'Komatiite ultramafic sulfide flow',provinces:['ultramafic','basalt','rift'],note:'Spinifex-textured dark ultramafic flow ledges pooling massive bronze basal sulfide lenses'}
 ],
 marble:[
  {id:'calacatta-karst',name:'Weathered white-marble karst bluff',provinces:['carbonate'],note:'Solution-fluted white and warm-gold veined contact marble bluff with natural exfoliated talus'},
  {id:'skarn-cipollino',name:'Folded skarn-contact marble',provinces:['granite','volcanic','crystalline'],note:'Contorted grey-white marble interbanded with green epidote-diopside calc-silicate skarn'},
  {id:'nero-calcite',name:'Calcite-veined black marble crags',provinces:['rift','impact','sedimentary'],note:'Charcoal-black crystalline marble ribs slashed by snow-white rhombohedral calcite veins'}
 ],
 zinc:[
  {id:'blackjack-sphalerite',name:'Blackjack sphalerite gossan lode',provinces:['volcanic','crystalline','granite','impact'],note:'Resinous dark-brown and honey-amber sphalerite ribs under gossan with white goslarite bloom'},
  {id:'smithsonite-karst',name:'Botryoidal smithsonite karst',provinces:['carbonate','sedimentary'],note:'Solution-pitted limestone lined with pearly ice-blue and seafoam botryoidal calamine crusts'},
  {id:'vms-sphalerite',name:'Rift sulfide sphalerite-barite mound',provinces:['rift'],note:'Hydrothermal sulfide mound encrusted with amber sphalerite crystals and white barite blades'}
 ],
 emerald:[
  {id:'muzo-shale',name:'Carbonaceous shale calcite vein',provinces:['sedimentary','carbonate','evaporite'],note:'Folded dark green-black shale cut by snow-white calcite veins bearing green hexagonal emeralds'},
  {id:'pegmatite-contact',name:'Biotite-gneiss pegmatite pocket',provinces:['crystalline','granite','impact','ultramafic'],note:'Gneiss-pegmatite contact opening into miarolitic vugs of green beryl and smoky quartz prisms'}
 ],
 turquoise:[
  {id:'spiderweb-porphyry',name:'Altered porphyry spiderweb veinlets',provinces:['volcanic','granite','crystalline'],note:'Bleached cream-buff arid porphyry netted with sky-blue turquoise veinlets in limonite matrix'},
  {id:'varnished-ironstone',name:'Desert-varnished nodular seam',provinces:['sedimentary','quartzite','rift'],note:'Dark desert-varnished ironstone fracture studded with botryoidal robin-egg turquoise nodules'}
 ],
 lodestone:[
  {id:'fulgurite-magnetite',name:'Lightning-struck fulgurite magnetite',provinces:['ultramafic','crystalline','granite','impact'],note:'Sub-metallic black magnetite tors scarred by fused glassy fulgurite and bristling iron-sand tufts'},
  {id:'magnetite-sandbar',name:'Magnetite black-sand ridge',provinces:['sedimentary','basalt','volcanic'],note:'Wind-rippled glittering black titanomagnetite bar with magnetized boulders bearded in filings'}
 ],
 peat:[
  {id:'sphagnum-hag',name:'Blanket-bog sphagnum hag',provinces:['crystalline','granite','quartzite','basalt'],note:'Wind-eroded living sphagnum hummock and dark fibrous peat hag overhanging a humic bog pool'},
  {id:'sedge-fen',name:'Lowland sedge-fen peat terrace',provinces:['sedimentary','carbonate','rift'],note:'Waterlogged black fen-peat bank with mossy sedge tussocks and dark tannin seepage channels'}
 ],
 silica:[
  {id:'blowout-dune',name:'White silica-sand blowout hollow',provinces:['sedimentary','granite','crystalline'],note:'Wind-sculpted dazzling white quartz-sand blowout crescent over clean friable sandstone'},
  {id:'tepui-grus',name:'Weathered orthoquartzite grus apron',provinces:['quartzite'],note:'Disaggregating pale tepui quartzite ledges shedding drifts of pure sparkling crystal sand'},
  {id:'blast-trinitite',name:'Vitrified blast-rim silica glass',ruin:true,provinces:['impact','volcanic'],note:'Crazed pale green-white fused silica melt-glass ridges and shattered white quartz sand'}
 ],
 quartz:[
  {id:'milky-druze-reef',name:'Milky-quartz druzy geode reef',provinces:['quartzite','sedimentary','impact'],note:'Stepped white bull-quartz spine split open into druzy cavities of clear hexagonal points'},
  {id:'smoky-cathedral',name:'Cathedral smoky-quartz pegmatite',provinces:['granite','crystalline','rift'],note:'Diverging cathedral prisms of translucent clove-brown smoky and clear rock crystal on pegmatite'},
  {id:'basalt-amethyst',name:'Split basalt amethyst geode bed',provinces:['basalt','volcanic'],note:'Rounded vesicular flood-basalt pillows cracked naturally open to violet amethyst druze'}
 ],
 alabaster:[
  {id:'karstic-domes',name:'Karstic gypsum-alabaster domes',provinces:['evaporite','sedimentary'],note:'Water-sculpted translucent honey-cream and snow-white rounded alabaster bosses and slabs'},
  {id:'onyx-flowstone',name:'Banded onyx-alabaster flowstone',provinces:['carbonate','volcanic','rift'],note:'Cascading amber-and-ivory banded calcareous alabaster flowstone draperies and bosses'}
 ],
 bitumen:[
  {id:'pitch-lake',name:'Ropy folded pitch-lake sheet',provinces:['sedimentary','evaporite'],note:'Viscous crept black asphalt dome wrinkled into concentric ropy folds with rainwater hollows'},
  {id:'gilsonite-dyke',name:'Conchoidal gilsonite fault-dyke',provinces:['rift','carbonate','volcanic'],note:'Mirror-glossy jet-black solid asphaltite vein jutting from fractured marl and siltstone'}
 ],
 opal:[
  {id:'boulder-ironstone',name:'Ironstone boulder-opal contact',provinces:['volcanic','basalt','sedimentary'],note:'Rust ironstone concretions and dark basalt dyke split by iridescent fire and black opal seams'},
  {id:'opaline-sinter',name:'Opaline geothermal sinter apron',provinces:['rift','quartzite'],note:'Pearlescent hydrated silica sinter terrace flashing spectral green-violet-orange opal bands'},
  {id:'ammolite-shellbed',name:'Opalized fossil-shell limestone',provinces:['carbonate'],note:'Weathered limestone shelf studded with iridescent opalized fossil shells and precious nodules'}
 ],
 diamond:[
  {id:'tepui-paleoplacer',name:'Tepui conglomerate paleoplacer',provinces:['quartzite','sedimentary'],note:'Eroded quartzite puddingstone bench with quartz pebbles, blood-red garnets and diamond octahedra'},
  {id:'kimberlite-pipe',name:'Weathered kimberlite blue-ground pipe',provinces:['crystalline','granite','ultramafic','rift'],note:'Serpentinized bluish-green diatreme breccia with mantle xenoliths, chrome-diopside and pyrope'},
  {id:'pothole-trap',name:'Scoured bedrock river-pothole trap',placer:true,provinces:['basalt','impact'],note:'Swirl-eroded bedrock river pothole concentrating heavy black gravel, garnets and clear octahedra'}
 ],
 jade:[
  {id:'alluvial-pounamu',name:'Alluvial nephrite river boulders',placer:true,provinces:['sedimentary','crystalline'],note:'Clear cobble stream holding water-polished spinach-green nephrite boulders with russet cortex'},
  {id:'serpentinite-lens',name:'Serpentinite-contact nephrite lens',provinces:['ultramafic','rift','impact'],note:'Sheared waxy green-black serpentinite crag with white talc slickensides and translucent jade lenses'}
 ],
 amber:[
  {id:'blue-earth-cliff',name:'Glauconitic blue-earth clifflet',provinces:['sedimentary','carbonate'],note:'Undercut blue-grey clay bank under dark lignite studded with golden-cognac fossil resin nodules'},
  {id:'swamp-resin-bank',name:'Swamp-forest petrified resin bank',provinces:['volcanic','rift','evaporite'],note:'Tangled ancient dark bog-wood and wet silt bank holding honey-amber and cherry-red resin masses'}
 ]
};
function resSourcesOf(kind){return RES_SOURCES[kind]||[{id:'outcrop',name:'Natural outcrop',note:'Natural mineral deposit'}];}
function resSourceVariant(kind,o){
 const list=RES_SOURCES[kind];if(!list||list.length<2)return 0;
 o=o||{};
 if(o.v!=null)return ((o.v|0)%list.length+list.length)%list.length;
 if(o.source){const idx=list.findIndex(s=>s.id===o.source||s.name===o.source);if(idx>=0)return idx;}
 if(o.placer){const pi=list.findIndex(s=>s.placer);if(pi>=0)return pi;}
 if(o.ruin){const ri=list.findIndex(s=>s.ruin);if(ri>=0)return ri;}
 const prov=o.province||null;
 if(prov){
  const matches=[];
  for(let i=0;i<list.length;i++)if(list[i].provinces&&list[i].provinces.indexOf(prov)>=0)matches.push(i);
  if(matches.length===1)return matches[0];
  if(matches.length>1){const h=KRAND.hash(KRAND.child(o.seed==null?0x524553:o.seed,'src:'+kind),Math.round(o.x==null?0:o.x),Math.round(o.z==null?0:o.z));return matches[h%matches.length];}
 }
 const h=KRAND.hash(KRAND.child(o.seed==null?0x524553:o.seed,'src:'+kind),Math.round(o.x==null?0:o.x),Math.round(o.z==null?0:o.z));
 return h%list.length;
}
RES_ORE.sources=RES_SOURCES;RES_ORE.sourcesOf=resSourcesOf;RES_ORE.sourceVariant=resSourceVariant;
globalThis.RES_SOURCES=RES_SOURCES;globalThis.resSourcesOf=resSourcesOf;globalThis.resSourceVariant=resSourceVariant;
