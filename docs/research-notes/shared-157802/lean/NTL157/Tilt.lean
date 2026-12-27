import NTL157.Cyclic
import Mathlib.Data.Finset.Prod
import Mathlib.RingTheory.Coprime.Basic
import Mathlib.Tactic.Choose
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Part C. The integer two-test injection

Use C = N a b / M with its sign, H = |C|. The scaled offsets U = N b A
and V = N a B can be arbitrary integers. For negative a the second scaled
residual belongs to (-s,s], so its right endpoint has to be allowed.
The proof works for any choice of integer witnesses for a passing index.
-/

set_option autoImplicit false

namespace NTL157.Tilt

open Finset NTL157.Cyclic
open scoped Classical

/-- Pairs counted in the numerator of the discrete kernel. -/
def pairs (N r s : ℕ) (w : ℤ) : Finset (ℤ × ℤ) :=
  (ticks r ×ˢ ticks s).filter fun p => (N : ℤ) ∣ p.1 - p.2 - w

/-- The sign convention is fixed by the original half-open unscaled windows. -/
def passes (N r s : ℕ) (a b C U V j : ℤ) : Prop :=
  ∃ m l : ℤ,
    let x := C*j + U - N*b*m
    let y := C*j + V - N*a*l
    (-(r : ℤ) ≤ x ∧ x < r) ∧
      (if a < 0 then -(s : ℤ) < y ∧ y ≤ s else -(s : ℤ) ≤ y ∧ y < s)

noncomputable def indices (M N r s : ℕ) (a b C U V : ℤ) : Finset ℤ :=
  (Ico 0 (M : ℤ)).filter (passes N r s a b C U V)

variable {M N r s : ℕ} {a b C U V : ℤ}

/-- Equality of images forces equality of input index and auxiliary tick,
regardless of the witnesses chosen for those indices. -/
theorem collision (hn : 0 < N) (hab : IsCoprime a b) (hc : C * M = N * a * b)
    {i j h k m l p q : ℤ}
    (hi : 0 ≤ i ∧ i < M) (hj : 0 ≤ j ∧ j < M)
    (hh : 0 ≤ h ∧ h < C.natAbs) (hk : 0 ≤ k ∧ k < C.natAbs)
    (hx : C*i + U - N*b*m + h = C*j + U - N*b*p + k)
    (hy : C*i + V - N*a*l + h = C*j + V - N*a*q + k) :
    i = j ∧ h = k := by
  have hn' : (N : ℤ) ≠ 0 := by omega
  have hdiff : b*(m-p) = a*(l-q) := mul_left_cancel₀ hn' (by linarith)
  obtain ⟨z, hz⟩ := hab.dvd_of_dvd_mul_left (show a ∣ b*(m-p) from ⟨l-q, hdiff⟩)
  have he : h-k = C*(M*z - (i-j)) := by
    linarith [congrArg (fun x : ℤ => (N : ℤ)*b*x) hz, congrArg (· * z) hc]
  have he0 := Int.eq_zero_of_dvd_of_natAbs_lt_natAbs (show C ∣ h-k from ⟨_, he⟩)
    (by omega)
  have hc0 : C ≠ 0 := by omega
  have hstep : i-j = M*z := by
    have hz0 := (mul_eq_zero.mp (he.symm.trans he0)).resolve_left hc0
    exact (sub_eq_zero.mp hz0).symm
  have hij := Int.eq_zero_of_dvd_of_natAbs_lt_natAbs (show (M : ℤ) ∣ i-j from ⟨z,hstep⟩)
    (by omega)
  exact ⟨sub_eq_zero.mp hij, sub_eq_zero.mp he0⟩

