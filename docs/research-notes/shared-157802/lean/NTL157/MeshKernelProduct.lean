import NTL157.ExceptionMesh
import NTL157.MeshCount

/-! Match the affine tests to the common integer kernel. Both periods
are allowed to be larger than the kernel period. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mesh
open Label JointLift Finset
open scoped Classical

variable {n B M p q N r s : ℕ} {i b a d : ℤ}

/-- The same integer slope relation determines both the phase and the
absolute radius of the mesh after rescaling. -/
theorem match_tick (X : ℤ) (h : (N:ℤ)*a = (B*M*p:ℕ)*i)
    (ht : 0 < B*M*p) :
    ((i*X:ℤ):ℝ) = N*(a:ℝ)*phase B M p X ∧
    ((i.natAbs*r:ℕ):ℝ) = N*|(a:ℝ)| * width B M p r := by
  have hc : (N:ℝ)*a = ((B*M*p:ℕ):ℝ)*i := by exact_mod_cast h
  have hz : 0 < ((B*M*p:ℕ):ℝ) := Nat.cast_pos.mpr ht
  constructor
  · rw [Int.cast_mul,phase,hc]
    field_simp
  · rw [Nat.cast_mul,Nat.cast_natAbs,Int.cast_abs,width,
      ← abs_of_nonneg (Nat.cast_nonneg N : (0:ℝ) ≤ N),← abs_mul,hc,
      abs_mul,abs_of_pos hz]
    field_simp

theorem width_le (ht : 0 < B*M*p) (hr : 2*r ≤ B*M*p) :
    width B M p r ≤ 1 :=
  (div_le_one (Nat.cast_pos.mpr ht : (0:ℝ) < _)).mpr (Nat.cast_le.mpr (by omega))

variable [NeZero B] [NeZero M] [NeZero p] [NeZero q]

/-- A single comparison with the kernel, including the uniform
mesh error. Here a and d are the actual affine steps. The unscaled
indices i and b enter the final expression. -/
theorem kernel_product (w w' : ℝ) (X Y : ℤ)
    (hn : 0 < n) (hN : 0 < N) (hM : n^12 ≤ M) (hm : M ∣ N)
    (hw : 0 ≤ w) (hw' : 0 ≤ w') (hr : 0 < r) (hs : 0 < s)
    (hfit : 2*r ≤ B*M*p) (hfit' : 2*s ≤ B*M*q)
    (ht : 1/(n:ℝ) ≤ width B M p r) (hu : 1/(n:ℝ) ≤ width B M q s)
    (ha : a ≠ 0) (ha' : a.natAbs ≤ n^2) (hd : 0 < d) (hd' : d.natAbs ≤ n^2)
    (had : IsCoprime a d)
    (hx : (N:ℤ)*d = (B*M*p:ℕ)*b) (hy : (N:ℤ)*a = (B*M*q:ℕ)*i) :
    (∑ j : ZMod M, val B M p r w a X j * val B M q s w' d Y j)/M ≤
      w*w' * (Kernel.D N (b.natAbs*r) (i.natAbs*s) (b*X-i*Y) + 4/(n:ℝ)^8) := by
  have h₁ := NeZero.pos (B*M*p)
  have h₂ := NeZero.pos (B*M*q)
  obtain ⟨hU,hR⟩ := match_tick (r := r) (B := B) (M := M) (p := p) X hx h₁
  obtain ⟨hV,hS⟩ := match_tick (r := s) (B := B) (M := M) (p := q) Y hy h₂
  rw [abs_of_pos (by positivity : (0:ℝ) < d)] at hR
  rw [product hr hs]
  apply mul_le_mul_of_nonneg_left _ (mul_nonneg hw hw')
  exact Exceptional.mesh_bound hn hN hM hm ha ha' hd hd' had
    ⟨ht,width_le h₁ hfit⟩ ⟨hu,width_le h₂ hfit'⟩ hU hV hR hS

end NTL157.Mesh

#print axioms NTL157.Mesh.match_tick
#print axioms NTL157.Mesh.width_le
#print axioms NTL157.Mesh.kernel_product
