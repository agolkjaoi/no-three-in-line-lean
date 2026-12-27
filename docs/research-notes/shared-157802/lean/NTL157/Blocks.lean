import NTL157.Penalty

/-! Witness blocks with a trial and a set of earlier successes.
The label retains multiplicity if two choices produce the same sets. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep
open Finset Score
open scoped Classical

structure BlockNode (J B : Type) where
  label : Option B
  U : Finset J
  V : Finset J

structure Rules (J B : Type) [DecidableEq J] where
  first : B → J
  marks : B → Finset J
  choices : Finset J → Finset J → Finset B
  valid : ℕ → Finset J → Finset J → Prop
  base : valid 0 ∅ ∅
  move : ∀ d U V, valid d U V → ∀ z ∈ choices U V,
    first z ∉ U ∧ Disjoint (marks z) V ∧
    valid (d+1) (insert (first z) U) (marks z ∪ V)

namespace Rules
variable {J B : Type} [DecidableEq J] (r : Rules J B)

def root (J B : Type) : BlockNode J B := ⟨none,∅,∅⟩

def push (x : BlockNode J B) (z : B) : BlockNode J B :=
  ⟨some z,insert (r.first z) x.U,r.marks z ∪ x.V⟩

def children (x : BlockNode J B) :=
  (r.choices x.U x.V).image (r.push x)

def weight (w : ℝ) (f g : J → ℝ) (x : BlockNode J B) :=
  w * (∏ i ∈ x.U, f i) * (∏ j ∈ x.V, g j)

def branch (f g : J → ℝ) (U V : Finset J) :=
  ∑ z ∈ r.choices U V, f (r.first z) * ∏ j ∈ r.marks z, g j

theorem traverse {node leaf : BlockNode J B → Prop} {k : ℕ}
    (step : ∀ d (x : BlockNode J B), r.valid d x.U x.V → d < k → node x)
    (last : ∀ x : BlockNode J B, r.valid k x.U x.V → leaf x) :
    throughout r.children node leaf k (root J B) := by
  suffices ∀ h d (x : BlockNode J B), d+h = k → r.valid d x.U x.V →
      throughout r.children node leaf h x from this k 0 _ (zero_add k) r.base
  intro h
  induction h with
  | zero =>
    intro d x he hx
    exact last _ (by simpa only [← he, Nat.add_zero] using hx)
  | succ h ih =>
    intro d x he hx
    refine ⟨step d x hx (by omega),?_⟩
    intro y hy
    obtain ⟨z,hz,rfl⟩ := mem_image.mp hy
    exact ih (d+1) _ (by omega) (r.move d _ _ hx z hz).2.2

theorem branch_eq (w : ℝ) (f g : J → ℝ) {d : ℕ} {x : BlockNode J B}
    (hx : r.valid d x.U x.V) :
    (∑ y ∈ r.children x, weight w f g y) =
      r.branch f g x.U x.V * weight w f g x := by
  have inj : Set.InjOn (r.push x) ↑(r.choices x.U x.V) := by
    intro y _ z _ h
    exact Option.some.inj (congrArg BlockNode.label h)
  rw [children,sum_image inj,branch,sum_mul]
  refine sum_congr rfl fun z hz => ?_
  have hs := r.move d _ _ hx z hz
  simp only [push,weight,prod_insert hs.1,prod_union hs.2.1]
  ring

end Rules
end NTL157.Sweep

#print axioms NTL157.Sweep.Rules.traverse
#print axioms NTL157.Sweep.Rules.branch_eq
