# GDScript Optimizer

Shared GDScript source transforms for Godot build tools. `StructPass` lowers selected
data classes to arrays; `InlinePass` expands supported static calls. The optimizer
plans and returns source edits; the caller owns file writes.

## Quick start

```gdscript
const Optimizer = preload("res://addons/_lib/gdscript_optimizer/src/optimizer.gd")

var context = Optimizer.Context.new()
context.set_global_classes({"MyClass": "res://my_class.gd"})
var sources = {"res://my_class.gd": "res://my_class.gd"}
var optimizer = Optimizer.new()
var prepared = optimizer.prepare(sources, context, [Optimizer.StructPass, Optimizer.InlinePass])
var outputs = {}
if prepared.errors.is_empty():
    for key in optimizer.planned_files():
        var lines = Array(FileAccess.get_file_as_string(sources[key]).split("\n"))
        var edited = optimizer.apply(key, lines)
        if not edited.errors.is_empty():
            outputs.clear()
            push_error("\n".join(edited.errors))
            break
        outputs[key] = edited.lines
    # Save outputs only after every planned file applied without errors.
```

Source keys are caller-owned identities; values are existing, imported project script
paths. Supply all participating sources, including struct users. References outside
that set can inform type lookup but are not rewritten. Preserve planned locations
between preparation and replay, or treat conflicts as errors.

## Main API

Access these through the preloaded `Optimizer` script:

| API | Return / purpose |
| --- | --- |
| `prepare(sources, context, pass_scripts = [StructPass])` | `{errors, warnings}`; builds fresh plans and preparation statistics. |
| `planned_files()` | Sorted array of affected source keys. |
| `apply(key, input_lines)` | On success: `{lines, errors, warnings, stats}`. On failure: original input `lines` and `errors`. |
| `Context.new()` / `context.set_global_classes(classes)` | Create the host context / set global class name → source path mappings. |
| `Config.from_file(path = "")` / `Config.from_dictionary(data)` | `{options, errors}`; validate YAML or an in-memory mapping. |
| `context.configure(options)` | Error array; applies validated settings and defaults. |

Preparation errors block replay; failed replay returns the original input lines.
`optimizer.errors`, `optimizer.warnings`, and `optimizer.stats` describe preparation;
`apply()` returns per-file replay diagnostics and statistics. See [integration](_export_ignore/doc/integration.md).

## Configuration and tags

```yaml
struct_mode: tagged # auto | tagged | off
inline_mode: tagged # auto | tagged | off
aggressive: false
debug_tags: false
```

These are the defaults. `tagged` selects `#! struct` / `#! inline` definitions;
`auto` discovers eligible definitions; `off` disables a pass even for tagged definitions.
`#! struct; off` and `#! inline; off` exclude individual definitions. Modes cannot
enable an omitted pass: the default pass list is **struct only**; select
`[Optimizer.StructPass, Optimizer.InlinePass]` for both, in that order.

- Conservative defaults require supported value types and preserve inline argument
  evaluation, conversions, and required reference captures.
- `aggressive: true` admits supported reference/Variant types and relaxes conversion
  and lifetime protection. Inline arguments still need proof unless explicitly substituted.
- `#! inline; substitute` permits skipping, repeating, or reordering argument
  expressions for that helper, changing evaluation, errors, aliasing, and destructor timing.

Unsupported sites remain unchanged or produce diagnostics; successful optimization
does not guarantee a runtime speedup. `debug_tags: true` adds searchable provenance comments.

## Reference

- [Integration](_export_ignore/doc/integration.md): context callbacks, configuration, pass contracts, diagnostics, and stats.
- [Structs](_export_ignore/doc/structs.md): eligibility, constructors, scalar replacement, and typed reads.
- [Inlining](_export_ignore/doc/inlining.md): expressions, templates, evaluation rules, substitution, and limits.
- [Testing and benchmarks](_export_ignore/doc/testing.md): suite and benchmark commands.
