import NTL157.AtlasRawCommon
import NTL157.ShortCommon

/-! # D4. A single projected form for all three sites

Role equality is unnecessary. A role merely supplies the common prime,
and the two radii are retained separately. The projection law is a
condition on the board draw before any pivot or pair is selected.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E : Type}
    {a : Design n (2001*M*P) M E}

namespace Labels
variable (l : Labels a) {x : Grid n} {r : Fin a.q} {k : Code}

/-- One form in the prime coordinate shared by the roles of that label. -/
def FormAt (r : Fin a.q) : Prop :=
  letI := a.prime r
  ∀ e, ∃ f : Four.GoodForm (a.layout.p r), ∀ y : Grid n,
    a.layout.p (a.layout.role y) = a.layout.p r →
    ZMod.castHom (l.divides r) (ZMod (a.layout.p r)) (l.quad y e) =
      Excess.eval f.val (pos (a.layout.p r) y)

def atPrime (y : Grid n) {p : ℕ} (h : a.layout.p (a.layout.role y) = p) :
    Label.Data 2001 M P p E where
  divides := h ▸ l.divides (a.layout.role y)
  c := l.c (a.layout.role y)
  position := pos M y
  quad := l.quad y
  radius := (a.site y).radius
  positive := (a.site y).positive
  fits := by
    subst p
    exact (l.period y rfl) ▸ (a.site y).fits
  mass := (a.site y).b
  nonneg := (a.site y).nonneg

omit [NeZero P] in
theorem site_prime (y : Grid n) {p : ℕ} (h : a.layout.p (a.layout.role y) = p) :
    a.site y = Label.site (l.atPrime y h) l.unit l.theta := by
  subst p
  exact l.site y rfl

variable (hx : a.layout.p (a.layout.role x) = a.layout.p r)
    (hy : a.layout.p (a.layout.role (first x k)) = a.layout.p r)
    (hz : a.layout.p (a.layout.role (last x k)) = a.layout.p r)

theorem raw_prime (u : ZMod (2001*M*P)) (e : E) :
    a.codeMean x u e k =
      (∑ V, Distinct.raw (l.atPrime x hx) (l.atPrime (first x k) hy)
        (l.atPrime (last x k) hz) l.unit l.theta u e V)/(M:ℝ)^2 := by
  unfold codeMean rawAt
  conv_lhs => rw [l.lift]
  rw [l.site_prime (first x k) hy,l.site_prime (last x k) hz,l.site_prime x hx]
  rfl

private theorem pos_step {p : ℕ} [Fact p.Prime] {y : Grid n} {W : Dir} {i : ℤ}
    (h : step W x y i) :
    pos p y = Short.point (pos p x) (vec p W) i := by
  have hz := sub_eq_iff_eq_add.mp (displacement p h)
  rw [hz, add_comm]
  rfl

omit [NeZero P] in
theorem on_line (hf : l.FormAt r) (hk : k ∈ a.codes x) (e : E) :
    letI := a.prime r
    ∃ f : Four.GoodForm (a.layout.p r), Short.OnLine (l.atPrime x hx)
      (l.atPrime (first x k) hy) (l.atPrime (last x k) hz) e k.1 k.2.1 f.val
      (pos (a.layout.p r) x) (vec (a.layout.p r) k.2.2) := by
  letI := a.prime r
  obtain ⟨_,_,_,_,_,_,he⟩ := a.mem_codes.mp hk
  obtain ⟨f,hf⟩ := hf e
  exact ⟨f,hf x hx,(hf _ hy).trans (congrArg (Excess.eval f.val) (pos_step he.near)),
    (hf _ hz).trans (congrArg (Excess.eval f.val) (pos_step he.far))⟩

theorem coeff_valid {p : ℕ} [Fact p.Prime] (h : ¬ Exceptional.Bad p k) :
    vec p k.2.2 ≠ 0 ∧ ¬ (p:ℤ) ∣ k.2.1 * (k.1:ℤ) * ((k.1:ℤ)-k.2.1) := by
  refine ⟨fun he => h (.inr (.inr he)),?_⟩
  have hi : ¬ (p:ℤ) ∣ k.2.1 := by
    rw [Int.natCast_dvd]
    exact fun he => h (.inr (.inl (.inl he)))
  have hb : ¬ (p:ℤ) ∣ (k.1:ℤ) := by
    rw [Int.natCast_dvd,Int.natAbs_natCast]
    exact fun he => h (.inl he)
  have hd : ¬ (p:ℤ) ∣ (k.1:ℤ)-k.2.1 := by
    rw [Int.natCast_dvd]
    exact fun he => h (.inr (.inl (.inr he)))
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd] at hi hb hd ⊢
  rw [Int.cast_mul,Int.cast_mul]
  exact mul_ne_zero (mul_ne_zero hi hb) hd

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.site_prime
#print axioms NTL157.GridLine.Design.Labels.raw_prime
#print axioms NTL157.GridLine.Design.Labels.on_line
#print axioms NTL157.GridLine.Design.Labels.coeff_valid
