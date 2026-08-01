/-
Copyright (c) 2026 <AUTHOR>. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: <AUTHOR>
-/
import Lean

/-!
Axiom/sorry audit for the paper's statement index.

Imports `Artifact.Results` and, for every declaration defined in that module,
collects its transitive axiom dependencies. Exits nonzero if any declaration
depends on an axiom outside the allowlist `propext`, `Classical.choice`,
`Quot.sound`. A surviving `sorry` appears as `sorryAx` and therefore fails.
The check is subset-based: constructive results using fewer axioms pass.

Run (CI does this): `lake exe axiom_audit`
-/

open Lean

def allowedAxioms : List Name := [``propext, ``Classical.choice, ``Quot.sound]

def resultsModule : Name := `Artifact.Results

unsafe def main (_ : List String) : IO UInt32 := do
  initSearchPath (← findSysroot)
  enableInitializersExecution
  let env ← importModules #[{module := resultsModule}] {}
  let mods := env.allImportedModuleNames
  -- declarations defined in the results module itself
  let mut targets : Array Name := #[]
  for (n, _) in env.constants.toList do
    if !n.isInternal then
      if let some idx := env.getModuleIdxFor? n then
        if mods[idx.toNat]! == resultsModule then
          targets := targets.push n
  if targets.isEmpty then
    IO.eprintln s!"axiom_audit: no declarations found in {resultsModule}"
    return 1
  let mut failed := false
  for n in targets.qsort (·.toString < ·.toString) do
    -- collectAxioms is monad-polymorphic; pin it to CoreM so .toIO resolves
    let (axs, _) ← ((collectAxioms n : CoreM (Array Name))).toIO
      { fileName := "<axiom_audit>", fileMap := default } { env }
    let bad := axs.filter (· ∉ allowedAxioms)
    if bad.isEmpty then
      IO.println s!"OK   {n} : {axs.toList}"
    else
      IO.eprintln s!"FAIL {n} depends on non-allowlisted axioms: {bad.toList}"
      failed := true
  return if failed then 1 else 0
