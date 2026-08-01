# Lean formalization artifact — <PAPER TITLE>

> **Template instructions (delete this block when instantiating):**
> 1. Click "Use this template" → name the new repo `paper-<slug>-lean`.
> 2. Replace every `<PLACEHOLDER>` in this README, `CITATION.cff`,
>    `.zenodo.json`, and the copyright headers.
> 3. Replace the example theorems in `Artifact/Results.lean` with the paper's
>    statement index, and list their names in `decls.txt`.
> 4. If the paper uses [HoangMathLib](https://github.com/hoanganhduc/HoangMathLib),
>    switch the `[[require]]` in `lakefile.toml` as commented there, then run
>    `lake update hoangmathlib && git add lake-manifest.json` (targeted —
>    a bare `lake update` would also move the deliberately floating checkdecls pin).
> 5. At submission freeze: tag, create a **GitHub Release** (not just a tag),
>    and follow the Zenodo section below for the DOI.

[![Verify](https://github.com/<OWNER>/<REPO>/actions/workflows/ci.yml/badge.svg)](https://github.com/<OWNER>/<REPO>/actions/workflows/ci.yml)

This repository contains the [Lean 4](https://lean-lang.org/) formalization
accompanying:

> <AUTHORS>, *<PAPER TITLE>*, <VENUE/ARXIV>, <YEAR>. DOI: `<PAPER-DOI>`

## Paper ↔ formalization correspondence

| Paper statement | Lean declaration | File |
|---|---|---|
| Theorem 1.1 | `Artifact.paper_thm_1_1` | [`Artifact/Results.lean`](Artifact/Results.lean) |
| Proposition 1.2 | `Artifact.paper_prop_1_2` | [`Artifact/Results.lean`](Artifact/Results.lean) |

`Artifact/Results.lean` is the **statement index**: one declaration per paper
theorem, docstrings restating each statement in words. CI checks that every
declaration listed in [`decls.txt`](decls.txt) exists in the compiled artifact.

## Verifying this artifact

**One-click (GitHub Codespaces):** open a Codespace on this repo (choose a
machine with **at least 8 GB RAM**, 16 GB recommended). The dev container
installs the pinned toolchain and fetches mathlib's prebuilt cache; then:

```bash
lake build            # compiles the artifact against pinned dependencies
lake exe axiom_audit  # axiom/sorry audit of the statement index
```

**Locally:** install [elan](https://github.com/leanprover/elan), then in a
clone run `lake exe cache get` first (fetches mathlib's prebuilt cache — the
Codespace does this automatically; without it, `lake build` compiles mathlib
from source for hours), followed by the same two commands. The exact toolchain comes from `lean-toolchain`;
all dependency versions are locked in `lake-manifest.json`.

## What "verified" means here (correctness guarantees)

Continuous integration runs this ladder on every commit:

1. **Pinned build** — the exact toolchain (`lean-toolchain`) and locked
   dependency revisions (`lake-manifest.json`) compile with no errors.
2. **Axiom/sorry audit** (`lake exe axiom_audit`) — every declaration in the
   statement index depends on **no axioms outside**
   `propext`, `Classical.choice`, `Quot.sound` (the three axioms built into
   Lean's classical type theory). Any surviving `sorry` appears as the
   `sorryAx` axiom and fails this gate. The check accepts subsets:
   constructive results legitimately use fewer axioms.
3. **Kernel re-check** (`leanchecker`) — the compiled environment is replayed
   through Lean's kernel, guarding against elaboration-level tricks. Note:
   this uses Lean's own kernel; it is a consistency re-check, not an
   independent verifier.
4. **Independent kernel** (manual, at submission freeze): the
   [nanoda workflow](.github/workflows/nanoda.yml) exports the compiled proofs
   and re-checks them with a separate kernel implementation written in Rust,
   independent of Lean's C++ kernel, under the same axiom allowlist.

For the strongest available guarantee (machine-checked *statement identity*
against a statements-only challenge file, with an axiom allowlist and an
independent kernel), see [leanprover/comparator](https://github.com/leanprover/comparator);
this repo's `Artifact/Results.lean` is structured to serve directly as the
solution side of a comparator run.

**Trust base:** Lean's kernel (plus nanoda's, independently) and the pinned
toolchain binaries; the statement index must be read to confirm the Lean
statements say what the paper claims — that reading is exactly what the
correspondence table above and the `Results.lean` docstrings are for.

## Citing this artifact / getting a DOI (Zenodo)

At submission freeze:

1. Log in to [Zenodo](https://zenodo.org) with your GitHub account
   (**dry-run first at [sandbox.zenodo.org](https://sandbox.zenodo.org)** —
   same flow, throwaway DOIs).
2. Profile → GitHub → Sync now → toggle **this repository** on.
3. `git tag v1.0.0 && git push origin v1.0.0`, then on GitHub create a
   **Release** from that tag (Zenodo ingests *Releases*, not bare tags).
   Optionally attach `artifact-bundle.tar.gz` — see the bundle section below
   for what that does and does not archive.
4. Zenodo mints a **version DOI** (cite this exact one in the paper, together
   with the repo URL, the tag, and the **commit SHA**) and a **concept DOI**
   (put its badge here; it always resolves to the latest version).
5. Metadata comes from [`.zenodo.json`](.zenodo.json) (which **overrides**
   `CITATION.cff` on Zenodo); update `<PAPER-DOI>` there first so the artifact
   is linked to the paper via `isSupplementTo`. Validate `CITATION.cff` with
   [`cffconvert`](https://github.com/citation-file-format/cffconvert).

**What the DOI actually archives:** Zenodo's GitHub integration archives the
release's **source snapshot only** — never release assets. That snapshot plus
`lean-toolchain` and `lake-manifest.json` is rebuildable *given* elan and the
mathlib cache staying available; state exactly that in the paper's appendix.

**Optional self-contained bundle** (for stronger archival): after `lake build`,

```bash
tar czf artifact-bundle.tar.gz .lake lean-toolchain lake-manifest.json
```

(do NOT `--exclude .git` inside `.lake/packages` — lake treats a package
without its `.git` as changed and re-clones from the network, defeating the
purpose; the top-level `.git` is not among the listed paths anyway). The
bundle is several GB: attach it to the GitHub Release only if under the 2 GiB
per-asset limit, and for genuine archival **upload it to the Zenodo deposit
directly** (manual upload / new-version flow) — GitHub-synced records will not
contain it. Validate `.zenodo.json` before tagging:
`python3 -m json.tool .zenodo.json && ! grep -n '<' .zenodo.json` (leftover
placeholders fail Zenodo's ingestion).

GitHub's "Cite this repository" button (from `CITATION.cff`) exports BibTeX;
for LaTeX, [`biblatex-software`](https://ctan.org/pkg/biblatex-software)
provides `@software`/`@softwareversion` entry types. Zenodo deposits are also
forwarded to [Software Heritage](https://www.softwareheritage.org/) — the
SWHID shown there is an ISO-standard archival identifier worth quoting in the
appendix.

## License

Apache License 2.0 (matching mathlib). See [LICENSE](LICENSE).
