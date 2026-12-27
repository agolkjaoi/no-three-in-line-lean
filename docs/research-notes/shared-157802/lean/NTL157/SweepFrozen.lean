import NTL157.SweepAccounts

/-! A positive credit left at termination has an observable cause.
No first stopping time has to be chosen. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

/-- Both orientations are retained so no symmetry of Q is required. -/
def fired (s : State J) (x : J) : Prop :=
  a.b ≤ s.credit x ∨
  (∃ L ∈ a.net.lines, x ∈ L ∧ a.bar L < s.S L) ∨
  (∃ y, 2*a.t < s.Q x y ∨ 2*a.t < s.Q y x)

def Frozen (s : State J) :=
  ∀ x ∈ a.sites, x ∉ s.live → 0 < s.credit x → a.fired s x

variable {a} {s : State J} {i x : J}

theorem Valid.grows (v : a.Valid s) (h : a.Fit) (u : a.Accounts s)
    (hi : i ∈ s.live) (X : Bool) :
    (∀ L ∈ a.net.lines, s.S L ≤ (a.advance s i X).S L) ∧
      ∀ x y, s.Q x y ≤ (a.advance s i X).Q x y := by
  have hp := (v.prob h hi).1.le
  constructor
  · intro L hl
    simp only [advance,attempt]
    split
    · rename_i him
      exact le_add_of_nonneg_right
        ((u.line L hl).increment (h.line hl) (v.free L hl i hi him) hp).1
    · exact le_rfl
  · intro x y
    simp only [advance,attempt]
    split
    · exact le_add_of_nonneg_right hp
    · exact le_rfl

omit [DecidableEq J] in
theorem not_quiet (hp : 0 < s.credit x) (hn : ¬a.quiet s x) : a.fired s x := by
  by_contra hh
  apply hn
  exact ⟨hp,lt_of_not_ge (fun h => hh (.inl h)),
    fun L hl hx => le_of_not_gt fun h => hh (.inr (.inl ⟨L,hl,hx,h⟩)),
    fun y => ⟨le_of_not_gt (fun h => hh (.inr (.inr ⟨y,.inl h⟩))),
      le_of_not_gt (fun h => hh (.inr (.inr ⟨y,.inr h⟩)))⟩⟩

theorem Frozen.step (f : a.Frozen s) (v : a.Valid s) (h : a.Fit) (u : a.Accounts s)
    (hi : i ∈ s.live) (X : Bool) : a.Frozen (a.advance s i X) := by
  intro x hx hx' hp
  have hne : x ≠ i := by
    rintro rfl
    change 0 < a.newCredit s x X x at hp
    simp [newCredit] at hp
  by_cases hm : x ∈ s.live
  · exact not_quiet hp fun hq => hx' (a.surviving.mpr ⟨mem_erase.mpr ⟨hne,hm⟩,hq⟩)
  have he : (a.advance s i X).credit x = s.credit x := by
    change a.newCredit s i X x = _
    rw [newCredit,if_neg hne,if_neg hm]
  obtain ⟨hs,hq⟩ := v.grows h u hi X
  rw [he] at hp
  rcases f x hx hm hp with hb|⟨L,hl,hxL,hb⟩|⟨y,hy|hy⟩
  · exact .inl (he.symm ▸ hb)
  · exact .inr (.inl ⟨L,hl,hxL,hb.trans_le (hs _ hl)⟩)
  · exact .inr (.inr ⟨y,.inl (hy.trans_le (hq x y))⟩)
  · exact .inr (.inr ⟨y,.inr (hy.trans_le (hq y x))⟩)

theorem Path.frozen (h : a.Fit) {l} (q : a.Path l) : a.Frozen (a.run l) := by
  induction q with
  | nil => exact fun _ hx hn => (hn hx).elim
  | step q hd X ih => exact ih.step (q.valid h) h (q.accounts h) hd.1 X

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.Valid.grows
#print axioms NTL157.Sweep.Params.Frozen.step
#print axioms NTL157.Sweep.Params.Path.frozen
