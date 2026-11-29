# 5 · Test evidence

All database tests run against private LocalDB copies restored from the committed `data/null.bak`. No shared, test-slot or live database was written by any automated or manual test in this experiment.

## Automated tests

`dotnet test OLI-it.Web.Tests --filter "FullyQualifiedName~Marking|FullyQualifiedName~AnglerTests|FullyQualifiedName~PostItCreationTests|FullyQualifiedName~TopLabCreationTests"`, local run on 2026-11-29: **32 passed, 0 failed**.

| Test | Covers |
|---|---|
| `MarkingServiceTests.ReadsCompleteRealProfileWithContextAndUnusualRows` | Real Code with the backup's `-1/-1` Ring: all rows shown, non-standard note, read-only for anonymous. |
| `…EmptyProfileIsDistinctFromZeroThreshold` | Empty profile vs a stored `2-0` row. |
| `…AddNodeMarkingCopiesKnotenDefaultsAndChangesNothingElse` | Exact inserted tuple (Netz, Knoten, NULL branch, `3-2` defaults); every other Ring and Loch unchanged. |
| `…ReusedBaumCreatesOneCoordinatePerAnchorWithEachAnchorsDefaults` | Same Zweig of a reused Baum via two anchors: two rows, each with its anchor's Netz and defaults. |
| `…NestedBranchRetainsAnchorKnoten` | Fixture case `nested-branch-retains-anchor` on real vocabulary. |
| `…InvalidCoordinatesAreRejectedWithoutWrites` | Fixture case `knoten-opens-baum`; unreachable Zweig; unknown Knoten/Zweig. |
| `…DuplicateAddIsSuppressedButNodeAndBranchMayCoexist` | Exact-coordinate duplicate suppression. |
| `…UpdateChangesOnlyTheAddressedRowAndValidatesWeights` | Fixture case `change-selected-branch` (`32 → 33`); rejects `34`, empty, NULL, `-1`, `3-3`, `00`, `333`. |
| `…RemoveDeletesExactlyOneRowEvenUnderTheSameKnoten` | Documented departure from fixture `clear-knoten-includes-branches`. |
| `…UnusualExistingRowsSurviveEditsOfTheSameProfile` | `-1/-1` row unchanged across add/remove; cannot be saved with an empty weight. |
| `…OnlyTheAuthorCanChangeCodeMarkings` | Anonymous, follower (`StammZust = 2`) and stranger rejected for add/update/remove; nothing written. |
| `…OnlyTheOwningStammCanChangeAnglerMarkingsAndRowsCannotCrossProfiles` | Angler ownership; a Ring cannot be updated or removed through an Angler. |
| `…ScopedFischenReflectsEditsOnlyWhenRunExplicitly` | Pair-scoped `oli.fischen` after edits: `32/20` → Spiegel row inserted, `beissen` 0; `33/20` → saving alone keeps Spiegel, `beissen` −1, re-run removes the pair; all other Spiegel rows and metadata unchanged. |
| `MarkingHttpTests.AnonymousVisitorSeesCompleteReadOnlyMarkingsOnBothPages` | Real HTTP: PostIt, Code and Angler pages render markings read-only; explorer JSON public. |
| `…AnonymousAndNonOwnerMutationsAreRejectedServerSide` | Direct POSTs with valid antiforgery tokens from anonymous, stranger and the other side's owner → 403 on all six handlers; rows unchanged. |
| `…MutationWithoutAntiforgeryTokenIsRejectedEvenForTheOwner` | 400, rows unchanged. |
| `…OwnersCanAddEditRemoveAndReloadOnBothPages` | Real login; add/update/remove/reload on Code (from the PostIt page) and Angler; exact persisted values; external `returnUrl` ignored. |
| `…BrowsingTheWortraumNeverWrites` | Explorer GETs as owner leave rows unchanged. |
| `AnglerTests.OwnerCanCreateAndEditAnglerWithRecordedCatches` | Existing test, updated for the new page dependencies; also asserts the owner sees an editable, empty profile. |

**Mutation check.** Weakening `CanEditAsync` (any user and any Wurzeln role allowed) made 5 of these tests fail; the original code was restored and all pass.

**Matching fixtures.** `pwsh -NoProfile -File docs/magic-match/replay-fixtures.ps1`: *Passed 19 pair and 4 reconciliation fixtures.* No SQL, schema or matching rule was changed.

**Not run.** `MatchmakingTests` (full `Code × Angler` Fischen, several minutes, unaffected because no SQL changed).

## Browser journey (local, Edge via Playwright, private LocalDB)

- Owner logged in, opened `/postit/71135C56-5FEA-4A1A-952D-4009EF3B3C53#markings` → "Markings (16)", "You can edit these markings".
- Keyboard only: focused "Browse the Wortraum", Enter → `aria-expanded=true`; Space on "2. Nachricht" opened its Knoten, showing an existing `3-2` chip and "(10)" markings inside.
- Mark on "1. Urheber" → redirected to the PostIt tab, "Markings (17)", status "Marked "1. Urheber" with the Knoten default 20."
- Remove → confirmation "Only this row is deleted." → "Markings (16)".
- Anonymous Angler page at 390 px with mobile emulation: document width 390 px, panel 350 px, no horizontal scroll.
- No browser console errors.

## CI

Workflow run [46257783685](https://github.com/nulllogicone/OLI-it.Web/actions/runs/46257783685) on `baf95e4`: build succeeded; `Passed! Failed: 0, Passed: 30` with the filter `PostItCreationTests|Marking|AnglerTests`; deployed to `ux-claude`; production job skipped.

## Slot smoke test (2026-11-29, read-only)

| Check | Result |
|---|---|
| Deployment footer on ux-claude | Branch `feature/magic-match-claude`, commit `baf95e4…` |
| Shared `test` slot after the deploy | Still `main` at `a8fe22c…` |
| `/postit/…`, `/code/…`, `/angler/…`, `/markings/wortraum`, and unchanged `/wortraum` | **HTTP 500**: the slot cannot resolve its Key Vault connection strings (see the [blocker](README.md#blocker-the-ux-claude-slot-cannot-reach-its-database)) |
| Anonymous POSTs to add/remove/update handlers | 400 (rejected before any handler ran) |

The read-only and owner journeys on the slot are therefore **not verified**. They pass locally and in CI against private copies of the same data.
