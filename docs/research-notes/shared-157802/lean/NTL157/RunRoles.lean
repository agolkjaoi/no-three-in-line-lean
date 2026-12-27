import NTL157.RunMotion

/-! In the finite D5 tests the pivot occurs only through its role.
A single representative of each occupied role suffices. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {x : Grid n}

namespace Motion

variable {l : a.Labels} {g : Cuts a.q} {m : Motion a.q}

theorem Valid.same (h : m.Valid l x g u) {y : Grid n}
    (he : a.layout.role x = a.layout.role y) : m.Valid l y g u := by
  have hr : (a.site x).radius = (a.site y).radius := by
    rw [a.layout.rad,a.layout.rad,he]
  refine ⟨h.cuts,?_,h.sieve,h.divisible,h.moves,h.minError,h.maxError,h.level,
    ?_,h.relative,h.enough,h.padding,h.fee⟩
  · refine ⟨h.short.modulus,?_,?_,?_⟩
    · simpa only [Labels.shortTriple,he,hr] using h.short.separated
    · simpa only [Labels.shortTriple,he,hr] using h.short.strict
    · simpa only [Labels.shortTriple,he,hr] using h.short.cap
  · simpa only [rule, Labels.phases,he,hr] using h.checks

def PerRole (l : a.Labels) (G : Fin a.q → Cuts a.q) (H : Fin a.q → Motion a.q)
    (u : ℕ) : Prop :=
  ∀ i ∈ a.sites.image a.layout.role, ∃ v ∈ a.sites, a.layout.role v = i ∧
    (H i).Valid l v (G i) u

theorem PerRole.at_site {G : Fin a.q → Cuts a.q} {H : Fin a.q → Motion a.q}
    (h : PerRole l G H u) (hx : x ∈ a.sites) :
    (H (a.layout.role x)).Valid l x (G (a.layout.role x)) u := by
  obtain ⟨_,_,he,ht⟩ := h _ (mem_image_of_mem a.layout.role hx)
  exact ht.same he

end Motion

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Motion.Valid.same
#print axioms NTL157.GridLine.Design.Motion.PerRole.at_site
