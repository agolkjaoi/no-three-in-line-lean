import NTL157.ShortTests
import NTL157.ShortSupport
import NTL157.ShortResonance

/-! A pointwise deletion at every lifted modulus. No upper bound on
the value of a short-pair term is needed. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Short
open Finset
open scoped Classical

namespace Triple
variable (d : Triple) {M V : ℕ} [Fact M.Prime] {z : ℤ} {θ : ZMod M}

variable {b i : ℤ}

theorem no_translate (h : d.Check M V) (hz : |z| ≤ V) (hok : ¬ d.Bad z θ)
    (p : Primitive d.J b i) (hother : ¬(d.x = d.y ∧ d.c = d.x))
    (t : ℤ) : ¬ |d.phase b i z θ - 2001*M*t| ≤ 2*b*d.W := by
  intro ht
  by_cases hf : d.freq b i = 0
  · have hxy : d.x ≠ d.y := by
      intro he
      have heq : d.freq b i = (b-i)*(d.c-d.x) := by rw [freq,← he]; ring
      have hc := (mul_eq_zero.mp (heq.symm.trans hf)).resolve_left p.gap.1.ne'
      exact hother ⟨he,sub_eq_zero.mp hc⟩
    rw [phase,hf,mul_zero,zero_mul,add_zero] at ht
    exact resonance h.pivot h.left h.right hxy p.pos p.index p.bound p.reduced
      hf hz (h.separated hxy) ht
  · exact hok (d.detected p hf ⟨t,ht⟩)

/-- A surviving test can use modulus G or pG. At a common label
the lift must have a nonzero offset modulo p. In the other cases
even this restriction on the lift disappears. -/
def Survives (b i : ℤ) (p : ℕ) (l : ℤ) :=
  Primitive d.J b i ∧ (d.x = d.y → d.c = d.x → ¬ (p:ℤ) ∣ l)

def lifted (b i z : ℤ) (θ : ZMod M) (l : ℤ) :=
  d.phase b i z θ + ((2001*M:ℕ):ℤ)*l

/-- No translated window intersection at any surviving short pair. -/
def Clear (z : ℤ) (θ : ZMod M) :=
  ∀ (b i : ℤ) (p : ℕ) (l t : ℤ), d.Survives b i p l →
    ¬ |d.lifted b i z θ l - ((p*(2001*M):ℕ):ℤ)*t| ≤ 2*b*d.W

theorem clear_of_not_bad (h : d.Check M V) (hz : |z| ≤ V) (hok : ¬ d.Bad z θ) :
    d.Clear z θ := by
  rintro b i p l t ⟨hp,hp'⟩ ht
  by_cases same : d.x = d.y ∧ d.c = d.x
  · obtain ⟨he,hc⟩ := same
    have hg : 2*b*((d.W:ℤ)+V) < ((2001*M:ℕ):ℤ) := by
      have hj := hp.width (d.W+V)
      rw [Nat.cast_add] at hj
      exact hj.trans_lt (by exact_mod_cast h.strict he hc)
    have heq : d.phase b i z θ = (b-i)*z := by
      simp [phase,offset,freq,hc,he]
    rw [lifted,heq] at ht
    have hw : (((2*b*d.W).toNat:ℕ):ℤ) + ((0:ℕ):ℤ) = 2*b*d.W := by
      rw [Nat.cast_zero,add_zero,Int.toNat_of_nonneg]
      have := hp.pos
      positivity
    have bad := gap (common_gap hp.pos hp.bound hz hg hw.le) (hp' he hc) t
    exact bad (ht.trans hw.ge)
  · apply d.no_translate h hz hok hp same (p*t-l)
    convert ht using 2
    unfold lifted
    push_cast
    ring

variable {p r s : ℕ} {l : ℤ}

theorem no_kernel (hc : d.Clear z θ) (hp : d.Survives b i p l)
    (hw : (r:ℤ)+s ≤ 2*b*d.W) :
    Kernel.D (p*(2001*M)) r s (d.lifted b i z θ l) = 0 := by
  refine le_antisymm (le_of_not_gt ?_) (by unfold Kernel.D; positivity)
  intro hi
  obtain ⟨t,ht⟩ := support hi
  exact hc b i p l t hp (ht.trans hw)

/-- Works also at noncoprime scaled slopes a' and b'. -/
theorem no_pass {a' b' C U T j : ℤ} (hc : d.Clear z θ) (hp : d.Survives b i p l)
    (hw : (r:ℤ)+s ≤ 2*b*d.W)
    (hd : ((p*(2001*M):ℕ):ℤ) ∣ U-T-d.lifted b i z θ l) :
    ¬ Tilt.passes (p*(2001*M)) r s a' b' C U T j := by
  intro hi
  obtain ⟨t,ht⟩ := pass_support hd hi
  exact hc b i p l t hp (ht.trans hw)

end Triple

end NTL157.Short

#print axioms NTL157.Short.Triple.no_translate
#print axioms NTL157.Short.Triple.clear_of_not_bad
#print axioms NTL157.Short.Triple.no_kernel
#print axioms NTL157.Short.Triple.no_pass
