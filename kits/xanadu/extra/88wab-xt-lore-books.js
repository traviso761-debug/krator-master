/* ================================================================= XANADU: the books of the Library of the Open Record (kits/qiblai/PLAN-GRAND-CHAPELS.md)
   [G data]: plain records; no three.js, no DOM. The owner, 2026-12-07: "players will be able to read a book of lore at each
   shelf". A shelf of the Library (88wb: a bay of its scripture boxes, a reading stand before it) carries one book; a book is a
   subject of the world's lore, by its section of LORE.md (ref) under a title as the History Monks would shelve it (proposed).
   The game shows the book's text; this is the catalogue and where each book stands. The order is the Library's: the Order's own
   book first, then the world, the Ancients, the peoples. Shelves take the books in this order, so a book added at the end moves
   no other. tests/test-temple-hall.js holds every ref to a real heading of LORE.md.
     XLORE.books        [{id, ref, title}]
     XLORE.at(n)        the book of the n-th shelf (the list round again where a library has more shelves than books) */
const XLORE=(function(){
 'use strict';
 const B=(ref,title)=>({id:'lore-'+ref,ref,title});
 const books=[
  B('6.15','The Rule of the Monks of History'),B('0','What Krator Is'),B('1','The World in One Leaf'),B('2','The Sky, the Planet and the Weight of Air'),
  B('3.1','The Shape of the Crater'),B('3.2','A Gazetteer of the Regions'),B('4','Of the Ancients'),B('5','Threads That Run Through Every People'),
  B('6.13','The Sultanate of Xanadu and the Decree'),B('6.1','Dalab and the Mound-Builders'),B('6.2','The Empire of Iziz'),B('6.3','The Iron Republic'),
  B('6.4','The Free Clans of Ardent'),B('6.5','The Painted Men'),B('6.6','The Beast Riders'),B('6.7','The Screamers and the Hexahedron'),
  B('6.8','The Eastern Nomads'),B('6.9','The Abyssal People and the Geomancers'),B('6.10','Reed Lake'),B('6.11','Yuni'),B('6.12','Voth'),
  B('6.14','Jimjam and Its Count of Days'),B('6.16','The Hykkousoi'),B('6.17','Peoples Known Only by Name'),B('6.18','Korona and the Hum'),
  B('6.19','The Eternal State'),B('6.20','The Lizardmen of the Rift Floor'),B('6.21','The Talovolci, the Tall Folk'),B('6.22','The Frogmen'),
  B('6.23','The Shumari'),B('6.24','The Kimr and the Labyrinth'),B('6.25','The Utari-Kuran'),B('6.26','The Gorge-Kingdoms and the Hush-Kin'),
  B('7','The Kinds of People'),B('8','A Natural History'),B('9','The Fleets of the Ring Sea'),B('10','Signs, Colours and Emblems'),B('11','Who Knows Whom')
 ];
 return{version:1,books,at:n=>books[((n%books.length)+books.length)%books.length]};
})();
if(typeof module!=='undefined')module.exports=XLORE;
