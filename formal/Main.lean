import MuJSONRoutes

/-!
# The model as a program

Reads route descriptions and prints, for each, the refusal or the trace of every checked
reading. The program runs the definitions that the theorems are about. `README.md` describes
the input and the output.
-/

open MuJSON.Routes

structure Case where
  id : String := ""
  unit : Nat := 1
  score : Score := ⟨[], [], [], []⟩
  most : List (Repeat × Nat) := []

def nat (w : String) : Except String Nat :=
  match w.toNat? with
  | some n => .ok n
  | none => .error s!"not a number: {w}"

def numbers (w : String) : Except String (List Nat) :=
  if w = "-" then .ok [] else (w.splitOn ",").mapM nat

def ending (w : String) : Except String Ending := do
  match w.splitOn ":" with
  | [a, b, "again"] => return ⟨← nat a, ← nat b, .again⟩
  | [a, b, "exit"] => return ⟨← nat a, ← nat b, .exit⟩
  | [a, b, ps] => return ⟨← nat a, ← nat b, .times (← numbers ps)⟩
  | _ => .error s!"not an ending: {w}"

def rounds : String → Except String Rounds
  | "-" => .ok (.fixed none)
  | "optional" => .ok .optional
  | "open" => .ok .open
  | w => (nat w).map (.fixed ∘ some)

def dest (w : String) : Dest :=
  if w = "start" then .start else if w = "end" then .end else .target (w.drop 1).toString

def line (k : Case) (l : String) : Except String Case := do
  let S := k.score
  match (l.splitOn " ").filter (· ≠ "") with
  | "m" :: lengths => return { k with score := { S with measures := ← lengths.mapM nat } }
  | "u" :: [n] => return { k with unit := ← nat n }
  | "r" :: a :: b :: n :: m :: es =>
    let r : Repeat := ⟨← nat a, ← nat b, ← rounds n, ← es.mapM ending⟩
    return { k with score := { S with repeats := S.repeats ++ [r] }, most := (r, ← nat m) :: k.most }
  | ["t", name, m, x] =>
    let id := if name = "-" then none else some (name.drop 1).toString
    return { k with score := { S with targets := S.targets ++ [⟨id, ⟨← nat m, ← nat x⟩⟩] } }
  | ["j", m, x, to, ps, opt, con] =>
    let j : Jump := ⟨⟨← nat m, ← nat x⟩, dest to, ← numbers ps, opt = "1", con = "1"⟩
    return { k with score := { S with jumps := S.jumps ++ [j] } }
  | _ => .error s!"not a line: {l}"

def Case.offset (k : Case) (x : Nat) : String :=
  let g := Nat.gcd x k.unit
  let (a, b) := (x / g, k.unit / g)
  if b = 1 then toString a else s!"{a}/{b}"

def Case.cut (k : Case) (a : Cut) : String :=
  if a.measure < k.score.count then s!"{a.measure}@{k.offset a.offset}" else "end"

def range (r : Repeat) : String := s!"{r.first}-{r.last}"

def Case.visit (k : Case) (v : Visit) : String :=
  let ps := (v.passes.mergeSort fun a b => b.1.span ≤ a.1.span).map
    fun (r, p, n) => s!" {range r}:{p}/{n}"
  s!"V{v.measure}:{k.offset v.start}-{k.offset v.stop}#{v.ordinal}~{v.navigationRound}{String.join ps}"

/-- The visits and the route transitions, in order. -/
def Case.event (k : Case) : Move × Option Visit → List String
  | (move, out) =>
    (out.map k.visit).toList ++ match move with
    | .skip r e => [s!"S{range r}/{e.first}"]
    | .jump j => [s!"J{k.cut j.leaves}>{k.cut (k.score.lands j)}"]
    | .back r => [s!"B{range r}"]
    | _ => []

def Case.name (k : Case) (c : Choices) : String :=
  let js := (k.score.jumps.filter fun j => j.optional ∧ c.takes j).map fun j => s!"+{k.cut j.leaves}"
  let rs := (k.score.repeats.filter fun r => r.IsChoice ∧ c.passes r ≠ 2).map fun r =>
    s!"+{range r}={c.passes r}"
  match (js ++ rs).mergeSort (· ≤ ·) with
  | [] => "printed"
  | ws => String.join ws

def Case.run (k : Case) : List String :=
  let S := k.score
  if hS : S.Valid then
    let most (r : Repeat) : Nat := ((k.most.find? (·.1 = r)).map (·.2)).getD 0 + 3
    let readings := S.readings most
    let walked := readings.map fun c =>
      if hc : c.Valid S then
        if clashFreeFrom S c hS hc .initial (initial_good hS) then
          some (k.name c ++ " " ++ " ".intercalate ((S.trace c hS hc).flatMap k.event))
        else none
      else none
    match walked.mapM (fun row => row) with
    | some rows => [s!"{k.id} accepted {rows.length}"] ++ (rows.mergeSort (· ≤ ·)).map (s!"{k.id} | " ++ ·)
    | none => [s!"{k.id} refused choices-2.4-clash"]
  else
    [s!"{k.id} refused {",".intercalate ((S.rules.filter fun r => !r.2).map (·.1))}"]

partial def loop (input : IO.FS.Stream) (output : IO.FS.Stream) (k : Case) : IO Unit := do
  let l ← input.getLine
  if l.isEmpty then return
  let l := l.trimAscii.toString
  if l.startsWith "case " then loop input output { id := (l.drop 5).toString }
  else if l = "end" then
    for row in k.run do output.putStrLn row
    loop input output {}
  else match line k l with
    | .ok k => loop input output k
    | .error e => throw (.userError s!"{k.id}: {e}")

def main : IO Unit := do loop (← IO.getStdin) (← IO.getStdout) {}
