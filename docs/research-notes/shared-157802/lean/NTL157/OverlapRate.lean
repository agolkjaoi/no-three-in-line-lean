import NTL157.Stride

/-! Normalize the D5 overlap variance bound into a failure probability.
A single parameter T controls the diagonal and both collision terms. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Overlap
open Finset

def harmonic (N : ℕ) : ℝ := ∑ t ∈ range N, 1/((t:ℝ)+1)

def charge (A B V H M L : ℝ) := 9*H^2*(A*V/M+2*B*L)

def rate (A B V H M L : ℝ) := M/(A^2*H) + 9/(2*A) + 9*B*M*L/(A^2*V)

theorem harmonic_log (N : ℕ) : harmonic N ≤ (Nat.log 2 N:ℝ)+2 := by
  have he : harmonic N = Stride.harm N := by
    unfold harmonic Stride.harm
    refine sum_bij' (fun t _ => t+1) (fun t _ => t-1) ?_ ?_ ?_ ?_ ?_
    · intro t ht
      exact mem_Icc.mpr ⟨by omega, mem_range.mp ht⟩
    · intro t ht
      obtain ⟨_,_⟩ := mem_Icc.mp ht
      exact mem_range.mpr (by omega)
    · intro t _
      omega
    · intro t ht
      exact Nat.sub_add_cancel (mem_Icc.mp ht).1
    · intro t _
      simp [one_div]
  exact he.le.trans (Stride.harm_log N)

theorem normalize {A B V H M L N : ℝ} (ha : 0 < A) (hv : 0 < V) (hh : 0 < H)
    (hm : 0 < M) (h : N*(M*(A*A*H/M)^2) ≤ A*A*M*(2*V*H+charge A B V H M L)) :
    N/(2*V*M) ≤ rate A B V H M L := by
  apply (div_le_iff₀ (by positivity : 0 < 2*V*M)).mpr
  apply le_of_mul_le_mul_right _ (by positivity : 0 < M*(A*A*H/M)^2)
  refine h.trans (le_of_eq ?_)
  unfold charge rate
  field_simp
  ring

theorem bound {A B V H M L T : ℝ} (ht : 0 < T) (ha : T ≤ A) (hv : 0 < V)
    (hh : 0 < H) (h₁ : M*T ≤ A^2*H) (h₂ : B*M*L*T ≤ A^2*V) :
    rate A B V H M L ≤ 15/T := by
  have ap : 0 < A := ht.trans_le ha
  have h₃ : M/(A^2*H) ≤ 1/T := by
    apply (div_le_div_iff₀ (by positivity) ht).mpr
    linarith only [h₁]
  have h₄ : 9/(2*A) ≤ 5/T := by
    apply (div_le_div_iff₀ (by positivity) ht).mpr
    linarith only [ht,ha]
  have h₅ : 9*B*M*L/(A^2*V) ≤ 9/T := by
    apply (div_le_div_iff₀ (by positivity) ht).mpr
    linarith only [h₂]
  exact (add_le_add (add_le_add h₃ h₄) h₅).trans (le_of_eq (by ring))

end NTL157.Overlap

#print axioms NTL157.Overlap.harmonic_log
#print axioms NTL157.Overlap.normalize
#print axioms NTL157.Overlap.bound
