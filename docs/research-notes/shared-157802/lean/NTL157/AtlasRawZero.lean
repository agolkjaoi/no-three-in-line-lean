import NTL157.AtlasRawWide
import NTL157.ShortResidual
import NTL157.ProxyGroup

/-! # D4. Clear samples eliminate short groups with unequal labels

The period 2001 M and the common draw are those of the original labels.
The proof tests the two actual masses at every slope before averaging.
No coprimality with the label primes is used.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E : Type}
    {a : Design n (2001*M*P) M E}

namespace Labels
variable (l : Labels a) {x : Grid n} {r s : Fin a.q} {k : Code}
    (hr : a.layout.role (first x k) = r) (hs : a.layout.role (last x k) = s)

/-- A short test covering this ordered role pair. It may have a larger
radius or a larger cutoff than the pair requires. -/
structure ShortRange (x : Grid n) (r s : Fin a.q) (b : ℕ) (t : Short.Triple) : Prop where
  pivot : t.c = l.c (a.layout.role x)
  left : t.x = l.c r
  right : t.y = l.c s
  near : 2001 * a.layout.p r * a.layout.k r ≤ t.W
  far : 2001 * a.layout.p s * a.layout.k s ≤ t.W
  short : b ≤ t.J
  other : ¬ (t.x = t.y ∧ t.c = t.x)

variable {u : ZMod (2001*M*P)} {e : E} {t : Short.Triple}

include hr hs in
theorem code_zero (hk : k ∈ a.codes x) (ht : l.ShortRange x r s k.1 t)
    (hu : u ∈ (a.site x).window) (hc : t.Clear ((a.site x).signed u) (l.theta e)) :
    a.codeMean x u e k = 0 := by
  obtain ⟨hp,h₁,h₂⟩ := limits hk
  obtain ⟨_,hy,hz⟩ := l.aligned hr hs hk (by omega)
  have hprim : Short.Primitive t.J k.1 k.2.1 :=
    ⟨hp.pos,Int.ofNat_le.mpr ht.short,hp.index,hp.bound,hp.distinct,hp.reduced⟩
  have hnear : (l.point (first x k) hr).radius ≤ t.W :=
    (l.radius _ hr).trans_le ht.near
  have hfar : (l.point (last x k) hs).radius ≤ t.W :=
    (l.radius _ hs).trans_le ht.far
  rw [l.site x rfl] at hu hc
  rw [l.raw hr hs]
  apply div_eq_zero_iff.mpr
  left
  refine sum_eq_zero fun V _ => ?_
  exact t.clear_mass_zero (l.point x rfl) (l.point (first x k) hr) (l.point (last x k) hs)
    ht.pivot ht.left ht.right hnear hfar l.unit l.theta hu e V (vec M k.2.2) k.1 k.2.1
    hy hz hprim ht.other hc

variable [Fintype E] {j : Tag a.q}

theorem portion_zero (ht : l.ShortRange x j.2.2.1 j.2.2.2 j.1 t)
    (hu : u ∈ (a.site x).window) (hc : t.Clear ((a.site x).signed u) (l.theta e)) :
    a.portion x j u e = 0 := by
  refine sum_eq_zero fun W hw => ?_
  obtain ⟨hk,he⟩ := a.mem_box.mp hw
  have hy := congrArg (fun i : Tag a.q => i.2.2.1) he
  have hz := congrArg (fun i : Tag a.q => i.2.2.2) he
  have h₀ : a.codeMean x u e (j.1,j.2.1,W) = 0 :=
    l.code_zero hy hz (a.kept hk).1 ht hu hc
  rw [h₀, zero_sub, max_eq_left]
  exact neg_nonpos.mpr (by unfold Exceptional.unit; positivity)

theorem local_zero {F : Type} (p : l.Phase F)
    {d : Short.Batch} {f : Proxy a.q M} (i : Fin d.m)
    (ht : l.ShortRange x j.2.2.1 j.2.2.2 j.1 (d.triple i))
    (hf : ∀ z θ, f j z θ = 0) :
    a.LocalTest p.split d x f j := by
  apply a.direct
  intro u hu e hc
  have hl : (d.triple i).Clear ((a.site x).signed u) (l.theta e) := by
    rw [p.value]
    exact hc i
  rw [l.portion_zero ht hu hl,hf]

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.code_zero
#print axioms NTL157.GridLine.Design.Labels.portion_zero
#print axioms NTL157.GridLine.Design.Labels.local_zero
