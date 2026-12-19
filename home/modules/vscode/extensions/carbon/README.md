# Carbon Themes for VS Code

Four unofficial themes based on the [Carbon Design System](https://www.carbondesignsystem.com/):

| Theme | Editor background | Appearance |
| --- | --- | --- |
| Carbon White | `#ffffff` | Light |
| Carbon Gray 10 | `#f4f4f4` | Light |
| Carbon Gray 90 | `#262626` | Dark |
| Carbon Gray 100 | `#161616` | Dark |

The themes cover the editor, sidebar, tabs, menus, inputs, panels, terminal,
notifications, diagnostics, and source-control changes. Syntax colors support
TextMate rules and semantic highlighting, which uses language-server information.

The surrounding interface uses Carbon's background, layer, text, border, focus,
link, button, and status tokens. Syntax and terminal colors use the IBM palette,
with darker shades for light themes and lighter shades for dark themes.
These syntax mappings are adaptations, not official Carbon editor themes.
Light themes use Carbon Yellow 60 for warning indicators so that outline icons
and squiggles remain visible. The themes do not change fonts, icons, or editor behavior.

## Use and validation

The desktop VS Code Home Manager module includes this extension through its
existing `localTheme` helper. Apply your normal desktop configuration to install it.
Then run `Preferences: Color Theme` in VS Code and choose a Carbon theme.
Installation does not change the selected theme. The WSL configuration imports
`vscode-server`, not this desktop module, so it does not install these themes.

From the repository root, run the tests with:

```sh
python home/modules/vscode/extensions/carbon/test_themes.py
nixfmt --check home/modules/vscode/default.nix
```

The tests cover JSON structure, theme registration, palette consistency, terminal
colors, a 4.5:1 contrast ratio for syntax and primary interface text, and a 3:1
contrast ratio for diagnostic indicators. They do not replace visual tests in VS Code.

## Sources and license

The color values are snapshots from `@carbon/themes` 11.87.0 and
`@carbon/colors` 11.63.0. The extension has no runtime dependencies.

- [Carbon color tokens](https://www.carbondesignsystem.com/guidelines/color/tokens/)
- [Carbon themes and layers](https://www.carbondesignsystem.com/guidelines/color/overview/)
- [Carbon source](https://github.com/carbon-design-system/carbon)

The Carbon-derived values and this adaptation use the Apache License 2.0.
See `LICENSE` and `NOTICE`. This extension is not affiliated with or endorsed by IBM.
