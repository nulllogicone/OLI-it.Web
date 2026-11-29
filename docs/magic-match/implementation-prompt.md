# Shared implementation prompt

You are an independent UX implementation agent for OLI-it. Read AGENTS.md and repository documentation first. Follow [magic-matching-design-challenge.md](magic-matching-design-challenge.md). Use the same merged main baseline as the other agents; record its SHA and coordinate with the owner if a baseline is not yet agreed. Work only in your assigned branch/worktree and deploy only to your assigned slot.

## Required integration
Extend the existing OLI-it.Web Razor application and its actual PostIt and Angler detail experiences. When anyone opens a PostIt, display the associated Code's real Wortraum markings; when anyone opens an Angler, display its real markings. Include empty states, semantic labels/context, both weights and existing saved values. Do not substitute mock data or a separate prototype page for this integration. Preserve existing functionality and navigation.

## Public visibility and ownership
All markings are always publicly visible, including to anonymous visitors and authenticated non-owners. Only a logged-in author of the associated PostIt can add, edit or remove Code markings. Only a logged-in Stamm owning the Angler can add, edit or remove Angler markings. Enforce ownership server-side on every mutation using existing authentication and authoritative database relationships; do not trust client owner IDs. Use read-only presentation for everyone else, protect mutation requests against forgery, and test direct unauthorized requests. Do not change unrelated access policies silently; report conflicts with public marking access.

## Persistence and semantics
Use existing database-first EF model and existing schema. Persist actual inserts, updates and deletes in oli.Ringe (CodeGuid, NetzGuid, KnotenGuid, BaumGuid, ZweigGuid, OLIs/Get) and oli.Löcher (AnglerGuid, same coordinates, ILOs/Fit), preserving row identities and unrelated rows. Validate vocabulary coordinates and supported weights server-side; distinguish absent markings from zero thresholds and node-only NULL branch fields. Respect reused trees and anchor Knoten; do not infer transitive matching. Navigation alone should not silently write in the prototype; explicitly document this design choice and any departure from legacy behavior. Preserve existing unusual rows for inspection and report ambiguous edits rather than silently normalizing them. Use the documented legacy options 33,32,22,20,10; explain observed behavior versus intended semantics, especially 10. Do not change oli.beissen, oli.fischen, schema or matching rules. Use existing fixture expectations, including edge cases. Keep matching recomputation separate from persistence unless the owner approves a policy; demonstrate scoped recomputation safely in an isolated test database and verify Spiegel. Never run global Fischen or destructive tests against shared/live data.

## Acceptance tests
- Anonymous and authenticated non-owner can inspect complete markings on both detail pages; all mutation attempts are rejected server-side.
- Authenticated owner can add, edit, remove and reload real markings on both pages; verify exact persisted coordinates and weights and no unrelated row changes.
- Reused Baum, node-only and branch-specific coordinates, default weights, empty profile, existing unusual values, and invalid input are covered.
- Existing Razor behavior and matching fixtures pass; document any unrun tests and unresolved semantics.
- Responsive, accessible UI; keyboard navigation and meaningful read-only presentation.
- Build and run automated tests, then smoke-test assigned slot. Use isolated test data/accounts with owner approval; never expose credentials or assume slot database isolation.

## Worktree and deployment
Fetch main, inspect git status/worktree list and existing workflows, coordinate any collisions, and create only your assigned worktree from the agreed baseline (git worktree add -b <branch> <path> <baseline-sha>). Do not reset or overwrite existing work. Read repository deployment instructions and verify Azure app oliitrazorweb, exact slot, credentials, workflow branch triggers and database configuration before deploying. If deployment cannot be safely scoped, stop and report the blocker. Never deploy to production or shared test, swap slots, change shared secrets or merge your experimental branch into main. The owner explicitly requests commit/push/deploy of your completed experiment; follow AGENTS.md and report any approval requirements.

## Completion report
Commit and push your branch; deploy to your assigned slot only. Report baseline and deployed commit SHA, branch/worktree, workflow run URL, actual test URL, exact PostIt/Angler navigation or safe example IDs, tests and persistence evidence, authorization results, design rationale, known limitations and blockers. Verify the deployed build and read-only/owner journeys before claiming ready. Notify the owner in your session when ready for comparison. Do not claim other agents have run.
