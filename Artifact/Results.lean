/-
Copyright (c) 2026 <AUTHOR>. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: <AUTHOR>
-/
import Mathlib.Combinatorics.SimpleGraph.Finite

/-!
# Results: statement index for the paper

One declaration per paper theorem, named `paper_thm_<number>` after the
theorem numbering in the paper. Each docstring restates the paper statement
in words; each proof either invokes the development elsewhere in this
artifact or cites the library lemma that provides it.

Every declaration in THIS FILE is audited by CI (`lake exe axiom_audit`):
it must depend on no axioms outside `propext`, `Classical.choice`,
`Quot.sound` — in particular a surviving `sorry` (= `sorryAx`) fails CI.

Replace the two examples below with the paper's actual theorems.
-/

namespace Artifact

open SimpleGraph

/-- **Paper Theorem 1.1 (example).** A vertex of positive degree has a
neighbor. Cited from mathlib; a typical classical statement whose axiom
footprint is the full allowlist. -/
theorem paper_thm_1_1 {V : Type*} (G : SimpleGraph V) (v : V)
    [Fintype (G.neighborSet v)] : 0 < G.degree v ↔ ∃ w, G.Adj v w :=
  G.degree_pos_iff_exists_adj v

/-- **Paper Proposition 1.2 (example).** A concrete finite computation,
proved by `decide`; its axiom footprint is smaller than the allowlist —
the audit accepts any subset. -/
theorem paper_prop_1_2 : (2 : ℕ) ^ 10 = 1024 := by decide

end Artifact
