import NTL157.RetirePlan
import NTL157.AlarmParts

/-! Pay once per root for retirement, retaining the site-specific rate. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

def retired (s : State J) (v : J) := a.b ≤ s.credit v

def pairEvent (s : State J) (v : J) :=
  ∃ y, 2*a.t < s.Q v y ∨ 2*a.t < s.Q y v

namespace RetireSetup
variable {a} {d e k : ℕ} {M : J → ℝ} (r : a.RetireSetup d e k M)

def records : Records J ↥a.sites where
  records := a.sites.attach
  v := Subtype.val
  tree := fun v => (r.plan v.property).tree

theorem part : a.Part r.records
    (fun x => retRate a.ε a.b a.t (a.m x) (M x) d e k) a.retired := by
  refine ⟨fun z _ => z.property,fun z _ => (r.plan z.property).initial,?_,?_,?_,?_⟩
  · intro x hx
    simp only [records]
    rw [sum_eq_single_of_mem (⟨x,hx⟩ : ↥a.sites) (mem_attach _ _)]
    · rw [if_pos rfl]
      exact le_rfl
    · intro y _ hne
      exact if_neg (fun e => hne (Subtype.ext e))
  · intro l q i hd z _
    exact (r.plan z.property).step q hd
  · intro l q _ z _
    exact (r.plan z.property).nonneg q
  · intro l q he x hx _ ht
    exact ⟨⟨x,hx⟩,mem_attach _ _,rfl,r.covers hx q he ht⟩

end RetireSetup

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.RetireSetup.part
