# Engineering ledger

## 0.1.0

Goal: prevent release approval from drifting across revisions. Six local Bats cases passed on Apple Silicon. Review found state could pollute a containing worktree. Added a guard and isolated test homes. Hosted results live in Actions.

### Pre-release review

Reproduced a missed key filename containing a newline and overwritten skill edits. NUL-delimited paths and an install manifest passed both regression tests. Updated the checkout pin and standard Apple Silicon runner after hosted deprecation warnings and queue delays.

## 0.1.1

Reproduced two checkout selection failures using a redirected Git environment
and a directory whose name ends in a newline. Preserve the complete Git path
before validation and reject overrides before state access. Tests also check
that a nested directory with spaces uses the parent checkout's state.

## 0.1.2

A checkout inside a verification command returned success without proof and
attributed the result to the new commit. Added fixtures for child statuses
0 and 23. Compare the ending HEAD to the original, preserve nonzero exits
and invalidate the verification without undoing any checkout edits.

## 0.2.0

A mistaken approval previously required replacing the whole plan to undo it
on the same commit. Revocation now removes one acceptance under the existing
lock and records the original revision. Tests exercise dirty and changed
checkouts, invalid IDs, release rejection and reuse of unaffected evidence.

## 0.3.0

Added a machine-readable release preview without recording a release event.
Status and release share the decision logic. Regression fixtures cover stale
proof, missing commits, sensitive filenames, withheld plan text and a
partially written last criterion that could previously be silently skipped.
