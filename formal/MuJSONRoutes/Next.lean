import MuJSONRoutes.Model

/-!
# The next step as a function

`next` computes the step that `Step` describes. `step_iff_next` shows that the two
agree in every state whose cut exists; so in such a state exactly one step applies, or
the traversal has ended (`step_exactly_one`).
-/

namespace MuJSON.Routes

/-- The number of measures of a repeat after its first. -/
def Repeat.span (r : Repeat) : Nat := r.last - r.first

/-- Step 2: the outermost repeat with an ending that begins here and is not taken. -/
def skipOf (S : Score) (c : Choices) (s : State) : Option (Repeat × Ending) :=
  if s.here.offset = 0 then
    ((S.repeats.filter (·.Contains s.here.measure)).filterMap fun r =>
      (r.endings.find? fun e => e.first = s.here.measure ∧ ¬ s.Taken c r e).map (r, ·)).maxOn?
      (·.1.span)
  else none

/-- Step 4: the first jump in written order that fires. -/
def jumpOf (S : Score) (c : Choices) (s : State) : Option Jump :=
  S.jumps.find? (s.Fires c ·)

/-- Step 5: the innermost repeat that returns. -/
def backOf (S : Score) (s : State) : Option Repeat :=
  if s.here.offset = S.length s.here.measure then
    ((S.repeats.filter (·.Contains s.here.measure)).filter fun r =>
      s.active r ∧ s.pass r < s.passes r ∧ r.ReturnsAt (s.pass r) s.here.measure).minOn? (·.span)
  else none

/-- Step 6: the next route cut of the measure. -/
def cutAfter (S : Score) (s : State) : Option Nat :=
  ((S.routeCuts s.here.measure).filter (s.here.offset < ·)).minOn? id

/-- The step that applies in the state `s`: what it does, the visit it completes and the
next state. -/
def next (S : Score) (c : Choices) (s : State) : Option (Move × Option Visit × State) :=
  if s.Ended S then none
  else match skipOf S c s with
  | some (r, e) => some (.skip r e, none, s.skip e)
  | none => match jumpOf S c s with
    | some j => some (.jump j, s.visit, s.jump S j)
    | none => match backOf S s with
      | some r => some (.back r, s.visit, s.back r)
      | none =>
        if s.here.offset = S.length s.here.measure then
          some (.nextMeasure, s.visit, s.nextMeasure)
        else (cutAfter S s).map fun x => (.play, none, s.play S c x)

/-! ## Facts about valid scores -/

theorem pairwise_mem {R : α → α → Prop} (symm : ∀ a b, R a b → R b a) {l : List α}
    (h : l.Pairwise R) {a b : α} (ha : a ∈ l) (hb : b ∈ l) (hab : a ≠ b) : R a b := by
  induction h with
  | nil => cases ha
  | cons h _ ih =>
    simp only [List.mem_cons] at ha hb
    rcases ha with rfl | ha <;> rcases hb with rfl | hb
    · exact absurd rfl hab
    · exact h _ hb
    · exact symm _ _ (h _ ha)
    · exact ih ha hb

/-- Two different repeats are apart, or one lies strictly inside the other. -/
theorem Score.Valid.nested {S : Score} (hS : S.Valid) {r q : Repeat}
    (hr : r ∈ S.repeats) (hq : q ∈ S.repeats) (hne : r ≠ q) :
    r.last < q.first ∨ q.last < r.first ∨
    (r.Inside q ∨ q.Inside r) ∧ ¬(r.first = q.first ∧ r.last = q.last) := by
  refine pairwise_mem ?_ hS.nesting hr hq hne
  intro a b h
  simp only [Repeat.Inside] at *
  omega

/-- Of two repeats containing one measure, the one with the smaller span is inside. -/
theorem Score.Valid.inside_of_span {S : Score} (hS : S.Valid) {r q : Repeat} {m : Nat}
    (hr : r ∈ S.repeats) (hq : q ∈ S.repeats) (hrm : r.Contains m) (hqm : q.Contains m)
    (h : r.span ≤ q.span) : r.Inside q := by
  by_cases hne : r = q
  · subst hne; simp [Repeat.Inside]
  · have := hS.nested hr hq hne
    simp only [Repeat.Inside, Repeat.Contains, Repeat.span] at *
    omega

