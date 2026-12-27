import NTL157.ProxyTail

/-! A sufficient condition without an input list of exceptional pairs
or a numerical allowance for the individual shared-form groups. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open NoThreeLine Finset
open scoped Classical
namespace Design
variable {n L M : ℕ} [NeZero L] [Fact M.Prime] {E F : Type}
    [Fintype E] [Fintype F] [Nonempty E] (a : Design n L M E)
    (r : Fin a.q → Table.Role) (e : E ≃ ZMod M × F)

structure Proxied (b : Grid n → Shift.Batch) (d : Grid n → Short.Batch)
    (P : Grid n → Proxy a.q M) : Prop extends a.Parameters r where
  large : (10:ℝ)^46 ≤ Real.log n
  grows : ∀ j, (10:ℝ)^46 ≤ a.layout.p j
  baseline : (tableMass - tol/2)*n ≤ ∑ x ∈ a.sites, (a.site x).b
  checks : ∀ x ∈ a.sites, (b x).Checks M (a.site x).radius
  tests : ∀ x ∈ a.sites, (d x).Checks M (a.site x).radius
  fits : ∀ x ∈ a.sites, (b x).budget + Partner.margin n ≤ a.room r x
  short : ∀ x ∈ a.sites, (d x).allowance M (a.site x).radius ≤ tol^2/432
  shifts : ∀ x ∈ a.sites, (b x).allowance ≤ tol^2/432
  localTest : ∀ x ∈ a.sites, ∀ j ∈ a.groups x, a.LocalTest e (d x) x (P x) j
  tail : (∑ x ∈ a.sites, (a.site x).b *
    (a.tailMean (d x) (b x) (P x) x / Partner.margin n)) ≤ tol^2/96*n

theorem separated_of_proxied {b : Grid n → Shift.Batch} {d : Grid n → Short.Batch}
    {P : Grid n → Proxy a.q M} (h : a.Proxied r e b d P) :
    a.Separated r e b d (Partner.margin n)
      (fun x => a.proxyDebit e (d x) (b x) (P x) x) := by
  have hn : 0 < n := Nat.cast_pos.mp (show 0 < (n:ℝ) by
    rw [← h.root]; exact pow_pos h.positive _)
  refine ⟨h.toParameters,Partner.margin_pos (le_trans (by norm_num) h.large),
    h.baseline,h.checks,?_,?_⟩
  · exact fun x hx => ⟨h.tests x hx,h.fits x hx,
      (fun u _ => a.debit_nn e _ _ _ x u),(fun u _ => a.to_shift e _ _ _ x u)⟩
  · let V (x : Grid n) := a.tailMean (d x) (b x) (P x) x / Partner.margin n
    have hh (x) (hx : x ∈ a.sites) :
        (a.site x).b * (a.payment (a.proxyDebit e (d x) (b x) (P x) x) (Partner.margin n) x +
          (d x).allowance M (a.site x).radius + (b x).allowance) ≤
        (a.site x).b * V x + (a.site x).b * (7*tol^2/864) := by
      rw [← mul_add]
      apply mul_le_mul_of_nonneg_left _ (a.site x).nonneg
      have he := a.debit_price e (d x) (b x) (P x)
        hn h.large h.roles (fun j => (a.prime j).out) h.grows (h.localTest x hx)
      unfold V
      linarith only [he,h.short x hx,h.shifts x hx]
    apply (sum_le_sum hh).trans
    rw [sum_add_distrib,← sum_mul]
    exact (add_le_add h.tail (mul_le_mul_of_nonneg_right (a.mass_cap h.toParameters hn)
      (show (0:ℝ) ≤ 7*tol^2/864 by positivity))).trans_eq (by ring)

end Design

def ProxyInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E)
    (r : Fin a.q → Table.Role) (F : Type) (_ : Fintype F) (e : E ≃ ZMod M × F)
    (b : Grid n → Shift.Batch) (d : Grid n → Short.Batch)
    (P : Grid n → Design.Proxy a.q M), a.Proxied r e b d P

theorem target_of_proxy (h : ProxyInputs) : Target157802 := by
  apply target_of_separated
  obtain ⟨N,g⟩ := h
  refine ⟨N,?_⟩
  intro n hn
  obtain ⟨L,M,nz,hp,E,fe,ne,a,r,F,ff,e,b,d,P,p⟩ := g n hn
  exact ⟨L,M,nz,hp,E,fe,ne,a,r,F,ff,e,b,d,Partner.margin n,_,
    a.separated_of_proxied r e p⟩

end NTL157.GridLine

#print axioms NTL157.GridLine.Design.separated_of_proxied
#print axioms NTL157.GridLine.target_of_proxy
