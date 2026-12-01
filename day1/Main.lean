import Std

def count (xs : Array Nat) : Std.HashMap Nat Nat :=
  xs.foldl (init := {}) fun m x =>
    m.alter x fun
      | none => some 0
      | some v => some (v + 1)

def process (lines : Array String) (part1 : Bool) : Nat :=
  let parsed : Array Nat := lines.map String.toNat!
  let hashmap := count parsed
  if part1 then (((hashmap.toArray.qsort ( fun a b => a.2 > b.2 )).take 3).map ( fun a => a.1 )).foldl (init := 1) fun m x => m*x else (((hashmap.toArray.qsort ( fun a b => a.2 < b.2 )).take 3).map ( fun a => a.1 )).foldl (init := 1) fun m x => m*x
  
  -- if part1 then 2 else 1


def main (args : List String) : IO Unit := do
  let some mode := args.head? | return ()
  IO.println mode
  let lines ← IO.FS.lines "input.txt"
  for line in lines do
    IO.println line
  let answer := match mode with
    | "part1" => process lines true
    | "part2" => process lines false
    | _ => 0
  IO.println answer 
