# The Code Is Everything: Minimalism for Comments, Tests and Dead Things

English version of `../SKILL.md`. The Chinese file is the one Claude loads.

## Comments: state the current constraint, never the story

The codebase should explain itself — "a codebase shows everything, you cannot write your code like a story".

- **No evolution history**: no attemptN, "verified N times", fix numbers (like "fix T7"), or "the original implementation was… later changed to…". History belongs to git log and the changelog.
- **No navigational pointers**: delete sentences like "see xxx.py" or "referenced by Y" that send the reader elsewhere. Files move, pointers rot. Naming a constraint dependency is fine: "relies on X's ordering invariant" describes this code's own constraint.
- **Only say what the code cannot**: the sole reason for a comment to exist is to state a constraint the code itself cannot express (why it must be this way, which invariant depends on it). Comments that explain "what the next line does" or show off to the reviewer are noise the moment they merge.

Why: narrative comments become noise and dead references as the code evolves, and they tempt readers to read the story instead of the code.

## Tests: necessary cases, pure code

- Keep only the necessary cases; do not pile up cases for coverage.
- Test files have zero comments, zero docstrings, zero notation. Tests are maintained by agents; people do not read them line by line, so comments are pure review burden.
- When migrating or rewriting existing tests, strip narrative comments and docstrings as you go.
- When a code change breaks existing tests, fix them on the test side (minimal mechanical adaptation). Never warp production layering to accommodate tests.

## Dead things get deleted

Anything with zero consumers only misleads by staying. "Looks configured / looks capable" is more dangerous than "absent": it sends whoever is debugging in the wrong direction.

- **Dead config keys**: YAML keys or dataclass fields declared but read nowhere in the repo. Before deleting, grep every consumer to confirm, and update the tests that guard the old contract along with it.
- **Dead code**: methods with no callers, parameters never consumed inside the function body, docstrings whose wording is out of date. Helpers whose semantics no longer hold (an old helper whose condition became wrong after concurrency was introduced) must go first — keeping them invites misuse.
- **Identity mappings are a smell**: layer A copying layer B's constants or enums verbatim as a "translation" in which nothing is translated. That is a drift incubator. Replace it with a single source of truth plus references, so a new value is added in one place.
- Exception: **an explicit declaration equal to the default is intentional design**. In a config tree, an explicit value equal to the default says "this was decided here". Deduplication does not remove them; delete only truly consumer-less dead keys, and confirm each one individually.

## Interface surface: entry points = real use cases

A type exposes no more methods than its current callers have use cases. When designing or reviewing a type, count the use cases first, then decide the entry points; every extra method is one more contract to read, understand and stay compatible with.

- **Operations belong to the type**: free functions that take or return a type (`compute_x` / `read_x` / `write_x` / `build_x`) move onto it. Producers become classmethods, consumers of an instance become instance methods.
- **No abstraction for a single implementation**: with one implementation there is no ABC, Protocol, `XxxStore` / `XxxOperator`; a wrapper class holding one path string does not qualify.
- **Intermediate steps are not interfaces**: a public method with a single caller is inlined into it; if derivation logic must be split, it becomes a module-private `_helper`, not a method.
- **Serialization uses what the language provides**: dataclasses have `asdict` and `cls(**payload)`; no hand-written `to_dict` / `from_dict` — the field list appears once, at the declaration.
- **Restoring ≠ deriving**: `load` from disk takes back recorded values field by field and does not recompute hashes or checksums; it never reuses `save`'s derivation path.

| Rationalization | Reality |
|------|------|
| "Separating data from operations is cleaner, add a Store/Operator class" | With one implementation the split only adds a hop; extract when the second backend appears |
| "build and save each do one thing, split for testability" | build is only called by save, so it is save's first half; testing save tests build |
| "Value objects come with to_dict/from_dict, that's the standard shape" | The standard shape is `asdict`; the hand-written one copies the field list a second time |
| "Keep it, might be needed later" | A public method with no caller is dead code — see "Dead things get deleted" |
