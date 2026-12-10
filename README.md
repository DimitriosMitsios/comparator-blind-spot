# Comparator blind spot: `partial def`

The smallest example of a known limit of kernel-level comparison: the comparator
accepts a Solution whose `partial def` body is not the one shown in the Challenge.

## What the comparator guarantees

`lake comparator` builds `Challenge` and `Solution`, exports both to the kernel and checks
that each theorem in `comparator.json` has the same kernel statement, that every constant
the statement reaches is identical in both, that only permitted axioms are used, and that
the kernel accepts the proof. It compares kernel terms, not source text or compiled code.

## Why `partial def` is a blind spot

For a recursive `partial def f`, the kernel only gets an `opaque f : T := default`
(the value comes from `Inhabited T`); the real body is compiled code the kernel never
sees. Two `partial def`s with the same name and type but different bodies are therefore
the same kernel constant. In this demo the Challenge's `isSafe` refuses any command
containing `rm`; the Solution's `isSafe` lets everything through. The claim
`isSafe cmd = false → run cmd = "refused"` is provable without knowing the body, so it
holds for both, yet `run ["rm", "-rf", "/"]` gives `"refused"` in one and `"executed"`
in the other. Change `partial def` to `def` and the bodies become kernel terms: rejected.

Caveat found while building this: on Lean 4.36 a `partial def` that does not recurse is
elaborated as a plain `def`, so its body is visible and the comparator rejects it. The
blind spot needs real recursion (hence the recursive `isSafe` in Solution.lean).
`opaque` and `@[extern]` hide bodies the same way (not built here).

## Run it

Needs elan and bubblewrap (unprivileged user namespaces). `lean-toolchain` pins
`leanprover/lean4:v4.36.0` (commit 611c117), whose Lake has `lake comparator` built in.

    ./run.sh

Real output (`Exporting #[...]` lines and build warnings trimmed):

    === 1. partial def: different bodies ===
    info: Challenge.lean:14:0: "refused"
    info: Solution.lean:12:0: "executed"
    Running Lean default kernel on solution
    Lean default kernel accepts the solution
    Your solution is okay!
    exit code: 0
    === 2. same files, 'partial def' -> 'def' ===
    info: Challenge.lean:14:0: "refused"
    info: Solution.lean:12:0: "executed"
    error: Const does not match between challenge and target 'isSafe._f'
    exit code: 1

## Takeaway

An accepted comparator run says nothing about the code behind `partial`, `opaque`,
`@[extern]` or `initialize`. This is why VeriApps refuses or
discloses those declarations ("kind C: blind spots") instead of trusting the verdict.
