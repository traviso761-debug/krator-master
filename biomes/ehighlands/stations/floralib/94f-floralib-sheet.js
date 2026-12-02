// ================================================================= HOST — the flora library: the kit's species grown alone, on a sheet, and exported (2026-12-02)
// FLORALIB.grow() asks core/world's nursery (84n) for every species of the kit at 4 variants and two levels (2 the hero, 1 the mid tree)
// and its floor at 2 variants of each profile (80w), and lays each prototype out on THE SHEET, a plain 6 km east of the stage, one row a
// species (its variants' heroes, then their mid trees), the floor patches in rows of their own, 40 m apart: the page's views look at it,
// and the plants' quality is judged there one at a time. Each part is an InstancedMesh of one instance (its mesh the nursery's, at the
// origin; its one matrix the sheet's place), its userData.flora the prototype's key:
//   '0|<species>|<variant>|<level>'   a tree (core/world 85's key: kit 0, the species' index in EHIGH.SPECIES)
//   'fl|<profile>|<variant>'          a floor patch, 32 m square
// FLORALIB.exportBox() is the sheet's box; while FLORALIB.exporting is set, core/export's items, materials and textures read the
// sheet alone (E.sceneReader over this page's scene: the station's own meshes and the sheet's ground are skipped), each instance
// written less the cell's corner, and godot/tools/export_flora_lib.py writes them as godot/data/flora-lib/ehighlands/ (world.json,
// world.glb, protos.json, tex/), the shape krator/world_stream.gd reads a flora library in.
var FLORALIB=(function(){
 const SX=6000,SZ=0,GAP=40,VARS=4,FVARS=2;
 const sheetY=()=>STAGE.datum+400;
 const out={protos:[],rows:[],SX,SZ,GAP,exporting:false,grown:false,group:null};
 function grow(){if(out.grown)return out;out.grown=true;
  const t0=performance.now();
  /* the station's own build left its records in the kit's raw lists: one harvest, thrown away, empties them */
  try{NURSERY.harvest('ehigh',0,0,false);}catch(e){}
  const want=[];
  EHIGH.SPECIES.forEach((S,sp)=>{for(const lv of [2,1])for(let v=0;v<VARS;v++){const key='0|'+sp+'|'+v+'|'+lv;
   NURSERY.get(key,{kit:'ehigh',sp,v,lv,sapling:false},0);want.push({key,row:sp,col:(lv===2?0:VARS)+v,sp,v,lv,S});}});
  const profs=Object.keys(WORLD_KITS[0].floor.profiles);
  profs.forEach((p,i)=>{for(let v=0;v<FVARS;v++){const key='fl|'+p+'|'+v;
   NURSERY.get(key,{kit:'ehigh',patch:true,profile:p,v},0);want.push({key,row:EHIGH.SPECIES.length+1+(i>>2),col:(i&3)*FVARS+v,floor:p,v});}});
  for(let g=0;g<64&&NURSERY.queued()>0;g++)NURSERY.update(1e6);
  const grp=new THREE.Group();grp.name='the flora library';scene.add(grp);out.group=grp;
  /* the sheet's ground: a plain to judge the plants on (skipped by the export) */
  const rows=EHIGH.SPECIES.length+1+Math.ceil(profs.length/4),cols=2*VARS;
  const plain=new THREE.Mesh(new THREE.PlaneGeometry(cols*GAP+80,rows*GAP+80).rotateX(-Math.PI/2),new THREE.MeshLambertMaterial({color:0x3a4a2c}));
  plain.position.set(SX+(cols-1)*GAP/2,sheetY()-.02,SZ+(rows-1)*GAP/2);plain.userData.floralibGround=true;grp.add(plain);
  const M=new THREE.Matrix4(),white=new THREE.Color(1,1,1);
  for(const q of want){const P=NURSERY.protos.get(q.key);if(!P||P.none||!P.parts||!P.parts.length)continue;
   const x=SX+q.col*GAP,z=SZ+q.row*GAP;M.makeTranslation(x,sheetY(),z);
   for(const part of P.parts){const m=new THREE.InstancedMesh(part.geo,part.mat,1);m.setMatrixAt(0,M);m.setColorAt(0,white);
    m.frustumCulled=false;m.userData.flora=q.key;m.userData.inspectLabel=q.floor?'floor '+q.floor:q.S.name;grp.add(m);}
   if(q.floor)out.protos.push({key:q.key,kit:'ehighlands',kind:'floor',profile:q.floor,v:q.v,lv:'u',H:1,crownR:16,at:[x,z]});
   else out.protos.push({key:q.key,kit:'ehighlands',k:0,sp:q.sp,species:q.S.key,name:q.S.name,v:q.v,lv:String(q.lv),
    H:+(P.H==null?10:P.H).toFixed(4),crownR:+(P.crownR==null?4:P.crownR).toFixed(3),at:[x,z]});
   out.rows[q.row]=q.floor?'floor':q.S.key;}
  out.ms=Math.round(performance.now()-t0);out.stats=NURSERY.stats;
  return out;}
 out.grow=grow;
 out.exportBox=()=>{const rows=EHIGH.SPECIES.length+4,cols=2*VARS;return[SX-GAP/2,SZ-GAP/2,SX+cols*GAP,SZ+rows*GAP];};
 /* the doc godot/tools/export_flora_lib.py writes as protos.json */
 out.doc=()=>({format:'krator-flora-protos',version:1,region:'ehighlands',kit:'biomes/ehighlands',sheet:{x:SX,z:SZ,gap:GAP,y:sheetY()},
  protos:out.protos.map(p=>{const o=Object.assign({},p);delete o.at;return o;})});
 return out;})();
