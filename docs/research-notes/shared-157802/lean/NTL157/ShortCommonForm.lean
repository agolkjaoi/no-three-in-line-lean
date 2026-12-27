import NTL157.ShortResidual

/-! D4. The shared quadratic form at three points on one arithmetic line. -/

set_option autoImplicit false
noncomputable section
namespace NTL157.Short

open NTL157.Label NTL157.Excess

/-- Evaluation at the signed index a on the line Z + a W. -/
def point {K : Type*} [Field K] (Z W : K × K) (a : K) : K × K :=
  (Z.1 + a*W.1, Z.2 + a*W.2)

/-- Both constant and linear terms cancel in this order of subtraction. -/
theorem line_difference {K : Type*} [Field K] (f : Form K) (Z W : K × K) (b i : K) :
    i*(eval f (point Z W b)-eval f Z) - b*(eval f (point Z W i)-eval f Z) =
      i*b*(b-i)*eval f W := by
  simp only [eval,point]
  ring

variable {M P p : ℕ} {E : Type}

/-- Integer representative of the projection of one site's quadratic
term to its own label prime. -/
def localQuad (s : Data 2001 M P p E) (e : E) : ℤ :=
  (ZMod.castHom s.divides (ZMod p) (s.quad e)).val

def quadDiff (s x y : Data 2001 M P p E) (e : E) (b i : ℤ) : ℤ :=
  i*(localQuad y e - localQuad s e) - b*(localQuad x e - localQuad s e)

variable [Fact p.Prime]

/-- Only the three projections in the actual draw must agree with the same
form. The other label coordinates need no assumptions. -/
structure OnLine (s x y : Data 2001 M P p E) (e : E) (b i : ℤ)
    (f : Form (ZMod p)) (Z W : ZMod p × ZMod p) : Prop where
  pivot : ZMod.castHom s.divides (ZMod p) (s.quad e) = eval f Z
  first : ZMod.castHom x.divides (ZMod p) (x.quad e) = eval f (point Z W i)
  second : ZMod.castHom y.divides (ZMod p) (y.quad e) = eval f (point Z W b)

variable {s x y : Data 2001 M P p E} {e : E} {b i : ℤ}
  {f : Form (ZMod p)} {Z W : ZMod p × ZMod p}

theorem OnLine.diff (h : OnLine s x y e b i f Z W) :
    (quadDiff s x y e b i : ZMod p) = i*b*(b-i)*eval f W := by
  unfold quadDiff localQuad
  push_cast
  simp only [ZMod.natCast_zmod_val, h.pivot, h.first, h.second]
  exact line_difference f Z W b i

theorem OnLine.nonzero (h : OnLine s x y e b i f Z W)
    (hf : f ∈ Anisotropic.forms (ZMod p)) (hW : W ≠ 0)
    (hcoeff : ¬ (p:ℤ) ∣ i*b*(b-i)) : ¬ (p:ℤ) ∣ quadDiff s x y e b i := by
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd, h.diff]
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd] at hcoeff
  push_cast at hcoeff
  exact mul_ne_zero hcoeff (Anisotropic.eval_ne_zero hf hW)

end NTL157.Short

#print axioms NTL157.Short.line_difference
#print axioms NTL157.Short.OnLine.diff
#print axioms NTL157.Short.OnLine.nonzero
