import NTL157.PairMass

/-!
# Part E. Charging a large pair to its two center lines

A trial off the line of the centers is determined by the ordered
pair of its center lines. This bounds the count even when the two
line families overlap.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] {a : Params J} {T : Finset J}
    {s : ℝ} {v w : J} {e k : ℕ}

theorem off_inj (hne : v ≠ w) :
    Set.InjOn (fun i => (a.net.link i v,a.net.link i w)) ↑(a.pairDomain v w) := by
  intro i hi j hj hpair
  obtain ⟨_,hiv,hiw,hoff⟩ := mem_pairDomain.mp hi
  obtain ⟨_,hjv,hjw,_⟩ := mem_pairDomain.mp hj
  obtain ⟨hl,hiL,hvL⟩ := a.net.joins i v (fun e => hiv.ne (congrArg a.rank e))
  obtain ⟨hm,hiM,hwM⟩ := a.net.joins i w (fun e => hiw.ne (congrArg a.rank e))
  obtain ⟨he1,he2⟩ := Prod.mk.inj hpair
  have hjL : j ∈ a.net.link i v := by
    rw [he1]
    exact (a.net.joins j v (fun e => hjv.ne (congrArg a.rank e))).2.1
  have hjM : j ∈ a.net.link i w := by
    rw [he2]
    exact (a.net.joins j w (fun e => hjw.ne (congrArg a.rank e))).2.1
  by_contra hij
  have eq := (a.net.unique hl hiL hjL hij).symm.trans (a.net.unique hm hiM hjM hij)
  rw [← eq] at hwM
  apply hoff
  rw [a.net.unique hl hvL hwM hne]
  exact hiL

theorem pair_large_count (nn : ∀ x, 0 ≤ a.m x) (hne : v ≠ w) (fv : v ∉ T) (fw : w ∉ T)
    (hc : T.card ≤ 3*k) (hs1 : s ≤ 1/4) (cv : (a.around s v).card ≤ e)
    (cw : (a.around s w).card ≤ e) :
    ((a.pairDomain v w \ T).filter fun i =>
      s < a.witnessMass v T i a.m ∧ s < a.witnessMass w T i a.m).card ≤ (e+3*k)^2 := by
  let G := a.pairLines s v T ×ˢ a.pairLines s w T
  have bound : G.card ≤ (e+3*k)^2 := by
    unfold G
    rw [card_product,sq]
    exact Nat.mul_le_mul (pairLines_card hc cv) (pairLines_card hc cw)
  apply le_trans _ bound
  apply card_le_card_of_injOn (fun i => (a.net.link i v,a.net.link i w))
  · intro i hi
    obtain ⟨hm,h1,h2⟩ := mem_filter.mp hi
    obtain ⟨_,hiv,hiw,_⟩ := mem_pairDomain.mp (mem_sdiff.mp hm).1
    exact mem_product.mpr
      ⟨witness_large_mem nn fv (fun e => hiv.ne (congrArg a.rank e)) hs1 h1,
       witness_large_mem nn fw (fun e => hiw.ne (congrArg a.rank e)) hs1 h2⟩
  · exact (off_inj hne).mono fun _ h => (mem_sdiff.mp (mem_filter.mp h).1).1

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.off_inj
#print axioms NTL157.Sweep.Params.pair_large_count
