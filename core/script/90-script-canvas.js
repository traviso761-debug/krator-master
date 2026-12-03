// ================================================================= CORE — script: a board drawn on a canvas  [web]
// Draws an ETSCRIPT board (core/script/30-script-eternian.js) onto a 2D canvas, for a build's sign textures: a shop's banner, an
// office's plaque, a way stone. Path2D only; the colours are the caller's, by ink.
//   KSCRIPT.draw(g, B, {x, y, k (px per unit; a sign is 44 units), inks: {ink, seal, gold}})  -> {w, h} in px
//   KSCRIPT.canvas(B, {k, pad (units, 6), bg, inks}) -> a canvas sized to the board (bg filled first when given)
// The material says who put the sign up (the chart, "Signs on the street"): cobalt cloth with white signs for a shop's banner,
// white porcelain with cobalt signs and a vermilion frame for the State's offices, gold on black lacquer for an Heir's, a
// vermilion frame on white for a warning, the cut forms (form: 'cut') for anything carved in stone.
(function(root){
  'use strict';
  if(root.KSCRIPT)return;
  var INKS={ink:'#17202b',seal:'#b0352a',gold:'#c9a23a',muted:'#5b6672'};
  function draw(g,B,o){
    o=o||{};var k=o.k==null?4:o.k,x=o.x==null?0:o.x,y=o.y==null?0:o.y,inks=o.inks||{};
    B.ops.forEach(function(op){
      var col=inks[op.ink]||INKS[op.ink]||INKS.ink,s=op.tf[2];
      g.save();g.translate(x+op.tf[0]*k,y+op.tf[1]*k);g.scale(s*k,s*k);
      var p=new Path2D(op.d);
      if(op.fill){g.fillStyle=col;g.fill(p);}
      else{g.strokeStyle=col;g.lineWidth=op.stroke/s*Math.min(1,s*1.6);g.lineCap=op.cut?'square':'round';g.lineJoin=op.cut?'miter':'round';g.stroke(p);}
      g.restore();
    });
    return {w:B.w*k,h:B.h*k};
  }
  function canvas(B,o){
    o=o||{};var k=o.k==null?4:o.k,pad=o.pad==null?6:o.pad,c=document.createElement('canvas');
    c.width=Math.ceil((B.w+2*pad)*k);c.height=Math.ceil((B.h+2*pad)*k);
    var g=c.getContext('2d');if(o.bg){g.fillStyle=o.bg;g.fillRect(0,0,c.width,c.height);}
    draw(g,B,{x:pad*k,y:pad*k,k:k,inks:o.inks});
    return c;
  }
  root.KSCRIPT={draw:draw,canvas:canvas,INKS:INKS};
})(typeof window!=='undefined'?window:globalThis);
