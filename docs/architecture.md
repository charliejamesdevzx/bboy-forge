# Architecture and troubleshooting

Bash supplies strict argument boundaries, regex validation and here-strings
on stock macOS. Git resolves subdirectories. The physical root path hashes
to a directory under ~/.bboy/forge. Moving a checkout changes the key.
The local plan contains plaintext user input. History stores UTC, operation,
commit and result or criterion index. A failed check invalidates the previous
proof. Evidence covers the commit, excluding ignored files and environment.
Acceptance is a human assertion. Inspect the command before running it.

A mkdir lock serializes state changes. After a hard kill, use forge init to
locate the directory, confirm no command or child remains, then remove only
the empty lock directory with rmdir. For a blocked release check forge status
and git status, commit changes, rerun verification and reaccept each criterion.
Exit 2 indicates usage or state errors. Gate rejection returns 1 and explicit
verification propagates the program status.

Inspired by [Superpowers](https://github.com/obra/superpowers) skill discovery
and [Private Journal](https://github.com/obra/private-journal-mcp) local records.
[Smallest Agent](https://github.com/obra/smallest-agent) illustrated the risks
of coupling model text to execution. All scripts and briefs here are original.
