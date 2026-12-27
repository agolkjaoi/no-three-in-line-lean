import NTL157.AngleFinish
import NTL157.TuneTransfer
import NTL157.AngleReal

/-! The large-board statement needs one finite enclosure per pivot.
The logarithmic endpoint error is absorbed uniformly, with no uniform
bound on the number of bins within that enclosure. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

open Tune Filter

variable {n u : ℕ}

def Pivot (a : Density) (p : Picture n) (v : Pieces u) (x : Grid n) : Prop :=
  ∃ R : (c : Chart) → Fin u → Region x c,
    (∀ c i y, y ∈ p.sites → v.region i y → earlier p.phase p.value y x →
      (centre y.1, centre y.2) ∈ (R c i).set) ∧
    Enclosed a v (fun c i => (R c i).sheet) (p.role x)

theorem Pivot.certified {a : Density} {p : Picture n} {v : Pieces u} {x : Grid n}
    (h : Pivot a p v x) : Certified a p v x := by
  obtain ⟨R,hr,he⟩ := h
  exact ⟨fun c i => (R c i).sheet,fun c i => (R c i).reaches (hr c i),he⟩

theorem risk_of_pivots (a : Density) (p : Picture n) (v : Pieces u) (h : v.Fits p)
    (hl : 480000*(u:ℝ)^2/Slack.gamma ≤ Real.log n)
    (hp : ∀ x ∈ p.sites, Pivot a p v x) : p.Angular a := by
  intro x hx
  have hs := (div_le_iff₀ Slack.gamma_pos).mp hl
  exact (risk_estimate a p v x h (hp x hx).certified).trans (by linarith only [hs])

def Inputs : Prop :=
  ∃ a : Density, a.Chords ∧ ∃ u w N : ℕ, ∀ n ≥ N,
    ∃ (p : Picture n) (v : Pieces u) (d : Fin w → Wall),
      v.Fits p ∧ a.Covered p.sites d ∧ ∀ x ∈ p.sites, Pivot a p v x

theorem pixels_of_angles (h : Inputs) : PixelInputs := by
  obtain ⟨a,ha,u,w,N,H⟩ := h
  have ht : Tendsto (fun n : ℕ => Real.log n) atTop atTop :=
    Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop
  obtain ⟨N₀,h₀⟩ := eventually_atTop.mp
    (ht.eventually (eventually_ge_atTop (480000*(u:ℝ)^2/Slack.gamma)))
  refine ⟨a,ha,u,w,max N N₀,?_⟩
  intro n hn
  obtain ⟨h₁,h₂⟩ := max_le_iff.mp hn
  obtain ⟨p,v,d,hv,hd,hp⟩ := H n h₁
  exact ⟨p,v,d,hv,hd,risk_of_pivots a p v hv (h₀ n h₂) hp⟩

theorem target_of_angles (h : Inputs) : Target157802 :=
  target_of_pixels (pixels_of_angles h)

end NTL157.Angle

#print axioms NTL157.Angle.Pivot.certified
#print axioms NTL157.Angle.risk_of_pivots
#print axioms NTL157.Angle.pixels_of_angles
#print axioms NTL157.Angle.target_of_angles
