import NTL157.AnglePoly

/-! The least admissible nonnegative radial span. Taking the supremum
handles empty, singleton and half-open cuts without choosing endpoints. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

open Tune

variable {n u : ℕ}

def rayAt (z : ℝ × ℝ) (c : Chart) (t s : ℝ) : ℝ × ℝ :=
  (z.1 + s * (if c.2 then -1 else 1) * (if c.1 then 1 else t),
   z.2 + s * (if c.1 then t else 1))

def lengths (z : ℝ × ℝ) (c : Chart) (P : Set (ℝ × ℝ)) (t : ℝ) : Set ℝ :=
  insert 0 {d | ∃ a b, rayAt z c t a ∈ P ∧ rayAt z c t b ∈ P ∧ d = b-a}

def spanLength (z : ℝ × ℝ) (c : Chart) (P : Set (ℝ × ℝ)) (t : ℝ) : ℝ :=
  sSup (lengths z c P t)

def boxed (P : Set (ℝ × ℝ)) : Prop :=
  ∀ z ∈ P, z.1 ∈ Set.Icc (0:ℝ) 1 ∧ z.2 ∈ Set.Icc (0:ℝ) 1

variable {P : Set (ℝ × ℝ)} (z : ℝ × ℝ) (c : Chart) (t : ℝ)

theorem lengths_bound (h : boxed P) : (1:ℝ) ∈ upperBounds (lengths z c P t) := by
  intro d hd
  rcases Set.mem_insert_iff.mp hd with rfl|⟨a,b,ha,hb,rfl⟩
  · exact zero_le_one
  obtain ⟨⟨h₁,h₂⟩,h₃,h₄⟩ := h _ ha
  obtain ⟨⟨h₅,h₆⟩,h₇,h₈⟩ := h _ hb
  rcases c with ⟨k,l⟩
  cases k <;> cases l <;>
    norm_num [rayAt] at h₁ h₂ h₃ h₄ h₅ h₆ h₇ h₈ <;> linarith

theorem spanLength_nn (h : boxed P) : 0 ≤ spanLength z c P t :=
  le_csSup ⟨1,lengths_bound z c t h⟩ (Set.mem_insert _ _)

theorem spanLength_ge (h : boxed P) (a b : ℝ)
    (ha : rayAt z c t a ∈ P) (hb : rayAt z c t b ∈ P) : b-a ≤ spanLength z c P t :=
  le_csSup ⟨1,lengths_bound z c t h⟩ (Set.mem_insert_iff.mpr (.inr ⟨a,b,ha,hb,rfl⟩))

theorem spanLength_le {B : ℝ} (hB : 0 ≤ B)
    (h : ∀ a b : ℝ, rayAt z c t a ∈ P → rayAt z c t b ∈ P → b-a ≤ B) :
    spanLength z c P t ≤ B := by
  apply csSup_le ⟨0,Set.mem_insert _ _⟩
  intro d hd
  rcases Set.mem_insert_iff.mp hd with rfl|⟨a,b,ha,hb,rfl⟩
  · exact hB
  · exact h a b ha hb

theorem poly_boxed (p : Picture n) (v : Pieces u) (x : Grid n) (i : Fin u) :
    boxed (poly p v x i) := fun _ hz => ⟨hz.1,hz.2.1⟩

def region (p : Picture n) (v : Pieces u) (x : Grid n) (c : Chart) (i : Fin u) :
    Region x c where
  set := poly p v x i
  convex := poly_convex p v x i
  chord := spanLength (centre x.1,centre x.2) c (poly p v x i)
  nn t _ _ := spanLength_nn _ c t (poly_boxed p v x i)
  span t _ _ a b := spanLength_ge (centre x.1,centre x.2) c t (poly_boxed p v x i) a b

end NTL157.Angle

#print axioms NTL157.Angle.lengths_bound
#print axioms NTL157.Angle.spanLength_nn
#print axioms NTL157.Angle.spanLength_ge
#print axioms NTL157.Angle.spanLength_le
#print axioms NTL157.Angle.poly_boxed
#print axioms NTL157.Angle.region
