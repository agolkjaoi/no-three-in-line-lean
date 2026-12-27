import NTL157.ExceptionSlice
import NTL157.ExceptionPrice

/-! The exceptional price is uniform on the entire draw space.
For distinct labels the same estimate will be applied to the mean. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Exceptional
open Finset
open scoped Classical

variable {p n : ℕ} [Fact p.Prime] {S : Finset Index}

def unit (n : ℕ) := 81/(n:ℝ)^2
def peak (p b : ℕ) := 1 + (p:ℝ)^2/b
def bill (n p : ℕ) := 729*(10*(Stride.harm n / p)+32)

theorem by_slice (hs : ∀ c ∈ S, Valid n c) (f : Index → ℝ) (D g : ℕ → ℝ)
    (hg : ∀ b, 0 ≤ g b)
    (hf : ∀ c ∈ S, f c ≤ unit n * g c.1)
    (hc : ∀ b, 1 ≤ b ∧ b ≤ n → ((slice S b).card:ℝ) ≤ 9*((n:ℝ)/b)^2 * D b) :
    ∑ c ∈ S, f c ≤ 729 * ∑ b ∈ Icc 1 n, D b * (g b/(b:ℝ)^2) := by
  rw [← sum_fiberwise_of_maps_to (t := Icc 1 n) (g := Prod.fst)
    (fun c h => mem_Icc.mpr (hs c h).1), mul_sum]
  refine sum_le_sum fun b hb => ?_
  have h := mem_Icc.mp hb
  have hn : 0 < n := by omega
  have hu : 0 ≤ unit n := by unfold unit; positivity
  have hd : ∑ c ∈ slice S b, f c ≤ ∑ _ ∈ slice S b, unit n * g b := by
    refine sum_le_sum fun c hh => ?_
    obtain ⟨hm,he⟩ := mem_filter.mp hh
    exact he ▸ hf c hm
  rw [sum_const,nsmul_eq_mul] at hd
  have hb' : 0 < b := by omega
  refine hd.trans ((mul_le_mul_of_nonneg_right (hc b h) (mul_nonneg hu (hg b))).trans_eq ?_)
  unfold unit
  field_simp
  ring

theorem sum_price (n : ℕ) :
    (∑ b ∈ Icc 1 n, multiplicity p b * price p b) ≤ 10*(Stride.harm n / p)+32 := by
  have hp := NeZero.pos p
  have he : (∑ b ∈ Icc 1 n, multiplicity p b * price p b) =
      2*(∑ b ∈ Icc 1 n with p ∣ b, (b:ℝ)*price p b) +
      6*(∑ b ∈ Icc 1 n with p ≤ 2*b, ((b:ℝ)/p)*price p b) +
      2*(∑ b ∈ Icc 1 n, ((b:ℝ)/p^2)*price p b) := by
    rw [sum_filter,sum_filter,mul_sum,mul_sum,mul_sum,← sum_add_distrib,← sum_add_distrib]
    refine sum_congr rfl fun b _ => ?_
    unfold multiplicity
    split_ifs <;> ring
  rw [he]
  linarith only [denom hp n,tail hp n,vector hp n]

theorem bad_sum (hs : ∀ c ∈ S, Valid n c) (hd : ∀ c ∈ S, Bad p c)
    (f : Index → ℝ) (hf : ∀ c ∈ S, f c ≤ unit n * peak p c.1) :
    ∑ c ∈ S, f c ≤ bill n p := by
  exact (by_slice hs f (multiplicity p) (peak p) (fun _ => by unfold peak; positivity)
    hf (fun _ hb => bad_card hs hd hb)).trans
    (mul_le_mul_of_nonneg_left (sum_price (p := p) n) (by norm_num : (0:ℝ) ≤ 729))

theorem all_sum (hs : ∀ c ∈ S, Valid n c) (f : Index → ℝ) {R : ℝ} (hr : 0 ≤ R)
    (hf : ∀ c ∈ S, f c ≤ unit n * R) :
    ∑ c ∈ S, f c ≤ 1458 * R * Stride.harm n := by
  apply (by_slice hs f (fun b => 2*b) (fun _ => R) (fun _ => hr)
    hf (fun _ hb => valid_card hs hb)).trans_eq
  rw [Stride.harm,mul_sum,mul_sum]
  refine sum_congr rfl fun b hb => ?_
  have hp : 0 < b := (mem_Icc.mp hb).1
  field_simp
  ring

end NTL157.Exceptional

#print axioms NTL157.Exceptional.by_slice
#print axioms NTL157.Exceptional.sum_price
#print axioms NTL157.Exceptional.bad_sum
#print axioms NTL157.Exceptional.all_sum
