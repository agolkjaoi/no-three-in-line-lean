import NTL157.TuneChords
import NTL157.TunePicture

/-! A fixed 160 by 160 table, real chords and an angular estimate
on a piecewise affine sweep suffice for the corrected target. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open NoThreeLine

def PixelInputs : Prop :=
  ∃ a : Density, a.Chords ∧ ∃ u w N : ℕ, ∀ n ≥ N,
    ∃ (p : Picture n) (v : Pieces u) (d : Fin w → Wall),
      v.Fits p ∧ a.Covered p.sites d ∧ p.Angular a

theorem geometry_of_pixels (h : PixelInputs) : GeometryInputs := by
  obtain ⟨a,hc,u,w,N,H⟩ := h
  refine ⟨u,max N (max (massStart w) (10^10)),?_⟩
  intro n hn
  obtain ⟨hn₁,hn₂⟩ := max_le_iff.mp hn
  obtain ⟨ht,hl⟩ := max_le_iff.mp hn₂
  obtain ⟨p,v,d,hv,hd,hp⟩ := H n hn₁
  refine ⟨p.raw a,v.mosaic a p,⟨a.sample_mass p.sites hd ht,a.lines hc hl,?_⟩,
    v.to_exact a p hv⟩
  intro x hx
  rw [p.risk a x]
  exact hp x hx

theorem target_of_pixels (h : PixelInputs) : Target157802 :=
  target_of_geometry (geometry_of_pixels h)

end NTL157.Tune

#print axioms NTL157.Tune.geometry_of_pixels
#print axioms NTL157.Tune.target_of_pixels
