/* ================================================================= XANADU: the eight Prismatic Orders, as data (PLAN-MODULAR-TEMPLES.md section 6)
   [G data]: plain records; no three.js, no DOM, no draws. The temple record (88w, XTEMPLE) reads an Order's table for its
   dress, its predisposition, its room and what it venerates; a drawer reads the colours.
     XORDER.list            the eight, in spoke order (0 north, clockwise: the Qiblai kit's QSPOKE order)
     XORDER.get(key|spoke)  one Order's table, or null
     XORDER.LEAN            the share a predisposition takes of a menu (the owner, 2026-12-07: "strong but not absolute")
   An Order's table:
     key, spoke, colour, order (its name), wall, band (hex, QSPOKE's: tests/test-temple.js holds the two equal), trim (a palette
     name the drawer resolves: saffron, orderblue, red, white, gold)
     record     what LORE.md 6.13 has on it (the owner's)
     venerate   {id, name, what, piece (a kits/catalog key, or null: owed)}: what stands on the sanctum's throne
     room       {kind (a kits/interiors room kind; xt_* are new), name, what, pieces [catalog keys]}: its side room
     lean       {plan, crown, flank, skin, family, win, tile}: for each menu a list of groups, most wanted first; the first group with a
                member the temple may have takes XORDER.LEAN of the menu's weight. The rest keep their own weights between them.
     grand      the name of its grand chapel in Qiblai (proposed: kits/qiblai/PLAN-GRAND-CHAPELS.md; the saffron one the owner's:
                the Library of the Open Record); show {part, n}: that chapel's showpiece (a slot 'show' part of 88w) and what it
                counts (365 lamps, 600 bows, 64 cots, seven basins); grandVenerate: what stands on its throne there, where
                that is not what the Order's other temples carry (the Record lies open in Qiblai, sealed elsewhere)
     image      the Order's cult image (kits/xanadu/extra/77a-xa-statue-cast.js; settlements/xanadu/statues/STATUES.md): the
                statue's id there and its size at 1:1 (w, d the throne's footprint, h the top of the halo or the flame; metres);
                a great sanctum seats it on the throne behind the venerated thing (88wb). tests/test-temple-hall.js holds the
                sizes to the meshes
     only       {skin: [...]}: the skins it keeps to outright, where a predisposition is not enough (the White Lily's temples are white)
     lavish     a nudge on the sanctum's dial; electric: its lamps may be electric (on record for two Orders only)
     banner     a kits/catalog key, or null: owed
     touches    what stands outside
   On record and proposed are kept apart: record is the owner's; venerate, room, lean and touches are this plan's, for the
   owner to strike or change. */
