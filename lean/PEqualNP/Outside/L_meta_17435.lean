import PEqualNP.Defs

namespace PEqualNP.Outside.L_meta_17435

open PEqualNP.CircuitLowerBounds

private def witness : Circuit :=
  ⟨[⟨.and, [8, 9]⟩,
    ⟨.and, [2, 1]⟩,
    ⟨.and, [11, 3]⟩,
    ⟨.and, [5, 4]⟩,
    ⟨.and, [6, 13]⟩,
    ⟨.or, [12, 14]⟩,
    ⟨.and, [10, 15]⟩,
    ⟨.and, [11, 13]⟩,
    ⟨.and, [17, 0]⟩,
    ⟨.or, [16, 18]⟩,
    ⟨.and, [7, 19]⟩,
    ⟨.and, [6, 3]⟩,
    ⟨.and, [21, 0]⟩,
    ⟨.and, [8, 4]⟩,
    ⟨.and, [23, 1]⟩,
    ⟨.and, [2, 5]⟩,
    ⟨.and, [25, 9]⟩,
    ⟨.or, [24, 26]⟩,
    ⟨.and, [22, 27]⟩,
    ⟨.or, [20, 28]⟩,
    ⟨.not, [29, 29]⟩], 30⟩

end PEqualNP.Outside.L_meta_17435

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem PEqualNP.Outside.L_meta_17435.upperBound21 :
    PEqualNP.MetaComplexity.HasCircuitSize 10
      (fun x : Fin 10 → Bool =>
        !((x 4 && x 5 && x 6 && x 7 && x 8 && x 9) ||
          (x 0 && x 2 && x 3 && x 5 && x 6 && x 9) ||
          (x 0 && x 1 && x 3 && x 4 && x 6 && x 8) ||
          (x 0 && x 1 && x 2 && x 4 && x 5 && x 7) ||
          (x 1 && x 2 && x 3 && x 7 && x 8 && x 9))) 21 := by
  refine ⟨PEqualNP.Outside.L_meta_17435.witness, ?_, by decide, ?_⟩
  · unfold PEqualNP.MetaComplexity.FanInTwo
    intro g hg
    simp only [PEqualNP.Outside.L_meta_17435.witness, List.mem_cons, List.not_mem_nil,
      or_false] at hg
    rcases hg with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp
  · decide +kernel
