# AGENTS.md

Guidelines for AI coding agents working in this repository.

## Comments

Write as few comments as possible. Code and Nix module options should be
self-explanatory.

- Do **not** restate the user's request as a comment. Never write comments
  like `# Enable ssh per user request` or `# Add podman as asked`.
- Do **not** write a comment when the code already says what it does.
  If a comment would be deleted without losing information, it should not
  exist.
- Do not narrate your changes with comments such as `# new`, `# changed`,
  `# removed`, or section banners describing what was added.
- Acceptable comments are rare and limited to genuinely non-obvious
  context: a workaround for a known upstream bug (link the issue), a
  subtle Nix/option interaction, or a warning that the code cannot
  express.
- This applies to all languages in this repo, including `.nix`, shell
  scripts, and any other files.
- When modifying existing code, do not keep, update, or expand comments
  that merely restate the code; delete them if you touch those lines.

In short: default to zero comments. Add one only if the code alone cannot
explain why it exists.
