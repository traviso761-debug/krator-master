// Paradise: entry point for paradise.html. Fan work after the television series Paradise (2025): a town under a
// Colorado mountain, whose sky is a ceiling of screens run by servers. Every shape and every line of text is this
// project's own; no character, event or set from the series is drawn. It is about the machinery and the days: the
// plant that keeps the town alive, cut open, and the sky's clock, seasons and weather. On the starship page
// (src/starship/page.js) with a logarithmic depth buffer: you can look from the valley at the mountain, or at one tile.
import {starshipPage} from '../starship/page.js';
import {model} from './paradise.js';
starshipPage({
  city:'paradise',
  model,
  logDepth:true,
  prefix:'going under the mountain… ',
  labels:{config:'reading the plans',sky:'lighting the screens',hull:'cutting the mountain',ui:'opening the blast doors'},
  lines:[
    'Paradise: fan work after the 2025 series. A town of 25,000 in a cavern under a Colorado mountain.',
    'The sky is a screen: four and a half square kilometres of tiles, drawn by a hall of servers under the town.',
    'Its day follows the real sun at 39° north; its weather is a program, a day at a time, by the season.',
    'The rain comes down through the tiles. The fog comes off lines by the lake; the snow from guns at the cliff foot.',
    'Behind the cut: reactors, turbines, batteries, the air plant, water and wastewater, farms, stores, the lift.',
    'Cut it in half or take a quarter away; close it to stand in the town. T runs the clock faster.',
  ],
});
