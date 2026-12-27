import NTL157.Clip

/-!
# The deterministic high-line bound in D3

Each role is tested against its original passing set before any deletions.
The final mass can be reduced further by tests on other lines without
altering the bound. The proof uses no independence assumption.
-/

set_option autoImplicit false
noncomputable section
open Finset
open scoped Classical

namespace NTL157.Mark

variable {J R : Type*}

/-- Count the original passes of one role, including sites later deleted. -/
def passes (S : Finset J) (role : J → R) (passed : J → Prop) (r : R) :=
  S.filter fun j => role j = r ∧ passed j

theorem passes_mono {S T : Finset J} (h : S ⊆ T)
    (role : J → R) (passed : J → Prop) (r : R) :
    passes S role passed r ⊆ passes T role passed r :=
  filter_subset_filter _ h

/-- If the role retains a positive site, its original count was within
the threshold. Empty retained classes need no bound on the original count. -/
theorem retained_count (S : Finset J) (role : J → R) (m : R → ℕ)
    (passed : J → Prop) (f : J → ℝ)
    (hp : ∀ j ∈ S, 0 < f j → passed j)
    (hc : ∀ j ∈ S, 0 < f j → (passes S role passed (role j)).card ≤ 4*m (role j))
    (r : R) :
    (passes S role (fun j => 0 < f j) r).card ≤ 4*m r := by
  rcases eq_empty_or_nonempty (passes S role (fun j => 0 < f j) r) with h|⟨x,hx⟩
  · rw [h, card_empty]
    exact Nat.zero_le _
  · obtain ⟨hxS,hxr,hxf⟩ := mem_filter.mp hx
    have hcount := hc x hxS hxf
    rw [hxr] at hcount
    apply le_trans _ hcount
    refine card_le_card fun j hj => ?_
    obtain ⟨hjS,hjr,hjf⟩ := mem_filter.mp hj
    exact mem_filter.mpr ⟨hjS,hjr,hp j hjS hjf⟩

/-- The total marked load is bounded by the sum of the role allowances. -/
theorem cap [Fintype R] (S : Finset J) (role : J → R) (m : R → ℕ)
    (b : R → ℝ) (passed : J → Prop) (f : J → ℝ)
    (hb : ∀ r, 0 ≤ b r) (hf : ∀ j ∈ S, 0 ≤ f j)
    (hsite : ∀ j ∈ S, 0 < f j → f j ≤ b (role j))
    (hp : ∀ j ∈ S, 0 < f j → passed j)
    (hc : ∀ j ∈ S, 0 < f j → (passes S role passed (role j)).card ≤ 4*m (role j)) :
    ∑ j ∈ S, f j ≤ ∑ r : R, ((4*m r : ℕ) : ℝ) * b r := by
  let A := passes S role (fun j => 0 < f j)
  calc
    _ = ∑ r : R, ∑ j ∈ A r, f j := by
      simp only [A, passes, sum_filter]
      rw [sum_comm]
      refine sum_congr rfl fun j hj => ?_
      by_cases h : 0 < f j
      · simp [h]
      · have he := (hf j hj).antisymm (le_of_not_gt h)
        simp [← he]
    _ ≤ _ := by
      refine sum_le_sum fun r _ => ?_
      calc
        _ ≤ ∑ _j ∈ A r, b r := by
          refine sum_le_sum fun j hj => ?_
          obtain ⟨hjS,hjr,hjf⟩ := mem_filter.mp hj
          exact (hsite j hjS hjf).trans_eq (congrArg b hjr)
        _ ≤ _ := by
          rw [sum_const, nsmul_eq_mul]
          exact mul_le_mul_of_nonneg_right
            (Nat.cast_le.mpr (retained_count S role m passed f hp hc r)) (hb r)

end NTL157.Mark

namespace NTL157.Plane.Plan
open NoThreeLine Mark

variable {n L : ℕ} [NeZero L] {E K I R : Type} [Field K]
variable (p : Plan n L E K I)

/-- The count tests operate on the original draw, before any marks are made. -/
def rawPass (o : Draw L E K) (j : Grid n) : Prop :=
  0 < (p.site j).mass p.lift o

/-- A local condition on the alarm. Its definition is independent of which
other sites survive. A larger test set, such as the whole high line, is
permitted by the next theorem. -/
def MarksHeavy (role : Grid n → R) (m : R → ℕ) : Prop :=
  ∀ o x, x ∈ p.sites → ∀ i ∈ p.high x, ∀ j ∈ (p.ray x i).prev,
    4*m (role j) < (passes (p.ray x i).prev role (p.rawPass o) (role j)).card →
      p.alarm j o

theorem marksHeavy_of_larger (role : Grid n → R) (m : R → ℕ)
    (line : Grid n → I → Finset (Grid n))
    (hsub : ∀ x ∈ p.sites, ∀ i ∈ p.high x, (p.ray x i).prev ⊆ line x i)
    (hmark : ∀ o x, x ∈ p.sites → ∀ i ∈ p.high x, ∀ j ∈ line x i,
      4*m (role j) < (passes (line x i) role (p.rawPass o) (role j)).card →
        p.alarm j o) :
    p.MarksHeavy role m := by
  intro o x hx i hi j hj h
  have hs := hsub x hx i hi
  exact hmark o x hx i hi j (hs hj)
    (h.trans_le (card_le_card (passes_mono hs role (p.rawPass o) (role j))))

/-- This conclusion can be used directly as the loads field of Plan.Bounds.
The per-site test uses only deterministic values of b times the gain. -/
theorem loads_of_marks [Fintype R] (role : Grid n → R) (m : R → ℕ) (b : R → ℝ)
    (hb : ∀ r, 0 ≤ b r)
    (hsite : ∀ x ∈ p.sites, ∀ i ∈ p.high x, ∀ j ∈ (p.ray x i).prev,
      (p.site j).b * (p.site j).gain ≤ b (role j))
    (hbudget : ∀ x ∈ p.sites, (∑ r : R, ((4*m r : ℕ) : ℝ) * b r) ≤ p.h x)
    (hm : p.MarksHeavy role m) :
    ∀ o x, x ∈ p.sites → 0 < p.marked o x → ∀ i ∈ p.high x,
      ∑ j ∈ (p.ray x i).prev, p.marked o j ≤ p.h x := by
  intro o x hx _ i hi
  apply le_trans _ (hbudget x hx)
  refine cap _ role m b (p.rawPass o) (p.marked o) hb
    (fun j _ => (p.marked_sandwich o j).1) ?_ ?_ ?_
  · intro j hj _
    apply le_trans (p.marked_sandwich o j).2
    rw [Site.raw_formula]
    split
    · exact hsite x hx i hi j hj
    · exact hb _
  · intro j _ hj
    exact hj.trans_le (p.marked_sandwich o j).2
  · intro j hj hpos
    by_contra! h
    have ha := hm o x hx i hi j hj h
    rw [marked, if_pos ha] at hpos
    exact (lt_irrefl _ hpos).elim

end NTL157.Plane.Plan

#print axioms NTL157.Mark.retained_count
#print axioms NTL157.Mark.cap
#print axioms NTL157.Plane.Plan.marksHeavy_of_larger
#print axioms NTL157.Plane.Plan.loads_of_marks
