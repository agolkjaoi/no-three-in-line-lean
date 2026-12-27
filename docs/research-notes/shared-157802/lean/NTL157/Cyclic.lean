import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Equiv.Basic

/-!
Part D1. A common cyclic intercept projected to any divisor has exactly
uniform residues. Passing a translated half-open window leaves a uniform
signed tick, including when the window occupies the whole period.
-/

set_option autoImplicit false

namespace NTL157.Cyclic

open Finset
open scoped Classical

def hit {L : ℕ} (q r : ℕ) (u : ZMod L) : Prop :=
  ∃ x : ℤ, -(r : ℤ) ≤ x ∧ x < (r : ℤ) ∧ ((q : ℤ) ∣ ((u.val : ℤ) - x))

def ticks (r : ℕ) : Finset ℤ := Ico (-(r : ℤ)) (r : ℤ)

theorem card_ticks (r : ℕ) : (ticks r).card = 2*r := by
  rw [ticks, Int.card_Ico]
  omega

variable {L q r : ℕ} [NeZero L]

theorem projected_val (d : q ∣ L) (u : ZMod L) :
    ((u.val : ℤ) : ZMod q) = ZMod.castHom d (ZMod q) u := by
  rw [Int.cast_natCast, ← map_natCast (ZMod.castHom d (ZMod q)), ZMod.natCast_zmod_val]

/-- A hit is exactly the presence of a signed representative after projection. -/
theorem hit_iff (d : q ∣ L) (r : ℕ) (u : ZMod L) :
    hit q r u ↔ ∃ x ∈ ticks r, (x : ZMod q) = ZMod.castHom d (ZMod q) u := by
  simp only [hit, ticks, mem_Ico, ← projected_val d, ZMod.intCast_eq_intCast_iff_dvd_sub,
    and_assoc]

/-- Replace any base tick by its selected integer representative before shifting. -/
theorem hit_add_iff (d : q ∣ L) (r : ℕ) (u : ZMod L) (z : ℤ) :
    hit q r (u + (z : ZMod L)) ↔
      ∃ x ∈ ticks r, ((q : ℤ) ∣ ((u.val : ℤ) + z - x)) := by
  rw [hit_iff d]
  simp only [map_add, map_intCast, ← projected_val d u, ← Int.cast_add,
    ZMod.intCast_eq_intCast_iff_dvd_sub]

theorem hit_intCast_iff (d : q ∣ L) (r : ℕ) (z : ℤ) :
    hit q r (z : ZMod L) ↔ ∃ x ∈ ticks r, ((q : ℤ) ∣ (z - x)) := by
  rw [hit_iff d]
  simp only [map_intCast, ZMod.intCast_eq_intCast_iff_dvd_sub]

