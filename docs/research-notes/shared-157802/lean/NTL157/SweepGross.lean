import NTL157.SweepState

/-!
# Part E. Gross credit at an actual sweep step

Credit remains in the sum when an alarm removes a site from the live set.
At a trial only the pivot's credit is spent. In the local average its
replacement is the unit gain on the success branch.
-/
set_option autoImplicit false
noncomputable section

namespace NTL157.Sweep.Params
open Finset

variable {J : Type} [DecidableEq J] (a : Params J) (s : State J) (i : J)

/-- For each other site, averaging commutes with the update even if one
branch freezes that site. Frozen sites retain their previous credit. -/
theorem credit_average (hp : 0 ≤ s.credit i) (hp1 : s.credit i < 1)
    {x : J} (hx : x ≠ i) :
    Score.average (s.credit i) ((a.advance s i false).credit x)
      ((a.advance s i true).credit x) = s.credit x := by
  change Score.average _ (a.newCredit s i false x) (a.newCredit s i true x) = _
  by_cases hl : x ∈ s.live
  · have hu : Score.average (s.credit i)
        (a.update s i false (a.net.link i x)) (a.update s i true (a.net.link i x)) = 1 :=
      Score.factor_average hp hp1 (coeff_bounds _ _).2
    simp only [newCredit, if_neg hx, if_pos hl]
    unfold Score.average at hu ⊢
    calc
      _ = s.credit x * ((1-s.credit i) * a.update s i false (a.net.link i x)
          + s.credit i * a.update s i true (a.net.link i x)) := by ring
      _ = _ := by rw [hu,mul_one]
  · simp only [newCredit, if_neg hx, if_neg hl, Score.average]
    ring

theorem gross_average (hi : i ∈ s.live) (hs : i ∈ a.sites) (hn : i ∉ s.out)
    (hp : 0 ≤ s.credit i) (hp1 : s.credit i < 1) :
    Score.average (s.credit i) (a.gross (a.advance s i false))
      (a.gross (a.advance s i true)) = a.gross s := by
  -- The trial computes the same credit identity independently of its eligibility.
  have _ := hi
  have he := sum_congr (s₁ := a.sites.erase i) rfl fun x hx =>
    a.credit_average s i hp hp1 (mem_erase.mp hx).1
  unfold Score.average at he
  rw [sum_add_distrib, ← mul_sum, ← mul_sum] at he
  have credit (X : Bool) : (a.advance s i X).credit i = 0 := by
    change a.newCredit s i X i = 0
    rw [newCredit, if_pos rfl]
  have miss : (a.advance s i false).out = s.out := rfl
  have hit : (a.advance s i true).out = insert i s.out := rfl
  unfold gross Score.average
  rw [miss,hit,card_insert_of_notMem hn,Nat.cast_add,Nat.cast_one,
    ← sum_erase_add _ (a.advance s i false).credit hs,
    ← sum_erase_add _ (a.advance s i true).credit hs,
    ← sum_erase_add _ s.credit hs, credit, credit]
  linarith only [he]

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.credit_average
#print axioms NTL157.Sweep.Params.gross_average
