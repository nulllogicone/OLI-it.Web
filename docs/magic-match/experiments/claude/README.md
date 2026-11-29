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

## Deployment

Status on 2026-11-29: **deployed, but not ready for comparison on the slot because of a slot configuration blocker.** The implementation is ready and verified locally and in CI.

| Item | Value |
|---|---|
| Deployed commit | `baf95e4d54cb0e65517c48a3d63ff9b88cc156da` (shown in the slot's deployment footer) |
| Workflow run | https://github.com/nulllogicone/OLI-it.Web/actions/runs/46257783685 (build and 30 tests passed; deploy log shows `slot-name: ux-claude`; production skipped) |
| Workflow change | In this branch only, `deploy-test` resolves the slot to `ux-claude` when the ref is `feature/magic-match-claude`, otherwise `test`. Shared `test` still runs `main` at `a8fe22c` after the deploy. |

### Blocker: the ux-claude slot cannot reach its database

- Every page that queries the database returns HTTP 500 on the slot, including unchanged pages such as `/wortraum` and `/postit/{id}/code`. Pages without database access load.
- Cause: the slot's `ConnectionStrings__OliItDb` and `ConnectionStrings__OliItStorageConnectionString` are Key Vault references to `oli-it-kv-test`, and Azure reports them as **`MSINotEnabled`: "Reference was not able to be resolved because site Managed Identity not enabled."** The slot also has no VNet integration. The shared `test` slot has a system-assigned identity, VNet integration with `OLI-it-VNet/frontend`, and both references resolve.
- Fixing this requires the owner's decision because it changes shared infrastructure: enable an identity on the slot, grant it secret access on the shared test Key Vault, and add VNet integration. That would also point the slot at the **shared test database** (`null-test-connection`), so owner write journeys on the slot would change shared test data. An isolated database for the slot would avoid that.
- Anonymous write attempts on the slot were already rejected (400), but those results do not prove ownership checks there, because the app cannot reach the database.

### Safe example IDs (exist in both `data/null.bak` and the shared test data; use read-only)

| Purpose | URL path |
|---|---|
| PostIt with a 15-row Code profile (branches, mixed node/branch rows) | `/postit/71135C56-5FEA-4A1A-952D-4009EF3B3C53#markings` |
| The same Code's editor page | `/code/050F3020-9639-4780-AB76-E399A1AE39E4#markings` |
| Code with the non-standard `-1/-1` Ring | `/code/B06CD489-F755-4E58-9F2C-8B2BC4233CEB#markings` |
| Angler with 12 markings, deep reused-Baum branches | `/angler/763A8BF2-BC52-4E18-A0E0-9D3AFCAFBEA7#markings` |
| Angler without markings (empty state) | `/angler/E62CC2F6-FB79-40C8-8B3A-0761A138AA95#markings` |
