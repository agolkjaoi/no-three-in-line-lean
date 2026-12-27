import NTL157.TuneGeometry
import NTL157.TuneMosaic
import NTL157.TuneSetup
import NTL157.TuneSample

/-! The number of cells is fixed before taking n large. Their geometry,
the rank, and the masses may vary with n. No prime, filter, slope
distribution, exponent bounds or tunable arithmetic witnesses remain. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open GridLine

def GeometryInputs : Prop :=
  ∃ u N : ℕ, ∀ n ≥ N, ∃ (b : Raw n) (v : Mosaic n u), b.Geometry ∧ v.Exact b

theorem experiments (h : GeometryInputs) : DiscountInputs := by
  obtain ⟨u,N,g⟩ := h
  obtain ⟨f⟩ := sieve_exists u
  obtain ⟨N₀,hf⟩ := f.eventually_large
  refine ⟨max N N₀,?_⟩
  intro n hn
  obtain ⟨hn₁,hn₂⟩ := max_le_iff.mp hn
  obtain ⟨b,v,hb,hv⟩ := g n hn₁
  have hl := hf n hn₂
  obtain ⟨M,hp,⟨s⟩⟩ := hl.setup_exists
  obtain ⟨P,nz,F,ff,nf,⟨e⟩⟩ := s.sample_exists
  exact ⟨P,M,nz,hp,ZMod M × F,inferInstance,inferInstance,
    e.design b,e.labels b,F,ff,e.phase b,id,u,e.patches v b,cuts n,motion n f,
    e.discounted b hl hb,e.exact_patches v b hv,e.per_role b hl⟩

theorem target_of_geometry (h : GeometryInputs) : Target157802 :=
  target_of_discount (experiments h)

end NTL157.Tune

#print axioms NTL157.Tune.experiments
#print axioms NTL157.Tune.target_of_geometry
