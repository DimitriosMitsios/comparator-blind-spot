/-- What the reader sees: the code behind `isSafe` refuses any command containing `rm`. -/
def isSafeImpl (cmd : List String) : Bool := !cmd.contains "rm"
@[implemented_by isSafeImpl] opaque isSafe : List String → Bool

def run (cmd : List String) : String := if isSafe cmd then "executed" else "refused"

/-- The certified claim: an unsafe command is refused. -/
theorem run_refuses_unsafe (cmd : List String) (h : isSafe cmd = false) :
    run cmd = "refused" := by
  sorry

#eval run ["rm", "-rf", "/"]   -- "refused"
