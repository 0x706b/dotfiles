# Runtime theme switching

This document describes the proposed implementation. Implementation did not start.
The command examples describe the planned interface, not an existing command.

## 1. Goal and acceptance criteria

Provide one command that selects a theme without a Nix rebuild:

```sh
dotfiles-theme set kanagawa-dragon
```

To include Windows applications from WSL, supply the Windows user directory:

```sh
dotfiles-theme set kanagawa-dragon \
  --windows-user-dir /mnt/c/Users/0x706b
```

Success means:

- Newly launched, configured applications use the selected theme.
- The selection survives restarts and Nix rebuilds.
- Switching does not change unrelated configuration.
- The command updates available applications and reports each result.
- Unsupported names fail before any writes.
- Ordinary switching needs no network access or administrator privileges.

## 2. Scope

Support these 12 selections:

| Family | Command names |
| --- | --- |
| Cendre | `cendre`, `cendre-soft` |
| Vague | `vague` |
| Kanagawa | `kanagawa-wave`, `kanagawa-dragon`, `kanagawa-lotus` |
| Catppuccin | `catppuccin-latte`, `catppuccin-frappe`, `catppuccin-macchiato`, `catppuccin-mocha` |
| Mellifluous | `mellifluous-dark`, `mellifluous-light` |

Cover applications according to their existing configuration:

| Environment | Applications |
| --- | --- |
| Native NixOS | Neovim, Kitty, WezTerm, VS Code, Zellij |
| macOS | Neovim, Kitty, WezTerm, Zellij |
| WSL | Neovim and Zellij inside WSL, plus Windows VS Code, WezTerm, and Herdr App |

Do not add native VS Code to macOS merely to support this command.
Herdr App means the application at <https://herdr.dev/>, not Herdr TUI.
Only its main layout follows the shared selection.

Exclude live-update guarantees, automatic light/dark switching, tmux, desktop styling,
and Herdr layouts other than main.

## 3. Current behavior

Theme selection currently lives in separate files:

- `home/modules/neovim/nvim/lua/plugins.lua` enables Cendre and disables other theme plugins.
- Neovim's `config.colorscheme.current_color` also supplies colors to the status line.
- `home/modules/kitty/kitty-config/kitty.conf` includes a fixed palette.
- `home/modules/wezterm/wezterm.lua` assigns a fixed `config.color_scheme`.
- `home/modules/vscode/settings.json` declares `workbench.colorTheme`.
- `home/modules/zellij/default.nix` declares a fixed theme and several palettes.

Some application configurations link directly to this repository. Home Manager
generates others. The command must support both forms. It must not modify files
in the Nix store.

The inspected Windows configurations are:

| Application | Path relative to the Windows user directory |
| --- | --- |
| WezTerm | `.config/wezterm/wezterm.lua` |
| VS Code | `AppData/Roaming/Code/User/settings.json` |
| Herdr App | `.config/herdr-app/` |

Windows WezTerm has an independent Lua configuration that selects `cendre-soft`.
Windows VS Code selects `Kanagawa Dragon` at the time of inspection.
The user manages these configurations outside this repository.

Herdr stores custom palettes under `.config/herdr-app/themes/`. Its main layout
follows user theme configuration. The Terminals and Win98 layouts define their own
themes. Terminals also defines explicit color overrides.

## 4. Proposed approach

Use one theme registry. The registry lists supported themes and their names in each
application. Connect each application to the registry. Do not add a background service.

A palette is a set of colors. The registry records the base palette and variant
for each theme. Reuse existing palettes and editor themes. Add missing variants.
Record the source and license for each added variant.

Terminal applications can share base colors. Editors retain their own syntax
highlighting, which assigns colors to parts of source code. Do not reduce editor
themes to 16 terminal colors.

Save the requested selection in a directory for persistent user data. Store generated
palette files in a separate directory for theme configuration. For Windows
applications, place these files beneath the supplied Windows user directory.
Do not embed WSL paths in files that Windows applications read.

### Application integrations

| Application | Integration |
| --- | --- |
| Neovim | Read the saved selection during startup. Enable the requested theme plugins. Load the selected theme before the status line. Extend existing theme modules for variants. |
| Kitty | Replace the fixed theme include with an include of the generated current palette. |
| WezTerm | Add code that loads generated colors before `return config`. Preserve the remaining configuration. |
| Zellij | Select a fixed name such as `dotfiles-current`. Update the palette file for that name instead of rewriting the main Zellij configuration. |
| VS Code | Change only `workbench.colorTheme`. Install the required theme extensions during setup. |
| Herdr App | Give palette files a distinct prefix to prevent name conflicts. Install these files. Set the global theme for the main layout. Leave layout files untouched. |

For native VS Code, use the existing Home Manager
`programs.vscode.profiles.default.mutableUserSettings` option. Remove the
declarative color-theme selection so a rebuild does not reset it.

A parser reads structured text. For external JSON configuration, use an existing
parser that supports comments. Use it to edit only the required fields.
Preserve comments. Do not write a custom parser.

