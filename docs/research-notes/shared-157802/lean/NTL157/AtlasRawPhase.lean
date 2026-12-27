import NTL157.AtlasRaw

/-! # D4. Exact product in the nonzero determinant case

The phase factorization is shared by the entire board. The quadratic
forms are allowed to be correlated across sites. They need only be
constant in the phase coordinate.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane
open scoped Classical

variable {n B M P : ℕ} [Fact M.Prime] [NeZero B] [NeZero P] {E : Type}
    {a : Design n (B*M*P) M E}

namespace Labels
variable (l : Labels a) {x : Grid n} {r s : Fin a.q} {k : Code}
    (hr : a.layout.role (first x k) = r) (hs : a.layout.role (last x k) = s)

/-- Split off the phase once, independently of the chosen pair. -/
structure Phase (F : Type) where
  split : E ≃ ZMod M × F
  value : ∀ e, l.theta e = (split e).1
  fixed : ∀ y t j, l.quad y (split.symm (j,t)) = l.quad y (split.symm (0,t))

variable {F : Type} (d : l.Phase F)

omit [NeZero B] [NeZero P] in
theorem fixed_delta (y : Grid n) (h : a.layout.role y = r) (x : Grid n) (t : F) (j : ZMod M) :
    Distinct.delta (l.point x rfl) (l.point y h) (d.split.symm (j,t)) =
      Distinct.delta (l.point x rfl) (l.point y h) (d.split.symm (0,t)) := by
  simp only [Distinct.delta,point,d.fixed y t j,d.fixed x t j]

def frequency (z r s : Fin a.q) (b : ℕ) (i : ℤ) : ZMod M :=
  b*((l.c z:ZMod M)-l.c r)-i*((l.c z:ZMod M)-l.c s)

include d hr hs in
theorem distinct [Fintype E] [Nonempty E] [Fintype F]
    (hk : k ∈ a.codes x) (hm : n < M)
    (hf : l.frequency (a.layout.role x) r s k.1 k.2.1 ≠ 0) :
    Partner.avg (a.site x) (fun u e => a.codeMean x u e k) =
      (a.site (first x k)).b * (a.site (last x k)).b := by
  letI : NeZero (a.layout.p r) := ⟨(a.layout.pos r).ne'⟩
  letI : NeZero (a.layout.p s) := ⟨(a.layout.pos s).ne'⟩
  obtain ⟨hD,hy,hz⟩ := l.aligned hr hs hk hm
  rw [Int.cast_natCast] at hz
  rw [l.site x rfl]
  simp_rw [l.raw hr hs]
  refine Distinct.raw_mean (l.point x rfl) (l.point (first x k) hr)
    (l.point (last x k) hs) l.unit l.theta d.split ?_
  refine ⟨?_,?_,d.value,l.fixed_delta d _ hr x,l.fixed_delta d _ hs x,
    vec M k.2.2,k.2.1,k.1,hD,hy,hz,hf⟩
  · exact Dvd.intro (a.layout.k r) (l.radius _ hr).symm
  · exact Dvd.intro (a.layout.k s) (l.radius _ hs).symm

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.fixed_delta
#print axioms NTL157.GridLine.Design.Labels.distinct
