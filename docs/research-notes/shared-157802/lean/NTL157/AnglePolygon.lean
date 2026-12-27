import NTL157.AngleLength
import NTL157.AngleRoles
import NTL157.AngleTarget

/-! Remove the choice of covering regions from the angular input.
Only the weighted chord in each role enters the quadratic test. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

open Tune

variable {n u : ℕ} (a : Density) (p : Picture n) (v : Pieces u) (x : Grid n)

def chords (c : Chart) (r : Table.Role) (t : ℝ) :=
  ∑ i ∈ univ.filter (fun i => v.role i = r), a.g (v.cell i)*(region p v x c i).chord t

def Budget (r : Table.Role) (J : Chart → Table.Role → ℝ → ℝ) : Prop :=
  ∃ C : Chart → ℝ, (∀ c, Bins (roleEnergy r (J c)) 0 1 (C c)) ∧
    ∑ c, C c ≤ 2*Slack.Q0*Table.alpha r

theorem priced_pivot (hv : v.Fits p) (h : Budget (p.role x) (chords a p v x)) :
    Pivot a p v x := by
  obtain ⟨C,hc,ht⟩ := h
  refine ⟨region p v x,fun _ i y _ hy he => poly_contains p v hv x i y hy he,C,?_,ht⟩
  intro c
  rw [funext (role_identity a v (fun i => (region p v x c i).sheet) (p.role x))]
  exact hc c

def PolygonInputs : Prop :=
  ∃ a : Density, a.Chords ∧ ∃ u w N : ℕ, ∀ n ≥ N,
    ∃ (p : Picture n) (v : Pieces u) (d : Fin w → Wall),
      v.Fits p ∧ a.Covered p.sites d ∧
        ∀ x ∈ p.sites, Budget (p.role x) (chords a p v x)

theorem target_of_polygons (h : PolygonInputs) : Target157802 := by
  apply target_of_angles
  obtain ⟨a,ha,u,w,N,H⟩ := h
  refine ⟨a,ha,u,w,N,?_⟩
  intro n hn
  obtain ⟨p,v,d,hv,hd,hp⟩ := H n hn
  exact ⟨p,v,d,hv,hd,fun x hx => priced_pivot a p v x hv (hp x hx)⟩

end NTL157.Angle

#print axioms NTL157.Angle.priced_pivot
#print axioms NTL157.Angle.target_of_polygons
