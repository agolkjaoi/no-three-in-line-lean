import NTL157.FourDraw
import NTL157.CrowdTail

/-!
The two high-line failures for an actual role use a single plane draw.
It suffices to overcount positive filtered sites by all passing offsets.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset
open scoped Classical

variable {p M n m : ℕ} [Fact p.Prime] [Fact M.Prime]
variable (a : Draw p M) (s : Segment p M)

def crowd (m : ℕ) (_Q : Quad p) (V : Point M) : ℝ :=
  if excess (s.N/p) m ((a.k:ℝ)/M) (Slope.dot s.D V) then 1 else 0

theorem split_heavy (m : ℕ) (Q : Quad p) (V : Point M) :
    heavy a s m Q V ≤ many a s m Q V + crowd a s m Q V := by
  have line : Doubled.Slice (live a s Q V) (signed (s.N/p)) (fun j => (j:ZMod p))
      (p:ℤ) ((a.k:ℝ)/M) (Slope.dot s.D V) := by
    refine role_slice (x := a.x) (Q := Q) (z := a.z) (D' := s.v)
      (c := a.c) (θ := a.θ) (hu := a.unit) a.pos (fun _ hj => (mem_filter.mp hj).2) ?_
    exact role_range (N := s.N) (fun i hi j hj =>
      s.span i (mem_filter.mp hi).1 j (mem_filter.mp hj).1)
      (fun _ hp hk => mem_signed.mpr ⟨hp,hk⟩)
  unfold heavy many crowd
  split
  · rename_i h
    rcases Doubled.dichotomy line 0 h with hc|hm
    · rw [if_pos (show excess (s.N/p) m ((a.k:ℝ)/M) (Slope.dot s.D V) from hc)]
      split <;> norm_num
    · rw [if_pos (show 6*m^3 ≤ count a s Q V from hm)]
      split <;> norm_num
  · split <;> split <;> norm_num

theorem crowd_cut (hc : 0 < avg (crowd a s m)) : m ≤ 2*(s.N/p) := by
  by_contra h
  have zero (Q : Quad p) (V : Point M) : crowd a s m Q V = 0 := by
    unfold crowd
    exact if_neg fun he => h (excess_cut he)
  simp [avg, zero] at hc

theorem crowd_bound (h : Regime p M n a.k) (hn : s.N ≤ n)
    (hmesh : 8*n ≤ a.k) (he : 8*n^2 ≤ M) (hfit : 4*a.k ≤ M)
    (hm : 16*((s.N/p:ℕ):ℝ)*((a.k:ℝ)/M) ≤ (m:ℝ)) :
    avg (crowd a s m) * (m:ℝ)^2 ≤
      256*((a.k:ℝ)/M)*((Nat.log 2 n:ℝ)+2) * ((s.N/p:ℕ):ℝ) := by
  have hK := (Nat.div_le_self s.N p).trans hn
  have hpow := (Nat.mul_le_mul_left 8 (Nat.pow_le_pow_left hK 2)).trans he
  let f := fun y : ZMod M => if excess (s.N/p) m ((a.k:ℝ)/M) y then (1:ℝ) else 0
  have hf : ∀ y, 0 ≤ f y := by intro y; unfold f; split <;> norm_num
  apply le_trans (mul_le_mul_of_nonneg_right (avg_slope (p := p) s.slope f hf)
    (sq_nonneg (m:ℝ)))
  apply le_trans (excess_sum (hK.trans_lt h.size)
    ((Nat.mul_le_mul_left 8 hK).trans hmesh) hpow h.radius hfit hm)
  have hl : (Nat.log 2 (s.N/p) : ℝ) ≤ Nat.log 2 n := by
    exact_mod_cast Nat.log_mono_right hK
  gcongr

end NTL157.Four

#print axioms NTL157.Four.split_heavy
#print axioms NTL157.Four.crowd_bound
#print axioms NTL157.Four.crowd_cut
