import NTL157.FoldLinear

/-! Two kinds of compressed bin. A nonempty packet records only the common
integer floor and six residuals. The empty case avoids a zero denominator. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

inductive Packet (v : Table.Role) (B : Vectors) : ℕ → Ends → Prop
  | empty (h : ∀ i, ¬ 0 < totals B i) : Packet v B 0 (fun _ _ => 0)
  | priced (q : Prices v) (eta : ℕ) (hq : ∀ i, i ∈ q.E ↔ 0 < totals B i)
      (hr : q.R = scale) (he : q.p₀ = (eta:ℝ)) :
      Packet v B eta (residual B q.E q.p eta)

variable {v : Table.Role} {B : Vectors} {eta : ℕ} {E : Ends}

theorem quote_compressed (q : Prices v) (hr : q.R = scale) (he : q.p₀ = (eta:ℝ))
    (B : Vectors) (w : Wts) (G : Rows) (g : ℕ) (u U : ℝ) :
    q.quote (U/ticks) (fun i => coarse w G g u (B i) / ticks) =
      (coarse w G g u (residual B q.E q.p eta) + (eta:ℝ)*U) / scale / ticks := by
  have hp (i : Table.Role) (hi : i ∈ q.E) : eta ≤ q.p i := by
    exact Nat.cast_le.mp (he ▸ q.hlow i hi : (eta:ℝ) ≤ q.p i)
  rw [Prices.quote,hr,he,coarse_residual w G g u B q.E q.p eta hp]
  simp only [div_eq_mul_inv,← mul_assoc,← sum_mul]
  ring

theorem packet_bound (P : Packet v B eta E)
    (J : Table.Role → ℝ → ℝ) (t : ℝ) (w : Wts) (G : Rows) (g : ℕ) (u U : ℝ)
    (hn : ∀ i, 0 ≤ J i t)
    (hJ : ∀ i, J i t ≤ coarse w G g u (B i) / ticks)
    (hU : (∑ i, J i t) ≤ U/ticks) :
    let x := (coarse w G g u E + (eta:ℝ)*U) / scale / ticks
    0 ≤ x ∧ roleEnergy v J t ≤ x^2 := by
  have hz (i : Table.Role) (hi : ¬0 < totals B i) : J i t = 0 :=
    absent_bound w G g u B i hi _ (hn i) (hJ i)
  cases P with
  | empty h =>
    have hj (i : Table.Role) : J i t = 0 := hz i (h i)
    simp [coarse,blend,mix,lerp,roleEnergy,hj]
  | priced q eta hq hr he =>
    have h := q.point J t (U/ticks) (fun i => coarse w G g u (B i) / ticks)
      (fun i _ => hn i) (fun i hi => hz i (mt (hq i).mpr hi)) hU (fun i _ => hJ i)
    rw [quote_compressed q hr he B w G g u U] at h
    exact h

end NTL157.Fold

#print axioms NTL157.Fold.quote_compressed
#print axioms NTL157.Fold.packet_bound
