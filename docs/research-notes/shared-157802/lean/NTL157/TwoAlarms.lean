import NTL157.AllLines
import NTL157.LineRate

/-!
The remaining sweep obligations have no line records. Their numerical
budget is combined with a uniform estimate for all line records on
the actual selected field.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157
open Sweep Finset NoThreeLine
open scoped Classical

namespace Sweep.Params
variable {J : Type} [DecidableEq J] (p : Params J)

theorem allRate_eq (k : ℕ) (x : J) :
    p.allRate k x = Real.exp (p.smallJ k) * p.Hsum k x := by
  rw [Hsum,mul_sum]
  rfl

end Sweep.Params

namespace GridLine.Design
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} {ε b t u loss μ : ℝ}
    {k : ℕ} (a : Design n L M E) {f : Grid n → ℝ}

def lineBound (ε t u : ℝ) (k : ℕ) : ℝ :=
  Real.exp (96*(4/ε)*t*(k:ℝ)^2) *
    (16*(6*a.C)^4 * ((1+ε/8)⁻¹)^(k-4) / t^4 + (n:ℝ)^2 * (u/t)^k)

theorem sweep_lineBound (mg : a.Margins loss) (hf : a.Exact f)
    (fit : (a.sweepParams f ε b t).Fit) (x : Grid n)
    (low : 2/a.U ≤ u) (high : a.cap ≤ u) (hk : 4 ≤ k) :
    (a.sweepParams f ε b t).allRate k x ≤ a.lineBound ε t u k := by
  rw [Params.allRate_eq]
  exact mul_le_mul_of_nonneg_left (a.sweep_Hsum mg hf fit x low high hk) (Real.exp_pos _).le

omit [NeZero L] in
theorem line_setup (hf : a.Exact f) (fit : (a.sweepParams f ε b t).Fit)
    (hk : 4 ≤ k) (ht : 3*(k:ℝ)*b ≤ t) : (a.sweepParams f ε b t).LineSetup k := by
  refine ⟨fit,?_,by omega,ht⟩
  intro x hx
  exact le_antisymm (le_of_not_gt (fun hp => hx ((a.sweep_mem hf x).mpr hp))) (hf.small x).1

structure TwoAlarms (μ loss ε b t u : ℝ) (k : ℕ) : Prop where
  scales : a.SweepScales ε b t
  peak : 1/(2*a.U) < b
  depth : 4 ≤ k
  scale : 3*(k:ℝ)*b ≤ t
  low : 2/a.U ≤ u
  high : a.cap ≤ u
  rest : ∀ f : Grid n → ℝ, a.Exact f → (μ-3*loss)*n < ∑ j ∈ a.sites, f j →
    let p := a.sweepParams f ε b t
    ∃ (R : Type) (P : Records (Grid n) R) (r : Grid n → ℝ),
      p.Part P r p.otherEvent ∧ ∀ x ∈ p.sites, a.lineBound ε t u k + r x ≤ loss

theorem certificates_of_two (mg : a.Margins loss) (w : a.TwoAlarms μ loss ε b t u k) :
    a.SweepCertificates μ loss ε b t := by
  refine ⟨w.scales,w.peak,?_⟩
  intro f hf hm
  obtain ⟨R,P,r,q,budget⟩ := w.rest f hf hm
  have fit := a.sweep_fit hf w.scales (fun j _ => (hf.small j).2.trans_lt w.peak)
  have ls := a.line_setup hf fit w.depth w.scale
  refine ⟨_,_,ls.certificate q ?_⟩
  intro x hx
  have bound := a.sweep_lineBound mg hf fit x w.low w.high w.depth
  exact (add_le_add bound le_rfl).trans (budget x hx)

end GridLine.Design

namespace GridLine

def TwoInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E)
    (ε b t u : ℝ) (k : ℕ), a.Margins tol ∧ a.Estimates tableMass tol ∧
      a.TwoAlarms tableMass tol ε b t u k

theorem target_of_two_inputs (h : TwoInputs) : Target157802 := by
  obtain ⟨N,h⟩ := h
  refine ⟨N, fun n hn => ?_⟩
  obtain ⟨L,M,hL,hM,E,fE,ne,a,ε,b,t,u,k,mg,e,w⟩ := h n hn
  exact a.sweep_finish mg e (a.certificates_of_two mg w)

end GridLine
end NTL157

#print axioms NTL157.Sweep.Params.allRate_eq
#print axioms NTL157.GridLine.Design.sweep_lineBound
#print axioms NTL157.GridLine.Design.line_setup
#print axioms NTL157.GridLine.Design.certificates_of_two
#print axioms NTL157.GridLine.target_of_two_inputs
