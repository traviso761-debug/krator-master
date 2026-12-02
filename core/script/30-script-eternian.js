// ================================================================= CORE — script: the Eternian signs (GENERATED: do not edit)
// Lifted unchanged from lore/tongues-of-krator.html, its Eternian section, by core/script/eternian.py. Edit the chart.  [G data]
//   ETSCRIPT.board({dir: 'v' | 'h', form: '' | 'cut', items: ['house:bread', '~wòke', '#12', '!gold', 'anchor', ...]})
//     -> {w, h, ops: [{d, fill | stroke (width), ink: 'ink' | 'seal' | 'gold', tf: [tx, ty, scale], cut}]}: a sign as people put
//     one up (the chart, "Signs on the street"); core/script/90-script-canvas.js draws it, Godot reads eternian-signs.json
//   ETSCRIPT.SIGNS[key] {d (the Ancients' icon), en, c (the dialect reading), k (the court reading), o, g (its group)},
//     ETSCRIPT.BR[key] (the brush strokes), ETSCRIPT.FRAMES, ETSCRIPT.NUM, ETSCRIPT.reading(frame, key) -> [worn, court, English]
//   ETSCRIPT.boardSVG(B, label), ETSCRIPT.opsSVG(ops), ETSCRIPT.render(text) (sound-marks): SVG markup strings, no DOM
var ETSCRIPT=(function(){
 'use strict';
 const C=(x,y,r)=>`M${x-r} ${y}a${r} ${r} 0 1 0 ${2*r} 0a${r} ${r} 0 1 0 ${-2*r} 0`;
 const SIGNS={
  man:{d:C(20,8,4.5)+"M20 14L20 27M10 19L30 19M20 27L13 37M20 27L27 37",en:"person",c:"mã",k:"mane",o:"the figure on the Ancients' doors"},
  water:{d:"M20 4Q9 20 12 28Q15 36 20 36Q25 36 28 28Q31 20 20 4Z",en:"water",c:"wò",k:"wòta",o:"a drop: taps and water points"},
  fire:{d:"M20 4Q31 16 28 28Q25 36 20 36Q15 36 12 28Q10 20 16 14Q16 22 20 24Q24 16 20 4Z",en:"fire",c:"fa",k:"faia",o:"the flame on hazard labels"},
  sun:{d:C(20,20,7)+"M20 4L20 8M20 32L20 36M4 20L8 20M32 20L36 20M8.7 8.7L11.5 11.5M28.5 28.5L31.3 31.3M8.7 31.3L11.5 28.5M28.5 11.5L31.3 8.7",en:"sun, day",c:"sõ",k:"sane",o:"the brightness control"},
  gate:{d:"M8 4L26 4L26 36L8 36ZM14 20L34 20M29 15L34 20L29 25",en:"gate, way out",c:"gè",k:"geite",o:"the exit"},
  high:{d:"M4 36L12 36L12 28L20 28L20 20L28 20L28 12L36 12L36 4",en:"high, rank",c:"ha",k:"hai",o:"stairs: height for rank"},
  eye:{d:"M3 20Q20 4 37 20Q20 36 3 20Z"+C(20,20,5),en:"eye, see",c:"a",k:"ai",o:"the view icon"},
  danger:{d:"M20 4L37 35L3 35ZM20 14L20 25M20 29L20 31",en:"danger",c:"dẽ",k:"deinza",o:"the warning triangle"},
  power:{d:"M12 11A12 12 0 1 0 28 11M20 3L20 19",en:"power; an Heir",c:"po",k:"paua",o:"the power switch: what the Call wakes"},
  go:{d:"M5 20L33 20M24 11L33 20L24 29",en:"go",c:"gò",k:"gou",o:"the arrow"},
  no:{d:C(20,20,15)+"M9.4 9.4L30.6 30.6",en:"no, not; know",c:"nò",k:"nou",o:"no entry; read for know as well"},
  home:{d:"M4 19L20 5L36 19M9 15L9 35L31 35L31 15M17 35L17 25L23 25L23 35",en:"house, home",c:"hò",k:"houme",o:"the home screen"},
  paper:{d:"M9 3L25 3L32 10L32 37L9 37ZM25 3L25 10L32 10M14 17L27 17M14 23L27 23M14 29L23 29",en:"paper, record",c:"pè",k:"peipa",o:"the document icon"},
  market:{d:"M5 14L33 14M27 8L33 14L27 20M35 27L7 27M13 21L7 27L13 33",en:"trade, market",c:"ma",k:"makete",o:"exchange"},
  word:{d:"M5 7L35 7L35 26L19 26L11 34L12 26L5 26Z",en:"word, speech",c:"wè",k:"wède",o:"the speech bubble"},
  loop:{d:"M31 14A12 12 0 1 0 32 24M31 5L31 14L22 14",en:"eternal, again",c:"tẽ",k:"itènale",o:"repeat, refresh"},
  seal:{d:"M11 18L29 18L29 36L11 36ZM14 18L14 12Q14 5 20 5Q26 5 26 12L26 18M20 25L20 30",en:"sealed, secret",c:"si",k:"sile",o:"the padlock"},
  woman:{d:C(20,7,4.5)+"M20 12L28 30L12 30ZM11 19L29 19M16 30L16 37M24 30L24 37",en:"woman",c:"wume",k:"wumane",o:"the figure on the other door",g:"people"},
  child:{d:C(20,13,3.5)+"M20 17L20 28M13 22L27 22M20 28L15 36M20 28L25 36",en:"child",c:"sau",k:"sailede",o:"the small figure",g:"people"},
  shield:{d:"M20 4L34 9L33 22Q31 32 20 37Q9 32 7 22L6 9Z",en:"guard, protect",c:"siu",k:"silede",o:"the shield of the Ancients' guarded doors",g:"people"},
  bread:{d:"M5 30Q5 12 20 12Q35 12 35 30ZM13 17L16 23M20 16L23 22M27 17L30 23",en:"bread, food",c:"brè",k:"berède",o:"the loaf on bakery doors",g:"food"},
  grain:{d:"M20 37L20 5M20 10L14 6M20 10L26 6M20 17L13 13M20 17L27 13M20 24L13 20M20 24L27 20",en:"grain, rice",c:"grẽ",k:"gereine",o:"the ear of grain on sacks",g:"food"},
  mushroom:{d:"M5 20Q5 6 20 6Q35 6 35 20ZM16 20L16 34L24 34L24 20"+C(13,13,1.5)+C(25,11,1.5),en:"mushroom; a cellar's crop",c:"mosre",k:"mosurume",o:"the mushroom on the cellar door",g:"food"},
  fish:{d:"M4 20Q16 6 28 20Q16 34 4 20ZM28 20L36 12L36 28Z"+C(11,18,1.5),en:"fish",c:"fi",k:"fise",o:"the fish",g:"food"},
  meat:{d:"M11 29L29 11"+C(8,30,3)+C(12,33,3)+C(28,8,3)+C(32,12,3),en:"meat",c:"mi",k:"mite",o:"the bone",g:"food"},
  cup:{d:"M9 16L31 16L28 34L12 34ZM31 20Q37 22 30 28M16 4Q13 8 16 12M24 4Q21 8 24 12",en:"cup; tea, a drink",c:"ko",k:"kape",o:"the steaming cup",g:"food"},
  bowl:{d:"M4 17L36 17Q35 33 20 33Q5 33 4 17ZM14 33L14 37L26 37L26 33",en:"bowl; porcelain",c:"bou",k:"boule",o:"the bowl",g:"food"},
  wine:{d:"M17 3L23 3L23 12Q29 15 29 22L29 37L11 37L11 22Q11 15 17 12ZM11 25L29 25",en:"wine, spirits",c:"wã",k:"waine",o:"the bottle",g:"food"},
  eat:{d:"M12 4L12 14Q12 18 15 18Q18 18 18 14L18 4M15 4L15 37M27 37L27 4Q33 10 31 20L27 20",en:"eat; an eating-house",c:"i",k:"ite",o:"the fork and knife",g:"food"},
  bed:{d:"M4 10L4 34M4 22L36 22L36 34M4 27L36 27M7 15L15 15L15 22L7 22Z",en:"bed, sleep; lodging",c:"bè",k:"bède",o:"the bed on lodging signs",g:"care"},
  bath:{d:"M3 24L37 24M5 24Q5 36 20 36Q35 36 35 24M12 4Q8 10 12 14Q16 18 12 21M20 3Q16 9 20 13Q24 17 20 21M28 4Q24 10 28 14Q32 18 28 21",en:"bath, hot water",c:"ba",k:"base",o:"the steaming basin",g:"care"},
  privy:{d:"M20 3L20 37"+C(10,7,2.5)+"M10 11L10 22M10 22L6 34M10 22L14 34"+C(30,7,2.5)+"M30 11L24 28L36 28Z",en:"privy",c:"prive",k:"perive",o:"the two figures side by side",g:"care"},
  medicine:{d:"M14 10A6 6 0 0 1 26 10L26 30A6 6 0 0 1 14 30ZM14 20L26 20",en:"medicine",c:"mède",k:"mèdasane",o:"the capsule",g:"care"},
  heart:{d:"M20 34L7 21Q2 15 7 9Q13 4 20 11Q27 4 33 9Q38 15 33 21Z",en:"heart; care, healing",c:"ha",k:"hate",o:"the heart",g:"care"},
  hammer:{d:"M8 6L28 6L28 14L8 14ZM18 14L18 37",en:"make, work; a smith",c:"hame",k:"hama",o:"the hammer",g:"work"},
  needle:{d:"M8 34L32 6M30 9Q36 24 22 30Q12 34 16 24"+C(30,9,2),en:"sew, a tailor",c:"nide",k:"nidale",o:"the needle and thread",g:"work"},
  hide:{d:"M8 5L32 5L32 35L8 35ZM13 10Q20 8 27 10L26 18Q30 24 26 30Q20 32 14 30Q10 24 14 18Z",en:"hide, leather; a tannery",c:"lède",k:"lèdare",o:"the hide stretched on its frame",g:"work"},
  shirt:{d:"M14 4L4 10L8 17L12 15L12 36L28 36L28 15L32 17L36 10L26 4Q20 10 14 4Z",en:"clothes, cloth",c:"sè",k:"sète",o:"the shirt",g:"work"},
  book:{d:"M20 9Q12 5 4 8L4 33Q12 30 20 34Q28 30 36 33L36 8Q28 5 20 9ZM20 9L20 34",en:"book, learning",c:"bu",k:"buke",o:"the open book",g:"work"},
  brush:{d:"M28 4L36 12L14 34L5 36L7 27ZM24 8L32 16",en:"write; a scribe",c:"bro",k:"berase",o:"the pen",g:"work"},
  coin:{d:C(20,20,15)+"M15 15L25 15L25 25L15 25Z",en:"money, coin",c:"kõ",k:"koine",o:"the coin",g:"work"},
  scale:{d:"M20 6L20 34M12 34L28 34M6 10L34 10M6 10L2 22L10 22ZM34 10L30 22L38 22Z",en:"weigh; law, a court",c:"èkèu",k:"sekeile",o:"the balance",g:"work"},
  key:{d:C(11,20,6)+"M17 20L36 20M30 20L30 27M35 20L35 26",en:"key, lock",c:"ki",k:"ki",o:"the key",g:"work"},
  cart:{d:"M4 12L32 12L28 26L8 26ZM32 12L37 6"+C(12,31,4)+C(26,31,4),en:"cart, carry",c:"ka",k:"kate",o:"the cart",g:"way"},
  boat:{d:"M3 24L37 24L31 33L9 33ZM20 4L20 24M21 5L33 20L21 20Z",en:"boat, ship",c:"bò",k:"boute",o:"the sailing boat",g:"way"},
  anchor:{d:C(20,7,3)+"M20 10L20 35M12 16L28 16M6 24Q8 35 20 35Q32 35 34 24",en:"harbour",c:"ãke",k:"angka",o:"the anchor",g:"way"},
  road:{d:"M16 4L6 36M24 4L34 36M20 8L20 13M20 18L20 24M20 29L20 35",en:"road, street",c:"rò",k:"roude",o:"the road running away",g:"way"},
  bridge:{d:"M3 18L37 18M6 18L6 34M34 18L34 34M6 34Q20 20 34 34",en:"bridge",c:"brize",k:"berize",o:"the arch",g:"way"},
  left:{d:"M35 20L7 20M16 11L7 20L16 29",en:"left",c:"lè",k:"lèfete",o:"the arrow back",g:"way"},
  up:{d:"M20 35L20 7M11 16L20 7L29 16",en:"up, above",c:"o",k:"ape",o:"the arrow up",g:"way"},
  down:{d:"M20 5L20 33M11 24L20 33L29 24",en:"down, below",c:"dã",k:"daune",o:"the arrow down",g:"way"},
  in:{d:"M22 4L36 4L36 36L22 36M4 20L28 20M21 13L28 20L21 27",en:"in, entrance",c:"ĩ",k:"ine",o:"the arrow into the box",g:"way"},
  here:{d:"M20 37Q8 22 8 15A12 12 0 1 1 32 15Q32 22 20 37Z"+C(20,15,4),en:"here, this place",c:"hi",k:"hi",o:"the map pin",g:"way"},
  north:{d:"M20 3L30 36L20 28L10 36Z",en:"north",c:"nò",k:"nòse",o:"the north arrow on maps",g:"way"},
  tree:{d:C(20,14,10)+"M20 24L20 37M14 37L26 37",en:"tree, wood, timber",c:"tri",k:"teri",o:"the tree",g:"land"},
  mountain:{d:"M2 34L14 14L20 22L27 10L38 34Z",en:"mountain, stone",c:"mãte",k:"mauntane",o:"the mountain on maps",g:"land"},
  field:{d:"M6 6L34 6L34 34L6 34ZM20 6L20 34M6 20L34 20",en:"field, farm",c:"fiu",k:"filede",o:"the farmland on maps",g:"land"},
  well:{d:C(20,25,11)+"M20 3Q14 11 20 14Q26 11 20 3Z",en:"well, spring",c:"wèu",k:"wèle",o:"the well on maps: a ring and a drop",g:"land"},
  moon:{d:"M26 4A16 16 0 1 0 26 36A12 12 0 1 1 26 4Z",en:"moon, night",c:"mũ",k:"mune",o:"the night setting",g:"land"},
  star:{d:"M20 3L24 15L37 15L26 22L30 35L20 27L10 35L14 22L3 15L16 15Z",en:"star",c:"èta",k:"seta",o:"the star",g:"land"},
  cloud:{d:"M10 22Q4 22 4 16Q4 10 11 10Q13 4 20 4Q28 4 29 11Q36 11 36 17Q36 22 30 22ZM12 27L10 33M20 27L18 33M28 27L26 33",en:"cloud, rain",c:"kla",k:"kelaude",o:"the raincloud",g:"land"},
  sea:{d:"M3 13Q8 8 13 13Q18 18 23 13Q28 8 33 13M3 22Q8 17 13 22Q18 27 23 22Q28 17 33 22M3 31Q8 26 13 31Q18 36 23 31Q28 26 33 31",en:"sea",c:"si",k:"si",o:"the waves",g:"land"},
  bell:{d:"M20 4L20 8M10 30Q12 10 20 8Q28 10 30 30ZM6 30L34 30"+C(20,34,2.5),en:"bell; the hour",c:"bèu",k:"bèle",o:"the bell",g:"state"},
  clock:{d:C(20,20,16)+"M20 10L20 20L28 25",en:"time, the clock",c:"klò",k:"kelòke",o:"the clock face",g:"state"},
  flag:{d:"M8 4L8 37M8 5L32 10L8 20",en:"flag; the army",c:"fla",k:"felage",o:"the flag",g:"state"},
  sword:{d:"M20 3L24 8L24 26L16 26L16 8ZM10 26L30 26M20 26L20 36",en:"sword, weapon",c:"sò",k:"sòde",o:"the sword",g:"state"},
  lamp:{d:C(20,15,10)+"M15 24L15 31L25 31L25 24M16 35L24 35",en:"lamp, light",c:"lã",k:"lampe",o:"the bulb",g:"state"},
  letter:{d:"M5 9L35 9L35 31L5 31ZM5 9L20 22L35 9",en:"letter, the post",c:"lète",k:"lèta",o:"the envelope",g:"state"},
  song:{d:C(13,31,5)+"M18 31L18 5L32 9L32 15L18 11",en:"song, music",c:"sõ",k:"sònge",o:"the note",g:"state"},
  open:{d:"M11 18L29 18L29 36L11 36ZM14 18L14 12Q14 5 20 5Q26 5 26 9M20 25L20 30",en:"open",c:"òpe",k:"oupane",o:"the open padlock",g:"state"},
  stop:{d:"M12 36L12 16Q12 13 14 13Q16 13 16 16L16 6Q16 4 18 4Q20 4 20 6L20 16L20 5Q20 3 22 3Q24 3 24 5L24 16L24 8Q24 6 26 6Q28 6 28 8L28 26Q28 36 20 36Z",en:"stop, halt",c:"ètò",k:"setòpe",o:"the raised hand",g:"state"},
  yes:{d:"M6 21L15 31L34 8",en:"yes, right, done",c:"yè",k:"yèse",o:"the tick",g:"state"}
 };
 /* the brush forms: centuries of brushing carried the signs from the icons. Circles became boxes, curves single
    strokes, and each stroke has the brush's shape: L pressed at both ends, S a sweep that tapers, D a dot. */
 const BR={
  man:[["D",[20,4,22,8]],["L",[8,16,32,15]],["S",[20,9,19,22,8,36]],["S",[20,22,33,35]]],
  water:[["L",[23,4,14,17,12,28,17,35,25,33,28,25]],["D",[19,22,21,26]]],
  fire:[["D",[10,12,13,17]],["D",[30,12,27,17]],["S",[21,4,19,22,8,36]],["S",[19,21,32,35]]],
  sun:[["L",[9,7,9,33]],["L",[9,7,31,7,31,33]],["L",[9,33,31,33]],["D",[19,19,21,22]],["D",[14,1,15,4]],["D",[26,1,25,4]]],
  gate:[["L",[8,4,8,36]],["L",[8,4,25,4,25,36]],["L",[13,20,35,20]],["S",[29,13,35,20,28,28]]],
  high:[["L",[4,33,16,33]],["L",[14,24,26,24]],["L",[24,15,36,15]],["S",[36,5,36,15,33,19]]],
  eye:[["L",[4,20,20,8,36,19]],["S",[5,21,20,32,34,22]],["D",[19,18,21,22]]],
  danger:[["S",[20,4,6,32]],["S",[20,5,34,32]],["L",[8,34,32,34]],["L",[20,13,20,24]],["D",[19,28,21,30]]],
  power:[["L",[13,10,6,22,12,33,20,35,28,33,34,22,27,10]],["L",[20,3,20,20]]],
  go:[["L",[5,20,32,20]],["L",[24,10,34,20,24,30]]],
  no:[["L",[20,5,8,11,6,26,19,35]],["L",[21,5,33,12,34,27,21,35]],["S",[8,8,33,33]]],
  home:[["D",[20,2,21,6]],["D",[6,11,7,17]],["L",[6,10,34,10,32,16]],["L",[11,18,11,35]],["L",[11,18,29,18,29,35]],["L",[11,35,29,35]],["L",[20,26,20,35]]],
  paper:[["L",[9,4,9,36]],["L",[9,4,26,4,31,9,31,36]],["L",[14,14,26,14]],["L",[14,21,26,21]],["L",[14,28,22,28]]],
  market:[["L",[5,13,33,13]],["S",[27,7,34,13]],["L",[35,27,7,27]],["S",[13,33,6,27]]],
  word:[["L",[6,6,6,26]],["L",[6,6,34,6,34,26]],["L",[6,26,34,26]],["S",[17,26,10,36]]],
  loop:[["L",[31,13,24,6,12,8,6,20,12,32,24,34,32,26]],["L",[31,4,31,14,23,14]]],
  seal:[["L",[13,17,13,9,20,4,27,9,27,17]],["L",[9,17,9,35]],["L",[9,17,31,17,31,35]],["L",[9,35,31,35]],["D",[19,25,21,28]]],
  woman:[["D",[20,3,21,8]],["L",[8,17,32,16]],["S",[20,10,15,22,8,31]],["S",[20,10,25,22,32,31]],["L",[9,32,31,32]]],
  child:[["D",[20,9,21,13]],["L",[11,20,29,19]],["S",[20,14,19,25,13,35]],["S",[20,25,27,35]],["D",[31,33,33,36]]],
  shield:[["L",[6,8,20,4,34,8]],["S",[6,9,8,24,20,36]],["S",[34,9,32,24,20,36]],["L",[20,11,20,27]]],
  bread:[["L",[5,31,6,19,14,12,26,12,34,19,35,31]],["L",[5,32,35,32]],["D",[13,17,16,22]],["D",[20,16,22,21]],["D",[27,17,29,22]]],
  grain:[["L",[20,4,20,37]],["S",[19,9,12,4]],["S",[21,9,28,4]],["S",[19,17,11,12]],["S",[21,17,29,12]],["S",[19,25,12,20]],["S",[21,25,28,20]]],
  mushroom:[["L",[5,20,9,10,20,6,31,10,35,20]],["L",[5,20,35,20]],["S",[17,21,16,35]],["S",[23,21,24,35]],["D",[12,12,14,15]],["D",[24,10,26,13]]],
  fish:[["L",[4,21,15,10,27,19]],["S",[4,21,15,31,28,20]],["S",[36,10,28,20]],["S",[36,30,28,20]],["D",[10,16,12,19]]],
  meat:[["L",[11,29,29,11]],["D",[5,28,8,31]],["D",[9,32,12,35]],["D",[27,5,30,8]],["D",[31,9,34,12]]],
  cup:[["L",[9,16,31,16]],["L",[10,16,13,34,27,34,30,16]],["S",[31,19,36,24,29,29]],["S",[17,3,14,12]],["S",[25,3,22,12]]],
  bowl:[["L",[4,17,36,17]],["L",[5,18,10,30,20,33,30,30,35,18]],["L",[13,37,27,37]]],
  wine:[["L",[16,3,24,3]],["L",[17,4,17,12,11,18,11,36]],["L",[23,4,23,12,29,18,29,36]],["L",[11,36,29,36]],["D",[19,24,21,29]]],
  eat:[["L",[11,4,11,13,15,18,19,13,19,4]],["L",[15,18,15,37]],["L",[27,37,27,4]],["S",[27,5,32,12,30,20]]],
  bed:[["L",[4,9,4,34]],["L",[4,23,36,23,36,34]],["L",[4,28,36,28]],["D",[8,15,14,21]]],
  bath:[["L",[3,24,37,24]],["L",[5,25,10,34,20,36,30,34,35,25]],["S",[13,3,9,12,13,21]],["S",[21,2,17,11,21,20]],["S",[29,3,25,12,29,21]]],
  privy:[["L",[20,3,20,37]],["D",[9,4,11,9]],["S",[10,11,10,22,6,34]],["S",[10,22,14,34]],["D",[29,4,31,9]],["S",[30,11,24,28]],["S",[30,11,36,28]],["L",[24,29,36,29]]],
  medicine:[["L",[14,5,14,35]],["L",[14,5,26,5,26,35]],["L",[14,35,26,35]],["L",[14,20,26,20]]],
  heart:[["L",[20,12,14,6,6,9,6,18,20,34]],["S",[20,12,26,6,34,9,34,18,21,33]]],
  hammer:[["L",[8,5,8,14]],["L",[8,5,28,5,28,14]],["L",[8,14,28,14]],["S",[18,14,18,37]]],
  needle:[["L",[8,35,31,6]],["D",[29,8,31,11]],["S",[31,9,34,22,22,30,15,26]]],
  hide:[["L",[8,5,32,5]],["L",[8,5,8,35]],["L",[32,5,32,35]],["S",[14,11,11,22,14,30]],["S",[26,11,29,22,26,30]],["L",[14,31,26,31]]],
  shirt:[["L",[4,10,14,4]],["L",[26,4,36,10]],["S",[14,4,20,9,26,4]],["L",[12,15,12,36,28,36,28,15]]],
  book:[["L",[20,8,20,35]],["L",[19,9,5,8,5,33,19,34]],["L",[21,9,35,8,35,33,21,34]]],
  brush:[["L",[30,5,35,10]],["S",[32,8,8,33]],["D",[6,33,8,36]]],
  coin:[["L",[6,6,6,34]],["L",[6,6,34,6,34,34]],["L",[6,34,34,34]],["L",[15,15,15,25]],["L",[15,15,25,15,25,25]],["L",[15,25,25,25]]],
  scale:[["L",[5,9,35,9]],["L",[20,4,20,34]],["L",[11,34,29,34]],["S",[6,10,3,22]],["S",[34,10,37,22]],["L",[2,23,10,23]],["L",[30,23,38,23]]],
  key:[["L",[5,14,5,26]],["L",[5,14,16,14,16,26]],["L",[5,26,16,26]],["L",[16,20,36,20]],["L",[30,20,30,27]],["L",[35,20,35,26]]],
  cart:[["L",[4,12,32,12]],["L",[5,12,9,25,28,25,31,12]],["D",[11,29,13,33]],["D",[25,29,27,33]],["S",[32,12,37,5]]],
  boat:[["L",[3,24,37,24]],["L",[4,25,10,33,30,33,36,25]],["L",[20,3,20,24]],["S",[21,5,33,19,21,19]]],
  anchor:[["D",[19,4,21,8]],["L",[11,15,29,15]],["L",[20,9,20,35]],["S",[6,23,10,33,20,35]],["S",[34,23,30,33,20,35]]],
  road:[["S",[16,4,6,36]],["S",[24,4,34,36]],["D",[19,8,21,12]],["D",[19,18,21,23]],["D",[19,29,21,34]]],
  bridge:[["L",[3,17,37,17]],["L",[6,17,6,35]],["L",[34,17,34,35]],["L",[6,34,10,28,15,25,20,24,25,25,30,28,34,34]]],
  left:[["L",[35,20,8,20]],["L",[16,10,6,20,16,30]]],
  up:[["L",[20,35,20,8]],["L",[10,16,20,6,30,16]]],
  down:[["L",[20,5,20,32]],["L",[10,24,20,34,30,24]]],
  in:[["L",[22,4,35,4,35,36,22,36]],["L",[4,20,27,20]],["L",[20,12,29,20,20,28]]],
  here:[["L",[20,37,9,22,8,13,14,5,20,4,26,5,32,13,31,22,20,37]],["D",[19,13,21,17]]],
  north:[["S",[20,3,10,36]],["S",[20,3,30,36]],["L",[11,35,20,28,29,35]]],
  tree:[["L",[6,15,34,15]],["L",[20,3,20,37]],["S",[20,15,7,30]],["S",[20,15,33,30]]],
  mountain:[["L",[4,34,36,34]],["L",[20,6,20,34]],["L",[7,14,7,34]],["L",[33,14,33,34]]],
  field:[["L",[6,6,6,34]],["L",[6,6,34,6,34,34]],["L",[6,34,34,34]],["L",[20,6,20,34]],["L",[6,20,34,20]]],
  well:[["L",[9,14,9,35]],["L",[9,14,31,14,31,35]],["L",[9,35,31,35]],["D",[19,3,21,9]]],
  moon:[["L",[26,4,14,7,8,20,14,33,26,36]],["S",[26,5,20,12,19,22,24,33]]],
  star:[["L",[4,15,36,15]],["S",[20,3,9,35]],["S",[20,3,31,35]]],
  cloud:[["L",[10,22,4,16,11,10,20,4,29,11,36,17,30,22,10,22]],["S",[13,27,10,34]],["S",[21,27,18,34]],["S",[29,27,26,34]]],
  sea:[["S",[3,13,9,9,15,14,21,10,27,14,35,10]],["S",[3,22,9,18,15,23,21,19,27,23,35,19]],["S",[3,31,9,27,15,32,21,28,27,32,35,28]]],
  bell:[["D",[19,3,21,7]],["L",[8,30,12,13,20,9,28,13,32,30]],["L",[5,30,35,30]],["D",[19,33,21,37]]],
  clock:[["L",[5,5,5,35]],["L",[5,5,35,5,35,35]],["L",[5,35,35,35]],["L",[20,11,20,21,28,25]]],
  flag:[["L",[8,3,8,37]],["L",[8,5,32,10,9,19]]],
  sword:[["L",[20,3,20,26]],["L",[9,26,31,26]],["L",[20,26,20,36]],["D",[18,35,22,38]]],
  lamp:[["L",[12,6,12,22]],["L",[12,6,28,6,28,22]],["L",[12,22,28,22]],["L",[15,28,25,28]],["L",[16,34,24,34]],["D",[19,12,21,16]]],
  letter:[["L",[5,9,5,31]],["L",[5,9,35,9,35,31]],["L",[5,31,35,31]],["L",[6,10,20,22,34,10]]],
  song:[["D",[10,28,15,34]],["L",[18,30,18,5]],["L",[18,5,31,9,31,15]]],
  open:[["L",[13,17,13,9,20,4,27,8]],["L",[9,17,9,35]],["L",[9,17,31,17,31,35]],["L",[9,35,31,35]],["D",[19,25,21,28]]],
  stop:[["L",[16,5,16,18]],["L",[20,3,20,18]],["L",[24,5,24,18]],["L",[28,8,28,24]],["S",[11,15,11,27,20,36]],["L",[14,36,26,36]]],
  yes:[["L",[6,20,15,31]],["S",[15,31,34,7]]]
 };
 function stroke(kind,a,w){
   const P=[];for(let i=0;i<a.length;i+=2)P.push([a[i],a[i+1]]);
   const seg=[];let L=0;for(let i=1;i<P.length;i++){const l=Math.hypot(P[i][0]-P[i-1][0],P[i][1]-P[i-1][1]);seg.push(l);L+=l}
   const n=Math.max(6,Math.ceil(L/1.2)),S=[];
   for(let k=0;k<=n;k++){let d=k/n*L,i=0;while(i<seg.length-1&&d>seg[i]){d-=seg[i];i++}
     const f=seg[i]?Math.min(1,d/seg[i]):0;S.push([P[i][0]+(P[i+1][0]-P[i][0])*f,P[i][1]+(P[i+1][1]-P[i][1])*f])}
   const lf=[],rt=[];
   S.forEach((p,k)=>{const a2=S[Math.max(0,k-1)],b2=S[Math.min(S.length-1,k+1)];let dx=b2[0]-a2[0],dy=b2[1]-a2[1];const m=Math.hypot(dx,dy)||1;dx/=m;dy/=m;
     const t=k/n;const ww=kind==="S"?w*(1.2-1.05*Math.pow(t,1.3)):kind==="D"?w*1.5*Math.sin(Math.PI*(0.2+0.8*t)):w*(1.05-0.38*Math.sin(Math.PI*t));
     lf.push([p[0]-dy*ww/2,p[1]+dx*ww/2]);rt.push([p[0]+dy*ww/2,p[1]-dx*ww/2])});
   const f=q=>q[0].toFixed(1)+" "+q[1].toFixed(1);
   return "M"+lf.map(f).join("L")+"L"+rt.reverse().map(f).join("L")+"Z";
 }
 const brushD=k=>BR[k].map(([kind,a])=>stroke(kind,a,3.2)).join("");
 const sign=(k,cls)=>`<svg class="esg${cls?" "+cls:" br"}" viewBox="-2 -2 44 44" role="img" aria-label="${SIGNS[k].en}"><path d="${cls?SIGNS[k].d:brushD(k)}"/></svg>`;
 /* the numerals: the Ancients' seven-bar figures off their clocks and meters, brushed one bar a stroke */
 const SEG={A:[15,5,28,5],B:[28,5,26,20],C:[26,20,24,35],D:[11,35,24,35],E:[13,20,11,35],F:[15,5,13,20],G:[13,20,26,20]};
 const NUM={"0":["ABCDEF","zero","zire","zirou"],"1":["BC","one","wõ","wane"],"2":["ABGED","two","tu","tu"],"3":["ABGCD","three","tri","seri"],
  "4":["FGBC","four","fò","fò"],"5":["AFGCD","five","fave","faive"],"6":["AFGEDC","six","si","sikese"],"7":["ABC","seven","sève","sèvane"],
  "8":["ABCDEFG","eight","è","eite"],"9":["ABCDFG","nine","nã","naine"]};
 Object.keys(NUM).forEach(n=>{const [s,en,c,k]=NUM[n],cut=(a)=>{const dx=a[2]-a[0],dy=a[3]-a[1],l=Math.hypot(dx,dy),e=2/l;return [a[0]+dx*e,a[1]+dy*e,a[2]-dx*e,a[3]-dy*e]};
  SIGNS["n"+n]={d:[...s].map(q=>{const a=cut(SEG[q]);return `M${a[0].toFixed(1)} ${a[1].toFixed(1)}L${a[2].toFixed(1)} ${a[3].toFixed(1)}`}).join(""),en,c,k,o:"the seven-bar figure",g:"number"};
  BR["n"+n]=[...s].map(q=>["L",cut(SEG[q])])});
 /* the first seventeen signs' groups (the signs added later carry theirs) */
 const G0={man:"people",eye:"people",water:"land",fire:"land",sun:"land",gate:"way",go:"way",high:"state",danger:"state",power:"state",
  no:"state",loop:"state",seal:"state",home:"care",paper:"work",market:"work",word:"work"};
 Object.keys(G0).forEach(k=>{if(SIGNS[k])SIGNS[k].g=G0[k]});
 /* the frames: a sign drawn small inside another makes the sign of a place or a rule. The house of X is where X is made or sold;
    the ministry's box round X is the State's office for X; the ring struck through X forbids it; the triangle round X warns of it.
    a frame: strokes (brush), d (the cut form), the core's box [x, y, scale], ink ('seal' or 'ink'), the reading (X stands for the core's) */
 const FRAMES={
  house:{en:"the house of",read:"X-sò",ink:"ink",box:[9,15,.55],d:"M2 13L20 3L38 13M6 13L6 38M34 13L34 38",
   br:[["L",[2,14,20,3,38,14]],["L",[6,14,6,38]],["L",[34,14,34,38]]]},
  office:{en:"the State's office of",read:"X-òfe",ink:"seal",box:[6.8,6.8,.66],d:"M3 3L37 3L37 37L3 37Z",
   br:[["L",[3,3,3,37]],["L",[3,3,37,3,37,37]],["L",[3,37,37,37]]]},
  no:{en:"no",read:"nò X",ink:"seal",box:[7.6,7.6,.62],over:true,d:SIGNS.no.d,br:BR.no},
  beware:{en:"beware",read:"dẽze X",ink:"seal",box:[11.6,17,.42],d:"M20 3L37 36L3 36Z",
   br:[["S",[20,2,3,36]],["S",[20,3,37,36]],["L",[3,37,37,37]]]}
 };
 const tfPts=(a,b)=>a.map((v,i)=>i%2?b[1]+v*b[2]:b[0]+v*b[2]);
 /* drawing operations: {d, fill (a brush outline) | stroke width, ink ('ink' | 'seal' | 'gold' | 'muted'), tf [tx, ty, s]} in a 40 x 40 cell */
 function signOps(k,form,ink,box){
   const S=SIGNS[k];if(!S)return [];
   if(form==="ico"||form==="cut")return [{d:S.d,stroke:form==="cut"?3.4:1.6,ink:ink||"ink",tf:box||[0,0,1],cut:form==="cut"}];
   const B=BR[k].map(([kind,a])=>stroke(kind,box?tfPts(a,box):a,box?3.2*Math.max(.62,box[2]):3.2)).join("");
   return [{d:B,fill:true,ink:ink||"ink",tf:[0,0,1]}];
 }
 function composeOps(frame,k,form){
   const F=FRAMES[frame];if(!F)return signOps(k,form);
   const core=form==="ico"||form==="cut"?signOps(k,form,"ink",F.box):signOps(k,"","ink",F.box);
   const fr=form==="ico"||form==="cut"?[{d:F.d,stroke:form==="cut"?3.4:1.6,ink:F.ink,tf:[0,0,1],cut:form==="cut"}]
     :[{d:F.br.map(([kind,a])=>stroke(kind,a,3.2)).join(""),fill:true,ink:F.ink,tf:[0,0,1]}];
   return F.over?core.concat(fr):fr.concat(core);
 }
 /* the svg of a list of ops in one cell (the chart's view); ink as a CSS variable */
 const INKV={ink:"var(--ink,currentColor)",seal:"var(--seal,#b0352a)",gold:"var(--gold,#9a7a22)",muted:"var(--muted,#5b6672)"};
 function opsSVG(ops,cls,label){
   return `<svg class="esgx ${cls||"brx"}" viewBox="-2 -2 44 44" role="img" aria-label="${label||""}">`+ops.map(o=>{
     const t=o.tf&&(o.tf[0]||o.tf[1]||o.tf[2]!==1)?` transform="translate(${o.tf[0]} ${o.tf[1]}) scale(${o.tf[2]})"`:"";
     const st=o.fill?`fill="${INKV[o.ink]}" stroke="none"`:`fill="none" stroke="${INKV[o.ink]}" stroke-width="${(o.stroke/(o.tf?o.tf[2]:1)).toFixed(2)}" stroke-linecap="${o.cut?"square":"round"}" stroke-linejoin="${o.cut?"miter":"round"}"`;
     return `<path${t} d="${o.d}" ${st}/>`}).join("")+`</svg>`;
 }
 /* the readings of a sign or a framed sign: [worn, court, English] */
 function reading(frame,k){
   const S=SIGNS[k];if(!S)return ["","",""];
   if(!frame)return [S.c,S.k,S.en];
   const F=FRAMES[frame],r=(x,y)=>F.read.replace("X",x).replace("-sò",y?"-sòpe":"-sò").replace("-òfe",y?"-òfese":"-òfe").replace("nò ",y?"nòu ":"nò ").replace("dẽze ",y?"deinza ":"dẽze ");
   return [r(S.c,false),r(S.k,true),F.en+" "+S.en.split(/[;,]/)[0]];
 }
 /* a board: a sign as people put one up. spec: {dir 'v' (top to bottom, a hanging banner) | 'h' (left to right, a lintel or a
    way stone), form '' (brushed) | 'cut' (carved), items: ['bread', 'house:bread', '#12' (a number), '~wòke' (sound-marks, small),
    '!gold' (the next item in gold, as the Heirs' things are)]} -> {w, h, ops: [{d, fill|stroke, ink, tf}]}: a cell is 44 units */
 function marksOps(text,ink){
   const svg=render(text,false),out=[],st=[[0,0,1]];
   const re=/<(\/?)(g|path|circle)\b([^>]*?)(\/?)>/g;let m;
   const tfOf=(a)=>{const t=[0,0,1],r=/(translate|scale)\(([^)]*)\)/g;let q;while((q=r.exec(a||""))){const n=q[2].trim().split(/[\s,]+/).map(Number);
     if(q[1]==="translate"){t[0]+=t[2]*n[0];t[1]+=t[2]*(n[1]||0)}else t[2]*=n[0]}return t};
   const comp=(p,c)=>[p[0]+p[2]*c[0],p[1]+p[2]*c[1],p[2]*c[2]];
   while((m=re.exec(svg))){
     const [,close,tag,attrs,self]=m,at={};attrs.replace(/([\w-]+)="([^"]*)"/g,(_,k,v)=>{at[k]=v;return ""});
     if(tag==="g"){if(close)st.pop();else st.push(comp(st[st.length-1],tfOf(at.transform)));continue}
     const tf=comp(st[st.length-1],tfOf(at.transform)),mk=/mk2/.test(at.class||""),dot=/dt/.test(at.class||"");
     const d=tag==="path"?at.d:`M${+at.cx-+at.r} ${at.cy}a${at.r} ${at.r} 0 1 0 ${2*at.r} 0a${at.r} ${at.r} 0 1 0 ${-2*at.r} 0`;
     out.push(dot?{d,fill:true,ink:mk?"seal":ink,tf}:{d,stroke:2.4,ink:mk?"seal":ink,tf});
   }
   const w=+/viewBox="[^ ]+ [^ ]+ ([^ ]+)/.exec(svg)[1];
   return {ops:out,w:w,h:48};
 }
 function board(spec){
   const dir=spec.dir||"v",form=spec.form||"",ops=[];let x=0,y=0,W=0,H=0,gold=false;
   const put=(cellOps,cw,ch,scale)=>{const s=scale||1;
     cellOps.forEach(o=>ops.push(Object.assign({},o,{tf:[(dir==="v"?(44-cw*s)/2:x)+o.tf[0]*s,(dir==="v"?y:(44-ch*s)/2)+o.tf[1]*s,o.tf[2]*s]})));
     if(dir==="v"){y+=ch*s+4;W=Math.max(W,44);H=y}else{x+=cw*s+4;H=Math.max(H,44);W=x}};
   (spec.items||[]).forEach(it=>{
     if(it==="!gold"){gold=true;return}
     const ink=gold?"gold":"ink";gold=false;
     if(it[0]==="~"){const M=marksOps(it.slice(1),ink),s=dir==="v"?Math.min(.5,40/M.w):.5;put(M.ops,M.w,M.h,s);return}
     if(it[0]==="#"){[...it.slice(1)].forEach(dg=>{if(NUM[dg])put(signOps("n"+dg,form,ink).map(o=>Object.assign(o,{tf:[2,2,o.tf[2]]})),40,40,dir==="v"?.8:.8)});return}
     const [a,b]=it.includes(":")?it.split(":"):[null,it];
     put((a?composeOps(a,b,form):signOps(b,form,ink)).map(o=>Object.assign({},o,{ink:o.ink==="ink"?ink:o.ink,tf:[o.tf[0]+2,o.tf[1]+2,o.tf[2]]})),44,44,1);
   });
   return {w:Math.max(W-(dir==="h"?4:0),1),h:Math.max(H-(dir==="v"?4:0),1),ops};
 }
 function boardSVG(B,label){
   return `<svg class="eboard" viewBox="-4 -4 ${B.w+8} ${B.h+8}" role="img" aria-label="${label||""}">`+B.ops.map(o=>{
     const t=` transform="translate(${o.tf[0].toFixed(2)} ${o.tf[1].toFixed(2)}) scale(${o.tf[2].toFixed(3)})"`;
     const st=o.fill?`fill="${INKV[o.ink]}" stroke="none"`:`fill="none" stroke="${INKV[o.ink]}" stroke-width="${(o.stroke/o.tf[2]*Math.min(1,o.tf[2]*1.6)).toFixed(2)}" stroke-linecap="${o.cut?"square":"round"}" stroke-linejoin="${o.cut?"miter":"round"}"`;
     return `<path${t} d="${o.d}" ${st}/>`}).join("")+`</svg>`;
 }
 /* the sound-marks: consonant parts drawn in 0..20 x 0..28 */
 const CP={"":"M10 2L10 26",p:"M2 4L18 4M6 4L6 27",t:"M2 9L18 9M10 2L10 27",k:"M3 4L17 4L8 27",m:"M3 5L3 25L17 25L17 5",
  n:"M4 3Q16 8 7 27",s:"M16 3L5 14L17 26",f:"M3 5L17 5M11 5Q3 16 11 27",l:"M9 2L9 21Q9 27 17 25",r:"M3 8Q11 1 16 9Q12 17 4 17L17 27",
  w:"M3 6Q10 34 17 6",y:"M3 4L10 14L17 4M10 14L10 27",h:"M4 2L4 27M4 13Q16 10 15 27",
  c:"M7 2L7 27M13 2L13 10",q:"M10 2L10 18M8.3 25a1.7 1.7 0 1 0 3.4 0a1.7 1.7 0 1 0 -3.4 0",x:"M6 2L6 27M14 2L14 27",
  "þ":"M2 9L18 9M10 2L10 27M10 13Q19 15 10 21","ƕ":"M4 2L4 27M4 13Q16 10 15 27M15 27Q19 31 22 25"};
 const VOICED={b:"p",d:"t",g:"k",z:"s",v:"f"};
 const VM={a:"",è:'<path class="mk2" d="M24 22L27.5 17"/>',i:'<circle class="dt mk2" cx="12" cy="4" r="1.8"/>',o:'<path class="mk2" d="M5 41L19 41"/>',
  ò:'<path class="mk2" d="M5 41L19 41L22 38"/>',u:'<path class="mk2" d="M23 30Q28 35 23 40"/>',e:'<circle class="dt mk2" cx="25.5" cy="12" r="1.6"/>'};
 const NAS={"ã":"a","ẽ":"è","ĩ":"i","õ":"o","ũ":"u"};
 const ALIAS={"ɓ":"b","ɗ":"d","j":"y","ō":"o","é":"e"};
 const isV=ch=>ch in VM||ch in NAS;
 function part(cons){
   if(cons in VOICED)return `<path transform="translate(2 9)" d="${CP[VOICED[cons]]}"/><path class="mk2" d="M20 1L22 6M24 1L26 6"/>`;
   return `<path transform="translate(2 9)" d="${CP[cons]}"/>`;
 }
 function block(cons,v,x,alpha){
   let g=part(cons);
   if(v!=null){let vv=v,n=false;if(v in NAS){vv=NAS[v];n=true}
     g+=VM[vv]||"";if(n)g+='<circle class="mk2" cx="4" cy="4" r="2.6"/>';}
   else if(!alpha)g=`<g transform="translate(1 17) scale(.55)">${g}</g>`;
   return `<g transform="translate(${x} 0)">${g}</g>`;
 }
 function units(w){
   w=w.normalize("NFC").toLowerCase();const out=[];
   for(const raw of w){const ch=ALIAS[raw]||raw;if(ch in CP||ch in VOICED||isV(ch))out.push(ch)}
   return out;
 }
 /* syllables: C+V, a bare V on the carrier, a lone C with the killing stroke */
 function render(text,alpha){
   const words=String(text).split(/\s+/).filter(Boolean);let x=0,g="";
   words.forEach((wd,wi)=>{
     const pcs=wd.split("-");
     pcs.forEach((pc,pi)=>{
       const u=units(pc);
       for(let i=0;i<u.length;i++){
         const ch=u[i];
         if(alpha){
           if(isV(ch)){g+=block("",ch,x,true);x+=24}
           else{g+=block(ch,null,x,true);x+=26}
           continue;
         }
         if(isV(ch)){g+=block("",ch,x);x+=28;continue}
         if(i+1<u.length&&isV(u[i+1])){g+=block(ch,u[i+1],x);i++;x+=30}else{g+=block(ch,null,x);x+=16}
       }
       if(pi<pcs.length-1)x+=4;
     });
     if(wi<words.length-1)x+=14;
   });
   const W=Math.max(x,10);
   return `<svg class="ets" viewBox="-2 -2 ${W+4} 48" role="img" aria-label="${String(text).replace(/"/g,"")}">${g}</svg>`;
 }
 return {SIGNS,BR,NUM,FRAMES,stroke,signOps,composeOps,reading,board,marksOps,render,opsSVG,boardSVG};
})();
if(typeof module!=='undefined')module.exports=ETSCRIPT;
