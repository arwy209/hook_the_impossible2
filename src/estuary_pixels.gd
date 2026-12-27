extends RefCounted
# The indexed Aseprite masters live outside the import tree.
const tiles={
	"bobbin":preload("res://assets/art/estuary/bobbin.png"),
	"buoy":preload("res://assets/art/estuary/buoy.png"),
	"ch_skiff_cat":preload("res://assets/art/estuary/ch_skiff_cat.png"),
	"crate":preload("res://assets/art/estuary/crate.png"),
	"fin":preload("res://assets/art/estuary/fin.png"),
	"float":preload("res://assets/art/estuary/float.png"),
	"fork":preload("res://assets/art/estuary/fork.png"),
	"grass":preload("res://assets/art/estuary/grass.png"),
	"gull":preload("res://assets/art/estuary/gull.png"),
	"heart":preload("res://assets/art/estuary/heart.png"),
	"hull":preload("res://assets/art/estuary/hull.png"),
	"jaw":preload("res://assets/art/estuary/jaw.png"),
	"keel":preload("res://assets/art/estuary/keel.png"),
	"kelp":preload("res://assets/art/estuary/kelp.png"),
	"mussel":preload("res://assets/art/estuary/mussel.png"),
	"needle":preload("res://assets/art/estuary/needle.png"),
	"pinch":preload("res://assets/art/estuary/pinch.png"),
	"post":preload("res://assets/art/estuary/post.png"),
	"prawn":preload("res://assets/art/estuary/prawn.png"),
	"reed":preload("res://assets/art/estuary/reed.png"),
	"rock":preload("res://assets/art/estuary/rock.png"),
	"shad":preload("res://assets/art/estuary/shad.png"),
	"shell":preload("res://assets/art/estuary/shell.png"),
	"shield":preload("res://assets/art/estuary/shield.png"),
	"spool":preload("res://assets/art/estuary/spool.png"),
	"star":preload("res://assets/art/estuary/star.png"),
	"swift":preload("res://assets/art/estuary/swift.png"),
	"whale":preload("res://assets/art/estuary/whale.png"),
}
const WATCH=[320,160,260,80]
const BRACE=[100,120,160,100]

static func pose(ms,brace):
	var delays=BRACE if brace else WATCH
	var tick=ms%(480 if brace else 820)
	for frame in 4:
		tick-=delays[frame]
		if tick<0:return frame+(4 if brace else 0)
	return 0
