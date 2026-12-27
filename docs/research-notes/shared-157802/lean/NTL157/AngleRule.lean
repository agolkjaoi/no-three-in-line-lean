import NTL157.AngleBase

/-! A positive evaluation on a bin. Its interval guarantee is needed only
at specified endpoints and does not assume any regularity of the function. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

structure Rule where
  eval : (ℝ → ℝ) → ℝ
  add : ∀ f g, eval (fun t => f t + g t) = eval f + eval g
  scale : ∀ (c : ℝ) f, eval (fun t => c * f t) = c * eval f

def cover (a b t : ℝ) : ℝ := if a ≤ t ∧ t ≤ b then 1 else 0

def Cut (s : Finset ℝ) (l r a : ℝ) : Prop := l < a → a < r → a ∈ s

structure Samples (s : Finset ℝ) (l r : ℝ) (A : Rule) : Prop where
  mono : ∀ f g, (∀ t, l < t → t < r → f t ≤ g t) → A.eval f ≤ A.eval g
  span : ∀ a b, Cut s l r a → Cut s l r b →
    min r b - max l a ≤ A.eval (cover a b)

variable {s : Finset ℝ} {l r x : ℝ} {A B : Rule}

theorem Rule.zero (A : Rule) : A.eval (fun _ => 0) = 0 := by
  simpa using A.scale 0 (fun _ => 1)

theorem Rule.sum (A : Rule) {ι : Type} (S : Finset ι) (f : ι → ℝ → ℝ) :
    A.eval (fun t => ∑ i ∈ S, f i t) = ∑ i ∈ S, A.eval (f i) := by
  induction S using Finset.induction_on with
  | empty => simp [A.zero]
  | @insert i S hi ih =>
    simp only [sum_insert hi]
    rw [A.add (f i) (fun t => ∑ j ∈ S, f j t), ih]

theorem Samples.nn (ha : Samples s l r A) {f : ℝ → ℝ}
    (hf : ∀ t, l < t → t < r → 0 ≤ f t) : 0 ≤ A.eval f :=
  A.zero.symm.le.trans (ha.mono _ f hf)

theorem Samples.cover_nn (ha : Samples s l r A) (a b : ℝ) : 0 ≤ A.eval (cover a b) :=
  ha.nn fun _ _ _ => by unfold cover; split <;> norm_num

def join (A B : Rule) : Rule where
  eval f := A.eval f + B.eval f
  add f g := by rw [A.add,B.add]; ring
  scale c f := by rw [A.scale,B.scale,mul_add]

theorem Samples.joined (ha : Samples s l x A) (hb : Samples s x r B)
    (hl : l < x) (hr : x < r) : Samples s l r (join A B) := by
  constructor
  · intro f g h
    exact add_le_add (ha.mono f g fun t h₁ h₂ => h t h₁ (h₂.trans hr))
      (hb.mono f g fun t h₁ h₂ => h t (hl.trans h₁) h₂)
  intro a b ca cb
  change _ ≤ A.eval _ + B.eval _
  have left := ha.span a b (fun h i => ca h (i.trans hr)) (fun h i => cb h (i.trans hr))
  have right := hb.span a b (fun h i => ca (hl.trans h) i) (fun h i => cb (hl.trans h) i)
  rcases le_or_gt x a with he|he
  · rw [max_eq_right he] at right
    rw [max_eq_right (hl.le.trans he)]
    exact right.trans (le_add_of_nonneg_left (ha.cover_nn _ _))
  rcases le_or_gt b x with hf|hf
  · rw [min_eq_right hf] at left
    rw [min_eq_right (hf.trans hr.le)]
    exact left.trans (le_add_of_nonneg_right (hb.cover_nn _ _))
  rw [min_eq_left hf.le] at left
  rw [max_eq_left he.le] at right
  linarith only [left,right]

end NTL157.Angle

#print axioms NTL157.Angle.Rule.sum
#print axioms NTL157.Angle.Samples.nn
#print axioms NTL157.Angle.Samples.joined
