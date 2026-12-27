import NTL157.KnotFaces
import NTL157.KnotClock

/-! On an open triangle, the difference of the scaled coordinates lies
strictly between two consecutive integers. Thus the threshold test at
any point of the triangle reduces to a test on its two endpoint values. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open NoThreeLine Angle

private theorem interval_abs (d : ℤ) {t : ℝ} (lo : (d:ℝ) < t) (hi : t < (d:ℝ)+1)
    (a : ℕ) : a ≤ min d.natAbs (d+1).natAbs ↔ (a:ℝ) ≤ |t| := by
  by_cases hd : 0 ≤ d
  · have hn : (0:ℝ) ≤ d := by exact_mod_cast hd
    rw [abs_of_nonneg (hn.trans lo.le)]
    constructor
    · intro ha
      have he : (a:ℤ) ≤ d := by omega
      exact (show (a:ℝ) ≤ d by exact_mod_cast he).trans lo.le
    · intro ha
      have he : (a:ℤ) < d+1 := by exact_mod_cast ha.trans_lt hi
      omega
  · have hn : (d:ℝ)+1 ≤ 0 := by exact_mod_cast (show d+1 ≤ 0 by omega)
    rw [abs_of_nonpos (hi.le.trans hn)]
    constructor
    · intro ha
      have he : (d:ℝ)+1 ≤ -(a:ℝ) := by exact_mod_cast (show d+1 ≤ -(a:ℤ) by omega)
      linarith only [hi,he]
    · intro ha
      have he : d < -(a:ℤ) := by
        exact_mod_cast (show (d:ℝ) < -(a:ℝ) by linarith only [lo,ha])
      omega

theorem distance_iff (i : Grid 160) (s : Bool) (z : ℝ × ℝ)
    (h : holds (triFaces i s) z) (a : ℕ) :
    a ≤ distance i s ↔ (a:ℝ) ≤ |160*z.1 - 160*z.2| := by
  obtain ⟨hx,hx',hy,hy',hd⟩ := (tri_spec i s z).mp h
  let d := (i.1.val:ℤ)-i.2.val
  have he : (d:ℝ) = (i.1.val:ℝ)-i.2.val := by unfold d; push_cast; rfl
  cases s with
  | false =>
    simp only [Bool.false_eq_true,if_false] at hd
    exact interval_abs d (by linarith only [he,hd]) (by linarith only [he,hx',hy]) a
  | true =>
    simp only [if_true] at hd
    change a ≤ min d.natAbs (d-1).natAbs ↔ _
    rw [min_comm]
    have hb := interval_abs (d-1) (t := 160*z.1 - 160*z.2)
      (by rw [Int.cast_sub,Int.cast_one]; linarith only [he,hx,hy'])
      (by rw [Int.cast_sub,Int.cast_one]; linarith only [he,hd]) a
    simpa only [sub_add_cancel] using hb

theorem earlyRole_val (i : Grid 160) (s : Bool) (z : ℝ × ℝ)
    (h : holds (triFaces i s) z) :
    (earlyRole i s).val =
      (thresholds.filter (fun a : ℕ => decide ((a:ℝ) ≤ |160*z.1 - 160*z.2|))).length := by
  simp only [earlyRole,distance_iff i s z h]

end NTL157.Knot

#print axioms NTL157.Knot.distance_iff
#print axioms NTL157.Knot.earlyRole_val