/-- No duplicate residues in a half-open interval of length at most q. -/
theorem ticks_inj (hr : 2*r ≤ q) :
    Set.InjOn (fun x : ℤ => (x : ZMod q)) (ticks r : Set ℤ) := by
  intro a ha b hb he
  change a ∈ ticks r at ha
  change b ∈ ticks r at hb
  rw [ticks, mem_Ico] at ha hb
  change (a : ZMod q) = (b : ZMod q) at he
  have h : (a + (r : ℤ)) % q = (b + (r : ℤ)) % q := by
    apply (ZMod.intCast_eq_intCast_iff' _ _ q).mp
    rw [Int.cast_add, Int.cast_add, he]
  rw [Int.emod_eq_of_lt (by omega) (by omega), Int.emod_eq_of_lt (by omega) (by omega)] at h
  omega

variable {A : Type*} [AddCommMonoid A]

/-- A translation argument proves uniformity for arbitrary weights on residues.
The total on the left uses the projection from the common period L. -/
theorem uniform [NeZero q] (d : q ∣ L) (f : ZMod q → A) :
    q • (∑ u : ZMod L, f (ZMod.castHom d (ZMod q) u)) =
      L • (∑ x : ZMod q, f x) := by
  let π := ZMod.castHom d (ZMod q)
  have outer (x : ZMod q) : (∑ u : ZMod L, f (π u)) = ∑ u : ZMod L, f (π u + x) := by
    obtain ⟨z, rfl⟩ := ZMod.castHom_surjective d x
    symm
    apply Fintype.sum_equiv (Equiv.addRight z)
    intro u
    change f (π u + π z) = f (π (u+z))
    rw [map_add]
  have inner (u : ZMod L) : (∑ x : ZMod q, f (π u + x)) = ∑ x : ZMod q, f x :=
    Fintype.sum_equiv (Equiv.addLeft (π u)) _ _ fun _ => rfl
  calc
    _ = ∑ _ : ZMod q, ∑ u : ZMod L, f (π u) := by
      rw [sum_const, card_univ, ZMod.card]
    _ = ∑ x : ZMod q, ∑ u : ZMod L, f (π u + x) :=
      sum_congr rfl fun x _ => outer x
    _ = _ := by
      rw [sum_comm]
      simp_rw [inner]
      rw [sum_const, card_univ, ZMod.card]

/-- Weighted hit identity after any translation of the common intercept.
A function on residues may take arbitrary prescribed values on the signed
ticks thanks to injectivity. No division by a count is used. -/
theorem hit_uniform (hq : 0 < q) (d : q ∣ L) (hr : 2*r ≤ q)
    (v : ZMod L) (f : ZMod q → A) :
    q • (∑ u : ZMod L, if hit q r (u+v) then f (ZMod.castHom d (ZMod q) (u+v)) else 0) =
      L • ∑ x ∈ ticks r, f (x : ZMod q) := by
  letI : NeZero q := ⟨hq.ne'⟩
  let S := (ticks r).image (fun x : ℤ => (x : ZMod q))
  let g : ZMod q → A := fun a => if a ∈ S then f a else 0
  let π := ZMod.castHom d (ZMod q)
  have member (u : ZMod L) : hit q r u ↔ π u ∈ S := by
    rw [hit_iff d]
    exact mem_image.symm
  calc
    _ = q • ∑ u : ZMod L, g (π u) := by
      congr 1
      apply Fintype.sum_equiv (Equiv.addRight v)
      intro u
      change (if hit q r (u+v) then f (π (u+v)) else 0) = g (π (u+v))
      simp only [member, g]
    _ = L • ∑ x : ZMod q, g x := uniform d g
    _ = _ := by
      unfold g S
      rw [← sum_filter, filter_mem_eq_inter, univ_inter, sum_image (ticks_inj hr)]

/-- The width bound makes the signed representative on a hit unique. -/
theorem hit_unique (d : q ∣ L) (hr : 2*r ≤ q) (u : ZMod L) :
    hit q r u ↔ ∃! x ∈ ticks r, ((q : ℤ) ∣ ((u.val : ℤ) - x)) := by
  have hi := ticks_inj hr
  rw [hit_iff d]
  constructor
  · rintro ⟨x, hx, he⟩
    refine ⟨x, ⟨hx, ?_⟩, ?_⟩
    · rw [← projected_val d, ZMod.intCast_eq_intCast_iff_dvd_sub] at he
      exact he
    · rintro y ⟨hy, he'⟩
      rw [← ZMod.intCast_eq_intCast_iff_dvd_sub, projected_val d] at he'
      exact hi hy hx (he'.trans he.symm)
  · rintro ⟨x, ⟨hx, he⟩, _⟩
    exact ⟨x, hx, by rw [← projected_val d, ZMod.intCast_eq_intCast_iff_dvd_sub]; exact he⟩

/-- An observable on the large group may be evaluated on signed ticks
whenever its value on a successful intercept is determined by that tick. -/
theorem hit_filter_signed (hq : 0 < q) (d : q ∣ L) (hr : 2*r ≤ q)
    (v : ZMod L) (F : ZMod L → A) (f : ℤ → A)
    (hF : ∀ u : ZMod L, ∀ x ∈ ticks r,
      ((q : ℤ) ∣ (((u+v).val : ℤ) - x)) → F u = f x) :
    q • (∑ u ∈ univ.filter (fun u : ZMod L => hit q r (u+v)), F u) =
      L • ∑ x ∈ ticks r, f x := by
  let g : ZMod q → A := fun a => ∑ x ∈ ticks r, if (x : ZMod q) = a then f x else 0
  have hg (x : ℤ) (hx : x ∈ ticks r) : g (x : ZMod q) = f x := by
    unfold g
    rw [sum_eq_single_of_mem x hx]
    · simp
    · intro y hy hne
      exact if_neg (fun h => hne (ticks_inj hr hy hx h))
  rw [sum_filter]
  refine Eq.trans ?_ ((hit_uniform hq d hr v g).trans ?_)
  · congr 1
    refine sum_congr rfl fun u _ => ?_
    by_cases hu : hit q r (u+v)
    · rw [if_pos hu, if_pos hu]
      obtain ⟨x, hx, he⟩ := (hit_iff d r (u+v)).mp hu
      rw [← he, hg x hx]
      rw [← projected_val d, ZMod.intCast_eq_intCast_iff_dvd_sub] at he
      exact hF u x hx he
    · rw [if_neg hu, if_neg hu]
  · exact congrArg (fun y : A => L • y) (sum_congr rfl hg)

theorem hit_count_add (hq : 0 < q) (d : q ∣ L) (hr : 2*r ≤ q) (v : ZMod L) :
    (univ.filter (fun u : ZMod L => hit q r (u+v))).card * q = L * (2*r) := by
  have h := hit_uniform hq d hr v (fun _ => (1 : ℕ))
  simpa [← sum_filter, card_ticks, Nat.mul_comm q] using h

theorem hit_count (hq : 0 < q) (d : q ∣ L) (hr : 2*r ≤ q) :
    ((Finset.univ : Finset (ZMod L)).filter (hit q r)).card * q = L * (2*r) := by
  simpa using hit_count_add hq d hr 0

#print axioms NTL157.Cyclic.hit_add_iff
#print axioms NTL157.Cyclic.hit_intCast_iff
#print axioms NTL157.Cyclic.uniform
#print axioms NTL157.Cyclic.hit_uniform
#print axioms NTL157.Cyclic.hit_unique
#print axioms NTL157.Cyclic.hit_filter_signed
#print axioms NTL157.Cyclic.hit_count_add
#print axioms NTL157.Cyclic.hit_count

end NTL157.Cyclic
