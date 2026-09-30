# Six Axioms for Kernel + Site Frameworks

English version of `../SKILL.md`. The Chinese file is the one Claude loads.

Process (propose → ruling) belongs to design-first; deletion and comment rules belong to code-minimalism. This skill only answers "which layer, how does a site plug in, how is it verified". Every ownership judgment in a proposal cites the axiom number it rests on, so the person ruling can argue with an axiom rather than with a feeling.

## Axiom 1 | The kernel defines contracts; it does not prepare data

The kernel reads an input that is already built and writes an output whose shape is already declared. Fetching, assembling, sampling and splitting are done by the site, outside the job.

- Test: a "generate / fetch / materialize" verb inside kernel code is a boundary violation.
- Symptom when missing: the kernel grows an `if` branch for one site's data source; job startup time is eaten by data preparation.

## Axiom 2 | One object is the site's entry point; the choice lives in code, not config

Every site decision (renderer, output side, dataset kind, …) hangs on one Provider object. The config tree holds only "how to run" knobs; "what it is" facts live in site code. Extensible choices go through a kernel registry (name → one paired set of implementations); sites choose, they do not register.

- Test: when a proposal adds a config key "so the site can choose a behavior", first ask whether it can be an attribute on the Provider. It almost always can.
- Registry entries are paired: implementations that depend on each other (a dataset and its loader) sit in one entry; mixing and matching is not allowed.
- Limit: with three or more sites that reuse each other's components, the single object bloats — split it into per-domain sub-interfaces under the Provider, keeping "one entry point, chosen in site code".

## Axiom 3 | One source of truth per number, in the layer closest to its meaning

Each layer speaks its own vocabulary; layers touch through a single read-only query (e.g. "how many rows does worker w get after sharding"). When the same quantity is computed a second time, delete the copy farther from the meaning; do not keep the two in sync.

- Test: a log line printing the same fact twice ("len=302 (actual 302)") means two sources of truth.
- Ownership examples: batch count belongs to the loader, how rows arrive to the dataset, total steps to the orchestrator, epoch size to the loader.

## Axiom 4 | Control gates sit at the consumer; the producer only produces

Stopping, total steps and retry rounds are counted on the pulling side; the pushing side knows nothing about quotas. Parallelism = min(available parallelism, the data's natural shard count); idle units get no resources and no quota.

- Test: a counter, quota or threshold check on the producing side (worker, iterator) is suspect.
- Cost: stopping early at the consumer wastes a few prefetched batches, which is negligible; in exchange the producer holds zero state.

## Axiom 5 | Capabilities without a real use case are deleted; extension points keep rules, not implementations

Two kinds of "might need it later": a capability nobody depends on (`lifetime="detached"`, a parallel scan) → delete; a rule for "how to add a new implementation" (a registry, a contract method) → keep.

- Test: interface count ≤ real use cases; no abstract base class for a single implementation; contracts are written in the consumer's docstring, not in a separate Protocol.
- Division of labor with code-minimalism: that skill decides what to delete; this one decides the shape of the extension points that remain.

## Axiom 6 | Correctness is verified in tiers; cross-layer wiring is trusted only when actually run

Unit tests guard intra-layer invariants (sharding with no duplicates or losses, contract methods present). Integration gates guard cross-layer wiring (shell environment variables, explicit key lists, handle lifetimes, guard alignment). The second kind is structurally unreachable by CPU tests.

- Test: every cross-layer seam has at least one real-run criterion, and the criterion is a number (`submitted=13`), not "it ran".
- Fix mode: wiring bugs are fixed, rerun and summarized at the end in one batch; only trade-offs go back to design-first for a ruling.

## One sentence

The kernel is contracts plus a registry; a site is one object; quantities live only at the consumer; capabilities need a use case; wiring must be run for real.
