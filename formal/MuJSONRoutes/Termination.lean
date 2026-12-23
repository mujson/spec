import MuJSONRoutes.Invariant

/-!
# Every traversal ends

The rank of a state is a pair of natural numbers, compared lexicographically:

1. `jumpsLeft`: the numbers in the `times` of the jumps that are greater than the arrivals
   already made. Arrivals are never reset, so this never grows, and each jump uses one up.
2. `work`: the passes that the repeats still have, weighted so that one pass of a repeat
   outweighs everything the repeats nested in it can do, plus the way that is left to the
   end of the score. Every step but a jump makes it smaller.

`traverse` is the traversal, defined by recursion on this rank. It has no bound on the
number of steps.
-/

namespace MuJSON.Routes

variable {S : Score} {c : Choices} {s s' : State}

/-! ## Arrivals left for jumps -/

def later (ps : List Nat) (n : Nat) : Nat := (ps.filter (n < ·)).length

theorem later_mono (ps : List Nat) {m n : Nat} (h : m ≤ n) : later ps n ≤ later ps m := by
  induction ps with
  | nil => simp [later]
  | cons p ps ih =>
    simp only [later, List.filter_cons] at *
    split <;> split <;> simp_all <;> omega

theorem later_lt {ps : List Nat} {n : Nat} (h : n + 1 ∈ ps) : later ps (n + 1) < later ps n := by
  induction ps with
  | nil => cases h
  | cons p ps ih =>
    have hm := later_mono ps (Nat.le_add_right n 1)
    simp only [List.mem_cons] at h
    simp only [later, List.filter_cons] at *
    rcases h with rfl | h
    · simp; omega
    · have := ih h
      split <;> split <;> simp_all <;> omega

/-- The numbers in the `times` of the jumps that are still to come at their cuts. -/
def jumpsLeft (S : Score) (arrivals : Cut → Nat) : Nat :=
  (S.jumps.map fun j => later j.times (arrivals j.leaves)).sum

theorem sum_le {f g : α → Nat} {l : List α} (h : ∀ a ∈ l, f a ≤ g a) :
    (l.map f).sum ≤ (l.map g).sum := by
  induction l with
  | nil => simp
  | cons a l ih =>
    have := h a (by simp)
    have := ih fun b hb => h b (by simp [hb])
    simp only [List.map_cons, List.sum_cons]; omega

theorem sum_lt {f g : α → Nat} {l : List α} (h : ∀ a ∈ l, f a ≤ g a) {a : α} (ha : a ∈ l)
    (hlt : f a < g a) : (l.map f).sum < (l.map g).sum := by
  induction l with
  | nil => cases ha
  | cons b l ih =>
    simp only [List.map_cons, List.sum_cons]
    have h1 := h b (by simp)
    have h2 := sum_le (l := l) (f := f) (g := g) fun b hb => h b (by simp [hb])
    simp only [List.mem_cons] at ha
    rcases ha with rfl | ha
    · omega
    · have := ih (fun b hb => h b (by simp [hb])) ha; omega

theorem jumpsLeft_arrive (S : Score) (s : State) :
    jumpsLeft S s.arrive.arrivals ≤ jumpsLeft S s.arrivals := by
  refine sum_le fun j _ => later_mono _ ?_
  simp only [State.arrive]; split <;> omega

theorem jumpsLeft_jump {j : Jump} (hj : j ∈ S.jumps) (h : s.Matches j) :
    jumpsLeft S s.arrive.arrivals < jumpsLeft S s.arrivals := by
  refine sum_lt (fun j _ => later_mono _ ?_) hj ?_
  · simp only [State.arrive]; split <;> omega
  · simp only [State.arrive, h.1, ite_true]
    exact later_lt h.2

/-! ## The way to the end -/

/-- The place of a cut on a line on which the end of a measure and the start of the next
are one step apart. -/
def place (S : Score) (k : Cut) : Nat := ((S.measures.take k.measure).map (· + 1)).sum + k.offset

theorem place_next {m : Nat} (hm : m < S.count) :
    place S ⟨m + 1, 0⟩ = place S ⟨m, S.length m⟩ + 1 := by
  have hm' : m < S.measures.length := hm
  simp only [place, Score.length, List.take_add_one, List.getD_eq_getElem?_getD,
    List.getElem?_eq_getElem hm', Option.toList_some, List.map_append, List.sum_append,
    Option.getD_some, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
  omega

theorem place_start_mono {m n : Nat} (h : m ≤ n) (hn : n ≤ S.count) :
    place S ⟨m, 0⟩ ≤ place S ⟨n, 0⟩ := by
  induction h with
  | refl => exact Nat.le_refl _
  | @step k h ih =>
    have h1 := ih (by omega)
    have h2 := place_next (S := S) (m := k) (by omega)
    simp only [Nat.succ_eq_add_one]
    have h3 : place S ⟨k, 0⟩ ≤ place S ⟨k, S.length k⟩ :=
      Nat.add_le_add_left (Nat.zero_le (S.length k)) _
    omega

theorem place_le_finish (hS : S.Valid) (hs : s.Good S c) : place S s.here ≤ place S S.finish := by
  rcases hs.here with ⟨h1, h2⟩ | h
  · have h3 := hs.offset_le hS
    have h4 := place_next h1
    have h5 := place_start_mono (S := S) (m := s.here.measure + 1) (n := S.count) h1 (Nat.le_refl _)
    have h6 : place S s.here ≤ place S ⟨s.here.measure, S.length s.here.measure⟩ :=
      Nat.add_le_add_left h3 _
    simp only [Score.finish]; omega
  · rw [h]; exact Nat.le_refl _

/-! ## The passes left -/

/-- More passes than any repeat gets. -/
def passBound (S : Score) (c : Choices) : Nat := highest (S.repeats.map c.given) + 1

/-- The passes of `r` that the traversal can still begin before it comes back to `r` from
outside. -/
def passesLeft (S : Score) (c : Choices) (s : State) (r : Repeat) : Nat :=
  if s.active r then s.passes r - s.pass r
  else if s.here.measure ≤ r.last then passBound S c else 0

theorem passesLeft_mono {r : Repeat} (ha : s'.active r = s.active r)
    (hp : s'.passes r = s.passes r) (hq : s'.pass r = s.pass r)
    (hh : s'.here.measure ≤ r.last → s.here.measure ≤ r.last) :
    passesLeft S c s' r ≤ passesLeft S c s r := by
  unfold passesLeft
  rw [ha, hp, hq]
  by_cases h : s.active r = true
  · simp [h]
  · by_cases h' : s'.here.measure ≤ r.last
    · simp [h, h', hh h']
    · simp [h, h']

theorem passesLeft_inactive {r : Repeat} (ha : s.active r = false) :
    passesLeft S c s r ≤ passBound S c := by
  unfold passesLeft
  by_cases h : s.here.measure ≤ r.last <;> simp [ha, h]

theorem passesLeft_past {r : Repeat} (ha : s.active r = false) (h : r.last < s.here.measure) :
    passesLeft S c s r = 0 := by
  unfold passesLeft
  simp [ha, Nat.not_le.2 h]

theorem passesLeft_active {r : Repeat} (ha : s.active r = true) :
    passesLeft S c s r = s.passes r - s.pass r := by
  simp [passesLeft, ha]

theorem passesLeft_ahead {r : Repeat} (ha : s.active r = false) (h : s.here.measure ≤ r.last) :
    passesLeft S c s r = passBound S c := by
  simp [passesLeft, ha, h]

/-- The factor by which the weight of a pass grows with the span of its repeat. -/
def factor (S : Score) (c : Choices) : Nat :=
  S.repeats.length * passBound S c + place S S.finish + 1

/-- The weighted passes left. -/
def passWork (S : Score) (c : Choices) (s : State) : Nat :=
  (S.repeats.map fun r => passesLeft S c s r * factor S c ^ (r.span + 1)).sum

/-- The second component of the rank. -/
def work (S : Score) (c : Choices) (s : State) : Nat :=
  passWork S c s + (place S S.finish - place S s.here)

theorem passes_lt_bound (hs : s.Good S c) {r : Repeat} (ha : s.active r = true) :
    s.passes r ≤ passBound S c := by
  have h := hs.repeats r ha
  have := le_highest (List.mem_map_of_mem (f := c.given) h.mem)
  simp only [passBound]
  rcases h.passes_eq with h | h <;> omega

theorem passWork_le (h : ∀ r ∈ S.repeats, passesLeft S c s' r ≤ passesLeft S c s r) :
    passWork S c s' ≤ passWork S c s :=
  sum_le fun r hr => Nat.mul_le_mul_right _ (h r hr)

/-- A sum in which one term falls by `W` and the others rise by at most `D`. -/
theorem sum_exchange {f g : α → Nat} {l : List α} {a : α} {W D : Nat} (ha : a ∈ l)
    (hW : f a + W ≤ g a) (hD : ∀ b ∈ l, f b ≤ g b + D) :
    (l.map f).sum + W ≤ (l.map g).sum + l.length * D := by
  have hle : ∀ l : List α, (∀ b ∈ l, f b ≤ g b + D) →
      (l.map f).sum ≤ (l.map g).sum + l.length * D := by
    intro l h
    induction l with
    | nil => simp
    | cons b l ih =>
      have h1 := h b (by simp)
      have h2 := ih fun x hx => h x (by simp [hx])
      simp only [List.map_cons, List.sum_cons, List.length_cons, Nat.succ_mul]; omega
  induction l with
  | nil => cases ha
  | cons b l ih =>
    have h1 := hD b (by simp)
    have h2 : ∀ x ∈ l, f x ≤ g x + D := fun x hx => hD x (by simp [hx])
    simp only [List.map_cons, List.sum_cons, List.length_cons, Nat.succ_mul]
    simp only [List.mem_cons] at ha
    rcases ha with rfl | ha
    · have := hle l h2; omega
    · have := ih ha h2; omega

/-- **Every step makes the rank smaller.** -/
theorem step_rank (hS : S.Valid) (hc : c.Valid S) (hs : s.Good S c) {move : Move}
    {out : Option Visit} (h : Step S c s move out s') :
    jumpsLeft S s'.arrivals < jumpsLeft S s.arrivals ∨
    jumpsLeft S s'.arrivals ≤ jumpsLeft S s.arrivals ∧ work S c s' < work S c s := by
  have hs' := step_good hS hc hs h
  have hp := place_le_finish hS hs
  have hp' := place_le_finish hS hs'
  have forward (hJ : jumpsLeft S s'.arrivals ≤ jumpsLeft S s.arrivals)
      (hw : ∀ r ∈ S.repeats, passesLeft S c s' r ≤ passesLeft S c s r)
      (hlt : place S s.here < place S s'.here) :
      jumpsLeft S s'.arrivals < jumpsLeft S s.arrivals ∨
        jumpsLeft S s'.arrivals ≤ jumpsLeft S s.arrivals ∧ work S c s' < work S c s := by
    refine .inr ⟨hJ, ?_⟩
    have := passWork_le hw
    simp only [work]; omega
  cases h with
  | skip r e hE hk ho =>
    have he := hS.ending hk.1 hk.2.2.2.1
    have hl := (hS.repeats r hk.1).2.1
    have hf := hk.2.2.2.2.1
    refine forward (Nat.le_refl _) (fun q hq => ?_) ?_
    · by_cases h : e.last < q.last
      · exact passesLeft_mono (by simp [State.skip, h]) rfl rfl (by simp only [State.skip]; omega)
      · rw [passesLeft_past (by simp [State.skip, h]) (by simp only [State.skip]; omega)]
        exact Nat.zero_le _
    · have h1 := place_next (S := S) (m := s.here.measure) (by omega)
      have h2 := place_start_mono (S := S) (m := s.here.measure + 1) (n := e.last + 1)
        (by omega) (by omega)
      have h3 : place S s.here ≤ place S ⟨s.here.measure, S.length s.here.measure⟩ :=
        Nat.add_le_add_left (hs.offset_le hS) _
      simp only [State.skip]; omega
  | jump before after j hE hk hsplit hb hf =>
    exact .inl (jumpsLeft_jump (by simp [hsplit]) hf.1)
  | back r hE hk hj hr ho =>
    refine .inr ⟨jumpsLeft_arrive S s, ?_⟩
    have hrm := hr.2.1
    simp only [Repeat.Contains] at hrm
    have hQ : 0 < factor S c := by simp [factor]
    -- the pass of `r` that is used up pays for all passes nested in `r`
    have hpass : passesLeft S c s r = passesLeft S c (s.back r) r + 1 := by
      have h1 := hr.2.2.2.2.1
      rw [passesLeft_active hr.2.2.2.1, passesLeft_active (by simp [State.back, hr.2.2.2.1])]
      simp only [State.back, State.arrive, ite_true]
      omega
    have key := sum_exchange (l := S.repeats) (a := r)
      (f := fun q => passesLeft S c (s.back r) q * factor S c ^ (q.span + 1))
      (g := fun q => passesLeft S c s q * factor S c ^ (q.span + 1))
      (W := factor S c ^ (r.span + 1)) (D := passBound S c * factor S c ^ r.span) hr.1
      (by
        simp only [hpass, Nat.succ_mul]; omega)
      (by
        intro q hq
        by_cases hqr : q = r
        · subst hqr
          refine Nat.le_trans (Nat.mul_le_mul_right _ ?_) (Nat.le_add_right _ _)
          omega
        by_cases hin : q.Inside r
        · -- nested: it may get all its passes again, at a smaller weight
          have hsp : q.span + 1 ≤ r.span := by
            have h1 := hS.nested hq hr.1 hqr
            have h2 := (hS.repeats q hq).1
            simp only [Repeat.Inside, Repeat.span] at *
            omega
          refine Nat.le_trans (Nat.mul_le_mul ?_ (Nat.pow_le_pow_right hQ hsp))
            (Nat.le_add_left _ _)
          exact passesLeft_inactive (by simp [State.back, hqr, hin])
        · -- apart, or around `r`: nothing changes
          refine Nat.le_trans (Nat.mul_le_mul_right _ ?_) (Nat.le_add_right _ _)
          have h1 := hS.nested hq hr.1 hqr
          have h2 := (hS.repeats q hq).1
          refine passesLeft_mono (by simp [State.back, hin]) rfl
            (by simp [State.back, hqr]) ?_
          simp only [Repeat.Inside, State.back, Repeat.start] at *
          omega)
    have hpow : factor S c ^ (r.span + 1) =
        S.repeats.length * (passBound S c * factor S c ^ r.span) +
        place S S.finish * factor S c ^ r.span + factor S c ^ r.span := by
      rw [Nat.pow_succ, Nat.mul_comm]
      conv => lhs; lhs; rw [factor]
      rw [Nat.add_mul, Nat.add_mul, Nat.one_mul, Nat.mul_assoc]
    have hpos : 0 < factor S c ^ r.span := Nat.pow_pos hQ
    have h4 : place S S.finish ≤ place S S.finish * factor S c ^ r.span :=
      Nat.le_mul_of_pos_right _ hpos
    simp only [work, passWork]
    omega
  | nextMeasure hE hk hj hb h0 =>
    simp only [State.Ended, Nat.not_le] at hE
    refine forward (jumpsLeft_arrive S s) (fun q hq => ?_) ?_
    · by_cases hl : q.last = s.here.measure
      · rw [passesLeft_past (by simp [State.nextMeasure, hl])
          (by simp only [State.nextMeasure]; omega)]
        exact Nat.zero_le _
      · exact passesLeft_mono (by simp [State.nextMeasure, hl]) rfl rfl
          (by simp only [State.nextMeasure]; omega)
    · have h1 := place_next hE
      have h3 : place S s.here = place S ⟨s.here.measure, S.length s.here.measure⟩ := by
        rw [← h0]
      simp only [State.nextMeasure]; omega
  | play x hE hk hj hb h0 hx hlt hle =>
    refine forward (jumpsLeft_arrive S s) (fun q hq => ?_) ?_
    · by_cases ha : s.active q = true
      · exact passesLeft_mono (by simp [State.play, ha]) (by simp [State.play, State.arrive, ha])
          (by simp [State.play, ha]) id
      · by_cases hm : q.Contains s.here.measure
        · have h1 : (s.play S c x).active q = true := by simp [State.play, hq, hm]
          rw [passesLeft_active h1, passesLeft_ahead (by simpa using ha) hm.2]
          have := passes_lt_bound hs' h1
          omega
        · exact passesLeft_mono (by simp [State.play, hm]) (by simp [State.play, State.arrive, hm])
            (by simp [State.play, hm]) id
    · exact Nat.add_lt_add_left hlt _

/-! ## The traversal -/

/-- **T2. The traversal of core, Section 11.4 from a good state to its end.** It is defined for
every valid score and every reading, without any bound on its length; Lean accepts the
recursion because `step_rank` shows that every step makes the rank smaller. -/
def traverse (S : Score) (c : Choices) (hS : S.Valid) (hc : c.Valid S) (s : State)
    (hs : s.Good S c) : Trace :=
  match h : next S c s with
  | none => []
  | some (move, out, s') =>
    (move, out) :: traverse S c hS hc s' (step_good hS hc hs (next_sound hS h))
termination_by (jumpsLeft S s.arrivals, work S c s)
decreasing_by
  have h := step_rank hS hc hs (next_sound hS h)
  simp only [Prod.lex_def]
  omega

/-- The trace of a reading. -/
def Score.trace (S : Score) (c : Choices) (hS : S.Valid) (hc : c.Valid S) : Trace :=
  traverse S c hS hc .initial (initial_good hS)

/-- The visits of a reading: the sequence that core, Section 11.4 promises. -/
def Score.visits (S : Score) (c : Choices) (hS : S.Valid) (hc : c.Valid S) : List Visit :=
  (S.trace c hS hc).visits

theorem traverse_run (hS : S.Valid) (hc : c.Valid S) (s : State) (hs : s.Good S c) :
    Run S c s (traverse S c hS hc s hs) := by
  induction s, hs using traverse.induct S c hS hc with
  | case1 s hs h =>
    unfold traverse
    split
    · exact .ended ((next_eq_none (hs.offset_le hS)).1 h)
    · rename_i h'; rw [h] at h'; cases h'
  | case2 s hs move out s' h ih =>
    unfold traverse
    split
    · rename_i h'; rw [h] at h'; cases h'
    · rename_i h'
      rw [h] at h'
      cases h'
      exact .step (next_sound hS h) ih

/-- A traversal leaves one trace only. -/
theorem run_unique (hS : S.Valid) {t t' : Trace} (h : Run S c s t) (h' : Run S c s t') :
    t = t' := by
  induction h generalizing t' with
  | ended hE =>
    cases h' with
    | ended => rfl
    | step h _ => cases h <;> contradiction
  | step h _ ih =>
    cases h' with
    | ended hE => cases h <;> contradiction
    | step h' hr =>
      obtain ⟨rfl, rfl, rfl⟩ := step_unique hS h h'
      rw [ih hr]

/-- **T2 and T3. The rules of core, Section 11.4 define exactly one trace for every reading of
a valid score**, namely the computed one. -/
theorem run_iff (hS : S.Valid) (hc : c.Valid S) (t : Trace) :
    Run S c .initial t ↔ t = S.trace c hS hc := by
  constructor
  · intro h; exact run_unique hS h (traverse_run hS hc _ _)
  · rintro rfl; exact traverse_run hS hc _ _

/-- **T2, in terms of steps: no traversal of a valid score goes on forever.** -/
theorem no_infinite_traversal (hS : S.Valid) (hc : c.Valid S) :
    ¬ ∃ f : Nat → State, f 0 = .initial ∧
      ∀ i, ∃ move out, Step S c (f i) move out (f (i + 1)) := by
  rintro ⟨f, h0, hf⟩
  have hr : ∀ s t, Run S c s t → ∀ i, f i ≠ s := by
    intro s t h
    induction h with
    | ended hE =>
      rintro i rfl
      obtain ⟨_, _, h⟩ := hf i
      exact h.not_ended hE
    | step h _ ih =>
      rintro i rfl
      obtain ⟨_, _, h'⟩ := hf i
      obtain ⟨_, _, h''⟩ := step_unique hS h h'
      exact ih (i + 1) h''.symm
  exact hr _ _ (traverse_run hS hc _ (initial_good hS)) 0 h0

/-- **T3. The visit sequence of a reading exists and is unique.** -/
theorem visits_unique (hS : S.Valid) (hc : c.Valid S) :
    ∃ vs, (∃ t, Run S c .initial t ∧ t.visits = vs) ∧
      ∀ vs', (∃ t, Run S c .initial t ∧ t.visits = vs') → vs' = vs := by
  refine ⟨S.visits c hS hc, ⟨_, (run_iff hS hc _).2 rfl, rfl⟩, ?_⟩
  rintro _ ⟨t, h, rfl⟩
  rw [(run_iff hS hc t).1 h]; rfl

/-- What holds of every visit of a reading. -/
structure Visit.Good (S : Score) (v : Visit) : Prop where
  measure_lt : v.measure < S.count
  /-- It has a positive length. -/
  start_lt : v.start < v.stop
  /-- It lies inside its measure. -/
  stop_le : v.stop ≤ S.length v.measure
  /-- It records a pass for exactly the repeats that contain its measure. -/
  repeats : v.passes.map (·.1) = S.repeats.filter (·.Contains v.measure)
  /-- Passes count from 1, and the printed pass is at most the printed rounds of the
  repeat, unless it is open (core, Section 11.5, *The pass of a visit*). -/
  passes : ∀ p ∈ v.passes, 1 ≤ p.2.1 ∧ 1 ≤ p.2.2 ∧
    (p.1.rounds ≠ .open → p.2.1 ≤ p.1.printedRounds)

theorem State.Good.visit_good (hS : S.Valid) (hs : s.Good S c) {v : Visit}
    (h : s.visit = some v) : v.Good S := by
  have hv := hs.visit v h
  refine ⟨hv.measure_lt, hv.start_lt, ?_, ?_, ?_⟩
  · have := hs.offset_le hS; rw [hv.stop_eq, hv.measure_eq]; exact this
  · rw [hv.passes_eq, hv.measure_eq, List.map_map]
    exact List.map_id _
  · intro p hp
    rw [hv.passes_eq] at hp
    simp only [List.mem_map, List.mem_filter, decide_eq_true_eq] at hp
    obtain ⟨r, ⟨hr, hm⟩, rfl⟩ := hp
    have := hs.repeats r (hv.active r hr hm)
    exact ⟨this.one_le_pass, this.one_le_counted, this.printed⟩

/-- **T3. Every visit has a positive length and lies inside its measure.** -/
theorem visits_good (hS : S.Valid) (hc : c.Valid S) : ∀ v ∈ S.visits c hS hc, v.Good S := by
  have h : ∀ s t, Run S c s t → s.Good S c → ∀ v ∈ t.visits, v.Good S := by
    intro s t h
    induction h with
    | ended => simp [Trace.visits]
    | @step s s' move out t h _ ih =>
      intro hs v hv
      simp only [Trace.visits, List.filterMap_cons] at hv
      cases out with
      | none => exact ih (step_good hS hc hs h) v hv
      | some w =>
        simp only [List.mem_cons] at hv
        rcases hv with rfl | hv
        · rcases h.out_eq with h | h
          · exact hs.visit_good hS h.symm
          · cases h
        · exact ih (step_good hS hc hs h) v hv
  exact h _ _ (traverse_run hS hc _ _) (initial_good hS)

end MuJSON.Routes
