# Development and review workflow

New development and build changes go through a feature branch and Pull Request. Do not push development directly to main.

New development is under `native/`, with NPL and mynpl. Read the
[native development handbook](native/DEVELOPMENT.md), run
`bash native/verify-linux.sh`, and add native regressions for behavior changes.
Electron/Node.js and Android are frozen; do not extend their runtimes, update
their dependencies, or run their old CI checks as native acceptance.

Open PRs early and push frequent, reviewable commits. Request CodeRabbit review early and normally use one or two effective review-and-fix rounds; do not repeatedly chase optional feedback or bot approval at the expense of feature delivery. Fix known blocking correctness/security issues and add regressions. Resolve repaired threads and explicitly record any accepted risks or deferred non-blocking suggestions.

Required checks must pass on the exact merge head. If CodeRabbit is rate-limited or otherwise unavailable after effective review-and-fix rounds, a maintainer-authorized merge may proceed when no known blocking issue remains. Record the completed review revision, subsequent repairs, verification and review-service limitation in the PR. This exception does not permit an unreviewed PR, failing required checks, or an unfixed blocking finding. Passing tests alone does not replace the initial effective review.

PRs that change `native/` or its workflow run the Linux Native Vault check.
Its build and screenshots are for review,
not publication. Old platform artifacts and workflows are retained in Git and
GitHub history only; this project does not publish a native installer yet.

Compatibility remains a clean-room, original MIT implementation based on public behavior. Keep all incomplete parent features unchecked. Test real upstream plugin bytes only in disposable vaults, without rewriting, incorporating or distributing those implementations.
