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

## Flake input documentation

When editing configuration for a flake input, do not guess option names,
defaults, or module usage from memory. Look up the official documentation for
the input you are touching. If a web search tool (e.g. Kagi search/fetch) is
available, use it to fetch the current docs, option references, and examples —
documentation for these projects changes frequently and local knowledge may
be stale. If no search tool is available, `nix eval` on the flake or reading
the module sources under the input's GitHub repo are acceptable fallbacks.

| Input | What it is | Official docs |
| --- | --- | --- |
| `nixpkgs` / `nixpkgs-unstable` | Package set and NixOS modules | NixOS manual: <https://nixos.org/manual/nixos/stable/> · Nixpkgs manual: <https://nixos.org/manual/nixpkgs/stable/> · Option search: <https://search.nixos.org/options> |
| `home-manager` | Declarative user home configuration | <https://nix-community.github.io/home-manager/> (option appendix in the manual) |
| `disko` | Declarative disk partitioning | <https://github.com/nix-community/disko/tree/master/docs> (start at `INDEX.md`; quickstart, how-to, reference) |
| `impermanence` | Persistent state on ephemeral root | <https://github.com/nix-community/impermanence> (the README is the doc; NixOS and Home Manager modules) |
| `nixos-hardware` | Hardware-specific NixOS modules | <https://github.com/NixOS/nixos-hardware> (README table of models; `flake.nix` lists all `nixosModules`) |
| `microvm-nix` | NixOS MicroVMs | <https://microvm-nix.github.io/microvm.nix/> |
| `nvf` | Neovim configuration framework | <https://nvf.notashelf.dev> (manual with full option reference) |
| `plasma-manager` | KDE Plasma configuration via Home Manager | <https://nix-community.github.io/plasma-manager/> (options: <https://nix-community.github.io/plasma-manager/options.html>) |
| `pi` | This coding agent's harness | <https://github.com/earendil-works/pi> (README and `docs/`) |