/-- Each passing index contributes H different pairs to the enlarged rectangle.
The right side has half-open integer windows with radii r+H and s+H. -/
theorem inject_bound (hn : 0 < N) (hab : IsCoprime a b) (hc : C * M = N * a * b)
    (r s : ℕ) (U V : ℤ) :
    (indices M N r s a b C U V).card * C.natAbs ≤
      (pairs N (r+C.natAbs) (s+C.natAbs) (U-V)).card := by
  let S := indices M N r s a b C U V
  let T := Ico 0 (C.natAbs : ℤ)
  have witness (j : ℤ) (hj : j ∈ S) :
      ∃ m l : ℤ,
        (-(r : ℤ) ≤ C*j + U - N*b*m ∧ C*j + U - N*b*m ≤ r) ∧
        (-(s : ℤ) ≤ C*j + V - N*a*l ∧ C*j + V - N*a*l ≤ s) := by
    obtain ⟨m,l,hx,hy⟩ := (mem_filter.mp hj).2
    refine ⟨m,l,⟨hx.1,hx.2.le⟩,?_⟩
    split at hy
    · exact ⟨hy.1.le,hy.2⟩
    · exact ⟨hy.1,hy.2.le⟩
  choose! m l hm using witness
  let F : ℤ × ℤ → ℤ × ℤ := fun p =>
    (C*p.1 + U - N*b*m p.1 + p.2, C*p.1 + V - N*a*l p.1 + p.2)
  have hT : T.card = C.natAbs := by rw [Int.card_Ico]; omega
  change S.card * C.natAbs ≤ _
  rw [← hT, ← card_product, hT]
  apply card_le_card_of_injOn F
  · rintro ⟨j,h⟩ hp
    obtain ⟨hj,hh⟩ := mem_product.mp hp
    obtain ⟨hx,hy⟩ := hm j hj
    have hh' := mem_Ico.mp hh
    refine mem_filter.mpr ⟨mem_product.mpr ⟨?_,?_⟩,?_⟩
    · change C*j + U - N*b*m j + h ∈ ticks (r + C.natAbs)
      rw [ticks, mem_Ico]
      omega
    · change C*j + V - N*a*l j + h ∈ ticks (s + C.natAbs)
      rw [ticks, mem_Ico]
      omega
    · refine ⟨a*l j - b*m j, ?_⟩
      unfold F
      dsimp
      ring
  · rintro ⟨i,h⟩ hi ⟨j,k⟩ hj he
    obtain ⟨h₁,h₂⟩ := mem_product.mp hi
    obtain ⟨h₃,h₄⟩ := mem_product.mp hj
    obtain ⟨hx,hy⟩ := Prod.mk.inj he
    obtain ⟨rfl,rfl⟩ := collision hn hab hc
      (mem_Ico.mp (mem_filter.mp h₁).1) (mem_Ico.mp (mem_filter.mp h₃).1)
      (mem_Ico.mp h₂) (mem_Ico.mp h₄) hx hy
    rfl

/-- Specialize the injection with the prescribed signed step. -/
theorem enlarged_kernel (hn : 0 < N) (hm : M ∣ N) (hab : IsCoprime a b)
    (r s : ℕ) (U V : ℤ) :
    let C := ((N/M : ℕ) : ℤ) * a * b
    let H := N / M * a.natAbs * b.natAbs
    (indices M N r s a b C U V).card * H ≤ (pairs N (r+H) (s+H) (U-V)).card := by
  intro C H
  have hc : C * M = N * a * b := by
    unfold C
    rw [mul_right_comm _ b, mul_right_comm _ a, ← Nat.cast_mul, Nat.div_mul_cancel hm]
  have hh : C.natAbs = H := by simp only [C,H,Int.natAbs_mul,Int.natAbs_natCast]
  rw [← hh]
  exact inject_bound hn hab hc r s U V

/-! ## Removing the two extra strips

For each new first coordinate x, all partner y have the same residue.
Adding 0,...,N−1 to each y therefore gives disjoint intervals contained
in [-s,s+N). This counts the boundary strip without dividing into cases
for the quotient or the width. -/

private theorem swap_le (N r s : ℕ) (w : ℤ) :
    (pairs N r s w).card ≤ (pairs N s r (-w)).card := by
  apply card_le_card_of_injOn Prod.swap
  · rintro ⟨x,y⟩ hp
    obtain ⟨h, hd⟩ := mem_filter.mp hp
    obtain ⟨hx,hy⟩ := mem_product.mp h
    refine mem_filter.mpr ⟨mem_product.mpr ⟨hy,hx⟩,?_⟩
    change (N : ℤ) ∣ y-x-(-w)
    rw [show y-x-(-w) = -(x-y-w) by ring]
    exact dvd_neg.mpr hd
  · intro p _ q _ he
    exact Prod.swap_injective he

theorem swap_card (N r s : ℕ) (w : ℤ) :
    (pairs N r s w).card = (pairs N s r (-w)).card := by
  exact le_antisymm (swap_le _ _ _ _) (by simpa only [neg_neg] using swap_le N s r (-w))

