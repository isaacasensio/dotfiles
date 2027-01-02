# Agent wiki

Isaac's shared agent wiki is cloned at `~/projects/agent-wiki`. It holds lessons from coding agents on all his
projects. On this Mac you read it and propose notes to it, the same way the project VMs do. Only the curator writes
pages.

## Read

- At the start of a session, run `git -C ~/projects/agent-wiki pull --ff-only --quiet` (carry on if it fails), then
  read `~/projects/agent-wiki/index.md` and any page it lists that fits the task.
- Pages under `wiki/environment/` describe the devvm project VMs on the SER8, not this Mac. This Mac has direct
  internet and none of the VM proxies or links. Apply an environment page here only if it says it covers the Mac.
  Pages under `tools`, `conventions` and `decisions` apply everywhere unless they say otherwise.
- Never edit `wiki/`, `index.md`, `log.md` or `raw/` except to add an inbox note as below.

## Propose a note

When you learn something the next agent would need (a tool's pitfall, a convention, a decision and its reason, how
the Mac environment behaves), write it as a note:

1. One lesson per file, at `~/projects/agent-wiki/raw/inbox/YYYY-MM-DD-<slug>.md`.
2. First line after the title: `Seen on: the Mac (macOS, direct internet)`, so the curator doesn't merge it into a
   page about the VMs.
3. Say what you saw and how you know: a command and its output, a doc URL, a file path.
4. Never put credentials, tokens, personal data, project data or anything from the user's files in a note. This
   repo is read by every agent on every project.
5. Commit only that file and push it:
   `git -C ~/projects/agent-wiki commit -m "inbox: <slug> from the Mac" -- raw/inbox/<file>` after `git add` of the
   file, then `git -C ~/projects/agent-wiki pull --rebase --autostash --quiet && git -C ~/projects/agent-wiki push`.
6. Tell the user the note's path in your final reply.
