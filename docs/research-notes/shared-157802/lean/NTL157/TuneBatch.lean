import NTL157.TuneInput
import NTL157.TunePay
import NTL157.TunePower
import NTL157.RunMotion

/-! One pair of schedules for all boards with the same size and cell count.
Only the pivot role, the two predecessor roles and the fixed sieve enter. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open GridLine.Design

variable {n u M : ℕ} (s : Setup n M) {f : Sieve u}

def label (v : Table.Role) := Table.group v+1

theorem label_range (v : Table.Role) : 1 ≤ label v ∧ label v ≤ 9 := by
  have ht := Table.data v
  unfold label
  omega

def J (n : ℕ) (v : Table.Role) (t : Table.Role × Table.Role) :=
  small (Real.log n) (powDiscount n v t.1 t.2)

def cuts (n : ℕ) (v : Table.Role) : Cuts 21 where
  J := J n v
  B t := last (Real.log n) (powDiscount n v t.1 t.2)
  D := 10^46

def motion (n : ℕ) (f : Sieve u) (v : Table.Role) : Motion 21 where
  A t := moves (Real.log n) (powDiscount n v t.1 t.2)
  Q := f.Q
  cutoff := f.d
  η := f.η
  T := 10^31

def Setup.size (r : Table.Role) := s.p r * s.k r

def Setup.both (t : Table.Role × Table.Role) := max (s.size t.1) (s.size t.2)

theorem Setup.long_size (i : Table.Role) : 8*n ≤ s.size i :=
  (s.long i).trans (Nat.le_mul_of_pos_left _ (s.pos i))

theorem Setup.thin (h : f.Large n) (i : Table.Role) :
    (s.size i:ℝ)*Real.log n ≤ M := by
  have hs : 2*Real.log n ≤ powWidth n i := by linarith only [h.width i,h.one]
  have he : powWidth n i * s.size i ≤ 2*(M:ℝ) := (s.window i).high
  linarith only [he,mul_le_mul_of_nonneg_right hs (Nat.cast_nonneg (s.size i) (α := ℝ))]

theorem Setup.test (h : f.Large n) (v : Table.Role) (t : Table.Role × Table.Role) :
    Fits M ((cuts n v).J t) ((motion n f v).A t) f.Q (s.both t) (s.size v)
      (label v) (label t.1) (label t.2) (Real.log n) (powDiscount n v t.1 t.2) := by
  have hr := h.rounded v t.1 t.2
  have hn : 1 ≤ n := le_trans (by decide) h.base
  have hm : 8*n ≤ M := by
    refine le_trans ?_ s.grid
    exact Nat.mul_le_mul_left _ (by rw [sq]; exact Nat.le_mul_of_pos_left _ hn)
  have hq : f.Q < n := by
    exact_mod_cast (show (f.Q:ℝ) < n by linarith only [h.factor,h.one,h.board])
  have hv : 10^32 ≤ n := by
    exact_mod_cast (show (10:ℝ)^32 ≤ n by linarith only [h.big,h.board])
  have hs : n ≤ 8*n := Nat.le_mul_of_pos_left _ (by decide)
  have hu := hr.twice
  have hl := h.base
  refine ⟨powers hn (s.window v) (s.window t.1) (s.window t.2),h.big,hr.one,
    by omega,hr.first,hr.shortStep,hr.moveStep.1,?_,hr.logBound,f.stride,
    hq.trans_le (hs.trans hm),h.factor,?_,hv.trans (hs.trans (s.long_size v)),?_,
    s.thin h v,label_range v,label_range t.1,label_range t.2⟩
  · change moves (Real.log n) (powDiscount n v t.1 t.2) ≤ M
    omega
  · exact hq.le.trans (hs.trans ((s.long_size t.1).trans (le_max_left _ _)))
  · unfold Setup.both
    rcases le_total (s.size t.1) (s.size t.2) with he|he
    · rw [max_eq_right he]; exact s.thin h _
    · rw [max_eq_left he]; exact s.thin h _

end NTL157.Tune

#print axioms NTL157.Tune.label_range
#print axioms NTL157.Tune.Setup.long_size
#print axioms NTL157.Tune.Setup.thin
#print axioms NTL157.Tune.Setup.test
