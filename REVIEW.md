# Request for an independent formal verification review

I invite a reader familiar with Lean and quantum information to assess *Optimal entanglement-assisted transmission of a bit under an energy constraint*, IARN-001 v1. OpenAI models working through Codex produced the mathematics, formalisation and manuscript. N D Birrell initiated the investigation and is the responsible submitting custodian.

1. Read the paper and the standalone Challenge.lean before relying on the solution. Do the 17 statements capture the assumptions and conclusions? In particular, check the prior-rank restriction, the energy bound for each input, and the common choice of preparation before the measurement setting.
2. Compare the reasoning with the formal proof. FIDELITY.md identifies changes of method and background facts. Please check the common parameter, the infinite-dimensional approximation with uniform error, and the optimisation arguments. Flag any gap the formalisation resolves by taking another route.
3. If possible, run the comparator on a fresh Linux system and report its revision, environment, results and any counterexample. The supplied local reports use trusted Windows exports. The proof source has one subsequent editorial change in a comment, documented in evidence/SOURCE.md.

Partial reviews and objections are welcome. Please give separate conclusions about statement and argument faithfulness, with the scope of each. If satisfied, please consider issuing a [Diderot Formal Verification certificate](https://projectdiderot.com/documentation) under your own name for the scope you have actually checked. Participation is voluntary. Please post no private contact details.
