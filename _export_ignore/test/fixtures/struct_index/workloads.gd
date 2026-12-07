extends RefCounted
## One identical read/write loop per field-index form; `named_*` read a named enum (`Slot.X`).
## `runtime` is the positive control: its receiver is a Variant, so `X` is looked up every access.
## The storage groups keep literal indexes and vary only the container's element typing; the
## alloc group builds a fresh 2-int struct per iteration, inline or through a create() helper,
## against `alloc_object`, the RefCounted class StructPass replaces. The node groups modify a
## property on a node held in an untyped vs typed array, against a typed local (no array).

const Lowered = preload("res://addons/_lib/gdscript_optimizer/_export_ignore/test/fixtures/struct_index/lowered.gd")
const LoweredInner = preload("res://addons/_lib/gdscript_optimizer/_export_ignore/test/fixtures/struct_index/lowered.gd").Inner

## Each group's first case is its baseline; cases in a group must return the same checksum.
const GROUPS = [
	["literal", "inner_class", "preload_const", "preload_tail", "global_class",
		"named_local", "named_inner", "named_preload", "named_global", "runtime"],
	["literal", "typed_float", "packed_float"],
	["untyped_int", "typed_int", "packed_int"],
	["alloc_untyped", "alloc_typed", "alloc_packed", "alloc_packed_resize",
		"create_untyped", "create_typed", "create_packed", "alloc_object"],
	["node_untyped", "node_typed", "node_local"],
	["mover_untyped", "mover_typed", "mover_local"],
]

enum Slot { X, Y }

class Local:
	enum { X, Y }
	enum Slot { X, Y }


class Mover extends Node:
	var value := 0.0


class Obj:
	var x: int
	var y: int
	func _init(a: int, b: int) -> void:
		x = a
		y = b


static func literal(n:int) -> float:
	var a := [1.0, 2.0]
	var total := 0.0
	for i in n:
		a[0] += 0.5
		total += a[0] + a[1]
	return total


static func inner_class(n:int) -> float:
	var a := [1.0, 2.0]
	var total := 0.0
	for i in n:
		a[Local.X] += 0.5
		total += a[Local.X] + a[Local.Y]
	return total


static func preload_const(n:int) -> float:
	var a := [1.0, 2.0]
	var total := 0.0
	for i in n:
		a[Lowered.X] += 0.5
		total += a[Lowered.X] + a[Lowered.Y]
	return total


static func preload_tail(n:int) -> float:
	var a := [1.0, 2.0]
	var total := 0.0
	for i in n:
		a[LoweredInner.X] += 0.5
		total += a[LoweredInner.X] + a[LoweredInner.Y]
	return total


static func global_class(n:int) -> float:
	var a := [1.0, 2.0]
	var total := 0.0
	for i in n:
		a[StructIndexLowered.X] += 0.5
		total += a[StructIndexLowered.X] + a[StructIndexLowered.Y]
	return total


static func named_local(n:int) -> float:
	var a := [1.0, 2.0]
	var total := 0.0
	for i in n:
		a[Slot.X] += 0.5
		total += a[Slot.X] + a[Slot.Y]
	return total


static func named_inner(n:int) -> float:
	var a := [1.0, 2.0]
	var total := 0.0
	for i in n:
		a[Local.Slot.X] += 0.5
		total += a[Local.Slot.X] + a[Local.Slot.Y]
	return total


static func named_preload(n:int) -> float:
	var a := [1.0, 2.0]
	var total := 0.0
	for i in n:
		a[Lowered.Slot.X] += 0.5
		total += a[Lowered.Slot.X] + a[Lowered.Slot.Y]
	return total


static func named_global(n:int) -> float:
	var a := [1.0, 2.0]
	var total := 0.0
	for i in n:
		a[StructIndexLowered.Slot.X] += 0.5
		total += a[StructIndexLowered.Slot.X] + a[StructIndexLowered.Slot.Y]
	return total


