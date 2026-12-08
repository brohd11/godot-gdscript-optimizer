# Optimizer integration

[Back to README](../../README.md)

## Sources and context

Source keys are consumer-owned identities; values are existing, imported project
script paths. Supply the complete participating file set, including struct users.
References outside that set can be inspected for type lookup but are not rewritten.
This API does not import arbitrary external projects.

`Optimizer.Context.new()` supplies the host's naming and path policy:

| API / property | Purpose / default |
| --- | --- |
| `set_global_classes(classes)` | Global class name → source path; rebuilds reverse lookup and resets reference caches. |
| `removed_globals` | Dictionary of global names removed by the host; defaults to empty. |
| `map_path(key)` | Optional callback returning an output path for a source key; defaults to the key itself. |
| `scan_references(path)` | Optional callback returning an array of referenced paths; defaults to the shared dependency scanner. |
| `injection_header` | Injected-preload comment header; defaults to `### GDScript Optimizer Structs`. |
| `struct_mode`, `inline_mode`, `aggressive`, `debug_tags` | Policy settings, also assignable directly. |

Defaults retain source identities and global names. Each preparation creates fresh
pass instances and resets context reference caches. With `InlinePass` selected,
preparation stages preceding transforms in memory; inline definitions and cross-file
type resolution see the same post-struct source snapshots. Passes run in supplied order.
Inline replay resolves calls against its input buffer, including changes made by the struct pass.

Consumers must preserve planned locations until replay, or treat conflicts as errors.
The optimizer does not write files; callers can render all planned outputs and check
all errors before committing any output.

## Configuration and discovery

```yaml
struct_mode: tagged # auto | tagged | off
inline_mode: tagged # auto | tagged | off
aggressive: false
debug_tags: false
```

`tagged` considers explicitly tagged definitions; `auto` discovers eligible definitions;
`off` disables the pass even for tagged definitions. `#! struct; off` and `#! inline; off`
exclude individual definitions from discovery. Missing settings inherit the defaults above.
Unknown keys and invalid values are errors; there are no legacy configuration aliases.

`Optimizer.Config.from_file(path = "")` loads one YAML mapping using YAMLParser;
`from_dictionary(data)` validates an in-memory mapping. Both return `{options, errors}`.
Use `context.configure(options)` to apply validated defaults and overrides; it returns errors.
Context exposes `struct_mode`, `inline_mode`, `aggressive`, and `debug_tags` directly too.
The explicit pass list still selects which passes run; modes cannot enable an omitted pass.

Auto discovery uses parsed declarations without changing source tags. It considers file-level
and nested data classes, and top-level static functions. Explicit tags retain their identity
and permissions. Unsupported automatic candidates are skipped; malformed explicit struct
contracts remain preflight errors. Supply all participating sources so use checks can run.

## Results and diagnostics

`optimizer.prepare(sources, context, pass_scripts = [Optimizer.StructPass])` returns
`{errors: Array, warnings: Array}`. Preparation diagnostics also appear on
`optimizer.errors` and `optimizer.warnings`; preparation counts appear on `optimizer.stats`.
`planned_files()` returns sorted affected source identities.

`optimizer.apply(key, input_lines)` returns, on success:

```gdscript
{
    "lines": [],    # Array: transformed source lines.
    "errors": [],   # Array: empty on success.
    "warnings": [], # Array: replay diagnostics collected across passes.
    "stats": {}     # Dictionary: per-file replay counts summed across passes.
}
```

Preparation errors prevent replay. If preparation or a replay pass failed, `apply()`
returns `{lines: input_lines, errors: errors}`; `warnings` and `stats` are not present.
Replay results do not update the optimizer's preparation properties.

## Pass contract

A pass exposes `plans`, keyed by affected source identity, and implements:

| Method | Return |
| --- | --- |
| `prepare(sources, context)` | `{errors, warnings}`, optionally with preparation `stats`. |
| `apply(key, lines)` | `{lines, errors}`, optionally with replay `warnings` and additive integer `stats`. |

The optimizer aggregates diagnostics and stops replay on the first pass error,
returning the original input rather than partial edits. No file writes, export
lifecycle methods, or editor reporting belong in a pass.

## Statistics

| Phase / location | Counts |
| --- | --- |
| Preparation: `optimizer.stats` | `struct_candidates`, `struct_eligible`, `struct_candidates_skipped`, `inline_candidates`, `inline_eligible`, `inline_definitions_skipped`. |
| Struct replay: `apply(...).stats` | `scalar_structs`, `scalar_accesses`, `scalar_skipped`, `struct_typed_captures`, `struct_reads_skipped`. |
| Inline replay: `apply(...).stats` | `inline_calls`, `inline_skipped`, `inline_direct_calls`, `inline_expanded_calls`, `inline_early_return_calls`, `inline_substituted_args`, `inline_captured_args`, `inline_repeated_access_captures`. |

Counts describe source sites, not runtime invocations or guaranteed speedups.
Replay counts belong to each returned file result; callers can sum them for a whole run.

## Debug markers

Set `debug_tags: true` in YAML, or `context.debug_tags = true`, to mark successful
inline, struct, scalar, and typed-read sites with searchable `# optimizer-*;`
comments. Markers sit at logical statement boundaries and record source provenance;
inline markers include helper identity, mode, options and depth. Default is false.

## Dependencies

The optimizer uses `GDScriptParser` and the shared dependency scanner through
`utils_remote.gd`. Tag discovery and indexing use `EditorParser.TagParser`
(`addons/_lib/editor_parser/src/tag`); `src/tag_registry.gd` remains a compatibility
entry point.
