import NTL157.OverlapCases

/-! A single phase predicate for all coefficient domains belonging to
the same label and width triple. All tests are deterministic. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift
open Finset
open scoped Classical

structure Rule where
  B : ℕ
  Q : ℕ
  A : ℕ
  r : ℕ
  X : ℤ
  Y : ℤ
  x : ℤ
  y : ℤ

namespace Rule
variable (d : Rule) {M V : ℕ} [Fact M.Prime] {T : ℝ}

def first (z : ℤ) (θ : ZMod M) := d.X + z + (d.B:ℤ)*d.x*θ.val
def second (z : ℤ) (θ : ZMod M) := d.Y + z + (d.B:ℤ)*d.y*θ.val

def good (z : ℤ) (θ : ZMod M) :=
  ∀ j : ZMod M, Phase.allows d.A d.B d.Q (d.first z θ) (d.second z θ) ((d.B:ℤ)*d.r) j

def fee (z : ℤ) (θ : ZMod M) : ℝ := if d.good z θ then 0 else 1

structure Check (M V : ℕ) (T : ℝ) : Prop where
  base : 0 < d.B
  step : 0 < d.Q
  cases :
    M ≤ 2*d.r ∨
    (d.X = 0 ∧ d.Y = 0 ∧ d.x = 0 ∧ d.y = 0 ∧
      ∃ R : ℕ, d.B*M ≤ d.Q*d.A*R ∧ d.Q*V ≤ 2*d.B*d.r ∧ R*T ≤ V) ∨
    (d.A ≤ M ∧ (d.Q:ZMod M) ≠ 0 ∧ 2*d.r ≤ M ∧
      ((((d.x:ZMod M) ≠ 0 ∨ (d.y:ZMod M) ≠ 0) ∧ M*T ≤ (d.A:ℝ)*(2*d.r)) ∨
      ((d.x:ZMod M) ≠ (d.y:ZMod M) ∧ d.Q*d.A ≤ d.B*d.r ∧ 0 < d.r ∧ T ≤ d.A ∧
       M*T ≤ (d.A:ℝ)^2*(2*d.r) ∧
       (d.B:ℝ)*M*((Nat.log 2 (2*d.A):ℝ)+2)*T ≤ (d.A:ℝ)^2*V)))

theorem fee_bound (c : d.Check M V T) (ht : 0 < T) (hv : 0 < V) :
    (∑ z ∈ Cyclic.ticks V, ∑ θ : ZMod M, d.fee z θ) / (2*V*M) ≤ 15/T := by
  have he : (∑ z ∈ Cyclic.ticks V, ∑ θ : ZMod M, d.fee z θ) =
      Overlap.failures M d.A d.B V d.r d.Q d.X d.Y d.x d.y := by
    unfold Overlap.failures
    refine sum_congr rfl fun z _ => ?_
    rw [natCast_card_filter]
    refine sum_congr rfl fun θ _ => ?_
    unfold fee good first second
    split <;> rfl
  rw [he]
  have h₁ : 1/T ≤ 15/T := div_le_div_of_nonneg_right (by norm_num) ht.le
  have hQ : (0:ℤ) < d.Q := by exact_mod_cast c.step
  rcases c.cases with h|⟨hX,hY,hx,hy,R,hr,hs,hw⟩|⟨ha,hq,hr,ho⟩
  · rw [Overlap.d5_wide h,zero_div]
    positivity
  · rw [hX,hY,hx,hy]
    exact (Overlap.d5_common c.base c.step hr hs ht hv hw).trans h₁
  · have hu : ((d.Q:ℤ):ZMod M) ≠ 0 := by simpa using hq
    rcases ho with ⟨hxy,h⟩|⟨hxy,h,hp,hA,h₁',h₂⟩
    · exact (Overlap.d5_simple c.base hQ ha hu hxy hr d.X d.Y ht hv h).trans h₁
    · exact Overlap.d5_threshold c.base hQ ha hu hxy hr (by simpa using h)
        d.X d.Y hv hp ht hA h₁' h₂

end Rule

end NTL157.Shift

#print axioms NTL157.Shift.Rule.fee_bound
