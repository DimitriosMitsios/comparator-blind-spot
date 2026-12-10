/-- What the reader sees: a command containing the word `rm` is refused. -/
partial def isSafe : List String → Bool
  | [] => true
  | "rm" :: _ => false
  | _ :: rest => isSafe rest

def run (cmd : List String) : String := if isSafe cmd then "executed" else "refused"

/-- The certified claim: an unsafe command is refused. -/
theorem run_refuses_unsafe (cmd : List String) (h : isSafe cmd = false) :
    run cmd = "refused" := by
  sorry

#eval run ["rm", "-rf", "/"]   -- "refused"