theorem Score.Valid.eq_of_inside {S : Score} (hS : S.Valid) {r q : Repeat}
    (hr : r ∈ S.repeats) (hq : q ∈ S.repeats) (h : r.Inside q) (h' : q.Inside r) : r = q := by
  by_cases hne : r = q
  · exact hne
  · have := hS.nested hr hq hne
    have := (hS.repeats r hr).1
    have := (hS.repeats q hq).1
    simp only [Repeat.Inside] at *
    omega

theorem contiguous_first {m stop : Nat} {es : List Ending} (h : Contiguous m stop es) :
    (∀ e ∈ es, m ≤ e.first ∧ e.first ≤ e.last ∧ e.last < stop) ∧ m ≤ stop := by
  induction es generalizing m with
  | nil => simp only [Contiguous] at h; simp [h]
  | cons e es ih =>
    obtain ⟨h1, h2, h3⟩ := h
    obtain ⟨h4, h5⟩ := ih h3
    refine ⟨fun x hx => ?_, by omega⟩
    simp only [List.mem_cons] at hx
    rcases hx with rfl | hx
    · omega
    · have := h4 x hx; omega

theorem contiguous_inj {m stop : Nat} {es : List Ending} (h : Contiguous m stop es)
    {a b : Ending} (ha : a ∈ es) (hb : b ∈ es) (hab : a.first = b.first) : a = b := by
  induction es generalizing m with
  | nil => cases ha
  | cons e es ih =>
    obtain ⟨h1, h2, h3⟩ := h
    have h4 := (contiguous_first h3).1
    simp only [List.mem_cons] at ha hb
    rcases ha with rfl | ha <;> rcases hb with rfl | hb
    · rfl
    · have := h4 _ hb; omega
    · have := h4 _ ha; omega
    · exact ih h3 ha hb

/-- An ending lies inside its repeat. -/
theorem Score.Valid.ending {S : Score} (hS : S.Valid) {r : Repeat} {e : Ending}
    (hr : r ∈ S.repeats) (he : e ∈ r.endings) :
    r.first ≤ e.first ∧ e.first ≤ e.last ∧ e.last ≤ r.last := by
  have h := (hS.repeats r hr).2.2.1
  unfold Repeat.EndingsPlaced at h
  split at h
  · simp_all
  · have := (contiguous_first h.2).1 e he; omega

/-- At most one ending of a repeat begins at a measure. -/
theorem Score.Valid.ending_inj {S : Score} (hS : S.Valid) {r : Repeat} {a b : Ending}
    (hr : r ∈ S.repeats) (ha : a ∈ r.endings) (hb : b ∈ r.endings)
    (hab : a.first = b.first) : a = b := by
  have h := (hS.repeats r hr).2.2.1
  unfold Repeat.EndingsPlaced at h
  split at h
  · simp_all
  · exact contiguous_inj h.2 ha hb hab

/-! ## The function computes the step -/

theorem maxOn?_spec {f : α → Nat} {l : List α} {a : α} (h : l.maxOn? f = some a) :
    a ∈ l ∧ ∀ b ∈ l, f b ≤ f a := by
  refine ⟨List.maxOn?_mem h, fun b hb => ?_⟩
  have := List.le_apply_get_maxOn?_of_mem (f := f) hb
  simpa [h] using this

theorem minOn?_spec {f : α → Nat} {l : List α} {a : α} (h : l.minOn? f = some a) :
    a ∈ l ∧ ∀ b ∈ l, f a ≤ f b := by
  refine ⟨List.minOn?_mem h, fun b hb => ?_⟩
  have := List.apply_get_minOn?_le_of_mem (f := f) hb
  simpa [h] using this

theorem maxOn?_none {f : α → Nat} {l : List α} (h : l.maxOn? f = none) (a : α) : a ∉ l := by
  intro ha; have := List.isSome_maxOn?_of_mem (f := f) ha; simp [h] at this

theorem minOn?_none {f : α → Nat} {l : List α} (h : l.minOn? f = none) (a : α) : a ∉ l := by
  intro ha; have := List.isSome_minOn?_of_mem (f := f) ha; simp [h] at this

variable {S : Score} {c : Choices} {s : State}

theorem skipOf_mem (hS : S.Valid) (r : Repeat) (e : Ending) (h0 : s.here.offset = 0) :
    (r, e) ∈ ((S.repeats.filter (·.Contains s.here.measure)).filterMap fun r =>
      (r.endings.find? fun e => e.first = s.here.measure ∧ ¬ s.Taken c r e).map (r, ·)) ↔
    s.Skips S c r e := by
  simp only [List.mem_filterMap, List.mem_filter, decide_eq_true_eq, Option.map_eq_some_iff,
    Prod.mk.injEq, State.Skips]
  constructor
  · rintro ⟨q, ⟨hq, hm⟩, e', he, rfl, rfl⟩
    have h1 := List.mem_of_find?_eq_some he
    have h2 := List.find?_some he
    simp only [decide_eq_true_eq] at h2
    exact ⟨hq, hm, h0, h1, h2⟩
  · rintro ⟨hr, hm, _, he, hf, ht⟩
    refine ⟨r, ⟨hr, hm⟩, e, ?_, rfl, rfl⟩
    cases h : r.endings.find? fun e => decide (e.first = s.here.measure ∧ ¬ s.Taken c r e) with
    | none =>
      have := List.find?_eq_none.1 h e he
      simp [hf, ht] at this
    | some e' =>
      have h1 := List.mem_of_find?_eq_some h
      have h2 := List.find?_some h
      simp only [decide_eq_true_eq] at h2
      rw [hS.ending_inj hr h1 he (by omega)]

theorem skipOf_some (hS : S.Valid) {r : Repeat} {e : Ending} (h : skipOf S c s = some (r, e)) :
    s.Skips S c r e ∧ ∀ r' e', s.Skips S c r' e' → r'.Inside r := by
  unfold skipOf at h
  split at h
  case isFalse => cases h
  case isTrue h0 =>
    obtain ⟨h1, h2⟩ := maxOn?_spec h
    have h3 := (skipOf_mem hS r e h0).1 h1
    refine ⟨h3, fun r' e' h' => ?_⟩
    exact hS.inside_of_span h'.1 h3.1 h'.2.1 h3.2.1 (h2 _ ((skipOf_mem hS r' e' h0).2 h'))

theorem skipOf_none (hS : S.Valid) (h : skipOf S c s = none) (r : Repeat) (e : Ending) :
    ¬ s.Skips S c r e := by
  intro h'
  unfold skipOf at h
  rw [ite_eq_left h'.2.2.1] at h
  exact maxOn?_none h _ ((skipOf_mem hS r e h'.2.2.1).2 h')

theorem backOf_mem (r : Repeat) (h0 : s.here.offset = S.length s.here.measure) :
    r ∈ ((S.repeats.filter (·.Contains s.here.measure)).filter fun r =>
      s.active r ∧ s.pass r < s.passes r ∧ r.ReturnsAt (s.pass r) s.here.measure) ↔
    s.Returns S r := by
  simp only [List.mem_filter, decide_eq_true_eq, State.Returns, h0, true_and]
  constructor
  · rintro ⟨⟨a, b⟩, c⟩; exact ⟨a, b, c⟩
  · rintro ⟨a, b, c⟩; exact ⟨⟨a, b⟩, c⟩

theorem backOf_some (hS : S.Valid) {r : Repeat} (h : backOf S s = some r) :
    s.Returns S r ∧ ∀ r', s.Returns S r' → r.Inside r' := by
  unfold backOf at h
  split at h
  case isFalse => cases h
  case isTrue h0 =>
    obtain ⟨h1, h2⟩ := minOn?_spec h
    have h3 := (backOf_mem r h0).1 h1
    refine ⟨h3, fun r' h' => ?_⟩
    exact hS.inside_of_span h3.1 h'.1 h3.2.1 h'.2.1 (h2 _ ((backOf_mem r' h0).2 h'))

theorem backOf_none (h : backOf S s = none) (r : Repeat) : ¬ s.Returns S r := by
  intro h'
  unfold backOf at h
  rw [ite_eq_left h'.2.2.1] at h
  exact minOn?_none h _ ((backOf_mem r h'.2.2.1).2 h')

theorem jumpOf_none (h : jumpOf S c s = none) : ∀ j ∈ S.jumps, ¬ s.Fires c j := by
  intro j hj h'
  have := List.find?_eq_none.1 h j hj
  simp [h'] at this

theorem jumpOf_some {j : Jump} (h : jumpOf S c s = some j) :
    ∃ before after, S.jumps = before ++ j :: after ∧ (∀ i ∈ before, ¬ s.Fires c i) ∧
      s.Fires c j := by
  obtain ⟨h1, before, after, h2, h3⟩ := List.find?_eq_some_iff_append.1 h
  exact ⟨before, after, h2, by simpa using h3, by simpa using h1⟩

/-- The computed step is a step of the specification. -/
theorem next_sound (hS : S.Valid) {move : Move} {out : Option Visit} {s' : State}
    (h : next S c s = some (move, out, s')) : Step S c s move out s' := by
  unfold next at h
  split at h
  · cases h
  rename_i hE
  split at h
  · rename_i r e hk
    cases h
    obtain ⟨h1, h2⟩ := skipOf_some hS hk
    exact .skip r e hE h1 h2
  rename_i hk
  have hk := skipOf_none hS hk
  split at h
  · rename_i j hj
    cases h
    obtain ⟨before, after, h1, h2, h3⟩ := jumpOf_some hj
    exact .jump before after j hE hk h1 h2 h3
  rename_i hj
  have hj := jumpOf_none hj
  split at h
  · rename_i r hb
    cases h
    obtain ⟨h1, h2⟩ := backOf_some hS hb
    exact .back r hE hk hj h1 h2
  rename_i hb
  have hb := backOf_none hb
  split at h
  · rename_i h0
    cases h
    exact .nextMeasure hE hk hj hb h0
  · rename_i h0
    simp only [Option.map_eq_some_iff] at h
    obtain ⟨x, hx, h⟩ := h
    cases h
    obtain ⟨h1, h2⟩ := minOn?_spec hx
    simp only [List.mem_filter, decide_eq_true_eq] at h1 h2
    exact .play x hE hk hj hb h0 h1.1 h1.2 fun y hy hlt => h2 y ⟨hy, hlt⟩

theorem Step.not_ended {move : Move} {out : Option Visit} {s' : State}
    (h : Step S c s move out s') : ¬ s.Ended S := by
  cases h <;> assumption

/-- A step completes the visit under way or none. -/
theorem Step.out_eq {move : Move} {out : Option Visit} {s' : State}
    (h : Step S c s move out s') : out = s.visit ∨ out = none := by
  cases h <;> simp

/-- Two steps from one state are the same step. -/
theorem step_unique (hS : S.Valid) {m₁ m₂ : Move} {o₁ o₂ : Option Visit} {s₁ s₂ : State}
    (h₁ : Step S c s m₁ o₁ s₁) (h₂ : Step S c s m₂ o₂ s₂) :
    m₁ = m₂ ∧ o₁ = o₂ ∧ s₁ = s₂ := by
  cases h₁ with
  | skip r e hE hk ho =>
    cases h₂ with
    | skip r' e' hE' hk' ho' =>
      have : r = r' := hS.eq_of_inside hk.1 hk'.1 (ho' _ _ hk) (ho _ _ hk')
      subst this
      have : e = e' := hS.ending_inj hk.1 hk.2.2.2.1 hk'.2.2.2.1
        (hk.2.2.2.2.1.trans hk'.2.2.2.2.1.symm)
      subst this
      exact ⟨rfl, rfl, rfl⟩
    | jump _ _ _ _ hn => exact absurd hk (hn _ _)
    | back _ _ hn => exact absurd hk (hn _ _)
    | nextMeasure _ hn => exact absurd hk (hn _ _)
    | play _ _ hn => exact absurd hk (hn _ _)
  | jump before after j hE hn hsplit hb hf =>
    have hj : j ∈ S.jumps := by simp [hsplit]
    cases h₂ with
    | skip _ _ _ hk => exact absurd hk (hn _ _)
    | jump before' after' j' _ _ hsplit' hb' hf' =>
      have h : S.jumps.find? (s.Fires c ·) = some j :=
        List.find?_eq_some_iff_append.2 ⟨by simpa using hf, before, after, hsplit, by simpa using hb⟩
      have h' : S.jumps.find? (s.Fires c ·) = some j' :=
        List.find?_eq_some_iff_append.2
          ⟨by simpa using hf', before', after', hsplit', by simpa using hb'⟩
      rw [h] at h'
      cases h'
      exact ⟨rfl, rfl, rfl⟩
    | back _ _ _ hn => exact absurd hf (hn _ hj)
    | nextMeasure _ _ hn => exact absurd hf (hn _ hj)
    | play _ _ _ hn => exact absurd hf (hn _ hj)
  | back r hE hn hj hb ho =>
    cases h₂ with
    | skip _ _ _ hk => exact absurd hk (hn _ _)
    | jump _ _ _ _ _ hs _ hf => exact absurd hf (hj _ (by simp [hs]))
    | back r' _ _ _ hb' ho' =>
      have : r = r' := hS.eq_of_inside hb.1 hb'.1 (ho _ hb') (ho' _ hb)
      subst this
      exact ⟨rfl, rfl, rfl⟩
    | nextMeasure _ _ _ hn => exact absurd hb (hn _)
    | play _ _ _ _ hn => exact absurd hb (hn _)
  | nextMeasure hE hn hj hb h0 =>
    cases h₂ with
    | skip _ _ _ hk => exact absurd hk (hn _ _)
    | jump _ _ _ _ _ hs _ hf => exact absurd hf (hj _ (by simp [hs]))
    | back _ _ _ _ hb' => exact absurd hb' (hb _)
    | nextMeasure => exact ⟨rfl, rfl, rfl⟩
    | play _ _ _ _ _ h0' => exact absurd h0 h0'
  | play x hE hn hj hb h0 hx hlt hle =>
    cases h₂ with
    | skip _ _ _ hk => exact absurd hk (hn _ _)
    | jump _ _ _ _ _ hs _ hf => exact absurd hf (hj _ (by simp [hs]))
    | back _ _ _ _ hb' => exact absurd hb' (hb _)
    | nextMeasure _ _ _ _ h0' => exact absurd h0' h0
    | play x' _ _ _ _ _ hx' hlt' hle' =>
      have : x = x' := Nat.le_antisymm (hle _ hx' hlt') (hle' _ hx hlt)
      subst this
      exact ⟨rfl, rfl, rfl⟩

/-- In a state whose cut exists a step can be computed. -/
theorem next_isSome (hE : ¬ s.Ended S) (hs : s.here.offset ≤ S.length s.here.measure) :
    ∃ move out s', next S c s = some (move, out, s') := by
  unfold next
  rw [ite_eq_right hE]
  split
  · exact ⟨_, _, _, rfl⟩
  split
  · exact ⟨_, _, _, rfl⟩
  split
  · exact ⟨_, _, _, rfl⟩
  split
  · exact ⟨_, _, _, rfl⟩
  rename_i h0
  cases h : cutAfter S s with
  | none =>
    refine absurd ?_ (minOn?_none h (S.length s.here.measure))
    simp only [List.mem_filter, decide_eq_true_eq]
    exact ⟨by simp [Score.routeCuts], by omega⟩
  | some x => exact ⟨_, _, _, rfl⟩

/-- **The step of the specification and the computed step agree.** -/
theorem step_iff_next (hS : S.Valid) (hs : s.here.offset ≤ S.length s.here.measure)
    {move : Move} {out : Option Visit} {s' : State} :
    Step S c s move out s' ↔ next S c s = some (move, out, s') := by
  constructor
  · intro h
    have hE : ¬ s.Ended S := by cases h <;> assumption
    obtain ⟨m, o, t, h'⟩ := next_isSome (c := c) hE hs
    obtain ⟨rfl, rfl, rfl⟩ := step_unique hS (next_sound hS h') h
    exact h'
  · exact next_sound hS

theorem next_eq_none (hs : s.here.offset ≤ S.length s.here.measure) :
    next S c s = none ↔ s.Ended S := by
  constructor
  · intro h
    by_cases hE : s.Ended S
    · exact hE
    · obtain ⟨m, o, t, h'⟩ := next_isSome (c := c) hE hs
      simp [h] at h'
  · intro h; simp [next, h]

end MuJSON.Routes
