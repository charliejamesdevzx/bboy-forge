# BBOY Forge

Track what a change must do and which Git revision you actually checked.
Runs offline with Bash and Git. [Install or remove](docs/install.md).

From a clean Git worktree with at least one commit, try this small example.

```sh
forge init
forge doctor
forge plan "Document setup" "README exists" "Setup steps are understandable"
forge run documentation
forge review
forge verify -- test -s README.md
forge accept 1
# Read the setup steps before signing off
forge accept 2
forge status
forge release
forge history
```

Commit edits before verification. Release prints a candidate hash only after
all criteria are accepted and an explicit check passes on that clean commit.
It creates no tag. A new plan replaces the active one and clears evidence.

Use `forge build parser` to create branch forge/parser from HEAD and print
its isolated worktree path. Initialize a separate plan there or bring the
commit back for verification. Review a committed range with
`forge review BASE_HASH`. With no base, review compares tracked changes
against HEAD. It checks whitespace and flags common key filenames. Run
a dedicated secret scanner too. Bare `forge verify` runs static checks only.

## Skills and optional agents

List briefs with `forge skills`. Add .forge/skills/NAME.md using letters,
digits, underscores or hyphens, starting alphanumeric. Built-ins win.
Inspect the text with `forge run NAME` before sending it anywhere.

```sh
forge run review --allow-agent generic /bin/cat
forge run planning --allow-agent ollama localmodel
```

The second example requires a local alias. Other adapter names are claude,
codex, gemini and opencode. Each receives up to 16 KiB of the skill on
stdin. Check your CLI version and settings first. Agents may inspect files,
download models, call paid APIs or change the checkout. Only the explicit
flag starts one. Forge never interprets their responses.

See [design and troubleshooting](docs/architecture.md) and [security](SECURITY.md).

## Withdraw a decision

Use `forge status` to find the criterion number. Run `forge revoke 2`
to withdraw criterion 2, even with uncommitted work. Release stays blocked
until you accept it again. The plan, other decisions and verification proof
remain intact. If the recorded decision belongs to an earlier commit,
revocation also prevents that approval from returning on checkout.

## Check release readiness from a script

`forge status --json` emits one schema 1 object. The report contains
the commit ID, cleanliness and review results, criterion count, accepted
and pending criterion numbers, verification and release readiness. It omits
plan text and filenames. A valid report exits 0 even when release is blocked.

```sh
forge status --json
# Optional jq example for automation
forge status --json | jq -e '.schema == 1 and .release_ready'
```

A missing plan reports zero criteria. Before the first commit, revision is
null. Both block release. This snapshot leaves history unchanged. Run
`forge release` to recheck and record a candidate.