### Explicit Windows setup

Run this separate setup command before switching Windows applications:

```sh
dotfiles-theme setup \
  --windows-user-dir /mnt/c/Users/0x706b
```

Implement these setup steps:

1. Find the supported application configurations beneath the supplied Windows user directory.
2. Back up external files before you change them.
3. Add the code that loads the generated WezTerm colors.
4. Install the required theme files and extensions.
5. Report missing applications and conflicting configuration.

Setup must be safe to repeat. It must not add duplicate code to load colors.
If the user changes that code, setup must report a conflict instead of overwriting it.
Setup will preserve existing selections until the first explicit `set`.

If a command targets Windows, require the Windows user directory as an argument.
Do not silently reuse a previous directory. The inspected path is an example,
not a hard-coded default.

## 5. Failure behavior and recovery

Save the requested theme. Then attempt each configured application independently.
Report each application as updated, skipped, or failed. Skip missing applications.
Treat invalid configuration and failed writes as failures.

An exit status is a number that reports command success or failure.
If an application fails, return a nonzero exit status.
If the command cannot update any application, return a nonzero exit status.

Atomic replacement replaces a file in one filesystem operation. Write each changed
file to a temporary file first. Then replace the destination file atomically.
Before replacement, make sure that the external file still matches the version that the command read.
If the file changed, preserve the newer file instead of overwriting it.

A partial switch updates some applications but leaves others unchanged. It can leave
applications on different themes. Run the same command again to retry the selection.
Restore setup backups to undo changes to external configuration.

## 6. Affected files

Add a focused module under `home/modules/theme/` for the registry, command,
palette generation, and tests. This is a new path.

Update these existing files or modules:

- `home/default.nix`: Import the theme module.
- `home/modules/neovim/nvim/lua/plugins.lua`: Enable supported themes. Select the startup theme in one place.
- `home/modules/neovim/nvim/lua/config/colorscheme/`: Support the requested variants and matching status-line colors in the existing modules.
- `home/modules/kitty/default.nix` and `home/modules/kitty/kitty-config/kitty.conf`: Connect the current palette.
- `home/modules/wezterm/default.nix` and `home/modules/wezterm/wezterm.lua`: Connect the current palette.
- `home/modules/zellij/default.nix`: Use the fixed runtime theme name.
- `home/modules/vscode/default.nix` and `home/modules/vscode/settings.json`: Allow runtime selection. Provide theme files and extensions.
- `README.md`: Document setup, switching, supported themes, and recovery.

Preserve the existing local changes in `home/default.nix` and
`configuration/nixos-wsl/default.nix`. Do not change `flake.lock` or state versions.
Do not move unrelated configuration into the new module.

## 7. Implementation and test plan

1. Add the registry.
2. Complete the files for all 12 themes.
3. Add the command.
4. Add tests that use temporary user directories.
5. Connect native applications.
6. Add Windows setup with sample configurations for tests.
7. Document usage and recovery.
8. Use `nixfmt --check` or `nix-instantiate --parse` to make sure that changed Nix files have valid formatting or syntax.
9. Where feasible, evaluate the affected host configurations.
10. If the user gives separate permission, run setup on real hosts.
11. With that permission, test the applications on those hosts.

Automated tests must cover:

- The theme name for each application and the required palette fields.
- Repeated setup without duplicate code or lost configuration.
- Preservation of unrelated configuration and JSON comments.
- Invalid names without writes.
- Missing applications and partial failures.
- Preservation of external files that change during a command.
- Selection persistence after a Nix rebuild regenerates application configuration.

For each theme, launch each application and make sure that it uses the selected theme.
Include the Neovim status line in these tests. Make sure that the Herdr main layout
changes. Make sure that Terminals and Win98 remain unchanged.

## 8. Risks, dependencies, and implementation constraints

The repository lacks files for some requested variants. Add these files during
implementation. Do not assume that every application already supports every variant.

Theme sources and required VS Code extensions must be available before ordinary
switching. Runtime switching must not download missing files or extensions.

External configuration can change independently of this repository. Setup must
recognize the code that it installs. It must report conflicts instead of guessing.
Existing color overrides in each application can affect the displayed result.
The command must not silently remove unrelated overrides to force a match.

Partial switches are intentional. Running applications do not need to update
immediately. No application tests or host evaluations ran during this design session.
Implementation and host-changing commands require separate permission.

## References

- [Herdr App configuration guidance](https://github.com/herdrdev/herdr-app/blob/master/defaults/AGENTS.md).
  The installed `.config/herdr-app/AGENTS.md` also documents the inspected version.
- [Herdr App palette example](https://github.com/herdrdev/herdr-app/blob/master/defaults/themes/atom-one-dark.json).
- [Home Manager VS Code module at the inspected pinned revision](https://github.com/nix-community/home-manager/tree/54f903fdaaf5d5720ed36706fe75332af69eb793/modules/programs/vscode).
