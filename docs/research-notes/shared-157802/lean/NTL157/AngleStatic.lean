import NTL157.AnglePolygon
import NTL157.AnglePlanFit
import NTL157.AnglePlanCut

/-! A conditional theorem on one fixed unit square. Its input contains
no sequence of boards, asymptotic estimates or probabilistic assumptions. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

open Tune

variable {n u w : ℕ} (P : Plan u) (a : Density)

def Plan.J (z : ℝ × ℝ) (c : Chart) (r : Table.Role) (t : ℝ) :=
  ∑ i ∈ univ.filter (fun i => P.v.role i = r),
    a.g (P.v.cell i) * spanLength z c (P.zone z i) t

theorem Plan.J_nn (z : ℝ × ℝ) (c : Chart) (r : Table.Role) (t : ℝ) :
    0 ≤ P.J a z c r t := by
  refine sum_nonneg fun i _ => mul_nonneg (a.nonneg _) (spanLength_nn z c t ?_)
  exact fun _ hw => ⟨hw.1,hw.2.1⟩

theorem Plan.chords_eq (x : Grid n) :
    chords a (P.picture n) (liftPieces n P.v) x = P.J a (mid x) := by
  funext c r t
  unfold chords Plan.J
  refine sum_congr rfl fun i _ => ?_
  change a.g (P.v.cell i) * spanLength (mid x) c
    (poly (P.picture n) (liftPieces n P.v) x i) t = _
  rw [P.poly_eq]

def Plan.priced : Prop :=
  ∀ z, interior z → (∃ i, estate P.v i z) → Budget (P.role z) (P.J a z)

def StaticInputs : Prop :=
  ∃ a : Density, a.Chords ∧ ∃ (u w : ℕ) (P : Plan u) (d : Fin w → Wall),
    P.full a d ∧ P.priced a

theorem polygons_of_static (h : StaticInputs) : PolygonInputs := by
  obtain ⟨a,ha,u,w,P,d,hf,hp⟩ := h
  refine ⟨a,ha,u,w,0,?_⟩
  intro n _
  obtain ⟨b,hb⟩ := P.cover a d hf n
  refine ⟨P.picture n,liftPieces n P.v,b,P.fits n,hb,?_⟩
  intro x hx
  rw [P.chords_eq]
  exact hp _ (mid_interior x) (mem_filter.mp hx).2

theorem target_of_static (h : StaticInputs) : Target157802 :=
  target_of_polygons (polygons_of_static h)

theorem Plan.target (ha : a.Chords) (d : Fin w → Wall) (hf : P.full a d)
    (hp : P.priced a) : Target157802 :=
  target_of_static ⟨a,ha,u,w,P,d,hf,hp⟩

end NTL157.Angle

#print axioms NTL157.Angle.Plan.J_nn
#print axioms NTL157.Angle.Plan.chords_eq
#print axioms NTL157.Angle.polygons_of_static
#print axioms NTL157.Angle.target_of_static
#print axioms NTL157.Angle.Plan.target
