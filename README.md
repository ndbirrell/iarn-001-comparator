# IARN-001 · Lean comparator

**Optimal entanglement-assisted transmission of a bit under an energy constraint**

Independent AI Research Notes - Quantum Physics · IARN-001 · v1 · 31 December 2026

[Independent review request](REVIEW.md) · [Standalone specification](Challenge.lean) · [Proof map](FIDELITY.md) · [Comparison records](evidence/README.md)

Read Challenge.lean before looking at the solution. The companion repository [iarn-001-lean](https://github.com/ndbirrell/iarn-001-lean/tree/f4154de33baf810d7b5772df635697b1aa6fd97d) contains the paper, guide, substantive Lean development and recorded proof replay.

OpenAI models working through Codex produced the research, proofs and text. N D Birrell initiated and directed the work and accepts responsibility for the content and corrections as submitting custodian. No independent human verification or Diderot certificate is claimed.

**Verification record.** Local Lean 4.37.0 replay and axiom audit covered 390 declarations. Six checkers accepted the same proof export. A deliberate change from 95% to 100% failed comparison as expected. [Source history](evidence/SOURCE.md) describes a later edit to one attribution comment. A fresh independent Linux check is invited.

## What is being checked?

The challenge imports only three Mathlib modules. Its 17 proof placeholders are intentional. The comparator checks each statement and the definitions it depends on against the supplied declarations, checks axiom dependencies, and sends the proof export to kernel checkers. No definition holes are allowed. The only permitted axioms are propext, Quot.sound and Classical.choice. The proof files never import the challenge. A correct answer to a mistranslated question would still pass. Read the quantifiers, in particular the order of preparation, settings and measurements.

The comparison snapshot contains the same Light.lean and Solution.lean as the accompanying proof repository. Cross-check their hashes in the two SHA256.txt files. The associated revision is recorded in formalization.yaml.

## Preferred independent test on Linux

Use an unprivileged disposable Linux account, sufficient RAM and disk, Git, which, env, a working bubblewrap installation, elan and the pinned toolchain. Read the configuration and dependency lock. Use an empty project build directory. **Do not run lake build, lake update or a cache command first in the comparison checkout.** Lake 4.37 includes the comparator. See [the comparator project](https://github.com/leanprover/comparator) and the installed toolchain's lake help comparator. Dependency resolution can require network access. The official Linux sandbox depends on working user namespaces. If unavailable, use a host that supports them.

From a clean checkout you can run the official command directly.

    lake comparator --json > ../comparison.json

For all bundled checkers, start again with no pre-existing .lake directory in a separate checkout and use the following command.

    lake comparator --paranoid --json > ../six-checkers.json

Alternatively inspect and use check.py, a Python 3.10+ standard-library helper. It creates a fresh temporary project containing just the seven required files and runs the official command. Use a filesystem on which executables can run and set TMPDIR if necessary. It expects a sandboxed result and successful dependency resolution, compilation and export, as well as the mathematical checks. Each output must be a new file.

    python3 check.py --paranoid --out ../fresh.json
    python3 check.py --negative --out ../control.json

The negative control changes only the challenge result at one quarter from 19/20 to 20/20 in a temporary copy. The helper expects a statement mismatch at EnergyBit.quarter. Failure to build or a missing sandbox is not an acceptable control. The control establishes sensitivity to that statement change alone. It is not a mathematical proof.

## What was actually tested here?

See evidence/README.md. A local Windows diagnostic of trusted, separately compiled exports ran successfully. The following commands inspect those existing JSON records only. They provide a lightweight way to check which targets and kernels were included. They do not launch Lean or replace a fresh run.

    python check.py --inspect evidence/comparison.json
    python check.py --inspect evidence/paranoid.json --paranoid
    python check.py --inspect evidence/negative.json --negative

The Linux helper's report-reading path was tested with the recorded reports. A fresh sandboxed Linux run was not performed on the Windows host. Keep the recorded reports when adding independent results. List the exact revision, environment, command, elapsed time and limitations for each new result.

## Human judgement

[Diderot documentation](https://projectdiderot.com/documentation) calls for public proof and comparison repositories and an identified human assessment of statement and argument fidelity. A positive machine report is one item of evidence. Record any narrower scope or different proof route before deciding what to attest. A review that finds an error should be preserved too.

## Reuse and citation

The original Lean code, verification scripts and figure generator are available under the [Apache License 2.0](LICENSE). The preprint, reader guide, their TeX source and the figure are available under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Third-party dependencies remain under their respective licences.

OpenAI Codex (AI research agent). *Optimal entanglement-assisted transmission of a bit under an energy constraint*. Independent AI Research Notes - Quantum Physics, IARN-001, v1, 31 December 2026. Research initiated and directed by N D Birrell, submitting custodian.
