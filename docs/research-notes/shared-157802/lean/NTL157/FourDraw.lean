import NTL157.FourMass
import NTL157.WitnessSet
import NTL157.RoleSlice

/-!
D3. A line at a passing pivot. The experiment parameters do not
depend on its direction. All segments use the same form and slope.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset Anisotropic
open scoped Classical

structure Draw (p M : ℕ) where
  base : ℕ
  k : ℕ
  x : ℤ
  c : ℕ
  θ : ZMod M
  z : Point p
  unit : IsUnit (p:ZMod M)
  pos : 0 < base
  pivot : x ∈ Cyclic.ticks (base*p*k)

structure Segment (p M : ℕ) where
  D : Point M
  v : Point p
  I : Finset ℤ
  N : ℕ
  slope : D ≠ 0
  field : v ≠ 0
  short : ∀ i ∈ I, i.natAbs ≤ N
  span : ∀ i ∈ I, ∀ j ∈ I, (i-j).natAbs ≤ N

variable {p M n m : ℕ} [Fact p.Prime] [Fact M.Prime]

def avg (f : Quad p → Point M → ℝ) : ℝ :=
  (∑ Q ∈ forms (ZMod p), ∑ V, f Q V) / ((forms (ZMod p)).card * (M:ℝ)^2)

theorem avg_mono {f g : Quad p → Point M → ℝ}
    (h : ∀ Q ∈ forms (ZMod p), ∀ V, f Q V ≤ g Q V) : avg f ≤ avg g := by
  apply div_le_div_of_nonneg_right _ (by positivity)
  exact sum_le_sum fun Q hQ => sum_le_sum fun V _ => h Q hQ V

theorem avg_mul (f : Quad p → Point M → ℝ) (x : ℝ) :
    avg f * x = avg (fun Q V => f Q V * x) := by
  simp only [avg, ← sum_mul, div_mul_eq_mul_div]

theorem avg_add (f g : Quad p → Point M → ℝ) :
    avg (fun Q V => f Q V + g Q V) = avg f + avg g := by
  simp only [avg, sum_add_distrib, add_div]

theorem avg_sum {ι : Type*} (I : Finset ι) (f : ι → Quad p → Point M → ℝ) :
    avg (fun Q V => ∑ i ∈ I, f i Q V) = ∑ i ∈ I, avg (f i) := by
  simp only [avg, div_eq_mul_inv, ← sum_mul]
  congr 1
  rw [sum_comm (s := I)]
  exact sum_congr rfl fun _ _ => sum_comm

theorem avg_slope {D : Point M} (hd : D ≠ 0) (f : ZMod M → ℝ) (hf : ∀ y, 0 ≤ f y) :
    avg (fun (_ : Quad p) V => f (Slope.dot D V)) ≤ (∑ y, f y) / M := by
  rw [avg, Slope.single hd f, ZMod.card, sum_const, nsmul_eq_mul]
  by_cases hz : (forms (ZMod p)).card = 0
  · rw [hz, Nat.cast_zero, zero_mul, zero_div]
    exact div_nonneg (sum_nonneg fun _ _ => hf _) (Nat.cast_nonneg _)
  have hm := NeZero.pos M
  exact le_of_eq (by field_simp)

variable (a : Draw p M) (s : Segment p M)

def live (Q : Quad p) (V : Point M) : Finset ℤ :=
  s.I.filter fun j => roleHit a.base a.k a.unit a.x a.c s.D a.θ Q a.z s.v j V

def count (Q : Quad p) (V : Point M) :=
  Crowding.witnesses (live a s Q V) (fun j => (j:ZMod p)) 0

def many (m : ℕ) (Q : Quad p) (V : Point M) : ℝ :=
  if 6*m^3 ≤ count a s Q V then 1 else 0

def heavy (m : ℕ) (Q : Quad p) (V : Point M) : ℝ :=
  if 4*m < (live a s Q V).card then 1 else 0

theorem witness_average :
    avg (fun Q V => (count a s Q V:ℝ)) =
      ∑ r ∈ triples p s.I, roleFreq a.base a.k a.unit a.x a.c s.D a.θ a.z s.v r := by
  let H (r : Vec) (Q : Quad p) (V : Point M) : ℝ :=
    if sameRole a.base a.k a.unit a.x 1 a.c s.D a.θ Q a.z s.v r V then 1 else 0
  have eq (Q : Quad p) (V : Point M) :
      (count a s Q V:ℝ) = ∑ r ∈ triples p s.I, H r Q V := by
    unfold count
    rw [witness_sum (I := s.I) (S := live a s Q V) (filter_subset _ _)]
    refine sum_congr rfl fun r hr => ?_
    apply if_congr _ rfl rfl
    rw [sameRole_iff_roleHit]
    exact ⟨fun h i => (mem_filter.mp (h i)).2, fun h i =>
      mem_filter.mpr ⟨(mem_triples.mp hr).1 i, h i⟩⟩
  simp_rw [eq]
  exact avg_sum (triples p s.I) H

theorem expected (h : Regime p M n a.k) (hn : s.N ≤ n) :
    avg (fun Q V => (count a s Q V:ℝ)) ≤
      2 * price p n ((p:ℝ)*((a.k:ℝ)/M)) * (s.N:ℝ)^3 := by
  rw [witness_average]
  exact four_sum h hn a.pos a.unit a.pivot s.slope s.field a.θ a.z (triples p s.I)
    (fun _ hr => (mem_triples.mp hr).2)
    (fun _ hr i => s.short _ ((mem_triples.mp hr).1 i))

theorem many_bound (h : Regime p M n a.k) (hn : s.N ≤ n) (m : ℕ) :
    avg (many a s m) * (6*(m:ℝ)^3) ≤
      2 * price p n ((p:ℝ)*((a.k:ℝ)/M)) * (s.N:ℝ)^3 := by
  rw [avg_mul]
  apply le_trans _ (expected a s h hn)
  refine avg_mono fun Q _ V => ?_
  unfold many
  split
  · rename_i he
    rw [one_mul]
    exact_mod_cast he
  · rw [zero_mul]
    exact Nat.cast_nonneg _

end NTL157.Four

#print axioms NTL157.Four.avg_slope
#print axioms NTL157.Four.witness_average
#print axioms NTL157.Four.expected
#print axioms NTL157.Four.many_bound
