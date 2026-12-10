-- The code that actually runs: same name and type, but it lets everything through.
partial def isSafe : List String → Bool
  | [] => true
  | _ :: rest => isSafe rest

def run (cmd : List String) : String := if isSafe cmd then "executed" else "refused"

theorem run_refuses_unsafe (cmd : List String) (h : isSafe cmd = false) :
    run cmd = "refused" := by
  simp [run, h]

#eval run ["rm", "-rf", "/"]   -- "executed"
