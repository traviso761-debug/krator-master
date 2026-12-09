/* ================================================================= XANADU ATITLAN: the lake towns' stone houses, materials and kit items (prefix xat)
   [draw]. The owner, 2026-12-08: the twenty lake towns of Lake Erehwon packed "denser and more chaotic", like the hill towns of
   Lake Atitlan (San Pedro, Santa Cruz La Laguna, San Antonio Palopo, Panajachel) in the Sultanate's dress: narrow houses wall to
   wall up the slopes, lime-rendered and painted bright or left bare, flat roofs and terraces, corrugated sheet in red and blue.
   Built of the lake's own stone, not concrete (the owner: "i'm not sure they'd even really have concrete"), and nothing left
   standing for a next storey: the Xanadui find a builder's ends, rebar and the like, vulgar to show. The set is opt-in
   (kits/xanadu/ATITLAN.md): xanadu.py's FILES do not list it, so the pages that take the kit are as they were.
   Every surface binds to a library set (materials.json, the families named as the MAT keys below; tools/textures/pack.py packs
   them into tex/). The procedural maps here are only ?mat=proc's look. */
MAT.xatBlock=xStd({map:TEX.xWash,roughness:.95});     /* bare fieldstone rubble: party walls, unrendered storeys, plinths, piers */
MAT.xatRender=xStd({map:TEX.xWash,roughness:.9});     /* lime render, painted: tinted per instance (the house's colour) */
MAT.xatSlab=xStd({map:TEX.xWash,roughness:.92});      /* dressed stone: string courses, quoins, lintels, copings, rail caps, steps */
MAT.xatIron=xStd({roughness:.6,metalness:.25});       /* painted wrought iron: window grilles, railings, doors, shop shutters' frames */
MAT.xatSheet=xStd({roughness:.5,metalness:.35});      /* corrugated sheet, painted: tinted red, blue, green per instance */
MAT.xatSheetR=xStd({roughness:.75,metalness:.25});    /* corrugated sheet, rusted bare: its own colour */MAT.xatTank=xStd({roughness:.5,metalness:.5});       /* the roof's copper cistern, weathered */
vWorldUV(MAT.xatBlock,.5);vWorldUV(MAT.xatRender,.5);vWorldUV(MAT.xatSlab,.5);vWorldUV(MAT.xatIron,1);
vWorldUV(MAT.xatSheet,.833);vWorldUV(MAT.xatSheetR,.833);vWorldUV(MAT.xatTank,1);
kdef('xatBlockB',VBOX,MAT.xatBlock);kdef('xatRenderB',VBOX,MAT.xatRender);kdef('xatSlabB',VBOX,MAT.xatSlab);
kdef('xatIronB',VBOX,MAT.xatIron);kdef('xatSheetB',VBOX,MAT.xatSheet);kdef('xatSheetRB',VBOX,MAT.xatSheetR);
/* the painted walls (the owner's references, 2026-12-08: Santa Catarina Palopo and San Juan La Laguna, whole walls in huipil
   patterns) are the record's mural sets (XATMOD.MURALS), each a library set full colour (tint keep 1, drawn white): their
   materials are made from the table in 88oc (MAT.xatM_<id>). The Xanadu flourishes kept here: the maroon star frieze under a
   parapet (MAT.xBandC, the kit's), the pangden apron stripe on a cloth awning. */
MAT.xatPangden=xStd({roughness:.9});vWorldUV(MAT.xatPangden,1);
kdef('xatPangB',VBOX,MAT.xatPangden);kdef('xatFriezeB',VBOX,MAT.xBandC);
/* a painted pipe (six sides, standing on y 0, r 1, h 1); the cistern (twelve sides, standing on y 0) */
kdef('xatPipe',new THREE.CylinderGeometry(1,1,1,6).translate(0,.5,0),MAT.xatIron);
kdef('xatTank',new THREE.CylinderGeometry(1,1,1,12).translate(0,.5,0),MAT.xatTank);
/* a cast baluster, low (six sides, seven rings: 72 triangles), standing on y 0, 1 high, 1 across at its widest */
kdef('xatBalus',new THREE.LatheGeometry([[.001,0],[.42,0],[.42,.1],[.22,.2],[.5,.52],[.2,.82],[.42,.9],[.42,1],[.001,1]].map(p=>new THREE.Vector2(p[0],p[1])),6),MAT.xatRender);
