import NTL157.JointLift
import NTL157.GridLine
import NTL157.OuterForm
import Mathlib.Logic.Equiv.Prod

/-! Combine one independently sampled good quadratic per label into a
single polynomial on the whole board. Any role prime dividing the product
selects one factor, even if several roles use that prime. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.LabelCRT
open NoThreeLine GridLine JointLift Finset
open scoped Classical

variable {ι : Type} [Fintype ι] (p : ι → ℕ) [pr : ∀ i, Fact (p i).Prime]
    (inj : Function.Injective p)

abbrev Draw := ∀ i, Four.GoodForm (p i)

/-- The three coefficients are assembled once, before selecting a site. -/
def board {n : ℕ} (f : Draw p) (y : Grid n) : ZMod (∏ i, p i) :=
  let C := (crt p (fun i => (pr i).out) inj).symm
  C (fun i => (f i).val.1) * (y.1.val:ZMod (∏ i, p i))^2 +
  C (fun i => (f i).val.2.1) * y.1.val * y.2.val +
  C (fun i => (f i).val.2.2) * (y.2.val:ZMod (∏ i, p i))^2

/-- The reduction holds at every site, including pivots carrying a
different label. -/
theorem projection {n : ℕ} (f : Draw p) (y : Grid n) (i : ι) :
    ZMod.castHom (label_dvd p i) (ZMod (p i)) (board p inj f y) =
      Excess.eval (f i).val (pos (p i) y) := by
  have h (a : ∀ j, ZMod (p j)) :
      ZMod.castHom (label_dvd p i) (ZMod (p i))
        ((crt p (fun j => (pr j).out) inj).symm a) = a i :=
    congrFun ((crt p (fun j => (pr j).out) inj).apply_symm_apply a) i
  simp only [board,map_add,map_mul,map_pow,map_natCast,h,Excess.eval,pos]

omit [Fintype ι] in
/-- Expose one coordinate while retaining the product of all others. -/
def split (i : ι) :
    Draw p ≃ (∀ j : {j // j ≠ i}, Four.GoodForm (p j.val)) × Four.GoodForm (p i) :=
  (Equiv.piSplitAt i (fun j => Four.GoodForm (p j))).trans (Equiv.prodComm _ _)

omit [Fintype ι] in
theorem split_snd (i : ι) (f : Draw p) : (split p i f).2 = f i := rfl

omit [Fintype ι] in
private theorem prime_in {q : ℕ} (h : q.Prime) (S : Finset ι) (hd : q ∣ ∏ i ∈ S, p i) :
    ∃ i, q = p i := by
  induction S using Finset.induction_on with
  | empty =>
    rw [prod_empty] at hd
    exact (h.not_dvd_one hd).elim
  | @insert i S hi ih =>
    rw [prod_insert hi] at hd
    rcases h.dvd_mul.mp hd with hl|hr
    · exact ⟨i,(Nat.prime_dvd_prime_iff_eq h (pr i).out).mp hl⟩
    · exact ih hr

/-- Any prime role period dividing the chosen product admits the required
factorization and evaluation formula. No separate role map is needed. -/
theorem factor (n : ℕ) {q : ℕ} [hq : Fact q.Prime] (hd : q ∣ ∏ i, p i) :
    ∃ (A : Type) (_ : Fintype A) (g : Draw p ≃ A × Four.GoodForm q),
      ∀ (f : Draw p) (y : Grid n),
        ZMod.castHom hd (ZMod q) (board p inj f y) =
          Excess.eval (g f).2.val (pos q y) := by
  obtain ⟨i,rfl⟩ := prime_in p hq.out univ hd
  exact ⟨_,inferInstance,split p i,fun f y => projection p inj f y i⟩

end NTL157.LabelCRT

#print axioms NTL157.LabelCRT.projection
#print axioms NTL157.LabelCRT.split_snd
#print axioms NTL157.LabelCRT.factor
