# Struct optimization

[Back to README](../../README.md) · [Configuration and integration](integration.md)

`Optimizer.StructPass` lowers selected `#! struct` data classes to arrays.
Selection follows `struct_mode`; the default is tagged discovery. Use `#! struct; off`
to exclude a definition, including from automatic discovery.

## Eligibility

Structs contain fields and optionally a simple `_init` assigning arguments to fields.
Other methods, unsupported inheritance, accessors, and unsupported syntax prevent conversion.
Conservative mode requires proven value fields (explicit types or `:=`). Reference,
Variant, and unresolved fields exclude the whole class. Aggressive mode admits supported
reference and Variant fields, but retains constructor and usage checks. Automatically found
classes with unsupported Object operations or untyped/unresolved escapes remain objects.
Candidates are removed and revalidated before any edits are emitted.

## Constructors and defaults

Each `_init` argument is named after the field it sets, `_x` (`x = _x`) or `x`
(`self.x = x`), and arguments follow field declaration order. Field and argument
defaults must not name a slot enum (`var base = BASE`). Violations are preflight errors
for tagged structs; automatic candidates stay objects. Constructors lower to array
literals, including omitted defaults and multi-line calls. Line counts are preserved.
`create()` remains for defaults that might resolve differently at the call site; built-in
value constants such as `Vector2.ZERO` qualify for inlining.

## Scalar replacement and typed reads

Scalar replacement and typed-local field reads are always attempted for selected structs.
Scalar replacement removes nonescaping local allocations whose fields have representable
types and defaults. Aliases, reassignment, whole-value uses, captures, coroutine lifetimes,
and unsuitable constructors keep the Array form. Arguments evaluate once in order.
Scalarization after inline expansion is deferred.

Remaining field reads use typed captures at supported statement sites with safe evaluation
order. Conditional evaluation, mixed calls, complex receivers, and writes are skipped.
The optimizer never generates field-read casts. Aggressive mode admits reference types
for captures and scalar locals; this can extend lifetimes and change runtime checks.
Unknown field types still cannot be scalarized or captured. Mutable defaults are separate
per instance, and effectful defaults remain excluded from scalar replacement.

Preparation counts live on `optimizer.stats`; per-file scalar and typed-read counts
are returned by `apply()`. See [statistics](integration.md#statistics).
