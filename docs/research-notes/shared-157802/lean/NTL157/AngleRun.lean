import NTL157.AngleBase

/-! Count adjacent radial samples instead of isolated points. A span bound
only needs the extreme occupied edges. Conversely, convexity fills every
edge between the first and last occupied multiple of the height. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Finset
open scoped Classical

def bars (n : ℕ) : Finset ℤ := Ico (-(n:ℤ)) (n:ℤ)

def segment (n : ℕ) (p : ℤ → Prop) :=
  (bars n).filter fun r => p r ∧ p (r+1)

def fraction (n : ℕ) (p : ℤ → Prop) := ((segment n p).card : ℝ)/n

theorem bars_card (n : ℕ) : (bars n).card = 2*n := by
  rw [bars,Int.card_Ico]
  omega

theorem fraction_bounds {n : ℕ} (p : ℤ → Prop) :
    0 ≤ fraction n p ∧ fraction n p ≤ 2 := by
  unfold fraction
  refine ⟨by positivity,?_⟩
  by_cases hn : n = 0
  · simp [hn]
  have hc : (segment n p).card ≤ 2*n :=
    (card_le_card (filter_subset _ (bars n))).trans_eq (bars_card n)
  rw [div_le_iff₀ (by positivity : (0:ℝ) < n)]
  exact_mod_cast hc

private theorem spread (s : Finset ℤ) (he : s.Nonempty) :
    (s.card:ℤ) ≤ s.max' he + 1 - s.min' he := by
  have hs : s ⊆ Icc (s.min' he) (s.max' he) :=
    fun j hj => mem_Icc.mpr ⟨s.min'_le j hj,s.le_max' j hj⟩
  have hc := card_le_card hs
  have hm := s.min'_le _ (s.max'_mem he)
  rw [Int.card_Icc] at hc
  omega

theorem fraction_le {n : ℕ} (p : ℤ → Prop) {v : ℝ} (hv : 0 ≤ v)
    (hs : ∀ j k : ℤ, p j → p k → (k:ℝ)-j ≤ n*v) : fraction n p ≤ v := by
  unfold fraction
  by_cases hn : n = 0
  · simpa [hn] using hv
  let s := segment n p
  change (s.card:ℝ)/n ≤ v
  rcases s.eq_empty_or_nonempty with he|he
  · simpa [he] using hv
  have ha : p (s.min' he) := (mem_filter.mp (s.min'_mem he)).2.1
  have hb : p (s.max' he + 1) := (mem_filter.mp (s.max'_mem he)).2.2
  rw [div_le_iff₀ (by positivity : (0:ℝ) < n),mul_comm v]
  refine le_trans ?_ (hs _ _ ha hb)
  exact_mod_cast spread s he

theorem thin_count {n h : ℕ} (p : ℤ → Prop)
    (hc : ∀ i j k : ℤ, i ≤ j → j ≤ k → p i → p k → p j)
    (S : Finset ℤ) (hs : ∀ j ∈ S, j*(h:ℤ) ∈ bars n ∧ p (j*h)) :
    S.card*h ≤ (segment n p).card + h := by
  rcases S.eq_empty_or_nonempty with he|he
  · simp [he]
  let a := S.min' he
  let b := S.max' he
  obtain ⟨ha,pa⟩ := hs a (S.min'_mem he)
  obtain ⟨hb,pb⟩ := hs b (S.max'_mem he)
  have sub : Ico (a*(h:ℤ)) (b*h) ⊆ segment n p := by
    intro j hj
    obtain ⟨hl,hr⟩ := mem_Ico.mp hj
    refine mem_filter.mpr ⟨mem_Ico.mpr ⟨(mem_Ico.mp ha).1.trans hl,
      hr.trans (mem_Ico.mp hb).2⟩,hc _ _ _ hl hr.le pa pb,
      hc _ _ _ (by omega) (by omega) pa pb⟩
  have hu := card_le_card sub
  rw [Int.card_Ico] at hu
  have hw : b*(h:ℤ)-a*h ≤ ((segment n p).card:ℤ) := by omega
  have ht : (S.card:ℤ)*h ≤ ((segment n p).card:ℤ) + h := calc
    _ ≤ (b+1-a)*(h:ℤ) :=
      mul_le_mul_of_nonneg_right (spread S he) (Nat.cast_nonneg h)
    _ = b*(h:ℤ)-a*h+h := by ring
    _ ≤ _ := by omega
  exact_mod_cast ht

theorem thin {n h : ℕ} (hn : 1 ≤ n) (hh : 1 ≤ h) (p : ℤ → Prop)
    (hc : ∀ i j k : ℤ, i ≤ j → j ≤ k → p i → p k → p j)
    (S : Finset ℤ) (hs : ∀ j ∈ S, j*(h:ℤ) ∈ bars n ∧ p (j*h)) :
    (S.card:ℝ)/n ≤ fraction n p / h + 1/(n:ℝ) := by
  have ht : (S.card:ℝ)*h ≤ ((segment n p).card:ℝ) + h := by
    exact_mod_cast thin_count p hc S hs
  unfold fraction
  field_simp
  linarith only [ht]

end NTL157.Angle

#print axioms NTL157.Angle.bars_card
#print axioms NTL157.Angle.fraction_bounds
#print axioms NTL157.Angle.fraction_le
#print axioms NTL157.Angle.thin_count
#print axioms NTL157.Angle.thin
