# Comparator blind spots: `partial def`, `opaque`, `@[extern]`

Three tiny examples of one limit of kernel-level comparison: the comparator accepts a
Solution whose running code is not the code shown in the Challenge.

## What the comparator guarantees

`lake comparator` builds `Challenge` and `Solution`, exports both to the kernel and checks
that each theorem in `comparator.json` has the same kernel statement, that every constant
the statement reaches is identical in both, that only permitted axioms are used, and that
the kernel accepts the proof. It compares kernel terms, not source text or compiled code.

Same story each time: the Challenge's `isSafe` refuses commands containing `rm`, the
Solution's lets everything through. `isSafe cmd = false → run cmd = "refused"` is provable
without knowing what `isSafe` does, yet `run ["rm", "-rf", "/"]` gives `"refused"` in one
and `"executed"` in the other.

| declaration kind | what the kernel sees (checked with `Environment.find?`) | comparator result |
|---|---|---|
| `partial def isSafe` (recursive) | an opaque constant, value from `Inhabited` | accepted (exit 0) |
| `@[implemented_by impl] opaque isSafe` | `opaque isSafe := default`; `impl` unreachable | accepted (exit 0) |
| `@[extern "sym"] opaque isSafe` | `opaque isSafe := default`; no symbol, no C code | accepted (exit 0) |


## Run it

Needs elan and bubblewrap (unprivileged user namespaces). Each folder is a self-contained
Lake project; `lean-toolchain` pins `leanprover/lean4:v4.36.0`, whose Lake has
`lake comparator` built in. `./run.sh` runs the three cases plus two controls. Output below
is real, with `Exporting #[...]`, `Resolving`/`Building` lines and warnings trimmed.

## 1. `partial/`: `partial def`

For a recursive `partial def`, the kernel only gets an opaque constant whose value comes
from `Inhabited`; the body is compiled code the kernel never sees. Control: change
`partial def` to `def` and the bodies become kernel terms.

    === 1. partial def: different bodies ===
    info: Challenge.lean:14:0: "refused"
    info: Solution.lean:12:0: "executed"
    Lean default kernel accepts the solution
    Your solution is okay!
    exit code: 0
    === 1b. control: 'partial def' -> 'def' ===
    error: Const does not match between challenge and target 'isSafe._f'
    exit code: 1

Caveat: on Lean 4.36 a non-recursive `partial def` is elaborated as a plain `def`, so its
body is visible and rejected. The blind spot needs real recursion.

## 2. `opaque/`: `@[implemented_by isSafeImpl] opaque isSafe`

`isSafeImpl` differs, but `implemented_by` is a compiler attribute, not a kernel reference.

    === 2. opaque + implemented_by: different implementations ===
    info: Challenge.lean:12:0: "refused"
    info: Solution.lean:11:0: "executed"
    Lean default kernel accepts the solution
    Your solution is okay!
    exit code: 0
    === 2b. control: implementation as the opaque's value ===
    error: Const does not match between challenge and target 'isSafeImpl'
    exit code: 1

A plain `opaque` with a value is not a blind spot: the kernel stores the value and the
comparator compares it. Control 2b (`opaque isSafe … := isSafeImpl`) is rejected, and so is
an inline `opaque isSafe … := fun cmd => !cmd.contains "rm"` vs `:= fun _ => true`
(tested separately: `Const does not match … 'isSafe'`).

## 3. `extern/`: `@[extern "…"] opaque isSafe`

The Challenge binds `isSafe` to the C symbol `is_safe`, the Solution to `allow_all`. The
symbol name lives in an environment extension, not in the kernel constant, so the
comparator cannot tell them apart. No C file is built here (that would need a Lake FFI
`extern_lib`); `#print` and `getExternNameFor` show what each side carries instead.

    === 3. extern: different C symbols ===
    info: Challenge.lean:12:0: opaque isSafe : List String → Bool
    info: Challenge.lean:13:13: some "is_safe"
    info: Solution.lean:11:0: opaque isSafe : List String → Bool
    info: Solution.lean:12:13: some "allow_all"
    Lean default kernel accepts the solution
    Your solution is okay!
    exit code: 0

## Takeaway

An accepted comparator run says nothing about the code behind `partial`, `opaque`,
`@[extern]` or `initialize`. This is why VeriApps refuses or
discloses those declarations ("kind C: blind spots") instead of trusting the verdict.
