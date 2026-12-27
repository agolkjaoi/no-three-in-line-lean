import NTL157.HighRole
import NTL157.CrowdSum

/-!
The high-line alarm of D3, summed over directions. Each event depends
on the same random anisotropic form and the same random plane vector.
No independence between segments is assumed.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset Anisotropic HeightSum
open scoped Classical

variable {p M n m H : ℕ} [Fact p.Prime] [Fact M.Prime]
variable {ι : Type} (a : Draw p M) (D : ℕ → Finset ι) (s : ℕ → ι → Segment p M)

def alarm (H n m : ℕ) (Q : Quad p) (V : Point M) : ℝ :=
  if ∃ h ∈ Ioc H n, ∃ i ∈ D h, 4*m < (live a (s h i) Q V).card
    then 1 else 0

theorem alarm_sum (H n m : ℕ) :
    avg (alarm a D s H n m) ≤
      (∑ h ∈ Ioc H n, ∑ i ∈ D h, avg (many a (s h i) m)) +
      (∑ h ∈ Ioc H n, ∑ i ∈ D h, avg (crowd a (s h i) m)) := by
  let f (h : ℕ) (i : ι) (Q : Quad p) (V : Point M) :=
    many a (s h i) m Q V + crowd a (s h i) m Q V
  have hpoint (Q : Quad p) (V : Point M) : alarm a D s H n m Q V ≤
      ∑ h ∈ Ioc H n, ∑ i ∈ D h, f h i Q V := by
    have hn (h : ℕ) (i : ι) : 0 ≤ f h i Q V := by
      unfold f many crowd
      split <;> split <;> norm_num
    unfold alarm
    split
    · rename_i hit
      obtain ⟨h,hh,i,hi,hb⟩ := hit
      have hc := split_heavy a (s h i) m Q V
      rw [heavy, if_pos hb] at hc
      refine hc.trans (le_trans ?_ (single_le_sum (f := fun h => ∑ i ∈ D h, f h i Q V)
        (fun h _ => sum_nonneg fun i _ => hn h i) hh))
      exact single_le_sum (f := fun i => f h i Q V) (fun i _ => hn h i) hi
    · exact sum_nonneg fun h _ => sum_nonneg fun i _ => hn h i
  apply le_trans (avg_mono (fun Q _ => hpoint Q))
  rw [avg_sum (Ioc H n) (fun h Q V => ∑ i ∈ D h, f h i Q V), ← sum_add_distrib]
  apply le_of_eq
  refine sum_congr rfl fun h _ => ?_
  rw [avg_sum (D h) (f h), ← sum_add_distrib]
  exact sum_congr rfl fun i _ => avg_add (many a (s h i) m) (crowd a (s h i) m)

/-- The assumptions used for all high directions. No term in this list
bounds a probability of a line alarm. -/
structure Scales (H n m : ℕ) : Prop where
  regime : Regime p M n a.k
  high : 0 < H
  marks : 0 < m
  mesh : 8*n ≤ a.k
  error : 8*n^2 ≤ M
  fits : 4*a.k ≤ M
  count : ∀ h ∈ Ioc H n, (D h).card ≤ 8*h
  span : ∀ h ∈ Ioc H n, ∀ i ∈ D h, (s h i).N * h ≤ n
  separation : ∀ h ∈ Ioc H n, ∀ i ∈ D h,
    16*(((s h i).N/p:ℕ):ℝ)*((a.k:ℝ)/M) ≤ (m:ℝ)

def highCost (p M k H n m : ℕ) : ℝ :=
  8 * price p n ((p:ℝ)*((k:ℝ)/M)) * (n:ℝ)^3 / (3*(m:ℝ)^3*H) +
  16 * (256*((k:ℝ)/M)*((Nat.log 2 n:ℝ)+2)) * (n:ℝ)^2 / ((p:ℝ)^2*(m:ℝ)^3)

theorem high_bound (b : Scales a D s H n m) :
    avg (alarm a D s H n m) ≤ highCost p M a.k H n m := by
  have hn (h : ℕ) (hh : h ∈ Ioc H n) (i : ι) (hi : i ∈ D h) : (s h i).N ≤ n :=
    (Nat.le_mul_of_pos_right _ (lt_of_le_of_lt (Nat.zero_le _) (mem_Ioc.mp hh).1)).trans
      (b.span h hh i hi)
  have hp : 0 < p := by have := b.regime.odd; omega
  have hm : (0:ℝ) < m := by exact_mod_cast b.marks
  apply (alarm_sum a D s H n m).trans
  apply add_le_add
  · apply high_lines D (fun h i => (s h i).N) (fun h i => avg (many a (s h i) m))
      b.high (price_nonneg _ _ (by positivity)) hm le_rfl b.count b.span
    exact fun h hh i hi => many_bound a (s h i) b.regime (hn h hh i hi) m
  · apply crowd_sum D (fun h i => (s h i).N) (fun h i => avg (crowd a (s h i) m))
      hp b.marks (by positivity) b.count b.span
    · exact fun h hh i hi => crowd_bound a (s h i) b.regime (hn h hh i hi)
        b.mesh b.error b.fits (b.separation h hh i hi)
    · exact fun h _ i _ => crowd_cut a (s h i)

end NTL157.Four

#print axioms NTL157.Four.alarm_sum
#print axioms NTL157.Four.high_bound
