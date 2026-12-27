import NTL157.GridLegal
import NTL157.ShortIndex

/-! # D4. Canonical signed coefficients of a predecessor pair

Break the tie between opposite equally distant points by the positive
offset on the oriented primitive line. The common signed gcd is absorbed
by the displacement vector, which need not be primitive.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine Plane
open scoped Classical

variable {n : ℕ} {x y z : Grid n} {d : Dir}

abbrev Code := ℕ × ℤ × Dir

def front (x : Grid n) (d : Dir) (y z : Grid n) : Prop :=
  (idx x d y).natAbs < (idx x d z).natAbs ∨
    ((idx x d y).natAbs = (idx x d z).natAbs ∧ 0 < idx x d z)

theorem front_iff (hy : y ∈ line x d) (hz : z ∈ line x d) (hyz : y ≠ z) :
    front x d y z ↔ ¬ front x d z y := by
  have hne : idx x d y ≠ idx x d z := fun h => hyz (index_inj x d hy hz h)
  unfold front
  omega

structure Encoded (x y z : Grid n) (d : Dir) (c : Code) : Prop where
  primitive : Short.Primitive n c.1 c.2.1
  near : step c.2.2 x y c.2.1
  far : step c.2.2 x z c.1
  lower : ht d ≤ ht c.2.2
  upper : ht c.2.2 ≤ n / c.1
  nonzero : c.2.2 ≠ 0

theorem encode (hd : good d) (hy : y ∈ line x d) (hz : z ∈ line x d)
    (hyx : y ≠ x) (hzx : z ≠ x) (hyz : y ≠ z) (hf : front x d y z) :
    ∃ c, Encoded x y z d c := by
  have hne : idx x d y ≠ idx x d z := fun h => hyz (index_inj x d hy hz h)
  have hi := index_ne hy hyx
  have hj := index_ne hz hzx
  have hle : (idx x d y).natAbs ≤ (idx x d z).natAbs := by unfold front at hf; omega
  obtain ⟨g,i,b,h₁,h₂,hb,hcop,hg⟩ := Factors.oriented hi hj
  have hg' : 0 < g.natAbs := hg.symm ▸ Nat.gcd_pos_of_pos_left _ hi
  have hi' : i ≠ 0 := by
    intro h
    rw [h₁,h,mul_zero,Int.natAbs_zero] at hi
    omega
  have hdis : i ≠ b := fun h => hne (by rw [h₁,h₂,h])
  rw [h₁,h₂,Int.natAbs_mul,Int.natAbs_mul] at hle
  have hbound := Nat.le_of_mul_le_mul_left hle hg'
  let W : Dir := (g*d.1,g*d.2)
  have hw : ht d ≤ ht W := by
    simp only [W, ht, Int.natAbs_mul]
    exact max_le_max (Nat.le_mul_of_pos_left _ hg') (Nat.le_mul_of_pos_left _ hg')
  have hpos := (ht_pos hd).trans_le hw
  have hy' : step W x y i := by
    rw [step, (spec hy).1, (spec hy).2, h₁]
    dsimp [W]
    constructor <;> ring
  have hz' : step W x z b := by
    rw [step, (spec hz).1, (spec hz).2, h₂]
    dsimp [W]
    constructor <;> ring
  have len := length hz'
  have hb' : b.natAbs < n := (Nat.le_mul_of_pos_right _ hpos).trans_lt len
  have hn : (b.natAbs : ℤ) = b := by omega
  have hs : ht W ≤ n / b.natAbs := by
    rw [Nat.le_div_iff_mul_le (by omega : 0 < b.natAbs),mul_comm]
    exact len.le
  refine ⟨(b.natAbs,i,W), ?_⟩
  constructor
  · change Short.Primitive n (b.natAbs:ℤ) i
    rw [hn]
    exact ⟨hb,by omega,hi',abs_le.mpr (by omega),hdis,hcop.symm⟩
  · exact hy'
  · change step W x z (b.natAbs:ℤ)
    rwa [hn]
  · exact hw
  · exact hs
  · change W ≠ 0
    intro h
    rw [h] at hpos
    exact (by decide : ¬ 0 < ht 0) hpos

end NTL157.GridLine

#print axioms NTL157.GridLine.front_iff
#print axioms NTL157.GridLine.encode
