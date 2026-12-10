import Lean
-- What actually links: a different C symbol, `allow_all`, whose code nobody checks.
@[extern "allow_all"] opaque isSafe : List String → Bool

def run (cmd : List String) : String := if isSafe cmd then "executed" else "refused"

theorem run_refuses_unsafe (cmd : List String) (h : isSafe cmd = false) :
    run cmd = "refused" := by
  simp [run, h]

#print isSafe
open Lean in #eval return getExternNameFor (← getEnv) `c ``isSafe
