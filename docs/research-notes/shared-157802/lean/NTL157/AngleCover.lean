import NTL157.AngleStatic
import NTL157.AngleTriangle

/-! Finite pivot covers. Different leaves may use different subdivisions
or share their total chord. The cost test applies after summing all four
charts with the same barycentric weights. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

open Tune

variable {u w m : ℕ}

structure Tile where
  x : Fin 3 → ℝ
  y : Fin 3 → ℝ
  role : Table.Role
  Q : Fin 3 → Fin 3 → ℝ

def Tile.atWeights (D : Tile) (b : Fin 3 → ℝ) := (blend b D.x,blend b D.y)

def Tile.passes (D : Tile) : Prop :=
  ∀ i j, i ≤ j → D.Q i j + D.Q j i ≤ 2 * (2*Slack.Q0*Table.alpha D.role)

def Tile.encloses (D : Tile) (P : Plan u) (a : Density) : Prop :=
  ∀ b : Fin 3 → ℝ, (∀ i, 0 ≤ b i) → ∑ i, b i = 1 →
    ∀ z, D.atWeights b = z → interior z → (∃ i, estate P.v i z) → P.role z = D.role →
      ∃ C : Chart → ℝ, (∀ c, Bins (roleEnergy D.role (P.J a z c)) 0 1 (C c)) ∧
        ∑ c, C c ≤ ∑ i, ∑ j, b i*b j*D.Q i j

def Plan.covers (P : Plan u) (T : Fin m → Tile) : Prop :=
  ∀ z, interior z → (∃ i, estate P.v i z) →
    ∃ (k : Fin m) (b : Fin 3 → ℝ), (∀ i, 0 ≤ b i) ∧ ∑ i, b i = 1 ∧
      (T k).atWeights b = z ∧ P.role z = (T k).role

theorem Plan.from_tiles (P : Plan u) (a : Density) (T : Fin m → Tile)
    (h : P.covers T) (hc : ∀ k, (T k).encloses P a) (hp : ∀ k, (T k).passes) :
    P.priced a := by
  intro z hz hs
  obtain ⟨k,b,hb,he,hz',hr⟩ := h z hz hs
  obtain ⟨C,hn,ht⟩ := hc k b hb he z hz' hz hs hr
  rw [hr]
  exact ⟨C,hn,ht.trans (triangle_six hb he _ (hp k))⟩

theorem target_of_tiles (a : Density) (ha : a.Chords) (P : Plan u) (d : Fin w → Wall)
    (hf : P.full a d) (T : Fin m → Tile) (h : P.covers T)
    (hc : ∀ k, (T k).encloses P a) (hp : ∀ k, (T k).passes) :
    Target157802 :=
  P.target a ha d hf (P.from_tiles a T h hc hp)

end NTL157.Angle

#print axioms NTL157.Angle.Plan.from_tiles
#print axioms NTL157.Angle.target_of_tiles
