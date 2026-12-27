import Mathlib.Tactic.Ring
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Group.Basic

/-!
Part D3. The local dichotomy for one role on a high line.
A crowded class need not contain the pivot. Its signed differences still
force many hits in the same fixed test, so no union over classes is needed.
-/
set_option autoImplicit false
open Finset
namespace NTL157.Crowding

variable {G C : Type*} [DecidableEq C]

def other (S : Finset G) (c : G → C) (z : G) := S.filter fun x => c x ≠ c z

/-- Number of ordered triples with three different labels, all distinct
from that of the pivot. A label here is a residue within the given role. -/
def witnesses (S : Finset G) (c : G → C) (z : G) : ℕ :=
  let T := other S c z
  ∑ x ∈ T, ∑ y ∈ other T c x, (other (other T c x) c y).card

lemma exclude {m : ℕ} {S : Finset G} {c : G → C}
    (light : ∀ a, (S.filter fun x => c x = a).card ≤ m)
    {T : Finset G} (ht : T ⊆ S) (z : G) :
    T.card ≤ (other T c z).card + m := by
  have h := card_filter_add_card_filter_not (s := T) (fun x => c x = c z)
  have hh : (T.filter fun x => c x = c z).card ≤ m :=
    (card_le_card (filter_subset_filter _ ht)).trans (light _)
  have h' : (T.filter fun x => c x = c z).card + (other T c z).card = T.card := h
  omega

theorem many {m : ℕ} {S : Finset G} {c : G → C} (z : G)
    (big : 4*m < S.card) (light : ∀ a, (S.filter fun x => c x = a).card ≤ m) :
    6*m^3 ≤ witnesses S c z := by
  let T := other S c z
  have hT : T ⊆ S := filter_subset _ _
  have ht : 3*m ≤ T.card := by
    have h := exclude light (Subset.refl S) z
    unfold T
    omega
  have step (x : G) : 2*m*m ≤ ∑ y ∈ other T c x, (other (other T c x) c y).card := by
    have hu : 2*m ≤ (other T c x).card := by
      have h := exclude light hT x
      omega
    have hs : other T c x ⊆ S := Subset.trans (filter_subset _ T) hT
    calc
      _ ≤ (other T c x).card*m := Nat.mul_le_mul_right m hu
      _ = ∑ _y ∈ other T c x, m := by simp
      _ ≤ _ := sum_le_sum fun y _ => by have := exclude light hs y; omega
  calc
    _ = 3*m*(2*m*m) := by ring
    _ ≤ T.card*(2*m*m) := Nat.mul_le_mul_right _ ht
    _ = ∑ _x ∈ T, 2*m*m := by simp
    _ ≤ _ := sum_le_sum fun x _ => step x

/-- The test set is fixed independently of the crowded class and its anchor.
In the application G is the additive group of signed step indices and
the test set consists of nonzero multiples of p passing the doubled window. -/
theorem dichotomy [AddGroup G] [DecidableEq G] {m : ℕ} (S hits : Finset G)
    (c : G → C) (z : G) (big : 4*m < S.card)
    (test : ∀ x ∈ S, ∀ y ∈ S, c x = c y → x ≠ y → x-y ∈ hits) :
    m ≤ hits.card ∨ 6*m^3 ≤ witnesses S c z := by
  by_cases h : ∀ a, (S.filter fun x => c x = a).card ≤ m
  · exact Or.inr (many z big h)
  obtain ⟨a, ha⟩ := not_forall.mp h
  have ha := lt_of_not_ge ha
  let T := S.filter fun x => c x = a
  obtain ⟨y, hy⟩ := card_pos.mp (lt_of_le_of_lt (Nat.zero_le _) ha)
  have he : m ≤ (T.erase y).card := by
    rw [card_erase_of_mem hy]
    change m < T.card at ha
    omega
  left
  refine he.trans (card_le_card_of_injOn (fun x => x-y) ?_ ?_)
  · intro x hx
    obtain ⟨hne, hxt⟩ := mem_erase.mp hx
    obtain ⟨hxs, hxa⟩ := mem_filter.mp hxt
    obtain ⟨hys, hya⟩ := mem_filter.mp hy
    exact test x hxs y hys (hxa.trans hya.symm) hne
  · intro a _ b _ e
    exact sub_left_inj.mp e

end NTL157.Crowding

#print axioms NTL157.Crowding.many
#print axioms NTL157.Crowding.dichotomy
