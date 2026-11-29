# Magic Match UX design challenge

Three independent experiments: Copilot, Codex and Claude. Extend the existing Razor application, not a standalone demo. See [issue #63](https://github.com/nulllogicone/OLI-it.Web/issues/63).

## Understand first
Read [semantic-spec.md](semantic-spec.md), [persistence-contract.md](persistence-contract.md), [source-map.md](source-map.md), [open-questions.md](open-questions.md) and [fixtures.v1.json](fixtures.v1.json). Study the original Script and Dentler thesis linked from https://www.oli-it.com/Sites/Elemente/Links.aspx. Understand Code, Angler, NKBZ, OgIf, reused Bäume, onward links and reciprocal requirements. Distinguish documented intent from observed SQL behavior. Do not invent semantics or resolve open architect questions unilaterally.

## Independent design
Before inspecting the legacy UI or other agents' proposals, record at least three materially different concepts, with wireframes, example journeys, accessibility, mobile behavior, scalability, and representation of both weights. Consider search, direct navigation, progressive disclosure and optional natural-language assistance; none is mandatory. Make public read-only exploration as meaningful as editing. Preserve the initial proposal in your branch.

## Legacy comparison
Inspect the legacy JavaScript expanding tree and dropdowns using the source map (legacy Azure DevOps checkout may require owner assistance). Compare navigation, default weights, marking, clearing and persistence with your independent concepts. Record inaccessible sources rather than pretending to inspect them. Choose and justify a prototype; preserve expressive power without reproducing accidental complexity.

## Deliver
Follow [implementation-prompt.md](implementation-prompt.md) and your agent entry point. Record understanding, concepts, legacy analysis, comparison and test evidence in agent-specific Markdown files under docs/magic-match/experiments/<agent>/. Do not read other experiments until comparison. The owner will compare deployed implementations before selecting or combining them.
