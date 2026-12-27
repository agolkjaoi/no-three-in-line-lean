import NTL157.PartnerSite
import NTL157.PartnerSum

/-! Combine fixed pairs on one sample space without any independence
between groups. Each group may use a different label prime, form and
factorization of the external data. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Partner
open Finset Excess Anisotropic
open scoped Classical

variable {L M : ℕ} [NeZero L] [Fact M.Prime]
    {E F : Type} [Fintype E] [Fintype F] [Nonempty E]
    (site : Plane.Site L E (ZMod M)) (e : E ≃ ZMod M × F)

def Certified (H : ℕ) (U ε : ℝ) (f : ZMod L → E → ℝ) : Prop :=
  ∃ (p : ℕ) (_ : Fact p.Prime) (A : Type) (_ : Fintype A)
    (g : F ≃ A × Four.GoodForm p) (I : Finset Point) (w : Point → ℝ)
    (B r s : ℕ) (k m l c : ℤ) (t : ZMod L → ZMod M → A → ℤ),
      Box I w p (B*M) r s H l U ε ∧ 0 < B ∧ B ∣ r ∧
      Active B M site.radius r s k m ∧
      f = fun u y => excess I w (B*M) r s
        (arg B c k m (site.signed u) (e y).1) l g (t u (e y).1) (e y).2

def avg (f : ZMod L → E → ℝ) :=
  (∑ u ∈ site.window, ∑ y, f u y) / ((site.window.card:ℝ)*Fintype.card E)

theorem certified_bound {H : ℕ} {U ε : ℝ} {f : ZMod L → E → ℝ}
    (h : Certified site e H U ε f) :
    (∀ u y, 0 ≤ f u y) ∧ avg site f ≤ 324*U*(H:ℝ)^2*ε := by
  obtain ⟨p,hp,A,fa,g,I,w,B,r,s,k,m,l,c,t,box,hb,hd,ha,rfl⟩ := h
  exact ⟨fun _ _ => le_max_right _ _, site_excess site e I w box hb hd ha g c t⟩

structure Bundle (L : ℕ) (E : Type) where
  count : ℕ
  N : ℕ
  A : ℕ
  C : ℝ
  ε : ℝ
  b : Fin count → ℕ
  H : Fin count → ℕ
  U : Fin count → ℝ
  err : Fin count → ZMod L → E → ℝ
  rest : ZMod L → E → ℝ

namespace Bundle
variable (d : Bundle L E)

structure Checks : Prop where
  pos : 0 ≤ d.C
  eps : 0 ≤ d.ε
  lower : ∀ i, 1 ≤ d.b i ∧ d.b i ≤ d.N
  mass : ∀ i, d.U i * ((d.H i:ℝ) * d.b i)^2 ≤ d.C
  fibres : ∀ t ∈ Icc 1 d.N, (univ.filter fun i => d.b i = t).card ≤ d.A*t
  valid : ∀ i, Certified site e (d.H i) (d.U i) d.ε (d.err i)
  nonneg : ∀ u ∈ site.window, ∀ y, 0 ≤ d.rest u y

def total (u : ZMod L) (y : E) := d.rest u y + ∑ i, d.err i u y

def budget := avg site d.rest + d.A*(324*d.C*d.ε)*((Nat.log 2 d.N:ℝ)+2)

theorem total_bound (h : d.Checks site e) :
    (∀ u ∈ site.window, ∀ y, 0 ≤ d.total u y) ∧ avg site d.total ≤ d.budget site := by
  have he := fun i => certified_bound site e (h.valid i)
  refine ⟨fun u hu y => add_nonneg (h.nonneg u hu y)
    (sum_nonneg fun i _ => (he i).1 u y),?_⟩
  have ht : avg site d.total = avg site d.rest + ∑ i, avg site (d.err i) := by
    unfold avg total
    simp only [sum_add_distrib, div_eq_mul_inv]
    simp_rw [sum_comm (t := (univ : Finset (Fin d.count)))]
    rw [add_mul,← sum_mul]
  rw [ht,budget]
  exact add_le_add le_rfl ((sum_le_sum fun i _ => (he i).2).trans
    (sum_boxes univ d.b d.U d.H h.pos h.eps (fun i _ => h.lower i)
      (fun i _ => h.mass i) h.fibres))
end Bundle

end NTL157.Partner

#print axioms NTL157.Partner.certified_bound
#print axioms NTL157.Partner.Bundle.total_bound
