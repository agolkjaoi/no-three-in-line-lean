import NTL157.TuneDesign
import NTL157.RayPatches

/-! Geometry of the support before assigning any labels or primes. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open NoThreeLine GridLine GridLine.Design

structure Mosaic (n u : ℕ) where
  sides : Fin u → List Face
  keys : Fin u → List AffineKey
  deadline : Grid n → List ℝ
  role : Fin u → Table.Role
  mass : Fin u → ℝ

variable {n u : ℕ} (v : Mosaic n u) (b : Raw n)

def Mosaic.region (i : Fin u) (p : Grid n) := ∀ f ∈ v.sides i, f.holds p

structure Mosaic.Exact : Prop where
  partition : ∀ p, (∃ i, v.region i p) ↔ p ∈ b.sites
  unique : ∀ p i j, v.region i p → v.region j p → i = j
  roles : ∀ i p, v.region i p → b.role p = v.role i
  masses : ∀ i p, v.region i p → b.b p = v.mass i
  clock : ∀ x ∈ b.sites, ∀ i p, v.region i p →
    (prior (v.keys i) p (v.deadline x) ↔ b.rank p < b.rank x)

namespace Sample
variable {M P : ℕ} [Fact M.Prime] [NeZero P] {F : Type} {s : Setup n M}
    (e : Sample s P F)

def patches : (e.design b).Patches u := ⟨v.sides,v.keys,v.deadline,v.role,v.mass⟩

theorem exact_patches (hv : v.Exact b) : (e.patches v b).Exact :=
  ⟨hv.partition,hv.unique,hv.roles,hv.masses,hv.clock⟩

end Sample

end NTL157.Tune

#print axioms NTL157.Tune.Sample.exact_patches
