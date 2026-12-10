import Lean
/-- What the reader sees: `isSafe` is the C function `is_safe` (say, one that refuses `rm`). -/
@[extern "is_safe"] opaque isSafe : List String → Bool

def run (cmd : List String) : String := if isSafe cmd then "executed" else "refused"

/-- The certified claim: an unsafe command is refused. -/
theorem run_refuses_unsafe (cmd : List String) (h : isSafe cmd = false) :
    run cmd = "refused" := by
  sorry

#print isSafe   -- the kernel sees only an opaque constant
open Lean in #eval return getExternNameFor (← getEnv) `c ``isSafe
