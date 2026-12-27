import Mathlib.Data.Prod.Lex
import NTL157.TuneInput
import NTL157.RayClock

/-! A phase and its real clock value define a total sweep order by breaking
ties with grid coordinates. The natural rank and the affine ray test below
implement the very same strict comparison, including on flat pieces. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune
open NoThreeLine GridLine.Design

variable {n : ℕ} (phase value : Grid n → ℝ)

def clockStamp (p : Grid n) : ℝ ×ₗ ℝ ×ₗ ℕ ×ₗ ℕ :=
  toLex (phase p,toLex (value p,toLex (p.1.val,p.2.val)))

def earlier (p x : Grid n) : Prop :=
  clockStamp phase value p < clockStamp phase value x

def clockRank (x : Grid n) : ℕ :=
  (Finset.univ.filter fun p => clockStamp phase value p < clockStamp phase value x).card

theorem rank_lt (p x : Grid n) :
    clockRank phase value p < clockRank phase value x ↔ earlier phase value p x := by
  unfold clockRank earlier
  constructor
  · intro h
    by_contra! hn
    apply h.not_ge
    apply Finset.card_le_card
    intro y hy
    obtain ⟨hu,ht⟩ := Finset.mem_filter.mp hy
    exact Finset.mem_filter.mpr ⟨hu,lt_of_lt_of_le ht hn⟩
  · intro h
    apply Finset.card_lt_card
    constructor
    · intro y hy
      obtain ⟨hu,ht⟩ := Finset.mem_filter.mp hy
      exact Finset.mem_filter.mpr ⟨hu,ht.trans h⟩
    · intro hs
      have he := hs (Finset.mem_filter.mpr ⟨Finset.mem_univ p,h⟩)
      exact lt_irrefl _ (Finset.mem_filter.mp he).2

theorem rank_inj : Function.Injective (clockRank phase value) := by
  intro p x h
  have he : clockStamp phase value p = clockStamp phase value x := by
    apply le_antisymm
    · exact le_of_not_gt fun ht => ((rank_lt phase value x p).2 ht).ne h.symm
    · exact le_of_not_gt fun ht => ((rank_lt phase value p x).2 ht).ne h
  simp only [clockStamp, Equiv.apply_eq_iff_eq, Prod.mk.injEq] at he
  exact Prod.ext (Fin.ext he.2.2.1) (Fin.ext he.2.2.2)

def clockKeys (a b : AffineKey) : List AffineKey := [a,b,⟨1,0,0⟩,⟨0,1,0⟩]

def clockTime (x : Grid n) : List ℝ := [phase x,value x,x.1.val,x.2.val]

theorem prior_clock (p x : Grid n) (a b : AffineKey)
    (ha : a.val p = phase p) (hb : b.val p = value p) :
    prior (clockKeys a b) p (clockTime phase value x) ↔ earlier phase value p x := by
  simp only [clockKeys,clockTime,prior,ha,hb,earlier,clockStamp,Prod.Lex.toLex_lt_toLex]
  simp [AffineKey.val]

end NTL157.Tune

#print axioms NTL157.Tune.rank_inj
#print axioms NTL157.Tune.rank_lt
#print axioms NTL157.Tune.prior_clock
