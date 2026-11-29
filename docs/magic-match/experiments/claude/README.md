# Claude Magic Match experiment

Independent UX experiment for [#64](https://github.com/nulllogicone/OLI-it.Web/issues/64), following the [design challenge](../../magic-matching-design-challenge.md) and the [shared implementation prompt](../../implementation-prompt.md).

| Item | Value |
|---|---|
| Baseline | `main` at `a8fe22c3c23225cee27ab73abbfb0784bb85330d` (merge of #70) |
| Branch / worktree | `feature/magic-match-claude` · `../oli-claude` |
| App Service / slot | `oliitrazorweb` · `ux-claude` |
| Test URL | https://oliitrazorweb-ux-claude.azurewebsites.net |

## Documents, in the order they were written

1. [01-understanding.md](01-understanding.md): my reading of the semantics and of the real data, before designing.
2. [02-concepts.md](02-concepts.md): three independent concepts, recorded before inspecting any legacy UI. Preserved unchanged after the legacy comparison.
3. [03-legacy-comparison.md](03-legacy-comparison.md): what I could and could not inspect, and how it compares.
4. [04-prototype.md](04-prototype.md): the chosen prototype, its rules and departures from legacy.
5. [05-test-evidence.md](05-test-evidence.md): automated tests, persistence evidence, authorization results, deployment and smoke test.
