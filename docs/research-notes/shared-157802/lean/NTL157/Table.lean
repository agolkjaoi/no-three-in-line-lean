import NTL157.Price
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Data.Fintype.Basic

/-!
The 21 widths, the nine groups, and the integer prices of Part F.
A threshold representation of min avoids generating a separate family of
42 compressed prefix masks for each pivot. The large ranges are symbolic.
-/

set_option autoImplicit false
open Finset

namespace NTL157.Table

abbrev Role := Fin 21

def widths : List ℕ := [
  436260144642, 418496634721, 400678755930, 384936807638,
  315719119044, 307822510978, 285145297804, 258040853049,
  225823678812, 205546875331, 188923371574, 171073534499,
  144140665895, 139994172069, 126080403058, 115199210273,
  74388464243, 25930303140, 8763789592, 1700613338, 50000]

def width (i : Role) : ℕ := widths.getD i.val 0
def group (i : Role) : ℕ := if i.val < 16 then i.val / 4 else i.val - 12
def modulus (i : Role) : ℕ := widths.getD (if i.val < 16 then (i.val / 4)*4 else i.val) 0

def F : ℕ := 6000000000000
def K : ℕ := F + 60000

/-- Integer checks include the gap for the alternative four-point proof. -/
theorem data : ∀ i : Role, group i < 9 ∧ 50000 ≤ width i ∧
    width i ≤ modulus i ∧ modulus i ≤ 436260144642 ∧
    16 * (modulus i - width i) ≤ 1000000000000 ∧
    2 * modulus i ≤ 3 * width i := by decide

theorem same_mod : ∀ i j : Role, group i = group j → modulus i = modulus j := by
  decide

theorem ratio (i v : Role) (h : group i = group v) : 2 * width i ≤ 3 * width v := by
  have hi := data i
  have hv := data v
  have := same_mod i v h
  omega

def common (u t : ℕ) := max (2*t) (3*min t u)

def extra (v : Role) (g t : ℕ) :=
  if g = group v then 3*min t (width v) else 3*t - common (width v) t

def discount (v i j : Role) : ℕ :=
  let t := min (width i) (width j)
  if group i = group j then
    if group i = group v then max (3*t) (6*min t (width v)) else 3*t
  else common (width v) t

def price (v i j : Role) : ℕ := K - discount v i j

theorem discount_range (v i j : Role) :
    60000 ≤ discount v i j ∧ discount v i j ≤ F := by
  have hi := data i
  have hj := data j
  unfold discount common F
  dsimp only
  split <;> try split
  all_goals omega

theorem decompose (v i j : Role) :
    discount v i j =
      common (width v) (min (width i) (width j)) +
      if group i = group j then extra v (group i) (min (width i) (width j)) else 0 := by
  unfold discount extra common
  by_cases hij : group i = group j
  · by_cases hiv : group i = group v
    · have h := ratio i v hiv
      simp only [if_pos hij, if_pos hiv]
      omega
    · simp only [if_pos hij, if_neg hiv]
      omega
  · simp [hij]

/-- Height zero is unused by a group unless its label matches. Column 0
is the common part, columns 1 through 9 are local to their groups. -/
def level (v i : Role) (c : ℕ) : ℕ :=
  if c = 0 then common (width v) (width i)
  else if c = group i + 1 then extra v (group i) (width i) else 0

theorem level_le (v i : Role) (c : ℕ) : level v i c ≤ K := by
  have := data i
  unfold level extra common K F
  split_ifs <;> omega

theorem meet (v i j : Role) :
    ∑ c ∈ range 10, min (level v i c) (level v j c) = discount v i j := by
  rw [decompose, show 10 = 9 + 1 from rfl, sum_range_succ', add_comm]
  congr 1
  · simp only [level, if_true, common]
    omega
  · rw [sum_eq_single (group i)]
    · by_cases h : group i = group j
      · simp only [level, Nat.succ_ne_zero, h, if_true,
          if_false, extra, common]
        split <;> omega
      · simp [level, h]
    · intro k _ hk
      simp [level, hk]
    · intro hn
      exact False.elim (hn (mem_range.mpr (data i).1))

def masks : Finset (ℕ × ℕ) := range 10 ×ˢ range K

def bit (v : Role) (k : ℕ × ℕ) (i : Role) : ℕ :=
  if k.2 < level v i k.1 then 1 else 0

lemma layers (x y : ℕ) (hx : x ≤ K) :
    (∑ t ∈ range K, ((if t < x then 1 else 0 : ℕ) * (if t < y then 1 else 0))) =
      min x y := by
  have hf : (range K).filter (fun t => t < min x y) = range (min x y) := by
    ext t
    simp only [mem_filter, mem_range]
    omega
  calc
    _ = ∑ t ∈ range K, (if t < min x y then 1 else 0 : ℕ) := by
      refine sum_congr rfl fun t _ => ?_
      split_ifs <;> omega
    _ = _ := by rw [← sum_filter, hf]; simp

theorem entry (v i j : Role) :
    price v i j + ∑ k ∈ masks, 1 * bit v k i * bit v k j = K := by
  have h : (∑ k ∈ masks, 1 * bit v k i * bit v k j) = discount v i j := by
    rw [masks, sum_product, ← meet]
    refine sum_congr rfl fun c _ => ?_
    simp only [one_mul, bit]
    exact layers _ _ (level_le v i c)
  rw [h, price, Nat.sub_add_cancel]
  exact (discount_range v i j).2.trans (Nat.le_add_right _ _)

end NTL157.Table

#print axioms NTL157.Table.data
#print axioms NTL157.Table.entry
