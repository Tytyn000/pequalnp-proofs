import PEqualNP.Defs

namespace PEqualNP.Outside.L_meta_53440

open PEqualNP.CircuitLowerBounds

private def witnessCircuit : Circuit :=
  ⟨[⟨.or, [1, 2]⟩,
    ⟨.or, [5, 6]⟩,
    ⟨.or, [7, 8]⟩,
    ⟨.or, [11, 12]⟩,
    ⟨.or, [0, 10]⟩,
    ⟨.or, [3, 10]⟩,
    ⟨.and, [13, 14]⟩,
    ⟨.and, [0, 9]⟩,
    ⟨.and, [4, 15]⟩,
    ⟨.or, [16, 17]⟩,
    ⟨.or, [18, 19]⟩], 20⟩

end PEqualNP.Outside.L_meta_53440

theorem PEqualNP.Outside.L_meta_53440 :
    PEqualNP.Represents.RepSizeAtMost
      (fun (u : Fin 4) (v : Fin 6) => (391166 : ℕ).testBit (6 * u.val + v.val)) 11 := by
  refine ⟨PEqualNP.Outside.L_meta_53440.witnessCircuit, ?_, by decide, by decide⟩
  unfold PEqualNP.MetaComplexity.Monotone2
  intro g hg
  simp only [PEqualNP.Outside.L_meta_53440.witnessCircuit, List.mem_cons, List.not_mem_nil,
    or_false] at hg
  rcases hg with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp
