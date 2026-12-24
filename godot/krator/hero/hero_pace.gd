extends RefCounted
## HOW MUCH OF THE LOOK A CARD DRAWS IN TIME. A tier's name cannot say: a laptop's RTX 5060 held at 40 W drew "high" in 29 to 38 ms at
## 1920 x 1080 and "low" in 13 to 16 (the owner's run, 2026-12-23), and krator/look.gd's auto_tier() calls every such card "high".
## So the slice asks the card. It begins with the whole look, takes the card's own time over a few frames, and steps down a rung at a
## time until a frame fits: a few seconds at the start, then it stays there. hero_rim.gd does so when no --tier is given.
##
##   var got: Dictionary = await HeroPace.settle(light, get_viewport(), 60.0)      # {rung, says, card_ms: [each rung's]}
##
## What to look at is asked of the scene as it stands, so begin where there is most to draw. Never for pictures: they name their tier.

const HeroLight := preload("res://krator/hero/hero_light.gd")

# each a look of its own on top of the tier's (krator/look.gd's names; shadow_filter too, which the slice otherwise sets itself), the
# least missed given up first
const RUNGS: Array[Dictionary] = [
	{"says": "the whole look"},
	{"says": "edges from 2 samples, softer reading of the shadows", "msaa": 2, "lod_px": 1.5, "shadow_filter": RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM},
	{"says": "drawn at 0.87 of the size", "msaa": 2, "lod_px": 2.0, "shadow_filter": RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, "scale": 0.87, "upscale": "fsr1"},
	{"says": "0.77 of the size, half the shadow maps", "msaa": 2, "lod_px": 2.0, "shadow_filter": RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, "scale": 0.77, "upscale": "fsr1",
		"shadow_atlas": 4096, "ssil": false},
	{"says": "0.67 of the size", "msaa": 2, "lod_px": 2.5, "shadow_filter": RenderingServer.SHADOW_QUALITY_SOFT_LOW, "scale": 0.67, "upscale": "fsr1",
		"shadow_atlas": 4096, "ssil": false, "glow": false},
	{"says": "0.5 of the size", "msaa": 0, "lod_px": 3.0, "shadow_filter": RenderingServer.SHADOW_QUALITY_SOFT_LOW, "scale": 0.5, "upscale": "fsr1",
		"shadow_atlas": 4096, "ssil": false, "glow": false},
]
const SKIP := 8                            # frames after a change: new buffers, new pipelines, and the card's clock is read some frames late
const TAKE := 12


## the rung after one that took `ms` of a frame's `room`: the same if it fits, or if there is none under it
static func after(rung: int, ms: float, room: float) -> int:
	return rung if ms <= room else mini(rung + 1, RUNGS.size() - 1)


static func take(L: Dictionary, vp: Viewport, rung: int) -> void:
	HeroLight.dress(L, vp, RUNGS[rung])


static func middle(a: Array[float]) -> float:
	var b := a.duplicate()
	b.sort()
	return b[b.size() / 2]


## goes on: false when the scene has something else to do, and the look stays as it is then
static func settle(L: Dictionary, vp: Viewport, fps := 60.0, goes_on := Callable()) -> Dictionary:
	var room := 1000.0 / fps * 0.95        # (a little left for the frames that take longer)
	var id := vp.get_viewport_rid()
	var got := {"rung": 0, "says": "", "card_ms": []}
	RenderingServer.viewport_set_measure_render_time(id, true)
	while true:
		var ms: Array[float] = []
		for i in SKIP + TAKE:
			await RenderingServer.frame_post_draw
			if goes_on.is_valid() and not goes_on.call():
				RenderingServer.viewport_set_measure_render_time(id, false)
				return got
			if i >= SKIP:
				ms.append(RenderingServer.viewport_get_measured_render_time_gpu(id))
		got["card_ms"].append(snappedf(middle(ms), 0.1))
		var to := after(got["rung"], middle(ms), room)
		if to == got["rung"]:
			break
		got["rung"] = to
		take(L, vp, to)
	RenderingServer.viewport_set_measure_render_time(id, false)
	got["says"] = RUNGS[got["rung"]]["says"]
	return got
