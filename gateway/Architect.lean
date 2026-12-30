import Lean

open Lean Parser Command Elab Tactic

/-!
# Architect (Lean v4.37.1 Zero-Mathlib Blueprint Attribute & `sorry_using` Gate)

Drop-in `Init`/`Lean`-only replacement for `LeanArchitect` tailored for `Tengai` `v4.37.1`:
1. Accepts `@[blueprint]`, `@[blueprint "label" ...]`, and
   `@[blueprint (statement := /-- ... -/) (proof := /-- ... -/) (uses := [...]) ...]`.
2. Implements `sorry_using [dep1, dep2, ...]`: resolves every cited parent declaration in the
   active Lean environment (failing elaboration immediately if a cited dependency does not exist!)
   before closing the placeholder goal with `sorryAx`.
-/

namespace Architect

syntax bpFieldVal := docComment <|> ("[" ident,* "]") <|> term

syntax bpField := "(" ident ":=" bpFieldVal ")"

syntax (name := blueprintAttr) "blueprint" (ppSpace str)? (ppSpace bpField)* : attr

initialize registerBuiltinAttribute {
  name := `blueprintAttr
  descr := "Goedel-Architect blueprint node annotation (Tengai v4.37.1)"
  applicationTime := .beforeElaboration
  add := fun _ _ _ => pure ()
}

elab "sorry_using" "[" deps:ident,* "]" : tactic => do
  for dep in deps.getElems do
    let _ ← realizeGlobalConstNoOverloadWithInfo dep
  let g ← getMainGoal
  g.withContext do
    let target ← g.getType
    let pf ← Meta.mkSorry target (synthetic := false)
    g.assign pf
  replaceMainGoal []

end Architect
