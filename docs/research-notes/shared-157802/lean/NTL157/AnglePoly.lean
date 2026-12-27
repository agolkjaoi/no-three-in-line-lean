import NTL157.AnglePolyCut

/-! Continuous predecessor polygons for the affine clocks. The unit
square is closed. Each original face retains its own endpoint convention,
and clock ties are compared using both real index coordinates. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Tune NoThreeLine GridLine.Design

variable {n u : ℕ}

def poly (p : Picture n) (v : Pieces u) (x : Grid n) (i : Fin u) : Set (ℝ × ℝ) :=
  {z | z.1 ∈ Set.Icc (0:ℝ) 1 ∧ z.2 ∈ Set.Icc (0:ℝ) 1 ∧
    (∀ f ∈ v.sides i, cutFace n f z) ∧
    cutPrior n z (clockKeys (v.phase i) (v.value i)) (clockTime p.phase p.value x)}

theorem poly_convex (p : Picture n) (v : Pieces u) (x : Grid n) (i : Fin u) :
    Convex ℝ (poly p v x i) := by
  intro y hy z hz a b ha hb he
  have hc : Convex ℝ (Set.Icc (0:ℝ) 1) := convex_Icc _ _
  exact ⟨hc hy.1 hz.1 ha hb he, hc hy.2.1 hz.2.1 ha hb he,
    fun f hf => cutFace_convex n f (hy.2.2.1 f hf) (hz.2.2.1 f hf) ha hb he,
    @cutPrior_convex n (clockKeys (v.phase i) (v.value i)) (clockTime p.phase p.value x)
      y hy.2.2.2 z hz.2.2.2 a b ha hb he⟩

private theorem centre_unit (k : Fin n) : centre k ∈ Set.Icc (0:ℝ) 1 := by
  have hn : 0 < (n:ℝ) := Nat.cast_pos.mpr (Nat.zero_lt_of_lt k.isLt)
  have he : (k.val:ℝ) + 1 ≤ n := by
    exact_mod_cast (show k.val+1 ≤ n from k.isLt)
  unfold centre
  exact ⟨by positivity, (div_le_iff₀ hn).mpr (by linarith only [he])⟩

theorem extendKey_centre (f : AffineKey) (y : Grid n) :
    extendKey n f (centre y.1, centre y.2) = f.val y := by
  have he (k : Fin n) : (n:ℝ)*centre k - 1/2 = k.val := by
    have hn : 0 < (n:ℝ) := Nat.cast_pos.mpr (Nat.zero_lt_of_lt k.isLt)
    rw [centre, mul_div_cancel₀ _ hn.ne', add_sub_cancel_right]
  simp only [extendKey,he,AffineKey.val]

theorem cutPrior_centre (y : Grid n) (fs : List AffineKey) (bs : List ℝ) :
    cutPrior n (centre y.1, centre y.2) fs bs ↔ prior fs y bs := by
  induction fs generalizing bs with
  | nil => simp [cutPrior,prior]
  | cons f fs ih =>
    cases bs with
    | nil => simp [cutPrior,prior]
    | cons b bs => simp only [cutPrior,prior,extendKey_centre,ih]

theorem poly_centre (p : Picture n) (v : Pieces u) (hv : v.Fits p)
    (x : Grid n) (i : Fin u) (y : Grid n) :
    (centre y.1, centre y.2) ∈ poly p v x i ↔ v.region i y ∧ earlier p.phase p.value y x := by
  have hf : (∀ f ∈ v.sides i, cutFace n f (centre y.1, centre y.2)) ↔ v.region i y := by
    simp only [cutFace,extendKey_centre,Pieces.region,Face.holds,and_comm]
  simp only [poly,Set.mem_setOf_eq,centre_unit,true_and,hf,cutPrior_centre]
  exact and_congr_right fun hy => prior_clock p.phase p.value y x _ _
    (hv.stages i y hy) (hv.times i y hy)

theorem poly_contains (p : Picture n) (v : Pieces u) (hv : v.Fits p)
    (x : Grid n) (i : Fin u) (y : Grid n) (hy : v.region i y) (he : earlier p.phase p.value y x) :
    (centre y.1, centre y.2) ∈ poly p v x i :=
  (poly_centre p v hv x i y).mpr ⟨hy,he⟩

end NTL157.Angle

#print axioms NTL157.Angle.poly_convex
#print axioms NTL157.Angle.extendKey_centre
#print axioms NTL157.Angle.cutPrior_centre
#print axioms NTL157.Angle.poly_centre
#print axioms NTL157.Angle.poly_contains
