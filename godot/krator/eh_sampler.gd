extends "res://guari/gu_sampler.gd"
## The Eastern Highlands open world's sampler (ehighlands_open.gd): Guari's puna sampler over the region's streamed ground,
## the sward taking the blocks' talus up to 0.45 (the ichu climbs the slopes of the puna; Guari's basin is eased flat, the
## open blocks are not), a little denser than the capital's trodden basin.

var grass_slope_max := 0.45


func _init(p_ground: RefCounted) -> void:
	super._init(p_ground)
	grass_density = 0.40
