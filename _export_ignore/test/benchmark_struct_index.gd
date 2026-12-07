extends SceneTree
## Struct field read/write cost per form. Run with -- iterations samples. Group 1: does
## `arr[Class.CONST]` cost more than `arr[0]`? (`runtime` must be clearly slower, or the harness
## can't detect a lookup.) Groups 2-3: untyped Array vs Array[T] vs packed storage.

const Workloads = preload("res://addons/_lib/gdscript_optimizer/_export_ignore/test/fixtures/struct_index/workloads.gd")

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var iterations:int = int(args[0]) if args.size() > 0 else 2000000
	var samples:int = int(args[1]) if args.size() > 1 else 7
	if iterations < 1 or samples < 1:
		quit(1)
		return
	var target:Object = Workloads # untyped receiver so .call() resolves at runtime
	var report := []
	for cases:Array in Workloads.GROUPS:
		var times := {}
		var checksum:float = target.call(cases[0], iterations)
		for name:String in cases:
			target.call(name, 1000)
			times[name] = []
		for sample in samples:
			# Rotate the order each sample to spread warm-cache and scheduling bias.
			for k in cases.size():
				var name:String = cases[(k + sample) % cases.size()]
				var start := Time.get_ticks_usec()
				var actual:float = target.call(name, iterations)
				times[name].append(Time.get_ticks_usec() - start)
				if actual != checksum:
					printerr("%s checksum mismatch" % name)
					quit(1)
					return
		var base:int = 0
		for name:String in cases:
			var t:Array = times[name]
			t.sort()
			var median:int = t[samples >> 1]
			if base == 0:
				base = median
			var row := {"group": cases[0], "form": name, "median_us": median, "min_us": t[0], "vs_base": float(median) / base}
			report.append(row)
			print("%-20s median %8d us  min %8d us  x%.3f vs %s" % [name, median, t[0], row.vs_base, cases[0]])
		print("")
	print("STRUCT_INDEX_BENCHMARK " + JSON.stringify(report))
	quit()
