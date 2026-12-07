#! struct

extends RefCounted
## Whole-file `#! struct` fixture: the header tag makes the script itself the struct.

var x: float
var y: float

func _init(_x: float, _y: float) -> void:
	x = _x
	y = _y
