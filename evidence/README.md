# Local comparison evidence • IARN-001

31 December 2026 • Windows x86-64 • Lean 4.37.0

The purpose of the local run was to test the 17 specifications in comparator.json against the solution. The challenge and solution were compiled separately with automatic implicit declarations disabled. The proof source tree is supplied, not a precompiled object cache. Each challenge declaration deliberately uses a proof placeholder. Only the solution is relied on for proof.

## Observations

1. comparison.json records a successful statement comparison, axiom check and default kernel replay.
2. paranoid.json records a successful statement comparison, axiom check and successful Lean default, Lean paranoid, lean4lean, nanoda, con-leche and con-ron checks. The checkers count some internal declarations differently. These are checks of a common export, not six independent mathematical reviews.
3. negative.json deliberately fails at EnergyBit.quarter. Only the named unrestricted quarter score was changed from 19/20 to 20/20 in a test copy. The solution export was unchanged. A general process failure would not have counted as detecting that discrepancy.

## Exact method and trust boundary

The installed Lean binary distribution was used with pinned Mathlib dependencies already present. The two modules were compiled separately. The bundled leanexport received the modules Challenge and Solution separately with the ordered targets specified by the Lean 4.37 Lake implementation. The list consists of the four quotient constants, the 17 configured names, three permitted axioms and primitive targets. See targets.txt and the toolchain source in src/lean/lake/Lake/CLI/Check.lean, definitions compareIt, builtinTargets and primitiveTargets. The negative challenge used a separate module called Mismatch.

The local comparator read each NDJSON pair using its two from-export options. Windows has no Linux bubblewrap. The local diagnostic therefore used Lake's unsandboxed mode on trusted exports only, with a session-local executable lookup adapter for Windows. The raw reports accordingly say sandboxed=false and skip resolution, build and export inside Lake. Executable lookup used Windows where.exe under the name which.exe and Git's env.exe. No source or kernel was patched. Do not use this mode for untrusted code. Prefer the clean Linux procedure in the parent README.

exports.json identifies the large raw files by size and SHA-256. They are omitted from the archive and can be regenerated. The input package recorded in exports.json matched the locally compiled text after normalising line endings. See [SOURCE.md](SOURCE.md) for the later change to one comment. The manifest distinguishes byte hashes of the exact local inputs from the distributed files. File hashes identify content and cannot authenticate an issuer. Fresh outputs can depend on platform and toolchain. Review the statements and verdicts directly.

The Windows host did not run a hardened Linux build or obtain an outside attestation. No external proof review, prior-art certificate or Diderot endorsement is claimed.
