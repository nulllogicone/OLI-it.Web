# Codex experiment

Status: implemented and locally verified. Azure comparison pending isolated database configuration.

Baseline `a8fe22c3c23225cee27ab73abbfb0784bb85330d`. Branch `feature/magic-match-codex`. Sibling worktree `../oli-codex`. See the [initial concepts](concepts.md) and [semantic specification](../../semantic-spec.md).

## Design and legacy comparison

The saved list and staged picker give the public and owner the same view of persisted markings. A saved row shows the Netz and anchor Knoten with its Baum and Zweig when present, plus the verb and threshold. Owners choose a Code where a PostIt has several, then a Netz and anchor. The picker offers node-only or a reachable branch and preselects the supported weight pair from the anchor. A branch under a reused Baum can be selected separately through each valid anchor. A direct search would need to disambiguate anchors before saving. An expanding browser would provide more vocabulary context but make it harder to inspect the complete set of saved marks.

The pinned legacy AjaxWortraum JavaScript toggles keyed child containers and calls MakeWeiterKnoten or MakeWeiterZweig when opening a row. Separate dropdown and clear calls update the displayed mark. The server and domain flow in the [persistence contract](../../persistence-contract.md) explains when expansion creates a row, how defaults flow from Knoten to branches, and how clearing a Knoten can clear its branches. The prototype uses GET for browsing and explicit POST for mutations. Saving weights and removal use the selected saved row ID. A node-only row and branch rows can coexist. Ambiguous duplicates, invalid coordinates and previously stored unsupported weights remain visible and require review before editing. Both weights are shown as stored, including zero.

The original Script frames the sender, message and receiver as three dimensions. Dentler's thesis describes complementary Code and Angler markings over a partly hierarchical vocabulary. The editor follows the observed implementation where branch traversal retains its anchor until a Netz transition and matching evaluates the saved coordinates in both directions. Historical intent and the archived SQL differ on weight 10 and other cases listed in the [open questions](../../open-questions.md). [Script](https://www.oli-it.com/content/Script%202-spaltig.pdf) · [Dentler thesis](https://www.oli-it.com/content/2006%20Bachelorarbeit%20kathrin%20dentler%20NachrichtenVermittlung%20RDF%20OLI-it.pdf)

The picker uses native form controls, labels and wrapping Bootstrap layout. Large individual vocabulary groups can still produce long selects. Public readers can inspect existing coordinates but the picker is owner-only. Navigation from a loaded detail page is through the Wortraum markings heading.

## Verification

- Release test suite excluding the backup-wide matchmaking comparison passed 16 tests. New tests exercise real EF writes in a unique restored LocalDB database for both PostIt and Angler. They verify anonymous and non-owner reads, unauthorized mutations, invalid weights and branches, empty profiles, reused Baum under two anchors, node-only NULLs, zero threshold, row-local update/removal, duplicate insertion rejection and preservation of unusual rows. Defaults were checked using the selected anchor and round-tripped as saved pairs. The owner and non-owner checks invoke the Razor handlers.
- Anonymous HTTP smoke on the running Razor application with a dedicated restored LocalDB copy passed for `/PostIt/{id}`, `/postit/{id}/code` and `/Angler/{id}`. Each returned 200 with saved weights and without owner controls. POSTs without antiforgery tokens returned 400 at all three routes.
- The SQL replay passed 19 pair and 4 reconciliation fixtures against session-local temporary objects. Scoped recomputation verified Spiegel membership and retained metadata. Saving markings intentionally leaves Spiegel reconciliation separate.
- Authenticated browser journeys, keyboard and mobile browser walkthroughs, and Azure persistence remain unverified. The broader backup-wide comparison is separate from the fixture replay. Build reports existing dependency and Razor analyzer warnings.

## Deployment

Azure reports the assigned `ux-codex` slot under `oliitrazorweb`. Its [hostname](https://oliitrazorweb-ux-codex.azurewebsites.net) returned HTTP 200 before deployment. The Azure configuration check found no slot-specific database connection setting or connection string. A verified isolated database and authorized test accounts are required for deployment and owner smoke. The inherited app workflow skips its shared test deployment on this experiment branch and runs build and validation. No slot swap or infrastructure change is needed for this experiment.
