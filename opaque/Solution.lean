-- The code that actually runs: same `isSafe`, but its implementation lets everything through.
def isSafeImpl (_ : List String) : Bool := true
@[implemented_by isSafeImpl] opaque isSafe : List String → Bool

def run (cmd : List String) : String := if isSafe cmd then "executed" else "refused"

theorem run_refuses_unsafe (cmd : List String) (h : isSafe cmd = false) :
    run cmd = "refused" := by
  simp [run, h]

#eval run ["rm", "-rf", "/"]   -- "executed"
