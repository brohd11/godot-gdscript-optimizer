# Testing and benchmarks

[Back to README](../../README.md)

Run these commands from the Godot development project containing this package and its
imported dependencies. Benchmark arguments after `--` are iteration and sample counts.

## Test suite

```sh
godot --headless --path . --script res://addons/_lib/gdscript_optimizer/_export_ignore/test/run_headless.gd
```

The runner executes the optimizer suites and exits with `0` on success or `1` on failure.

## Early returns

```sh
godot --headless --path . --script res://addons/_lib/gdscript_optimizer/_export_ignore/test/benchmark_early_return.gd -- 200000 7
```

It compares original calls with optimizer output for first/second guards, fallthrough,
and mixed inputs. Void effects are inlined; typed-result helpers remain as a control
(the report includes `inlined`). Checksums verify behavior;
median timings exclude optimization, compilation, and warmup.

## Predicates

```sh
godot --headless --path . --script res://addons/_lib/gdscript_optimizer/_export_ignore/test/benchmark_expression.gd -- 200000 7
```

Original and transformed code report median microseconds and a checksum. The benchmark
compares typed and Variant callers with `aggressive` disabled/enabled; timings exclude
optimization, compilation, startup, and warmup. No fixed speedup is asserted.

## Evaluation-aware composition

```sh
godot --headless --path . --script res://addons/_lib/gdscript_optimizer/_export_ignore/test/benchmark_composition.gd -- 100000 7
```

It checks both result counts and the different expected call counts for ordinary and
substituted helpers before reporting median timings. Optimization, compilation, and
warmup are excluded from timings.
