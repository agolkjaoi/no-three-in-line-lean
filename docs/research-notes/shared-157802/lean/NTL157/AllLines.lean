import NTL157.AlarmParts
import NTL157.LineAlarm

/-! All line alarms for all roots, with the actual local rate. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J)

def lineKeys :=
  (a.sites ×ˢ a.net.lines).filter fun z => z.1 ∈ z.2

def oneRate (k : ℕ) (L : Finset J) :=
  Real.exp (a.smallJ k) * (a.A L / ((1+a.ε/8)*a.A L + a.t))^k

def allRate (k : ℕ) (x : J) :=
  ∑ L ∈ a.net.lines.filter (fun L => x ∈ L), a.oneRate k L

structure LineSetup (k : ℕ) : Prop where
  fit : a.Fit
  zero : ∀ x, x ∉ a.sites → a.m x = 0
  depth : 0 < k
  scale : 3*(k:ℝ)*a.b ≤ a.t

namespace LineSetup
variable {a} {k : ℕ} (u : a.LineSetup k)

include u in
theorem atKey (z : ↥a.lineKeys) : a.RootLine z.val.1 z.val.2 k := by
  obtain ⟨hb,ht⟩ := mem_filter.mp z.property
  exact ⟨u.fit,u.zero,(mem_product.mp hb).1,(mem_product.mp hb).2,ht,u.depth,u.scale⟩

def penalties : Records J ↥a.lineKeys where
  records := a.lineKeys.attach
  v := fun z => z.val.1
  tree := fun z => (u.atKey z).data.tree

theorem cost (x : J) (hx : x ∈ a.sites) :
    (∑ i ∈ u.penalties.records, if u.penalties.v i = x then (u.penalties.tree i).rate
      else 0) = a.allRate k x := by
  let g (z : J × Finset J) := if z.1 = x then a.oneRate k z.2 else 0
  change (∑ z ∈ a.lineKeys.attach, g z.val) = _
  rw [sum_attach,lineKeys,sum_filter,sum_product]
  rw [sum_eq_single_of_mem x hx]
  · simp [g,allRate,sum_filter]
  · intro y _ hne
    simp [g,hne]

theorem part : a.Part u.penalties (a.allRate k) a.lineEvent := by
  refine ⟨fun z _ => (u.atKey z).site,fun z _ => (u.atKey z).initial,
    fun x hx => (u.cost x hx).le,?_,?_,?_⟩
  · intro l q i hd z _
    exact (u.atKey z).step q hd
  · intro l q _ z _
    exact (u.atKey z).nonneg q
  · rintro l q he x hx _ ⟨L,hl,hxL,hS⟩
    let z : ↥a.lineKeys := ⟨(x,L),mem_filter.mpr ⟨mem_product.mpr ⟨hx,hl⟩,hxL⟩⟩
    exact ⟨z,mem_attach _ _,rfl,(u.atKey z).covers q he hS⟩

theorem certificate {R : Type} {P : Records J R} {r : J → ℝ} {loss : ℝ}
    (q : a.Part P r a.otherEvent)
    (budget : ∀ x ∈ a.sites, a.allRate k x + r x ≤ loss) :
    a.Certificate loss (merge u.penalties P) :=
  u.part.finish_two q budget

end LineSetup
end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.LineSetup.cost
#print axioms NTL157.Sweep.Params.LineSetup.part
#print axioms NTL157.Sweep.Params.LineSetup.certificate
