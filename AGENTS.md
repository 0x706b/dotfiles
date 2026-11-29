# Repository guidance

- Preserve local changes. Keep edits focused and follow existing module and formatting conventions.
- Put system settings under `configuration/`, user settings under `home/`, and reuse existing modules where practical. Respect NixOS, WSL, and Darwin differences.
- Keep Nix changes declarative and reproducible; do not update `flake.lock` or change state versions unless requested.
- Do not commit secrets, machine credentials, or generated build results.
- Validate changed Nix files with `nixfmt --check` or `nix-instantiate --parse`; evaluate or build the affected host when feasible. Report checks not run and failures.
- Do not run a system switch, garbage collection, or other host-changing commands without permission.
