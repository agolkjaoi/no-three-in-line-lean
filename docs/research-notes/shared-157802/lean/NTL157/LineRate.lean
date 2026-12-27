import NTL157.SweepGrid

/-!
# Part E. Summing the line penalties at one site

Use four powers for the fourth moment of the large loads and keep
the exponential decrease in the remaining powers. The small loads
are charged only the number of incident lines. Unique joins give
the sharp enough bound n² including a possible singleton line.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} (a : Params J)

def lineRate (k : ℕ) (L : Finset J) :=
  (a.A L / ((1+a.ε/8)*a.A L + a.t))^k

private theorem rate_four {A B t : ℝ} {k : ℕ} (ha : 0 ≤ A) (hb : 0 < B)
    (ht : 0 < t) (hk : 4 ≤ k) :
    (A / (B*A+t))^k ≤ A^4 * (B⁻¹)^(k-4) / t^4 := by
  have hd : 0 < B*A+t := by positivity
  have hr : 0 ≤ A / (B*A+t) := div_nonneg ha hd.le
  have hl : A / (B*A+t) ≤ A/t :=
    div_le_div₀ ha le_rfl ht (le_add_of_nonneg_left (mul_nonneg hb.le ha))
  have hu : A / (B*A+t) ≤ B⁻¹ := by
    rw [← one_div, div_le_div_iff₀ hd hb, one_mul, mul_comm A B]
    exact le_add_of_nonneg_right ht.le
  calc
    _ = (A / (B*A+t))^4 * (A / (B*A+t))^(k-4) := by
      rw [← pow_add, Nat.add_sub_of_le hk]
    _ ≤ (A/t)^4 * (B⁻¹)^(k-4) :=
      mul_le_mul (pow_le_pow_left₀ hr hl _) (pow_le_pow_left₀ hr hu _)
        (pow_nonneg hr _) (by positivity)
    _ = _ := by rw [div_pow, div_mul_eq_mul_div]

variable [DecidableEq J]

def Hsum (k : ℕ) (x : J) :=
  ∑ L ∈ a.net.lines.filter (fun L => x ∈ L), a.lineRate k L

/-- A single threshold suffices for every line incident to the pivot. -/
theorem Hsum_le {u W : ℝ} {N k : ℕ} (fit : a.Fit) (x : J) (hu : 0 ≤ u)
    (count : (a.net.lines.filter (fun L => x ∈ L)).card ≤ N)
    (moment : (∑ L ∈ a.net.lines.filter (fun L => x ∈ L ∧ u < a.A L), (a.A L)^4) ≤ W)
    (hk : 4 ≤ k) :
    a.Hsum k x ≤ W * ((1+a.ε/8)⁻¹)^(k-4) / a.t^4 + N * (u/a.t)^k := by
  let S := a.net.lines.filter (fun L => x ∈ L)
  let c := ((1+a.ε/8)⁻¹)^(k-4) / a.t^4
  have hb : 0 < 1+a.ε/8 := by linarith only [fit.eps]
  have ht := fit.pos
  have hc : 0 ≤ c := by unfold c; positivity
  have hm : (∑ L ∈ S, if u < a.A L then (a.A L)^4 else 0) ≤ W := by
    rw [← sum_filter]
    unfold S
    rw [filter_filter]
    exact moment
  calc
    _ ≤ ∑ L ∈ S, ((if u < a.A L then (a.A L)^4 else 0) * c + (u/a.t)^k) := by
      refine sum_le_sum fun L hL => ?_
      have ha := (fit.inc L (mem_filter.mp hL).1).1
      split
      · apply le_add_of_le_of_nonneg _ (by positivity)
        unfold c
        rw [← mul_div_assoc]
        exact rate_four ha hb ht hk
      · rename_i h
        rw [zero_mul,zero_add]
        have hi : 0 ≤ (1+a.ε/8)*a.A L := mul_nonneg hb.le ha
        exact pow_le_pow_left₀ (div_nonneg ha (by positivity))
          (div_le_div₀ hu (le_of_not_gt h) ht (le_add_of_nonneg_left hi)) _
    _ ≤ W*c + N * (u/a.t)^k := by
      rw [sum_add_distrib, ← sum_mul, sum_const, nsmul_eq_mul]
      exact add_le_add (mul_le_mul_of_nonneg_right hm hc)
        (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr count) (by positivity))
    _ = _ := by rw [mul_div_assoc]

/-- Encode each incident line by a second site if it has one.
Reserve the pivot for the singleton, which is counted at most once. -/
theorem incident_card [Fintype J] (x : J) :
    (a.net.lines.filter (fun L => x ∈ L)).card ≤ Fintype.card J := by
  let g : J → Finset J := fun y => if x = y then {x} else a.net.link x y
  have sub : (a.net.lines.filter (fun L => x ∈ L)) ⊆ univ.image g := by
    intro L h
    obtain ⟨hl,hx⟩ := mem_filter.mp h
    by_cases he : ∃ y ∈ L, x ≠ y
    · obtain ⟨y,hy,hne⟩ := he
      refine mem_image.mpr ⟨y,mem_univ _,?_⟩
      exact (if_neg hne).trans (a.net.unique hl hx hy hne)
    · refine mem_image.mpr ⟨x,mem_univ _,?_⟩
      change (if x = x then ({x} : Finset J) else a.net.link x x) = L
      rw [if_pos rfl]
      ext y
      rw [mem_singleton]
      exact ⟨fun hy => hy.symm ▸ hx, fun hy => Classical.byContradiction fun hh => he ⟨y, hy, Ne.symm hh⟩⟩
  exact (card_le_card sub).trans (card_image_le.trans (card_univ.le))

end NTL157.Sweep.Params

namespace NTL157.GridLine.Design
open Finset NoThreeLine Sweep
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} {ε b t u loss : ℝ}
    (a : Design n L M E) {f : Grid n → ℝ}

/-- Use the uniform fourth moment of the filtered grid. -/
theorem sweep_Hsum (mg : a.Margins loss) (hf : a.Exact f)
    (fit : (a.sweepParams f ε b t).Fit) (x : Grid n)
    (low : 2/a.U ≤ u) (high : a.cap ≤ u) {k : ℕ} (hk : 4 ≤ k) :
    (a.sweepParams f ε b t).Hsum k x ≤
      16*(6*a.C)^4 * ((1+ε/8)⁻¹)^(k-4) / t^4 + (n:ℝ)^2 * (u/t)^k := by
  have hu : 0 ≤ u := (div_nonneg (by norm_num) (a.lines mg).up.le).trans low
  have hs := a.sweep_incidence mg hf ε b t x low high
  have hcard := (a.sweepParams f ε b t).incident_card x
  have hc : Fintype.card (Grid n) = n^2 := by simp [Grid,sq]
  rw [hc] at hcard
  have h := (a.sweepParams f ε b t).Hsum_le fit x hu hcard hs.2 hk
  rw [Nat.cast_pow] at h
  exact h

end NTL157.GridLine.Design

#print axioms NTL157.Sweep.Params.Hsum_le
#print axioms NTL157.Sweep.Params.incident_card
#print axioms NTL157.GridLine.Design.sweep_Hsum
