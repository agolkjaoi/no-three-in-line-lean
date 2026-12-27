import NTL157.RunPack
import NTL157.RunScale

/-! D5. Every nonempty rectangle gives an admissible piece.
One actual index past the second cutoff guarantees room on the ray
for the whole shift. The two widths are inherited from the roles. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Runs
open NoThreeLine

variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {x : Grid n} (r : a.Runs x u)
    {g : Cuts a.q} {m : Motion a.q} {l : a.Labels}

theorem block_fits (h : m.Valid l x g u) (i : r.Tiles g)
    (hw : 0 ≤ r.price i.val.1 i.val.2) :
    (r.block g m i.val.1 i.val.2).Fits (m.rule l x (r.roles i.val.1 i.val.2)) m.η := by
  let t := r.roles i.val.1 i.val.2
  let L := n / ht i.val.1
  have hd : 0 < g.D := Nat.cast_pos.mp (lt_of_lt_of_le (by norm_num) h.cuts.thin)
  have hbl : g.B t < L := by
    obtain ⟨c,hc⟩ := r.exists_part g m l i
    obtain ⟨_,_,_,_,hl,hb,_,_⟩ := (r.mem_part g m l hd i).mp hc
    exact hl.2.1.trans_le hb
  have hq : 0 < m.Q := (h.checks t).step
  have he : 0 < m.edge t :=
    Nat.mul_pos (Nat.mul_pos (by decide) hq) (h.moves t)
  obtain ⟨hsize,hrel⟩ := run_scale hbl hd h.maxError he (h.relative t)
  have hroom (v : ℕ) : min L v + m.edge t ≤ 2*L := by
    rw [two_mul]
    exact Nat.add_le_add (min_le_left _ _) hsize
  have hp (j : Fin a.q) : 0 < 2001 * a.layout.p j * a.layout.k j :=
    Nat.mul_pos (Nat.mul_pos (by decide) (a.layout.pos j)) (a.layout.ticks j)
  have hmotion : m.Q*m.A t ≤ m.edge t :=
    Nat.mul_le_mul_right (m.A t) (Nat.le_mul_of_pos_left m.Q (by decide : 0 < 2))
  have hh : L / g.D + 1 ≤ 2*L := by
    have := Nat.div_le_self L g.D
    omega
  dsimp only [block]
  exact (r.rect g i.val.1 i.val.2).fits (le_max_left _ _) (le_max_left _ _)
    (hroom _) (hroom _) hw hh (Nat.succ_pos _) he h.sieve
    ⟨hp _,hp _,dvd_mul_of_dvd_left (dvd_mul_right _ _) _⟩ hmotion
    (m.width l x t hq) h.divisible hrel h.enough

end NTL157.GridLine.Design.Runs

#print axioms NTL157.GridLine.Design.Runs.block_fits