static func runtime(n:int) -> float:
	var s:Variant = Lowered
	var a := [1.0, 2.0]
	var total := 0.0
	for i in n:
		a[s.X] += 0.5
		total += a[s.X] + a[s.Y]
	return total


static func typed_float(n:int) -> float:
	var a:Array[float] = [1.0, 2.0]
	var total := 0.0
	for i in n:
		a[0] += 0.5
		total += a[0] + a[1]
	return total


static func packed_float(n:int) -> float:
	var a := PackedFloat64Array([1.0, 2.0])
	var total := 0.0
	for i in n:
		a[0] += 0.5
		total += a[0] + a[1]
	return total


static func untyped_int(n:int) -> float:
	var a := [1, 2]
	var total := 0
	for i in n:
		a[0] += 3
		total += a[0] + a[1]
	return total


static func typed_int(n:int) -> float:
	var a:Array[int] = [1, 2]
	var total := 0
	for i in n:
		a[0] += 3
		total += a[0] + a[1]
	return total


static func packed_int(n:int) -> float:
	var a := PackedInt64Array([1, 2])
	var total := 0
	for i in n:
		a[0] += 3
		total += a[0] + a[1]
	return total


static func alloc_untyped(n:int) -> float:
	var total := 0
	for i in n:
		var a := [i, 2]
		total += a[0] + a[1]
	return total


static func alloc_typed(n:int) -> float:
	var total := 0
	for i in n:
		var a:Array[int] = [i, 2]
		total += a[0] + a[1]
	return total


static func alloc_packed(n:int) -> float:
	var total := 0
	for i in n:
		var a := PackedInt64Array([i, 2])
		total += a[0] + a[1]
	return total


static func alloc_packed_resize(n:int) -> float:
	var total := 0
	for i in n:
		var a := PackedInt64Array()
		a.resize(2)
		a[0] = i
		a[1] = 2
		total += a[0] + a[1]
	return total


static func create_untyped(n:int) -> float:
	var total := 0
	for i in n:
		var a := _create_untyped(i, 2)
		total += a[0] + a[1]
	return total


static func create_typed(n:int) -> float:
	var total := 0
	for i in n:
		var a := _create_typed(i, 2)
		total += a[0] + a[1]
	return total


static func create_packed(n:int) -> float:
	var total := 0
	for i in n:
		var a := _create_packed(i, 2)
		total += a[0] + a[1]
	return total


static func _create_untyped(x:int, y:int) -> Array:
	return [x, y]


static func _create_typed(x:int, y:int) -> Array[int]:
	return [x, y]


static func _create_packed(x:int, y:int) -> PackedInt64Array:
	return PackedInt64Array([x, y])


static func alloc_object(n:int) -> float:
	var total := 0
	for i in n:
		var a := Obj.new(i, 2)
		total += a.x + a.y
	return total


static func node_untyped(n:int) -> float:
	var node := Node2D.new()
	var a := [node]
	var total := 0.0
	for i in n:
		a[0].position.x += 0.5
		total += a[0].position.x
	node.free()
	return total


static func node_typed(n:int) -> float:
	var node := Node2D.new()
	var a:Array[Node2D] = [node]
	var total := 0.0
	for i in n:
		a[0].position.x += 0.5
		total += a[0].position.x
	node.free()
	return total


static func node_local(n:int) -> float:
	var node := Node2D.new()
	var total := 0.0
	for i in n:
		node.position.x += 0.5
		total += node.position.x
	node.free()
	return total


static func mover_untyped(n:int) -> float:
	var node := Mover.new()
	var a := [node]
	var total := 0.0
	for i in n:
		a[0].value += 0.5
		total += a[0].value
	node.free()
	return total


static func mover_typed(n:int) -> float:
	var node := Mover.new()
	var a:Array[Mover] = [node]
	var total := 0.0
	for i in n:
		a[0].value += 0.5
		total += a[0].value
	node.free()
	return total


static func mover_local(n:int) -> float:
	var node := Mover.new()
	var total := 0.0
	for i in n:
		node.value += 0.5
		total += node.value
	node.free()
	return total
