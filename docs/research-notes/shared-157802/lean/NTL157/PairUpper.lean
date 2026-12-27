import NTL157.PairCount

/-!
# Part E. Initial budget of one pair record

If one witness mass is at most s, charge s times the other side.
The remaining pairs are counted by the product of the two line counts.
The support hypothesis is needed because A sums over whole lines and
Fit requires positive masses only inside the queue.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

def pairPrice (s R m : ℝ) (d e k : ℕ) :=
  2*s*(R+2*((d:ℝ)+3*k))+m*((e:ℝ)+3*k)^2

private theorem split_witness {u p q m s : ℝ} (hu : 0 ≤ u) (hu' : u ≤ m)
    (hp : 0 ≤ p ∧ p ≤ 1) (hq : 0 ≤ q ∧ q ≤ 1) (hs : 0 < s) :
    u*p*q ≤ s*(u*p) + s*(u*q) + if s < p ∧ s < q then m else 0 := by
  have hp' := mul_nonneg hu hp.1
  have hq' := mul_nonneg hu hq.1
  have np := mul_nonneg hs.le hp'
  have nq := mul_nonneg hs.le hq'
  split
  · apply le_add_of_nonneg_of_le (add_nonneg np nq)
    exact (mul_le_of_le_one_right hp' hq.2).trans ((mul_le_of_le_one_right hu hp.2).trans hu')
  · rename_i h
    rw [add_zero]
    by_cases he : s < p
    · have hq₀ := le_of_not_gt (fun hq₀ => h ⟨he,hq₀⟩)
      apply le_add_of_le_of_nonneg _ nq
      rw [mul_comm s]
      exact mul_le_mul_of_nonneg_left hq₀ hp'
    · apply le_add_of_nonneg_of_le np
      rw [mul_right_comm,mul_comm s]
      exact mul_le_mul_of_nonneg_left (le_of_not_gt he) hq'

variable {J : Type} [DecidableEq J]

theorem pair_upper {a : Params J} {v w : J} {d e k : ℕ} {s R m : ℝ} {T : Finset J}
    (h : a.Fit) (hne : v ≠ w) (hv : v ∈ a.sites) (hw : w ∈ a.sites)
    (fv : v ∉ T) (fw : w ∉ T) (hc : T.card ≤ 3*k)
    (hs : 0 < s) (hs1 : s ≤ 1/4)
    (heavy : ∀ x ∈ a.sites, (a.around (1/4) x).card ≤ d)
    (count : ∀ x ∈ a.sites, (a.around s x).card ≤ e)
    (risk : ∀ x ∈ a.sites, a.retRisk x ≤ R)
    (peak : ∀ i ∈ a.sites, a.m i ≤ m)
    (zero : ∀ i, i ∉ a.sites → a.m i = 0) :
    a.pairPay v w T a.m a.m ≤ pairPrice s R m d e k := by
  have nn (x : J) : 0 ≤ a.m x := by
    by_cases hx : x ∈ a.sites
    · exact (h.bound x hx).1.le
    · rw [zero x hx]
  have hm : 0 ≤ m := (nn v).trans (peak v hv)
  let S := a.pairDomain v w \ T
  let P (i) := a.witnessMass v T i a.m
  let Q (i) := a.witnessMass w T i a.m
  have sub (i) (hi : i ∈ S) := mem_pairDomain.mp (mem_sdiff.mp hi).1
  have lv := pair_side (S := S) h nn fv hc (heavy v hv) (risk v hv)
    (fun i hi => mem_filter.mpr ⟨(sub i hi).1,(sub i hi).2.1⟩)
  have lw := pair_side (S := S) h nn fw hc (heavy w hw) (risk w hw)
    (fun i hi => mem_filter.mpr ⟨(sub i hi).1,(sub i hi).2.2.1⟩)
  have ct : (((S.filter fun i => s < P i ∧ s < Q i).card):ℝ) ≤ ((e:ℝ)+3*k)^2 := by
    exact_mod_cast pair_large_count nn hne fv fw hc hs1 (count v hv) (count w hw)
  have point (i : J) (hi : i ∈ S) :
      a.m i * P i * Q i ≤ s*(a.m i * P i) + s*(a.m i * Q i) +
        if s < P i ∧ s < Q i then m else 0 :=
    split_witness (nn i) (peak i (sub i hi).1) (witness_initial_bounds nn v T i)
      (witness_initial_bounds nn w T i) hs
  apply (sum_le_sum point).trans
  rw [sum_add_distrib,sum_add_distrib,← mul_sum,← mul_sum,← sum_filter,sum_const,nsmul_eq_mul]
  unfold pairPrice
  apply add_le_add _ ((mul_le_mul_of_nonneg_right ct hm).trans_eq (mul_comm _ _))
  apply (add_le_add (mul_le_mul_of_nonneg_left lv hs.le)
    (mul_le_mul_of_nonneg_left lw hs.le)).trans
  exact le_of_eq (by ring)

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.pair_upper
