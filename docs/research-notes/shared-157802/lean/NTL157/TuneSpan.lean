import NTL157.TunePixel
import NTL157.GridSpan

/-! Count the board samples in a half-open cell by the real span of
the corresponding line parameters. A singleton costs one endpoint. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open NoThreeLine GridLine Finset

def inCell (i : Grid 160) (x y : ℝ) : Prop :=
  (i.1.val:ℝ) ≤ 160*x ∧ 160*x < (i.1.val:ℝ)+1 ∧
  (i.2.val:ℝ) ≤ 160*y ∧ 160*y < (i.2.val:ℝ)+1

def spans (x y : ℝ) (d : Dir) (i : Grid 160) (v : ℝ) : Prop :=
  0 ≤ v ∧ ∀ a b : ℝ, inCell i (x+a*d.1) (y+a*d.2) →
    inCell i (x+b*d.1) (y+b*d.2) → b-a ≤ v

def centre {n : ℕ} (p : Fin n) : ℝ := ((p.val:ℝ)+1/2)/n

variable {n : ℕ}

theorem pixel_centre (p : Fin n) :
    ((pixel p).val:ℝ) ≤ 160 * centre p ∧ 160 * centre p < ((pixel p).val:ℝ) + 1 := by
  have hn : 0 < n := Nat.zero_lt_of_lt p.isLt
  have hp : 0 < (n:ℝ) := by exact_mod_cast hn
  have hlo : (pixel p).val * (2*n) ≤ 160*(2*p.val+1) := Nat.div_mul_le_self _ _
  have hhi : 160*(2*p.val+1) < ((pixel p).val+1) * (2*n) :=
    (Nat.div_lt_iff_lt_mul (by omega : 0 < 2*n)).mp (Nat.lt_succ_self _)
  have hl : ((pixel p).val:ℝ) * (2*n) ≤ 160*(2*(p.val:ℝ)+1) := by exact_mod_cast hlo
  have hr : 160*(2*(p.val:ℝ)+1) < (((pixel p).val:ℝ)+1) * (2*n) := by exact_mod_cast hhi
  rw [centre, ← mul_div_assoc, le_div_iff₀ hp, div_lt_iff₀ hp]
  constructor <;> linarith only [hl, hr]

theorem inCell_pixel (q : Grid n) : inCell (pixel2 q) (centre q.1) (centre q.2) :=
  ⟨(pixel_centre q.1).1, (pixel_centre q.1).2, pixel_centre q.2⟩

private theorem centre_step {p q : Fin n} {j r : ℤ} (h : (q.val:ℤ) - p.val = j*r) :
    centre p + (j:ℝ)/n*r = centre q := by
  have he : (q.val:ℝ) - p.val = (j:ℝ)*r := by exact_mod_cast h
  unfold centre
  rw [div_mul_eq_mul_div, ← add_div]
  exact congrArg (fun x : ℝ => x/n) (by linarith only [he])

theorem span_card (p : Grid n) (d : Dir) (i : Grid 160) (v : ℝ)
    (h : spans (centre p.1) (centre p.2) d i v) :
    (((line p d).filter fun q => pixel2 q = i).card:ℝ) ≤ n*v+1 := by
  let S := (line p d).filter fun q => pixel2 q = i
  change (S.card:ℝ) ≤ n*v+1
  rcases S.eq_empty_or_nonempty with h0|hne
  · rw [h0, card_empty, Nat.cast_zero]
    exact add_nonneg (mul_nonneg (Nat.cast_nonneg _) h.1) zero_le_one
  have hm {q} (hq : q ∈ S) := mem_filter.mp hq
  have hs {q} (hq : q ∈ S) :
      inCell i (centre p.1 + (idx p d q:ℝ)/n*d.1) (centre p.2 + (idx p d q:ℝ)/n*d.2) := by
    have he := spec (hm hq).1
    rw [centre_step he.1, centre_step he.2, ← (hm hq).2]
    exact inCell_pixel q
  obtain ⟨a,ha,ha'⟩ := exists_min_image S (idx p d) hne
  obtain ⟨b,hb,hb'⟩ := exists_max_image S (idx p d) hne
  have hc : S.card ≤ (Icc (idx p d a) (idx p d b)).card := by
    refine card_le_card_of_injOn (idx p d) ?_ ((index_inj p d).mono (fun _ hq => (hm hq).1))
    exact fun q hq => mem_Icc.mpr ⟨ha' q hq, hb' q hq⟩
  rw [Int.card_Icc] at hc
  have hab := ha' b hb
  have hc' : (S.card:ℝ) ≤ (idx p d b:ℝ) - idx p d a + 1 := by
    exact_mod_cast (show (S.card:ℤ) ≤ idx p d b - idx p d a + 1 by omega)
  have he := h.2 _ _ (hs ha) (hs hb)
  have hn : 0 < (n:ℝ) := by exact_mod_cast Nat.zero_lt_of_lt p.1.isLt
  rw [← sub_div, div_le_iff₀ hn, mul_comm v] at he
  exact hc'.trans (add_le_add_left he _)

end NTL157.Tune

#print axioms NTL157.Tune.pixel_centre
#print axioms NTL157.Tune.inCell_pixel
#print axioms NTL157.Tune.span_card