FLORALIB.grow();

/* core/export: while FLORALIB.exporting, the sheet's prototypes are the items (each with its key: flora/<key>/<material>#<geometry>, the
   name krator/world_stream.gd parses), the materials and the textures; nothing else of the page is written.
   Exposed as FLORALIB.registerExport() so headless inject_export() can hook it after page load. */
FLORALIB.registerExport=function(){
 if(FLORALIB._exportRegistered||typeof EXPORT==='undefined'||!EXPORT||!EXPORT.sceneReader)return false;
 FLORALIB._exportRegistered=true;
 const E=EXPORT;
 const up=(m,f)=>{for(let p=m;p;p=p.parent)if(f(p))return true;return false;};
 const inLib=m=>up(m,p=>p===FLORALIB.group);
 const matKeys=()=>{const mk=new Map();let n=0;scene.traverse(m=>{if(!m||!m.isMesh)return;const ms=Array.isArray(m.material)?m.material:[m.material];
  for(const mt of ms){if(!mt||mk.has(mt))continue;const ud=mt.userData||{},b=ud.bio||(ud.kind&&ud.kind!=='plain'&&ud.kind!=='impostor'?{kind:ud.kind,key:null,opts:ud.opts||null}:null);
   if(b&&b.kind&&b.kind!=='plain')mk.set(mt,'bio_'+b.kind+'_'+(b.key||mt.name||'')+'_'+(n++));}});return mk;};
 const read=ctx=>ctx.memo('floralib-sheet',()=>E.sceneReader({name:'flora:ehighlands',source:'biomes/ehighlands',scene:scene,matKeys,
  kitOf:m=>m.userData&&m.userData.flora?'flora/'+m.userData.flora+'/'+(m.material&&m.material.name||'')+(m.geometry?'#'+m.geometry.id:''):null,
  itemKit:()=>'flora',
  skipInstanced:m=>!inLib(m)?'not the flora library':!(m.userData&&m.userData.flora)?'not a prototype':null,
  skipMesh:()=>'the flora library writes prototypes only',
  origin:WORLD_EXPORT_ORIGIN()}).assemble(ctx));
 /* each prototype's instance less its cell's corner would differ by prototype; the library is read for its meshes (world_stream takes
    each item's mesh and drops its matrix), so the case's origin is the sheet's corner */
 function WORLD_EXPORT_ORIGIN(){return[FLORALIB.SX,STAGE.datum+400,FLORALIB.SZ];}
 const on=f=>ctx=>FLORALIB.exporting?f(ctx):[];
 E.register('items',on(ctx=>read(ctx).items),{by:'floralib'});
 E.register('materials',on(ctx=>read(ctx).materials),{by:'floralib'});
 E.register('textures',on(ctx=>read(ctx).textures),{by:'floralib'});
 return true;};
FLORALIB.registerExport();
