import NTL157.GridSpan
import NTL157.GridShell
import NTL157.GridPair
import NTL157.GridParallel
import NTL157.HighFamily
import NTL157.LowPlan

/-!
Both tests on the actual integer board, including directions parallel
to an axis. The set of lines is defined before sampling or filtering.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine
open scoped Classical

variable {n M L q : ℕ} [Fact M.Prime] {E : Type} {U W C : ℝ} {x y : Grid n} {d : Dir}

def dirs (lo hi : ℕ) := (Ioc lo hi).biUnion shell
def family (n H : ℕ) : Finset (Finset (Grid n)) :=
  univ.biUnion fun x => (dirs H n).image (line x)
def rest (x : Grid n) (d : Dir) := (line x d).erase x

theorem mem_dirs {lo hi : ℕ} : d ∈ dirs lo hi ↔ good d ∧ lo < ht d ∧ ht d ≤ hi := by
  rw [dirs, mem_biUnion]
  constructor
  · rintro ⟨h,hl,hd⟩
    obtain ⟨hg,he⟩ := mem_shell.mp hd
    exact ⟨hg, he.symm ▸ mem_Ioc.mp hl⟩
  · rintro ⟨hg,he⟩
    exact ⟨ht d, mem_Ioc.mpr he, mem_shell.mpr ⟨hg,rfl⟩⟩

theorem line_mem (x : Grid n) {H : ℕ} (hd : d ∈ dirs H n) : line x d ∈ family n H :=
  mem_biUnion.mpr ⟨x,mem_univ _,mem_image.mpr ⟨d,hd,rfl⟩⟩

theorem through {H : ℕ} {S : Finset (Grid n)} (hS : S ∈ family n H) (hx : x ∈ S) :
    ∃ d ∈ dirs H n, S = line x d := by
  obtain ⟨y,_,h⟩ := mem_biUnion.mp hS
  obtain ⟨d,hd,rfl⟩ := mem_image.mp h
  exact ⟨d,hd,(line_eq hx).symm⟩

theorem all_pairs (H : ℕ) (hne : x ≠ y) :
    ∃ d ∈ dirs 0 H ∪ dirs H n, y ∈ line x d := by
  obtain ⟨d,hd,j,hj,h⟩ := pair hne
  have hh : ht d < n := (Nat.le_mul_of_pos_left _
    (Int.natAbs_pos.mpr hj)).trans_lt (length h)
  exact ⟨d,mem_union.mpr (by
    by_cases hc : ht d ≤ H
    · exact Or.inl (mem_dirs.mpr ⟨hd,ht_pos hd,hc⟩)
    · exact Or.inr (mem_dirs.mpr ⟨hd,lt_of_not_ge hc,hh.le⟩)),
    mem_line.mpr ⟨j,h⟩⟩

theorem low_charts [NeZero L] (p : Plane.Plan n L E (ZMod M) Dir)
    (hp : ∀ j, (p.site j).pos = pos M j) (x : Grid n)
    (hlo : p.low x = dirs 0 (Four.boundary U))
    (prev : ∀ d ∈ p.low x, p.lowPrev x d ⊆ rest x d) :
    p.LowLines x (rest x) U ht := by
  have hh (d : Dir) (hd : d ∈ p.low x) : good d ∧ ht d ≤ Four.boundary U := by
    rw [hlo] at hd
    exact ⟨(mem_dirs.mp hd).1,(mem_dirs.mp hd).2.2⟩
  refine ⟨⟨fun d hd => mem_Icc.mpr ⟨ht_pos (hh d hd).1,(hh d hd).2⟩,
    fun h _ => shell_union_card _ h _ hh⟩, ?_⟩
  intro d hd b
  refine chart (x := x) p.site hp (hh d hd).1 ?_
  cases b
  · exact prev d hd
  · exact Subset.rfl

/-- The value off the shells is immaterial. -/
def segment (p M : ℕ) [Fact p.Prime] [Fact M.Prime] (x : Grid n) (d : Dir) :=
  if hd : good d then seg p M x d hd else seg p M x (0,1) (by simp [good, IsCoprime])

def high_view [NeZero L] {site : Grid n → Plane.Site L E (ZMod M)}
    {ℓ : ZMod M →+ ZMod L} (a : LowRole.Layout site ℓ n q C (W*U^112))
    (r : Fin q) [Fact (a.p r).Prime] (b : a.FormData r)
    (hp : ∀ j, (site j).pos = pos M j) (hp' : ∀ j, b.pos j = pos (a.p r) j)
    (x : Grid n) : a.View (family n (Four.boundary U)) r x where
  data := b
  ι := Dir
  D := shell
  s := fun _ => segment (a.p r) M x
  count := fun h _ => shell_card h
  span := by
    intro h _ d hd
    obtain ⟨hg,he⟩ := mem_shell.mp hd
    rw [segment, dif_pos hg, ← he]
    exact Nat.div_mul_le_self n (ht d)
  trace := by
    intro S hS hx
    obtain ⟨d,hd,rfl⟩ := through hS hx
    obtain ⟨hg,lo,hi⟩ := mem_dirs.mp hd
    refine ⟨ht d,mem_Ioc.mpr ⟨lo,hi⟩,d,mem_shell.mpr ⟨hg,rfl⟩,idx x d,
      (index_inj x d).mono ?_,?_⟩
    · exact fun _ h => (mem_filter.mp h).1
    intro y hy _
    rw [segment, dif_pos hg,hp,hp,hp',hp']
    refine ⟨mem_image_of_mem (idx x d) hy,displacement M (spec hy),?_⟩
    have he := displacement (a.p r) (spec hy)
    rw [sub_eq_iff_eq_add', Prod.mk_add_mk] at he
    exact he

end NTL157.GridLine

#print axioms NTL157.GridLine.mem_dirs
#print axioms NTL157.GridLine.through
#print axioms NTL157.GridLine.all_pairs
#print axioms NTL157.GridLine.low_charts
#print axioms NTL157.GridLine.high_view
