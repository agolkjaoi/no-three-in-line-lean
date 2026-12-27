import NTL157.FoldRound
import NTL157.FoldPacket
import NTL157.FoldPrice

/-! The seven integers retained by the coarse pass. The active set is
computed before shifting, even if one shifted coordinate becomes zero. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

def reduce21 (v : Table.Role) (B : Vectors) : ℕ × Ends :=
  let m := totals B
  if h : 0 < ∑ i, m i then
    let s := priceShift m
    let eta := basePrice v m s (priceShift_pos m h)
    (eta,residual B (activeRoles m) (rateInt v m s) eta)
  else (0,fun _ _ => 0)

theorem reduce_sound (v : Table.Role) (B : Vectors) :
    Packet v B (reduce21 v B).1 (reduce21 v B).2 := by
  by_cases h : 0 < ∑ i, totals B i
  · simp only [reduce21,dif_pos h]
    let m := totals B
    let s := priceShift m
    have hs := priceShift_pos m h
    exact Packet.priced (rates v m s hs) _ (rates_mem v m s hs)
      (rates_R v m s hs) (rates_floor v m s hs)
  · simp only [reduce21,dif_neg h]
    refine Packet.empty fun i hi => h (hi.trans_le ?_)
    exact single_le_sum (fun _ _ => Nat.zero_le _) (mem_univ i)

def measured (v : Table.Role) (B : Vectors) (G : Rows) (g m k : ℕ) (U : Ends) :=
  assemble G g m k (reduce21 v B).1 (reduce21 v B).2 U

theorem measure_bound (v : Table.Role) (B : Vectors) (G : Rows) (g m k : ℕ)
    (hg : 0 < g) (hk : k < m) (U : Ends) (w : Wts) (hw : Simplex w)
    (J : Table.Role → ℝ → ℝ) (t u : ℝ) (hu : 0 ≤ u) (hu' : u ≤ 1)
    (hn : ∀ i, 0 ≤ J i t)
    (hJ : ∀ i, J i t ≤ coarse w G g (subpos k m u) (B i) / ticks)
    (hU : (∑ i, J i t) ≤ fine w u U/ticks) :
    roleEnergy v J t ≤ (fine w u (measured v B G g m k U) / ticks)^2 := by
  obtain ⟨hx,he⟩ := packet_bound (reduce_sound v B) J t w G g
    (subpos k m u) (fine w u U) hn hJ hU
  exact he.trans (pow_le_pow_left₀ hx
    (div_le_div_of_nonneg_right
      (assemble_bound w hw G g m k _ hg hk _ U u hu hu') (Nat.cast_nonneg _)) 2)

end NTL157.Fold

#print axioms NTL157.Fold.reduce_sound
#print axioms NTL157.Fold.measure_bound
