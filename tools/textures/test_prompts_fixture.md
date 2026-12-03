# Test fixture for tools/textures/test_gen_openai.py and test_gen_meshy.py

A stand-in for `core/materials/PROMPTS-NEEDED.md` in the shape that file uses, so the generators' tests do not depend on
what the real list still owes (it can run down to nothing). The ids are `test.*`: none is in the library, a batch file or
the archive. **Count: 6 prompts**

## 1. Surfaces (fixture)

`test.flag.basalt` (a fixture surface, tintable):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: an indoor floor of large irregular basalt flagstones, each 50 to 90 cm across, fitted closely with narrow joints; dark to mid grey. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`test.brass.plate` (a fixture surface, full colour):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: burnished brass plate (#c8a048) with fine brushing. Full colour: not tinted.
```

`test.steel.loader` (a fixture surface, tintable):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, perfectly flat surface filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: painted steel plate with bolt heads along its seams. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

`test.mud.ground` (a fixture ground, tintable):
```
Seamless tileable texture, square, 2048x2048. Top-down orthographic view of flat ground filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: wet grey-brown mud with shallow puddles. Keep colours natural but slightly muted and even, so the texture can be tinted to different palettes without looking stained.
```

## 2. A card and a pattern sheet (fixture)

`card.test.fern` (a fixture cut-out, tintable):
```
Flat sheet of cut-outs, square, 2048x2048, on a solid flat bright magenta background (#ff00ff); no magenta, pink or purple anywhere in the subject; no grey or white background; no shadow on the background. Flat, even, shadowless lighting. Subject: nine separate fern fronds in a 3 x 3 grid, each whole in its own cell with a clear margin. Keep colours natural but slightly muted and even, so the sheet can be tinted to different palettes without looking stained. No text, no border, no watermark.
```

`patterns/test/weave` (a fixture pattern sheet, full colour):
```
Seamless tileable texture, square, 2048x2048. Orthographic top-down view, a flat, front-on decorative panel filling the whole frame edge to edge. Flat, even, shadowless lighting, as if scanned: no highlights, no vignette, no shading gradient across the image. No perspective, no objects, no text, no border, no watermark. The left edge must continue into the right edge and the top into the bottom. Material: a woven tartan in red (#882420) and green (#2c4430). Full colour.
```
