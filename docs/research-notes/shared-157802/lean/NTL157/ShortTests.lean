import NTL157.ShortCount
import NTL157.ShortIndex

/-! One modular test covers all nonresonant short pairs. The offset term
is already a multiple of M, so only the difference b-i and the frequency
are needed. Retain the pivot tick for one count and discard it for another. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Short
open Finset
open scoped Classical

namespace Triple
variable (d : Triple) {M V : ℕ} [Fact M.Prime] {z : ℤ} {θ : ZMod M}

def Bad (z : ℤ) (θ : ZMod M) : Prop :=
  ∃ b i : ℤ, Primitive d.J b i ∧ d.freq b i ≠ 0 ∧
    Near M (2*d.J*d.W) (2001*d.freq b i) ((b-i)*z) θ

theorem detected {b i : ℤ} (p : Primitive d.J b i) (hf : d.freq b i ≠ 0)
    (h : ∃ t : ℤ, |d.phase b i z θ - 2001*M*t| ≤ 2*b*d.W) :
    d.Bad z θ := by
  obtain ⟨t,ht⟩ := h
  refine ⟨b,i,p,hf,2001*t-d.offset b i,?_⟩
  rw [show 2001*d.freq b i*θ.val+(b-i)*z-(M:ℤ)*(2001*t-d.offset b i) =
    d.phase b i z θ - 2001*M*t by unfold phase; ring]
  exact ht.trans (p.width d.W)

def count (M : ℕ) [Fact M.Prime] (z : ℤ) :=
  (univ.filter fun θ : ZMod M => d.Bad z θ).card

theorem pair_count (h : d.Check M V) (z : ℤ) :
    d.count M z ≤ (d.J*(2*d.J+1)) * (2*(2*d.J*d.W)+1) := by
  let s := Icc (1:ℤ) d.J ×ˢ Icc (-(d.J:ℤ)) d.J
  have hs : s.card = d.J*(2*d.J+1) := by
    unfold s
    rw [card_product, Int.card_Icc, Int.card_Icc]
    congr 1 <;> omega
  rw [← hs]
  refine le_trans (card_le_card ?_) (union_card (M := M) s
    (fun j => 2001*d.freq j.1 j.2) (fun j => (j.1-j.2)*z) _)
  intro t ht
  obtain ⟨b,i,p,hf,hn⟩ := (mem_filter.mp ht).2
  have hb := p.pos
  have hj := p.small
  have hi := abs_le.mp p.bound
  exact mem_filter.mpr ⟨mem_univ _,(b,i),mem_product.mpr
    ⟨mem_Icc.mpr (by omega),mem_Icc.mpr (by omega)⟩,
    mul_ne_zero (by decide) hf,d.unit_bound h p,hn⟩

theorem gap_count (h : d.Check M V) (hxy : d.x = d.y) (z : ℤ) :
    d.count M z ≤ 2*d.J * (2*(2*d.J*d.W)+1) := by
  let s := Icc (1:ℤ) (2*d.J)
  have hs : s.card = 2*d.J := by unfold s; rw [Int.card_Icc]; omega
  nth_rw 1 [← hs]
  refine le_trans (card_le_card ?_) (union_card (M := M) s
    (fun k => 2001*(k*(d.c-d.y))) (fun k => k*z) (2*d.J*d.W))
  intro t ht
  obtain ⟨b,i,p,hf,hn⟩ := (mem_filter.mp ht).2
  have he : d.freq b i = (b-i)*(d.c-d.y) := by rw [freq,hxy]; ring
  refine mem_filter.mpr ⟨mem_univ _,b-i,mem_Icc.mpr ⟨by have := p.gap; omega,p.gap.2⟩,?_⟩
  rw [← he]
  exact ⟨mul_ne_zero (by decide) hf,d.unit_bound h p,hn⟩

theorem freq_count (h : d.Check M V) (hz : |z| ≤ V) :
    d.count M z ≤ (32*d.J+1) * (2*(2*d.J*(d.W+V))+1) := by
  let s := Icc (-(16*(d.J:ℤ))) (16*d.J)
  have hs : s.card = 32*d.J+1 := by unfold s; rw [Int.card_Icc]; omega
  rw [← hs]
  refine le_trans (card_le_card ?_) (union_card (M := M) s
    (fun m => 2001*m) (fun _ => 0) _)
  intro t ht
  obtain ⟨b,i,p,hf,k,hk⟩ := (mem_filter.mp ht).2
  refine mem_filter.mpr ⟨mem_univ _,d.freq b i,mem_Icc.mpr (abs_le.mp (d.freq_bound h p)),
    mul_ne_zero (by decide) hf,d.unit_bound h p,k,?_⟩
  rw [add_zero,mul_add (2*d.J) d.W V,Nat.cast_add]
  rw [show 2001*d.freq b i*t.val - (M:ℤ)*k =
    (2001*d.freq b i*t.val + (b-i)*z - M*k) - (b-i)*z by ring]
  exact (abs_sub _ _).trans (add_le_add hk (p.shift hz))

end Triple

end NTL157.Short

#print axioms NTL157.Short.Triple.detected
#print axioms NTL157.Short.Triple.pair_count
#print axioms NTL157.Short.Triple.gap_count
#print axioms NTL157.Short.Triple.freq_count
