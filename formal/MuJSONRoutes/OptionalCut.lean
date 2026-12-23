import MuJSONRoutes.Clash

/-!
# The written order of optional cuts does not matter (choices, Section 2.4)

Core, Section 11.1 lets the first matching jump in author order take effect. With the clash rule
this order decides nothing about an optional cut: moving it before or after the other jumps
at its cut changes neither whether the score is accepted nor any reading.
-/

namespace MuJSON.Routes

variable {S : Score} {c : Choices} {s s' : State}

/-- The score with its jumps in another written order. -/
def Score.withJumps (S : Score) (js : List Jump) : Score := { S with jumps := js }

/-- `js` holds the jumps of `S`, with the plain jumps in the same order; only the optional
cuts have moved. -/
structure MovesCuts (S : Score) (js : List Jump) : Prop where
  perm : S.jumps.Perm js
  plain : S.jumps.filter (!·.optional) = js.filter (!·.optional)

theorem MovesCuts.symm {js : List Jump} (h : MovesCuts S js) :
    MovesCuts (S.withJumps js) S.jumps := ⟨h.perm.symm, h.plain.symm⟩

/-- Moving one optional cut over some jumps is such a change of order. -/
theorem movesCuts_one {before between after : List Jump} {j : Jump} (hj : j.optional = true)
    (h : S.jumps = before ++ j :: between ++ after) :
    MovesCuts S (before ++ between ++ j :: after) := by
  constructor
  · rw [h]
    simp only [List.append_assoc, List.cons_append]
    exact List.Perm.append_left _ (List.perm_middle.symm)
  · simp [h, hj]

theorem MovesCuts.valid {js : List Jump} (h : MovesCuts S js) (hS : S.Valid) :
    (S.withJumps js).Valid := by
  have hm : ∀ j, j ∈ js ↔ j ∈ S.jumps := fun j => h.perm.mem_iff.symm
  refine ⟨hS.measures, hS.repeats, hS.nesting, hS.innerRepeats, hS.targets, ?_, ?_, ?_, ?_⟩
  · exact fun j hj => hS.jumps j ((hm j).1 hj)
  · exact fun j hj ho => ⟨(hS.optionalCuts j ((hm j).1 hj) ho).1,
      (hS.optionalCuts j ((hm j).1 hj) ho).2.1,
      fun i hi => (hS.optionalCuts j ((hm j).1 hj) ho).2.2 i ((hm i).1 hi)⟩
  · exact fun o ho hk => ⟨(hS.openRepeats o ho hk).1,
      fun j hj => (hS.openRepeats o ho hk).2 j ((hm j).1 hj)⟩
  · have hp : S.choiceRanges.Perm (S.withJumps js).choiceRanges :=
      List.Perm.append_right _ ((h.perm.filter _).map _)
    exact (hp.pairwise_iff fun h => h.symm).1 hS.choices

/-- Where no optional cut clashes, the jumps that match are the same list. -/
theorem MovesCuts.matching {js : List Jump} (h : MovesCuts S js) (hS : S.Valid)
    (hE : ¬ s.Ended S) (hk : ∀ r e, ¬ s.Skips S c r e) (hc : ¬ Clash S c s) :
    S.jumps.filter (s.Matches ·) = js.filter (s.Matches ·) := by
  rw [← clashes_iff hS] at hc
  simp only [clashes, hE, decide_false, Bool.not_false, (skipOf_isNone hS).2 hk, Bool.true_and,
    Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, not_and, not_or] at hc
  have hp := h.perm.filter (s.Matches ·)
  cases ho : (S.jumps.filter (s.Matches ·)).any (·.optional) with
  | true =>
    have hl := (hc ho).1
    match hm : S.jumps.filter (s.Matches ·) with
    | [] => rw [hm] at hp; exact hp.nil_eq
    | [j] => rw [hm] at hp; exact (List.perm_singleton.1 hp.symm).symm
    | _ :: _ :: _ => rw [hm] at hl; simp at hl
  | false =>
    have plain (l : List Jump) (hl : (l.filter (s.Matches ·)).any (·.optional) = false) :
        l.filter (s.Matches ·) = (l.filter (!·.optional)).filter (s.Matches ·) := by
      rw [List.filter_filter]
      refine List.filter_congr fun j hj => ?_
      cases hj' : decide (s.Matches j) with
      | false => simp
      | true =>
        have := List.any_eq_false.1 hl j (List.mem_filter.2 ⟨hj, hj'⟩)
        simpa using this
    rw [plain _ ho, h.plain, ← plain]
    rw [Bool.eq_false_iff] at ho ⊢
    intro h'
    obtain ⟨j, hj, hj'⟩ := List.any_eq_true.1 h'
    exact ho (List.any_eq_true.2 ⟨j, hp.mem_iff.2 hj, hj'⟩)

theorem jumpOf_eq_matching (S : Score) (c : Choices) (s : State) :
    jumpOf S c s = (S.jumps.filter (s.Matches ·)).find? (s.Fires c ·) := by
  rw [jumpOf, List.find?_filter]
  congr 1
  funext j
  by_cases h : s.Matches j <;> simp [State.Fires, h]

/-- A step of the one score is the same step of the other. -/
theorem MovesCuts.step {js : List Jump} (h : MovesCuts S js) (hS : S.Valid)
    (hc : ¬ Clash S c s) {move : Move} {out : Option Visit} (hs : Step S c s move out s') :
    Step (S.withJumps js) c s move out s' := by
  have hm : ∀ j, j ∈ js ↔ j ∈ S.jumps := fun j => h.perm.mem_iff.symm
  cases hs with
  | skip r e hE hk ho => exact .skip r e hE hk ho
  | jump before after j hE hk hsplit hb hf =>
    have h1 : jumpOf S c s = some j :=
      List.find?_eq_some_iff_append.2 ⟨by simpa using hf, before, after, hsplit, by simpa using hb⟩
    have h2 : jumpOf (S.withJumps js) c s = some j := by
      rw [jumpOf_eq_matching] at h1 ⊢
      rw [← h1, h.matching hS hE hk hc]; rfl
    obtain ⟨before', after', h3, h4, h5⟩ := jumpOf_some h2
    exact .jump before' after' j hE hk h3 h4 h5
  | back r hE hk hj hr ho => exact .back r hE hk (fun j hj' => hj j ((hm j).1 hj')) hr ho
  | nextMeasure hE hk hj hb h0 =>
    exact .nextMeasure hE hk (fun j hj' => hj j ((hm j).1 hj')) hb h0
  | play x hE hk hj hb h0 hx hlt hle =>
    have hr (y : Nat) : y ∈ (S.withJumps js).routeCuts s.here.measure ↔
        y ∈ S.routeCuts s.here.measure := by
      simp only [Score.routeCuts, List.mem_cons, List.mem_map, List.mem_filter, List.mem_append]
      simp only [Score.withJumps, hm]
      rfl
    exact .play x hE hk (fun j hj' => hj j ((hm j).1 hj')) hb h0 ((hr x).2 hx) hlt
      fun y hy => hle y ((hr y).1 hy)

theorem MovesCuts.clash {js : List Jump} (h : MovesCuts S js) (hS : S.Valid) :
    Clash (S.withJumps js) c s ↔ Clash S c s := by
  rw [← clashes_iff hS, ← clashes_iff (h.valid hS)]
  have hp := h.perm.filter (s.Matches ·)
  have h1 : (js.filter (s.Matches ·)).any (·.optional) =
      (S.jumps.filter (s.Matches ·)).any (·.optional) := by
    rw [Bool.eq_iff_iff, List.any_eq_true, List.any_eq_true]
    simp only [hp.mem_iff]
  have h2 := hp.length_eq
  unfold clashes
  simp only [show (S.withJumps js).jumps = js from rfl, h1, h2]
  rfl

/-- **T5. The written order of an optional cut among the jumps does not matter.** If `js`
is a written order of the jumps of `S` in which only optional cuts have moved, then in every
reading an arrival clashes with the one order exactly when one does with the other, and
without a clash both orders give the same trace, so the same visits. -/
theorem optional_cut_order {js : List Jump} (h : MovesCuts S js) (hS : S.Valid)
    (hc : c.Valid S) :
    (ClashFree (S.withJumps js) c ↔ ClashFree S c) ∧
    (ClashFree S c →
      (S.withJumps js).trace c (h.valid hS) hc = S.trace c hS hc) := by
  have reach {S : Score} {js : List Jump} (h : MovesCuts S js) (hS : S.Valid)
      (hf : ClashFree S c) {s : State} (hr : Reaches (S.withJumps js) c .initial s)
      (hc : c.Valid S) : Reaches S c .initial s := by
    induction hr with
    | refl => exact .refl _
    | @step s' s'' m o hr hs ih =>
      have h1 := h.symm.step (h.valid hS) (fun hx => hf _ ih ((h.clash hS).1 hx)) hs
      exact .step ih h1
  constructor
  · constructor
    · intro hf s hr hx
      exact hf s (reach h.symm (h.valid hS) hf hr hc) ((h.clash hS).2 hx)
    · intro hf s hr hx
      exact hf s (reach h hS hf hr hc) ((h.clash hS).1 hx)
  · intro hf
    have run : ∀ s t, Run S c s t → Reaches S c .initial s → Run (S.withJumps js) c s t := by
      intro s t hrun
      induction hrun with
      | ended hE => exact fun _ => .ended hE
      | step hs _ ih => exact fun hr => .step (h.step hS (hf _ hr) hs) (ih (.step hr hs))
    exact ((run_iff (h.valid hS) hc _).1 (run _ _ ((run_iff hS hc _).2 rfl) (.refl _))).symm

/-- T5 for acceptance: both orders are accepted, or neither is. -/
theorem optional_cut_order_accepted {js : List Jump} (h : MovesCuts S js) :
    Accepted (S.withJumps js) ↔ Accepted S := by
  constructor
  · rintro ⟨h1, h2⟩
    have hS : S.Valid := h.symm.valid h1
    exact ⟨hS, fun c hc => ((optional_cut_order h hS hc).1).1 (h2 c hc)⟩
  · rintro ⟨h1, h2⟩
    exact ⟨h.valid h1, fun c hc => ((optional_cut_order h h1 hc).1).2 (h2 c hc)⟩

end MuJSON.Routes