const XORDER=(function(){
 'use strict';
 const LEAN=.7;
 const list=[
  {key:'crimson',spoke:0,colour:'Crimson',order:'the Order of the Flashing Eye',wall:0xa8302a,band:0x5a1c1c,trim:'saffron',
   record:'the Sultanate\'s scouts on the Rift: they watch the Lizardmen from their head house on the east volcano of Erewhon\'s lake',
   venerate:{id:'eye',name:'the Eye',what:'a lens of rock crystal the size of a shield in a gilt eye, set where the lantern\'s light strikes it: it flashes as the sun moves',piece:null},
   image:{id:'flashing-eye',name:'the Flashing Eye, four-armed, a ring of open eyes for its halo',seated:false,w:1.28,d:1.1,h:2.28},
   room:{kind:'xt_watch',name:'watch room',what:'a map table of the Rift, the signal lectern, a spyglass on its stand at the gallery',pieces:['xanadu_signal_lectern']},
   lean:{plan:[['tower'],['stacked']],crown:[['lantern']],flank:[['none']],skin:[['wash']],family:[['tibetan']],tile:[['mosD']]},
   grand:'the Chapel of the Open Eye',show:{part:'lightshaft'},lavish:0,electric:false,banner:'xanadu_crimson_banner',touches:['a lookout gallery under the eave','a signal mast']},
  {key:'saffron',spoke:1,colour:'Saffron',order:'the History Monks (the Order of Longsong)',wall:0xd8862a,band:0x1f3f78,trim:'orderblue',
   record:'the Order of Longsong\'s house on the council: the Order\'s blue trim, the parabolic gate between blue-banded pylons, the toron spire, drum halls with electric lanterns',
   venerate:{id:'record',name:'the Record',what:'a sealed casket of the Ancients\' own record, never opened in the hall, under the Order\'s device',piece:null},
   image:{id:'history-monks',name:'the History Monks\' three faces (past, present, to come) on the Broken Wheel',seated:true,w:1.27,d:1.27,h:1.54},
   room:{kind:'library',name:'archive',what:'scripture boxes, lecterns, a reading desk under a lamp',pieces:['xanadu_book_lectern']},
   lean:{plan:[['axial'],['stacked']],crown:[['toron']],flank:[['drum'],['none']],skin:[['wash']],family:[['tibetan']],tile:[['pietra']]},
   grand:'the Library of the Open Record',show:{part:'library'},alsoShow:['horns'],
   /* the owner, 2026-12-07: "make the History Monks Order's into a library of the Open Record": in Qiblai the Record is not sealed */
   grandVenerate:{id:'openrecord',name:'the Open Record',what:'the Ancients\' own record lying open on a great lectern, one leaf turned each day and read aloud to whoever comes',piece:null},lavish:0,electric:true,banner:null,touches:['the parabolic gate','blue-banded pylons']},
  {key:'gold',spoke:2,colour:'Gold',order:'the Yellow Monastery, the Order of the Beacon',wall:0xd4b040,band:0x6e4a1a,trim:'red',
   record:'its head house is the refurbished Ancient beacon fort over the Rift',
   venerate:{id:'lamp',name:'the Lamp',what:'a flame that is never let go out, in a gilt lantern on the throne; every other lamp in the hall is lit from it',piece:'xanadu_court_relic_lamp'},
   image:{id:'beacon',name:'the Beacon, its flame held up round the whole figure',seated:false,w:1.14,d:1.08,h:2.69},
   room:{kind:'xt_lamproom',name:'lamp room',what:'the keeper\'s lamp, the engine and dynamo, the switchboard, oil in sealed jars',pieces:['xanadu_common_keeper_lamp','xanadu_lamp_switchboard']},
   lean:{plan:[['tower'],['axial']],crown:[['beacon']],flank:[['none']],skin:[['wash'],['sandstone']],family:[['tibetan']],tile:[['gilt']]},
   grand:'the Chapel of the Unfailing Lamp',show:{part:'lampwall',n:365},lavish:.1,electric:true,banner:'xanadu_court_gold_banner',touches:['a lamp room at the top, lit at night']},
  {key:'green',spoke:3,colour:'Green',order:'the Order of Viridian Thought',wall:0x3f7a44,band:0x1f3f24,trim:'saffron',
   record:'the tea Order: its head monastery is a tea estate on the scarp\'s mist slopes; its court grows tea',
   venerate:{id:'bush',name:'the Mother Bush',what:'a living tea bush in a gilt tub on the throne, under the crown\'s daylight; the first leaves of each flush are laid before it',piece:null},
   image:{id:'viridian-thought',name:'Viridian Thought, seated under a fig leaf, a tea bowl in the lap',seated:true,w:1.2,d:1.2,h:1.34},
   room:{kind:'xt_tearoom',name:'tea hall',what:'a hearth and kettles, low tables, cushions: meditation is tea taken in silence',pieces:['xanadu_common_meditation_cushion']},
   lean:{plan:[['axial']],crown:[['lantern'],['gyaphib1']],flank:[['none'],['pavilion']],skin:[['wash'],['earth']],family:[['tibetan'],['indian']],tile:[['leaf']]},
   grand:'the Chapel of the First Leaf',show:{part:'rill'},lavish:-.1,electric:false,banner:null,touches:['a tea garden in the forecourt','an arcade across the front']},
  {key:'turquoise',spoke:4,colour:'Turquoise',order:'the Iridescent Order',wall:0x2a9a94,band:0x1a4a48,trim:'white',
   record:'it keeps a house in Laitwal, the Light Wall; its head monastery stands at the outlet of Laitwal\'s lake in Opal Valley, and a second great house at the opal road\'s ford',
   venerate:{id:'prism',name:'the Prism',what:'a great opal in a crystal case on the throne: the coloured windows are set so the light crosses it and breaks over the floor',piece:null},
   image:{id:'iridescent',name:'the Iridescent Order\'s figure, a prism between the hands',seated:false,w:1.0,d:1.01,h:2.09},
   room:{kind:'xt_lensroom',name:'lens room',what:'the lens-grinding wheel, glass and opal on the bench, a rack of finished panes',pieces:['xanadu_common_lens_grinding_wheel']},
   lean:{plan:[['domed'],['axial']],crown:[['tiledome'],['chhatri']],flank:[['minaret'],['chhatri']],skin:[['tile']],family:[['persian']],tile:[['zel']],win:[['glass']]},
   grand:'the Chapel of Broken Light',show:{part:'lightwall'},lavish:.1,electric:false,banner:'xanadu_court_bow_banner',touches:['coloured glass in every window','the whole wall in tile']},
  {key:'blue',spoke:5,colour:'Blue',order:'the Order of the Azure Dream',wall:0x2a4a9a,band:0x1a2a5a,trim:'gold',
   record:'its head monastery is Gret-Ail on the isle in Erewhon\'s lake: the Hall of Dreaming, cots, honey, milk and blue lotus; its prayer wheels stop at night; the fishermonks',
   venerate:{id:'sleeper',name:'the Sleeper',what:'an image lying asleep on a couch, a lotus tank at the throne\'s foot: the Song was dreamed',piece:null},
   image:{id:'azure-dream',name:'the Azure Dream, seated, the head bowed asleep',seated:true,w:1.14,d:1.14,h:1.51},
   room:{kind:'xt_dreamroom',name:'dreaming room',what:'cots in rows in place of cushions, the dream-cup table, an azure lamp turned low',pieces:['xanadu_common_azure_lamp']},
   lean:{plan:[['domed'],['axial']],crown:[['onion'],['gyaphib1']],flank:[['none'],['chhatri']],skin:[['wave']],family:[['persian'],['turkish']],tile:[['btile']]},
   grand:'the Chapel of the Sleeper',show:{part:'cotshall',n:64},lavish:0,electric:false,banner:null,touches:['a pool before the door','two-colour wave mosaic','its wheels stilled at night']},
  {key:'violet',spoke:6,colour:'Violet',order:'the Order of the Violet Storm',wall:0x6a3a8a,band:0x3a1a4a,trim:'saffron',
   record:'a martial Order of sword and bow; its head house is the House of the Tempest in the Gold March; it keeps the Vale and makes no war, riding out only to chase a raid',
   venerate:{id:'bow',name:'the Unstrung Bow',what:'a great bow hung unstrung above a sword in its scabbard: the storm withheld',piece:null},
   image:{id:'violet-storm',name:'the Violet Storm, four-armed, the sword kept point down',seated:false,w:1.16,d:1.08,h:2.44},
   room:{kind:'xt_practice',name:'practice hall',what:'racked bows and swords, a straw butt, a bare floor',pieces:[]},
   lean:{plan:[['stacked'],['tower']],crown:[['gyaphib2'],['gyaphib1']],flank:[['drum']],skin:[['wash'],['earth']],family:[['tibetan']],tile:[['haft']]},
   grand:'the Chapel of the Unstrung Bow',show:{part:'bowwall',n:600},lavish:-.05,electric:false,banner:'xanadu_court_storm_banner',touches:['a crenel in place of the parapet','a butt in the yard']},
  {key:'white',spoke:7,colour:'White',order:'the Order of the White Lily',wall:0xeee8dc,band:0x6e2a2a,trim:'red',
   record:'medicine and healing: its house in Qiblai is its head house and the city\'s hospital; it runs the latex house at Kirstabal',
   venerate:{id:'lily',name:'the Lily',what:'a white lily growing in a basin of clear water on the throne, the healer\'s bowl before it',piece:null},
   image:{id:'white-lily',name:'the White Lily, four-armed, the lily and the physic jar raised',seated:false,w:1.03,d:1.03,h:2.15},
   room:{kind:'qb_hospital',name:'dispensary and ward',what:'ward beds, the apothecary\'s rack, a washing basin',pieces:[]},
   lean:{plan:[['axial']],crown:[['gyaphib1'],['chhatri']],flank:[['none']],skin:[['marble'],['wash']],family:[['indian'],['tibetan']],tile:[['pietra']]},only:{skin:['marble','wash']},
   grand:'the Chapel of the Lily',show:{part:'basins',n:7},lavish:-.15,electric:false,banner:null,touches:['a lily pool','an herb bed against the south wall']}
 ];
 const byKey={};for(const O of list)byKey[O.key]=O;
 const get=k=>k==null?null:(typeof k==='number'?list[((k%8)+8)%8]:byKey[k])||null;
 return{version:1,LEAN,list,get,keys:list.map(O=>O.key)};
})();
if(typeof module!=='undefined')module.exports=XORDER;
