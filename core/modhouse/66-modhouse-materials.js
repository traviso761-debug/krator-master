/* ================================================================= CORE: library materials per part and palette (KMODHOUSE.materials; PROPOSALS.md P9)
   [G data], opt-in. A part declares the material roles it is made of; a palette maps each role to a family of the kit's
   materials.json, whose `lib` names a core/materials/library set (or a patterns/ sheet). One check lists every gap, so no face
   is drawn untextured by accident and each gap goes to core/materials/PROMPTS-NEEDED.md with its prompt.

     KMODHOUSE.ROLES                          wall, trim, timber, metal, glass, cloth, roof, stone, paint, ground, bone (horn, skull, ivory:
                                              the library's bone.* and organic.bone sets)
     KMODHOUSE.partRoles(E, o)                {part: [roles]}: a part's `roles` (declared), else o.infer(part id, part) (a kit's
                                              guess while it migrates); a part with neither is listed under `undeclared`
     KMODHOUSE.materialGaps(E, o)             [{part?, palette, role, family?, lib?, why}]: every gap, sorted
       o: palettes {palette: {role: family}} (the kit's), families (materials.json `families`), has(lib) -> bool (the library
          holds the set: the node CLI below reads core/materials), infer as above
       why: 'undeclared' (a part with no roles), 'no family' (a palette with no family for a role a part uses), 'not in
       materials.json', 'no lib' (a family with no library set: a procedural stand-in), 'missing set' (lib names no set)
     KMODHOUSE.promptStub(gap)                a PROMPTS-NEEDED.md entry to fill in (the set id, what it is for, the template's slots)
   Node CLI (no page loads it): node core/modhouse/66-modhouse-materials.js <record.js> <materials.json> <palettes.json>
     prints the gaps and exits 1 when there are any. */
(function(){
 'use strict';
 const KMH=typeof KMODHOUSE!=='undefined'?KMODHOUSE:require('./10-core-modhouse.js');
 const ROLES=['wall','trim','timber','metal','glass','cloth','roof','stone','paint','ground','bone'];
 function partRoles(E,o){o=o||{};const out={},undeclared=[];
  for(const id of Object.keys(E.PARTS).sort()){const P=E.PARTS[id];const r=P.roles||(o.infer?o.infer(id,P):null);
   if(!r||!r.length){undeclared.push(id);continue;}out[id]=r.slice();}
  return{roles:out,undeclared};}
 function materialGaps(E,o){o=o||{};const gaps=[],{roles,undeclared}=partRoles(E,o),fam=o.families||{},pal=o.palettes||{};
  for(const p of undeclared){if((E.PARTS[p].tris|0)===0)continue;gaps.push({part:p,palette:null,role:null,why:'undeclared'});}
  const used=new Set();for(const p in roles)for(const r of roles[p]){if(ROLES.indexOf(r)<0)gaps.push({part:p,palette:null,role:r,why:'unknown role'});used.add(r);}
  for(const pn of Object.keys(pal).sort())for(const r of[...used].sort()){const f=pal[pn][r];
   if(!f){gaps.push({palette:pn,role:r,why:'no family'});continue;}
   const F=fam[f];if(!F){gaps.push({palette:pn,role:r,family:f,why:'not in materials.json'});continue;}
   if(!F.lib){gaps.push({palette:pn,role:r,family:f,why:'no lib'});continue;}
   if(o.has&&!o.has(F.lib))gaps.push({palette:pn,role:r,family:f,lib:F.lib,why:'missing set'});}
  return gaps;}
 function promptStub(g){const id=g.lib||((g.role||'wall')+'.'+(g.palette||'kit'));
  return'### `'+id+'`\n\nFor: the modular houses\' '+(g.role||'?')+' in palette `'+(g.palette||'?')+'`'+(g.family?' (family `'+g.family+'`)':'')+
   '. Fill in from core/materials/PLAN.md, "Prompts for generated sources".\n\n```\n<seamless tileable PBR texture: what, where, scale, wear>\n```\n';}
 Object.assign(KMH,{ROLES,partRoles,materialGaps,promptStub});
 if(typeof module!=='undefined')module.exports=KMH;
 /* the CLI */
 if(typeof require!=='undefined'&&typeof module!=='undefined'&&require.main===module){
  const fs=require('fs'),path=require('path'),ROOT=path.join(__dirname,'..','..');
  const[rec,matsP,palsP]=process.argv.slice(2);if(!rec||!matsP||!palsP){console.log('usage: node 66-modhouse-materials.js <record.js> <materials.json> <palettes.json>');process.exit(2);}
  require(path.join(ROOT,'core','rand','08-core-rand.js'));global.KRAND=globalThis.KRAND;
  const E=require(path.resolve(rec)),mats=JSON.parse(fs.readFileSync(matsP,'utf8')),pals=JSON.parse(fs.readFileSync(palsP,'utf8'));
  const has=lib=>fs.existsSync(path.join(ROOT,'core','materials','library',lib))||fs.existsSync(path.join(ROOT,'core','materials',lib))||fs.existsSync(path.join(ROOT,'core','materials','patterns',lib.replace(/^patterns\//,'')));
  const gaps=materialGaps(E,{families:mats.families,palettes:pals.palettes||pals,has});
  for(const g of gaps)console.log([g.why,g.part||'',g.palette||'',g.role||'',g.family||'',g.lib||''].join('\t'));
  console.log(gaps.length+' gap(s)');process.exit(gaps.length?1:0);}
})();
