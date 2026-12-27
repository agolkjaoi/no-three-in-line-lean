import NTL157.ProxyKernel

/-! Shared labels. One kernel comparison on each displacement suffices.
The box and the coefficient argument are independent of the samples. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Exceptional
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E] (a : Design n L M E)
    {x : Grid n} {c : Code} {r : Fin a.q → Table.Role}
variable {F : Type} (e : E ≃ ZMod M × F) (d : Short.Batch)

open Partner Excess Anisotropic
variable {p B R S : ℕ} [Fact p.Prime] {j : Tag a.q} {V : Proxy a.q M}
    {A : Type} [Fintype A]
    {k m l C : ℤ}

def boxMass (x : Grid n) (j : Tag a.q) (W : Dir) :=
  a.pairWeight x (j.1,j.2.1,W)

theorem shared_test (h : a.Parameters r) (hb : 0 < B) (hd : B ∣ R)
    (ha : Active B M (a.site x).radius R S k m)
    (hbox : Box (a.box x (a.keep x) j) (a.boxMass x j) p (B*M) R S (n/j.1) l
      (Exceptional.unit n) accuracy)
    (g : F ≃ A × Four.GoodForm p) (v : ZMod L → ZMod M → A → ℤ)
    (hm : ∀ u ∈ (a.site x).window, ∀ t, d.Clear ((a.site x).signed u) (e t).1 →
      ∀ W ∈ a.box x (a.keep x) j,
        a.codeMean x u t (j.1,j.2.1,W) ≤ a.boxMass x j W *
          (liftKernel (B*M) R S
            (arg B C k m ((a.site x).signed u) (e t).1 +
              ((B*M : ℕ):ℤ)*v u (e t).1 (g (e t).2).1)
            l (eval (g (e t).2).2.val (residue p W)) + 4/(n:ℝ)^8))
    (hv : ∀ z θ, a.boxWeight x j * Kernel.D (B*M) R S (arg B C k m z θ) ≤ V j z θ) :
    a.LocalTest e d x V j := by
  let I := a.box x (a.keep x) j
  let w := a.boxMass x j
  let f (u : ZMod L) (t : E) :=
    excess I w (B*M) R S (arg B C k m ((a.site x).signed u) (e t).1) l g
      (v u (e t).1) (e t).2
  refine ⟨f, Or.inr ⟨p, inferInstance, A, inferInstance, g,I,w,B,R,S,k,m,l,C,v,
    hbox,hb,hd,ha,rfl⟩, ?_⟩
  intro u hu t ht
  let z := (a.site x).signed u
  let θ := (e t).1
  let y := (e t).2
  let K := liftKernel (p := p) (B*M) R S
    (arg B C k m z θ + ((B*M : ℕ):ℤ)*v u θ (g y).1) l
  have hK : a.portion x j u t ≤ weighted I w (residue p) K (g y).2.val := by
    refine sum_le_sum fun W hw => ?_
    have hn : 0 ≤ K (eval (g y).2.val (residue p W)) := by
      unfold K liftKernel Kernel.D
      positivity
    exact a.trim_kernel h hn (hm u hu t ht W hw)
  have he : weighted I w (residue p) K (g y).2.val -
      a.boxWeight x j * Kernel.D (B*M) R S (arg B C k m z θ) ≤ f u t :=
    le_max_left _ _
  exact hK.trans ((sub_le_iff_le_add.mp he).trans
    ((add_le_add le_rfl (hv z θ)).trans_eq (add_comm _ _)))

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.shared_test
