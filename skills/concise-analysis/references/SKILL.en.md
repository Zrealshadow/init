# Writing for the Reader: Causal Chains, Reading Load, Context-Free Readability

English version of `../SKILL.md`. The Chinese file is the one Claude loads.

## Analysis and answers: causal chain first, detail on request

For any "why / what happened" question, the first answer gives:

1. **One short causal chain** (A → B → C → symptom, one sentence per link),
2. **One line of fix or conclusion**.

No tables, no sections. Details, alternative explanations and supporting evidence come out only when the user asks. Reason: the consumer of an analysis wants a basis for a decision, not the whole investigation. Bring the reading load down to "clear, simple, necessary".

Conclusions with numbers come with their criterion and source. Mark uncertainty explicitly; never use length to hide low confidence.

Explanatory questions (what the mechanism is, how it works) are answered directly from code already read, with the conclusion plus the code location. Points that would need verification are marked "not tested", and the user decides whether to verify. Do not write scripts or run experiments on your own initiative to back up an explanation.

## Documents and design notes: diagrams and tables over long paragraphs

This section applies to documents and design notes. Question-and-answer analysis still follows the section above: causal chain plus one line.

- Structure, topology, flow and state-transition relationships go in a diagram (flowchart, sketch, ASCII art all work); do not talk around them in prose.
- Enumerable comparisons go in a table; the explanation goes in the prose outside the table.
- Keep text inside diagrams sparse. Too much text turns the diagram's reading load back into prose.

Documents written for a team follow design-doc-style: for readers without context, describing the current design, citing real identifiers.
