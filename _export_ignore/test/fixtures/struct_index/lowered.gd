class_name StructIndexLowered
extends RefCounted
## Slot enums as StructPass emits them, reached by benchmark_struct_index.gd through each
## receiver form the rewrite produces: global class, preload const, and preload `.Inner` tail.

enum { X, Y }
enum Slot { X, Y }

class Inner:
	enum { X, Y }
