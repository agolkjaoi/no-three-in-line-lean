import NTL157.PairSeen

/-!
# Part E. The pair alarm after exclusions

Fix a set T of forbidden trial sites. Compare Q directly with the
witness sum plus the trials of T. Every increment is paid immediately
by the first quantity outside T and the second quantity inside T.
The resulting inequality holds at every prefix.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] {a : Params J} {l : List (J × Bool)} {i : J}

theorem Path.pairPay_step (q : a.Path l) (h : a.Fit) (ord : a.Ordered)
    (hd : a.due (a.run l) i) (X : Bool) (v w : J) (T : Finset J) :
    a.pairPay v w T (a.trial l) (a.hit l) +
      (if a.charge (a.run l) i v w ∧ i ∉ T then (a.run l).credit i else 0) ≤
    a.pairPay v w T (a.trial ((i,X)::l)) (a.hit ((i,X)::l)) := by
  let P (r : List (J × Bool)) (x : J) :=
    a.trial r x * a.witnessMass v T x (a.hit r) * a.witnessMass w T x (a.hit r)
  let Δ (x : J) := P ((i,X)::l) x - P l x
  have nn (x) : 0 ≤ Δ x := by
    apply sub_nonneg.mpr
    have u := (q.step hd X).trial_nn h x
    exact mul_le_mul
      (mul_le_mul (q.trial_mono h hd X x) (q.witness_hit_mono h hd X v T x)
        (a.witness_hit_nn _ _ _ _) u)
      (q.witness_hit_mono h hd X w T x) (a.witness_hit_nn _ _ _ _)
      (mul_nonneg u (a.witness_hit_nn _ _ _ _))
  rw [add_comm,← le_sub_iff_add_le,pairPay,pairPay,← sum_sub_distrib]
  split
  · rename_i hc
    have mem := mem_sdiff.mpr ⟨q.charge_domain h ord hd hc.1,hc.2⟩
    apply le_trans _ (single_le_sum (f := Δ) (fun x _ => nn x) mem)
    obtain ⟨_,_,_,_,hv,hw⟩ := hc.1
    have v1 := (q.witness_seen h ord hd hv T).trans (q.witness_hit_mono h hd X v T i)
    have w1 := (q.witness_seen h ord hd hw T).trans (q.witness_hit_mono h hd X w T i)
    have hi := ((q.valid h).prob h hd.1).1.le
    simp only [Δ,P,trial_step,trial_live hd.1,zero_mul,sub_zero,ite_true]
    exact (le_mul_of_one_le_right hi v1).trans
      (le_mul_of_one_le_right (mul_nonneg hi (zero_le_one.trans v1)) w1)
  · exact sum_nonneg (fun x _ => nn x)

theorem Path.pair_account (q : a.Path l) (h : a.Fit) (ord : a.Ordered)
    (v w : J) (T : Finset J) :
    (a.run l).Q v w ≤ a.pairPay v w T (a.trial l) (a.hit l) + ∑ x ∈ T, a.trial l x := by
  induction q with
  | nil => simp [run,start,pairPay,trial]
  | @step l i q hd X ih =>
    have eq (x) : a.trial ((i,X)::l) x = a.trial l x +
        if x = i then (a.run l).credit i else 0 := by
      rw [trial_step]
      split
      · subst x
        rw [trial_live hd.1,zero_add]
      · exact (add_zero _).symm
    have trial_eq : (∑ x ∈ T, a.trial ((i,X)::l) x) =
        (∑ x ∈ T, a.trial l x) + if i ∈ T then (a.run l).credit i else 0 := by
      simp_rw [eq]
      rw [sum_add_distrib,sum_ite_eq']
    rw [trial_eq]
    have hp := ((q.valid h).prob h hd.1).1.le
    have step := q.pairPay_step h ord hd X v w T
    have inc : (a.run ((i,X)::l)).Q v w ≤ (a.run l).Q v w +
        ((if a.charge (a.run l) i v w ∧ i ∉ T then (a.run l).credit i else 0) +
         (if i ∈ T then (a.run l).credit i else 0)) := by
      simp only [run,advance,attempt]
      by_cases hc : a.charge (a.run l) i v w <;> by_cases hi : i ∈ T <;> simp [hc,hi,hp]
    linarith only [inc,ih,step]

theorem Path.pair_trigger (q : a.Path l) (h : a.Fit) (ord : a.Ordered)
    {v w : J} {T : Finset J} {k : ℕ} (_hne : v ≠ w) (hs : T ⊆ a.sites)
    (hc : T.card ≤ 3*k) (ht : 3*(k:ℝ)*a.b ≤ a.t)
    (alarm : 2*a.t < (a.run l).Q v w) :
    a.t ≤ a.pairPay v w T (a.trial l) (a.hit l) := by
  have hv := (q.pair_support h (by linarith only [h.pos,alarm] :
      0 < (a.run l).Q v w)).1
  have hb := (h.bound _ hv).1.le.trans (h.bound _ hv).2.le
  have small : (∑ x ∈ T, a.trial l x) ≤ a.t := by
    apply le_trans (sum_le_sum (s := T) fun x hx => (q.trial_lt h (hs hx)).le)
    rw [sum_const,nsmul_eq_mul]
    exact (mul_le_mul_of_nonneg_right (by exact_mod_cast hc) hb).trans ht
  linarith only [q.pair_account h ord v w T,alarm,small]

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.Path.pairPay_step
#print axioms NTL157.Sweep.Params.Path.pair_account
#print axioms NTL157.Sweep.Params.Path.pair_trigger