theorem strip (N r s H : ℕ) (w : ℤ) :
    (pairs N (r+H) s w).card * N ≤ (pairs N r s w).card * N + 2*H*(2*s+N) := by
  let R := pairs N r s w
  let R' := pairs N (r+H) s w
  let X := ticks (r+H) \ ticks r
  let Y := Ico (-(s : ℤ)) (s+ (N : ℤ))
  let T := Ico 0 (N : ℤ)
  have hincl : ticks r ⊆ ticks (r+H) := by
    intro i hi
    rw [ticks, mem_Ico] at hi ⊢
    omega
  have hR : R ⊆ R' := by
    intro p hp
    obtain ⟨h,hd⟩ := mem_filter.mp hp
    obtain ⟨hx,hy⟩ := mem_product.mp h
    exact mem_filter.mpr ⟨mem_product.mpr ⟨hincl hx,hy⟩,hd⟩
  have hsize : ((R' \ R) ×ˢ T).card ≤ (X ×ˢ Y).card := by
    refine card_le_card_of_injOn (fun p => (p.1.1, p.1.2+p.2)) ?_ ?_
    · rintro ⟨⟨x,y⟩,t⟩ hp
      obtain ⟨hxy,ht⟩ := mem_product.mp hp
      obtain ⟨h,hn⟩ := mem_sdiff.mp hxy
      obtain ⟨h,hd⟩ := mem_filter.mp h
      obtain ⟨hx,hy⟩ := mem_product.mp h
      refine mem_product.mpr ⟨mem_sdiff.mpr ⟨hx,?_⟩,?_⟩
      · exact fun he => hn (mem_filter.mpr ⟨mem_product.mpr ⟨he,hy⟩,hd⟩)
      · change y ∈ ticks s at hy
        change t ∈ Ico 0 (N : ℤ) at ht
        change y+t ∈ Ico (-(s : ℤ)) (s+(N : ℤ))
        rw [ticks, mem_Ico] at hy
        rw [mem_Ico] at ht ⊢
        omega
    · rintro ⟨⟨x,y⟩,u⟩ hp ⟨⟨x',z⟩,v⟩ hq he
      change (x,y+u) = (x',z+v) at he
      obtain ⟨rfl,h⟩ := Prod.mk.inj he
      obtain ⟨hp,hu⟩ := mem_product.mp hp
      obtain ⟨hq,hv⟩ := mem_product.mp hq
      have h₁ : (N : ℤ) ∣ x-y-w := (mem_filter.mp (mem_sdiff.mp hp).1).2
      have h₂ : (N : ℤ) ∣ x-z-w := (mem_filter.mp (mem_sdiff.mp hq).1).2
      have hd : (N : ℤ) ∣ u-v := by
        rw [show u-v = (x-y-w)-(x-z-w) by omega]
        exact dvd_sub h₁ h₂
      have hu' : 0 ≤ u ∧ u < N := mem_Ico.mp hu
      have hv' : 0 ≤ v ∧ v < N := mem_Ico.mp hv
      have h₀ := Int.eq_zero_of_dvd_of_natAbs_lt_natAbs hd (by omega)
      obtain rfl : u = v := sub_eq_zero.mp h₀
      obtain rfl : y = z := add_right_cancel h
      rfl
  have hT : T.card = N := by rw [Int.card_Ico]; omega
  have hX : X.card = 2*H := by
    rw [card_sdiff_of_subset hincl, card_ticks, card_ticks]
    omega
  have hY : Y.card = 2*s+N := by rw [Int.card_Ico]; omega
  rw [card_product, card_product, hT, hX, hY] at hsize
  have hcard : R'.card = R.card + (R' \ R).card := by
    rw [card_sdiff_of_subset hR]
    have := card_le_card hR
    omega
  change R'.card * N ≤ R.card * N + _
  rw [hcard, add_mul]
  exact Nat.add_le_add_left hsize _

/-- Bound the two discarded strips in a single expression. -/
theorem strip_total (N r s H : ℕ) (w : ℤ) :
    (pairs N (r+H) (s+H) w).card * N ≤
      (pairs N r s w).card * N + 4*H*(N+r+s+H) := by
  have h := strip N s r H (-w)
  rw [← swap_card, ← swap_card] at h
  calc
    _ ≤ _ := strip N r (s+H) H w
    _ ≤ _ := Nat.add_le_add_right h _
    _ = _ := by ring

/-- Integer form of the two-test inequality (B), including both strips.
With pass count P and kernel count D this says P*H*N ≤ D*N + 4H(N+r+s+H).
For positive radii and step, use r*s = N*M*H*t*u and divide by 4*r*s. -/
theorem two_test_bound (hn : 0 < N) (hab : IsCoprime a b) (hc : C * M = N * a * b)
    (r s : ℕ) (U V : ℤ) :
    (indices M N r s a b C U V).card * C.natAbs * N ≤
      (pairs N r s (U-V)).card * N + 4*C.natAbs*(N+r+s+C.natAbs) :=
  (Nat.mul_le_mul_right _ (inject_bound hn hab hc r s U V)).trans (strip_total ..)

/-- One-sided kernel estimate from the same injection with empty old strip.
Here N*D ≤ 4*r*s + 2*r*N. Interchanging the coordinates gives the other choice. -/
theorem kernel_le (N r s : ℕ) (w : ℤ) :
    (pairs N r s w).card * N ≤ 2*r*(2*s+N) := by
  have hz : pairs N 0 s w = ∅ := by simp [pairs, ticks]
  simpa only [zero_add, hz, card_empty, zero_mul] using strip N 0 s r w

#print axioms collision
#print axioms inject_bound
#print axioms enlarged_kernel
#print axioms strip
#print axioms two_test_bound
#print axioms kernel_le

end NTL157.Tilt
