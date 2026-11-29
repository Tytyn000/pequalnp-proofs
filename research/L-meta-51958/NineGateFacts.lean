import PEqualNP.Defs

namespace PEqualNP.Outside.L_meta_51958

def majority3 (a b c : Bool) : Bool := (a && b) || (a && c) || (b && c)

theorem majority3NoUnarySplit :
    ∀ (u : Bool → Bool) (v : Bool → Bool → Bool),
      (∃ a b c, majority3 a b c ≠ (u a && v b c)) ∧
      (∃ a b c, majority3 a b c ≠ (u a || v b c)) := by
  decide +kernel

def nineGraphEdges : List (Fin 8 × Fin 8) :=
  [(0,3), (1,4), (2,4), (0,5), (1,5), (3,5), (0,6), (2,6),
    (3,6), (5,6), (0,7), (1,7), (3,7), (4,7), (5,7), (6,7)]

def adjacent9 (a b : Fin 8) : Bool :=
  nineGraphEdges.any fun (u,v) => (a == u && b == v) || (a == v && b == u)

theorem noFalseTwins :
    ∀ a b : Fin 8, a ≠ b →
      ∃ c : Fin 8, adjacent9 a c ≠ adjacent9 b c := by
  decide +kernel

theorem triangleAfterDeletion :
    ∀ d : Fin 8, ∃ a b c : Fin 8,
      a ≠ d ∧ b ≠ d ∧ c ≠ d ∧
      adjacent9 a b = true ∧ adjacent9 a c = true ∧ adjacent9 b c = true := by
  decide +kernel

end PEqualNP.Outside.L_meta_51958
