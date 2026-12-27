import NTL157.PairPlan
import NTL157.RetirePart

/-! Sum over partners at a fixed root. Each record pays for the
credit at its first center. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

def pairKeys := (a.sites ×ˢ a.sites).filter fun z => z.1 ≠ z.2

namespace PairSetup
variable {a} {k : ℕ} {M : ℝ} (r : a.PairSetup k M)

def records : Records J ↥a.pairKeys where
  records := a.pairKeys.attach
  v := fun z => z.val.1
  tree := fun z =>
    let hz := mem_filter.mp z.property
    let hs := mem_product.mp hz.1
    (r.plan hs.1 hs.2 hz.2).tree

include r in
theorem fee_nn : 0 ≤ pairFee a.ε a.t M k :=
  mul_nonneg (Real.exp_pos _).le (pow_nonneg (div_nonneg r.size r.fit.pos.le) _)

theorem cost (x : J) (hx : x ∈ a.sites) :
    (∑ i ∈ r.records.records, if r.records.v i = x then (r.records.tree i).rate
      else 0) ≤ a.sites.card * pairFee a.ε a.t M k := by
  let g (z : J × J) := if z.1 = x then pairFee a.ε a.t M k else 0
  change (∑ z ∈ a.pairKeys.attach, g z.val) ≤ _
  rw [sum_attach]
  have nn : ∀ z, 0 ≤ g z := fun z => by
    unfold g
    split
    · exact r.fee_nn
    · exact le_rfl
  have sub : a.pairKeys ⊆ a.sites ×ˢ a.sites := filter_subset _ _
  apply (sum_le_sum_of_subset_of_nonneg sub (fun z _ _ => nn z)).trans
  rw [sum_product,sum_eq_single_of_mem x hx]
  · simp [g]
  · intro y _ hne
    simp [g,hne]

theorem part : a.Part r.records
    (fun _ => a.sites.card * pairFee a.ε a.t M k) a.pairEvent := by
  refine ⟨?_,?_,fun x hx => r.cost x hx,?_,?_,?_⟩
  · intro z _
    exact (mem_product.mp (mem_filter.mp z.property).1).1
  · intro z _
    exact (r.plan _ _ _).initial
  · intro l q i hd z _
    exact (r.plan _ _ _).step q hd
  · intro l q _ z _
    exact (r.plan _ _ _).nonneg q
  · rintro l q he v hv _ ⟨w,hw⟩
    have hq : 2*a.t < (a.run l).Q v w := hw.elim id (fun h => h.trans_eq (q.Q_symm w v))
    have pos : 0 < 2*a.t := by linarith only [r.fit.pos]
    obtain ⟨_,hs,hne⟩ := q.pair_support r.fit (pos.trans hq)
    let z : ↥a.pairKeys := ⟨(v,w),mem_filter.mpr ⟨mem_product.mpr ⟨hv,hs⟩,hne⟩⟩
    exact ⟨z,mem_attach _ _,rfl,r.covers hv hs hne q he hq⟩

end PairSetup

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.PairSetup.fee_nn
#print axioms NTL157.Sweep.Params.PairSetup.cost
#print axioms NTL157.Sweep.Params.PairSetup.part
