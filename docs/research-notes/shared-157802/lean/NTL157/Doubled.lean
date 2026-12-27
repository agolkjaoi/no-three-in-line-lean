import NTL157.Variance
import NTL157.Crowding

/-!
D3. A crowded residue class on a high line forces many doubled-window
hits in a fixed set of signed offsets. This costs one variance bound,
regardless of the number of classes or the choice of an anchor.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Doubled
open Finset Covariance
open scoped Classical

variable {M : ℕ} [Fact M.Prime] {i j p d : ℤ} {A B t : ℝ} {x y : ZMod M}

/-- Subtraction loses the integer part of the shift. A class need not
contain the pivot. -/
theorem subtract_hit (hi : hit i A t x) (hj : hit j B t x)
    (hs : ∃ l : ℤ, A - B = l) (hd : i - j = p*d) (hy : (p:ZMod M)*x = y) :
    hit d 0 (2*t) y := by
  obtain ⟨m,hm,hM⟩ := hi
  obtain ⟨n,hn,hN⟩ := hj
  obtain ⟨l,hl⟩ := hs
  have h : hit (p*d) 0 (2*t) x := by
    refine ⟨m-n-l, ?_, ?_⟩ <;> rw [← hd] <;> push_cast <;>
      rw [sub_mul, sub_div] <;> linarith only [hm, hM, hn, hN, hl]
  have he := Cancel.ind_mul p d 0 (2*t) x
  rw [hy, ind, ind, if_pos h] at he
  by_contra hh
  rw [if_neg hh] at he
  exact one_ne_zero he

variable {C : Type} [DecidableEq C] {I : Finset ℤ} {m N q k : ℕ}

def hits (I : Finset ℤ) (t : ℝ) (y : ZMod M) :=
  I.filter fun d => hit d 0 (2*t) y

/-- Every same-class difference has an offset in the predetermined
range and matching shifts modulo one. -/
structure Slice (S I : Finset ℤ) (c : ℤ → C) (p : ℤ) (t : ℝ) (y : ZMod M) : Prop where
  valid : ∃ (x : ZMod M) (a : ℤ → ℝ), (p:ZMod M)*x = y ∧
    (∀ i ∈ S, hit i (a i) t x) ∧
    ∀ i ∈ S, ∀ j ∈ S, c i = c j → i ≠ j →
      (∃ l : ℤ, a i - a j = l) ∧ ∃ d ∈ I, i-j = p*d

theorem dichotomy {S : Finset ℤ} {c : ℤ → C}
    (h : Slice S I c p t y) (z : ℤ) (big : 4*m < S.card) :
    m ≤ (hits I t y).card ∨ 6*m^3 ≤ Crowding.witnesses S c z := by
  obtain ⟨x,a,hy,hx,hd⟩ := h.valid
  have hh := Crowding.dichotomy S ((hits I t y).image fun d => p*d) c z big (by
    intro i hi j hj hc hne
    obtain ⟨hs,d,hI,he⟩ := hd i hi j hj hc hne
    exact mem_image.mpr ⟨d, mem_filter.mpr ⟨hI, subtract_hit (hx i hi) (hx j hj) hs he hy⟩,
      he.symm⟩)
  exact hh.imp_left fun hm => hm.trans card_image_le

/-- The exceptional slopes left after excluding the distinct-residue
triple case. This event may be defined using the entire pass set. -/
def exceptional (S : ZMod M → Finset ℤ) (c : ℤ → C) (z : ℤ) (m : ℕ) :=
  univ.filter fun y => 4*m < (S y).card ∧ Crowding.witnesses (S y) c z < 6*m^3

theorem bound (S : ZMod M → Finset ℤ) (c : ℤ → C) (z : ℤ)
    (grid : Variance.Grid M N q k I (fun _ => 0) (2*t))
    (line : ∀ y, Slice (S y) I c p t y)
    (enough : I.card * (4*t) ≤ (m:ℝ)) :
    (exceptional S c z m).card * ((m:ℝ) - I.card * (4*t))^2 / M ≤
      8*t * (8*N*((Nat.log 2 N : ℝ) + 2)) := by
  let f := fun y : ZMod M => ∑ i ∈ I, (ind i 0 (2*t) y - 2*(2*t))
  have hv := Variance.weighted grid (fun _ => 1) (by intro _ _; norm_num)
  simp only [one_mul] at hv
  have he (y : ZMod M) : f y = ((hits I t y).card:ℝ) - I.card * (4*t) := by
    unfold f hits ind
    rw [sum_sub_distrib, sum_boole, sum_const, nsmul_eq_mul]
    ring
  have hs : (exceptional S c z m).card * ((m:ℝ) - I.card * (4*t))^2 ≤
      ∑ y : ZMod M, (f y)^2 := by
    apply le_trans _ (sum_le_sum_of_subset_of_nonneg
      (subset_univ (exceptional S c z m)) (fun y _ _ => sq_nonneg (f y)))
    rw [← nsmul_eq_mul, ← sum_const]
    refine sum_le_sum fun y hy => ?_
    obtain ⟨big,small⟩ := (mem_filter.mp hy).2
    have hh := (dichotomy (line y) z big).resolve_right (not_le.mpr small)
    rw [he]
    exact pow_le_pow_left₀ (sub_nonneg.mpr enough)
      (sub_le_sub_right (Nat.cast_le.mpr hh) _) 2
  have eq : (4:ℝ)*(2*t) = 8*t := by ring
  rw [eq] at hv
  exact (div_le_div_of_nonneg_right hs (Nat.cast_nonneg M)).trans hv

end NTL157.Doubled

#print axioms NTL157.Doubled.subtract_hit
#print axioms NTL157.Doubled.dichotomy
#print axioms NTL157.Doubled.bound
