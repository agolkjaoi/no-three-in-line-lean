import NTL157.Table

/-! The integer discount from the geometric bound also gives the
case split for both the short tests and the four shift rules. Units
are 1 / (6 * 10^12) in all comparisons below. -/
set_option autoImplicit false
namespace NTL157.Table

theorem short_cases (v i j : Role) :
    let L := discount v i j
    let D := 6 * min (width i) (width j)
    let V := 6 * width v
    if group i = group j then
      if group i = group v then L = min V D else 2*L = D
    else 3*L = D ∨ 2*L = min V D := by
  unfold discount common
  dsimp only
  by_cases hij : group i = group j
  · by_cases hiv : group i = group v
    · have hh := ratio i v hiv
      simp only [if_pos hij,if_pos hiv]
      omega
    · simp only [if_pos hij,if_neg hiv]
      omega
  · simp only [if_neg hij]
    omega

theorem shift_cases (v i j : Role) :
    let L := discount v i j
    let D := 6 * min (width i) (width j)
    let V := 6 * width v
    if group i = group j ∧ group i = group v then
      L = D ∨ (L = V ∧ V < D ∧ D ≤ 2*V)
    else 2*L = D ∨ (group i ≠ group j ∧ 2*L < D ∧ D ≤ 3*L ∧ V ≤ 2*L) := by
  unfold discount common
  dsimp only
  by_cases hij : group i = group j
  · by_cases hiv : group i = group v
    · have hh := ratio i v hiv
      simp only [if_pos hij,if_pos hiv,if_pos (And.intro hij hiv)]
      omega
    · simp only [if_pos hij,if_neg hiv,if_neg ((fun h => hiv h.2) : ¬(group i = group j ∧ group i = group v))]
      exact .inl (by omega)
  · simp only [if_neg hij,if_neg ((fun h => hij h.1) : ¬(group i = group j ∧ group i = group v))]
    omega

end NTL157.Table

#print axioms NTL157.Table.short_cases
#print axioms NTL157.Table.shift_cases
