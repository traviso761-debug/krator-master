// ================================================================= ŌPAL-PHŌRḌ — backwards-compatible aliases for promoted Qiblai Order pieces
// Promoted to kits/qiblai/src/89q3-qb-sacred.js as qb_cell_range and qb_college_range{,_m,_s}; aliases kept here for legacy callers. [draw]
const buildOfCellRange=(G,o)=>buildQbCellRange(G,o);
const buildOfCollegeRange=(G,o)=>buildQbCollegeRange(G,o);
QB.def({key:'of_cell_range',name:'Range of cells (the Iridescent Order)',family:'Sacred — the monasteries',tags:QTAG('civic',['religious','multi-family dwelling'],{job:'worship',note:'alias of qb_cell_range'}),
 w:48,d:10,h:6,fw:48,fd:6.6,build:(G,o)=>buildQbCellRange(G,Object.assign({len:48},o))});
QB.def({key:'of_college_range',name:'College range (the house of studies)',family:'Sacred — the monasteries',tags:QTAG('civic',['religious','civic'],{job:'scribing',note:'alias of qb_college_range'}),
 w:80,d:15,h:9,fw:80,fd:11.6,build:(G,o)=>buildQbCollegeRange(G,Object.assign({len:80},o))});
QB.def({key:'of_college_range_m',name:'College range (the house of studies, side)',family:'Sacred — the monasteries',tags:QTAG('civic',['religious','multi-family dwelling'],{job:'scribing'}),
 w:50,d:15,h:9,fw:50,fd:11.6,build:(G,o)=>buildQbCollegeRange(G,Object.assign({len:50},o))});
QB.def({key:'of_college_range_s',name:'College range (the house of studies, gate side)',family:'Sacred — the monasteries',tags:QTAG('civic',['religious','multi-family dwelling'],{job:'scribing'}),
 w:31,d:15,h:9,fw:31,fd:11.6,build:(G,o)=>buildQbCollegeRange(G,Object.assign({len:31},o))});
