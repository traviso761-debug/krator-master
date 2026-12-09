// ================================================================= THE SHOWCASE: a row per kind, all grades + natural geological sources ([G data])
// Each row displays low, medium and high grade of the primary deposit (v=0), followed by high-grade examples of each
// alternative natural geological source (v=1, v=2) from RES_SOURCES (42t-res-sources.js), with clean file-safe view names.
const TITLE=KIT.title;
function resRowKeys(kind,label){
 const srcs=typeof RES_SOURCES!=='undefined'&&RES_SOURCES[kind]?RES_SOURCES[kind]:[{name:'Natural outcrop'}];
 const keys=[
  {key:'node-'+kind+'-low',o:{v:0,name:label+', low grade ('+srcs[0].name+')'}},
  {key:'node-'+kind+'-medium',o:{v:0,name:label+', medium grade ('+srcs[0].name+')'}},
  {key:'node-'+kind+'-high',o:{v:0,name:label+', high grade ('+srcs[0].name+')'}}
 ];
 for(let v=1;v<srcs.length;v++){
  keys.push({key:'node-'+kind+'-high',o:{v:v,name:label+', high grade ('+srcs[v].name+')'}});
 }
 return keys;
}
const FAMILIES=[
 ['iron','Iron ore','Iron ore (gossan lode, banded iron, bog-laterite)'],
 ['copper','Copper ore','Copper ore (malachite porphyry, native basalt, sulfide vent)'],
 ['gold','Gold ore','Gold ore (quartz reef, river placer, hot-spring sinter)'],
 ['tin','Tin ore','Tin ore (greisen granite, stream placer, pegmatite shoad)'],
 ['silver','Silver ore','Silver ore (galena lode, wire gossan, rhodochrosite reef)'],
 ['rare-earth','Rare earth','Rare earth (monazite pegmatite, carbonatite, ferromanganese)'],
 ['coal','Coal seam','Coal (bituminous bluff, anthracite hogback, petrified lignite)'],
 ['sulfur','Sulfur','Sulfur (fumarole solfatara, acid brimstone pool, cap-rock dome)'],
 ['saltpeter','Saltpeter','Saltpeter (caliche hardpan, nitre overhang, badland bloom)'],
 ['potash','Potash','Potash (sylvite salt polygons, bittern diapir spring)'],
 ['alkali','Alkali salts','Alkali salts (trona teepee crust, borate tufa mounds)'],
 ['oil','Oil seep','Oil (asphaltic crude seep, mud-volcano gryphons, tar-sand bluff)'],
 ['gypsum','Gypsum','Gypsum (bedded basin ledges, selenite and desert-rose pocket)'],
 ['halite','Rock salt','Rock salt (pressure-ridge polygons, salt-dome karst spires)'],
 ['nickel','Nickel ore','Nickel ore (norite pentlandite, garnierite laterite, komatiite)'],
 ['marble','Marble','Marble (white karst bluff, skarn-contact marble, black calcite)'],
 ['zinc','Zinc ore','Zinc ore (blackjack sphalerite, smithsonite karst, sulfide mound)'],
 ['emerald','Emerald','Emerald (Muzo black shale vein, pegmatite contact pocket)'],
 ['turquoise','Turquoise','Turquoise (spiderweb porphyry, desert-varnished ironstone)'],
 ['lodestone','Lodestone','Lodestone (fulgurite magnetite tors, black-sand ridge)'],
 ['peat','Peat bog','Peat (blanket-bog sphagnum hag, sedge-fen peat terrace)'],
 ['silica','Quartz sand','Quartz sand (white blowout dune, tepui grus, blast trinitite)'],
 ['quartz','Rock crystal','Rock crystal (milky druzy reef, smoky pegmatite, basalt amethyst)'],
 ['alabaster','Alabaster','Alabaster (karstic alabaster domes, banded onyx flowstone)'],
 ['bitumen','Pitch lake','Bitumen (ropy pitch-lake sheet, gilsonite fault-dyke)'],
 ['opal','Opal','Opal (boulder ironstone contact, opaline sinter, fossil ammolite)'],
 ['diamond','Diamond gravel','Diamond (tepui paleoplacer, kimberlite pipe, pothole trap)'],
 ['jade','Jade','Jade (alluvial pounamu boulders, serpentinite contact lens)'],
 ['amber','Amber','Amber (glauconitic blue-earth clifflet, swamp-wood resin bank)']
].map(([k,lbl,rowName])=>({name:rowName,keys:resRowKeys(k,lbl)}));
