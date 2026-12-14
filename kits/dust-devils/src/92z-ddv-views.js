// ================================================================= THE HQ VIEWS: the two camps up close (after 92-world.js's autoViews)
// The engine's row and site views frame a whole canyon camp, 300-400 m long, from far off, so the camp reads as dots between the
// tor lines. Each HQ adds two near views: over the camp's middle, and at Old Woman Crow's black tent. From DDVFIX.plan, as
// 88h-ddv-hq.js lays it (the camp centred on its site, the canyon along z).
(function(){if(typeof VIEWS==='undefined'||typeof SITES==='undefined')return;
 for(const S of SITES){const m=/^ddv-hq-(summer|winter)$/.exec(S.key);if(!m)continue;const season=m[1],L=ddvHqLay(season,S.o.stage||'established');if(L.error)continue;
  const cz=(L.box[1]+L.box[3])/2,at=p=>[S.x+p.x,S.z+p.z-cz],nm=season==='summer'?'Summer HQ at the Crows Table':'Winter HQ at the Thorn';
  const P=L.pl.pieces,mid=P.reduce((a,p)=>[a[0]+p.x/P.length,a[1]+p.z/P.length],[0,0]),c=at({x:mid[0],z:mid[1]});
  VIEWS[nm+' - over the camp']=[c[0]+34,22,c[1]+46,c[0],1.5,c[1]];
  const boss=P.find(p=>p.piece==='blacktent');if(boss){const b=at(boss);VIEWS[nm+' - at Old Woman Crows tent']=[b[0]+9,3.2,b[1]+14,b[0],1.4,b[1]];}}})();
