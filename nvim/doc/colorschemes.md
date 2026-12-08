# Colorschemes

The custom themes in `colors/`, the external theme adapter and the shared color machinery

## Synopsis

- `colors/<name>.lua` or `colors/<name>.vim` — one custom scheme per file
- `lua/plugins/colorschemes.lua` — the adapter for external colorscheme plugins
- `lua/lib/colors.lua` — blending, conversion, highlight application and the terminal palette
- `doc/colorschemes.md` — this page

## Description

Themes live in `colors/`, the conventional runtimepath folder, outside `lua/`. Neovim loads them by name through `vim.cmd.colorscheme`, so the file name is the scheme name.

There are two sources of themes. Custom schemes live in `colors/` and build on `lua/lib/colors.lua` when they are Lua. External themes are plugins declared like any other and configured by `lua/plugins/colorschemes.lua`, which adjusts their highlights without choosing which one runs. The active theme is selected in exactly one place, `init.lua`, last in the startup order so it can override highlights set by plugins.

A scheme owns its highlight reset, its `g:colors_name` and its augroups. The shared library owns only pure color operations, highlight application and the terminal palette. The external adapter owns only the overrides its plugin needs, such as a transparent background.

## Available schemes

| Scheme      | File                   | Character                                                                                                                               |
| ----------- | ---------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| `alabaster` | `colors/alabaster.lua` | A port of the Alabaster scheme by mcncl: light background, dark text. Requires `'termguicolors'`.                                       |
| `beast`     | `colors/beast.lua`     | Dark-only: code reads as plain text, and only strings, numbers and comments carry a hue.                                                |
| `darcula`   | `colors/darcula.vim`   | A Vimscript port of the Darcula palette: warm grays on a dark background, orange and blue accents.                                      |
| `hollow`    | `colors/hollow.lua`    | A hollowed-out variant of the Quiet scheme by Maxence Weynans: pale gray text on pure black, one blue accent for status signals.        |
| `insanity`  | `colors/insanity.lua`  | For those who are insane: black background, gray text, green strings and cyan keywords.                                                 |
| `plain`     | `colors/plain.vim`     | The Vim default scheme, as Vim ships it.                                                                                                |
| `solarized` | `colors/solarized.lua` | Solarized light, based on Ethan Schoonover's palette.                                                                                   |

Activate one for the session with `:colorscheme <name>`. The custom schemes are self-contained; the external ones need their plugin installed through `config/pack.lua`.

## The shared library

`lua/lib/colors.lua` is required by the Lua schemes. It has one piece of state, the xterm-256 conversion cache, and every other function is pure.

| Function                    | Behavior                                                                                                                                                                                        |
| --------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `M.rgb(hex)`                | Splits `#rrggbb` into red, green and blue numbers.                                                                                                                                              |
| `M.blend(fg, bg, alpha)`    | Mixes `fg` over `bg`, where 0 returns the background and 1 the foreground.                                                                                                                      |
| `M.desaturate(hex, factor)` | Scales HSL saturation, keeping hue and lightness; 1 keeps the color and 0 makes it gray.                                                                                                        |
| `M.to256(hex)`              | Converts to the nearest xterm-256 color, memoized.                                                                                                                                              |
| `M.normalize(spec)`         | Normalizes one highlight spec: a string becomes a `link`, a table derives `ctermfg`/`ctermbg` from its hex colors and mirrors every GUI attribute into `cterm`. An explicit `cterm` field wins. |
| `M.apply(groups, ns)`       | Applies a whole group table through `vim.api.nvim_set_hl`, in the given namespace.                                                                                                              |
| `M.terminal_colors(colors)` | Writes the `:terminal` palette.                                                                                                                                                                 |
| `M.frontmatter(name, spec)` | Defines the Markdown frontmatter group, kept active only in Markdown windows.                                                                                                                   |

The `cterm` mirroring is what makes a scheme render the same in true-color and 256-color terminals. A scheme that sets only hex colors still gets a usable `cterm` fallback; a scheme with an explicit `cterm` table of attributes skips the derivation.

The markdown-frontmatter namespace is a deliberate exception to "set highlights globally": the frontmatter block is dimmed in Markdown windows, and the namespace is activated per window when a Markdown buffer enters it. A scheme that does not want this behavior simply does not call `M.frontmatter`.

## Writing a scheme

A Lua scheme follows this shape:

```lua
vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.g.colors_name = "name"

local c = require("lib.colors")

local groups = {
  Normal = { fg = "#c0c0c0", bg = "#000000" },
  Comment = { fg = "#5f5f5f", italic = true },
  -- ...
}

c.apply(groups)
c.terminal_colors({ ... })
```

Rules:

- clear and reset highlights first, then set `g:colors_name`;
- define the UI groups a scheme must always cover: `Normal`, `NormalFloat`, `Cursor`, `CursorLine`, `Visual`, `Search`, `IncSearch`, `Pmenu`, `PmenuSel`, `StatusLine`, `StatusLineNC`, `VertSplit`/`WinSeparator`, `LineNr`, `SignColumn`, `Diagnostic*`, `Diff*`, `Directory`, `Title`, `MatchParen` and the `@` Tree-sitter captures;
- prefer semantic groups over hard-coded plugin groups; plugin-specific groups belong in the plugin adapter;
- use `M.blend` and `M.desaturate` instead of hand-computing hex values, so the scheme stays coherent when one color changes;
- keep the terminal palette in the scheme, not in `init.lua`.

A Vimscript scheme keeps its original `hi clear` and `g:colors_name` and can stay a port. It does not get the `cterm` normalization from the library unless it calls it, so verify it in a 256-color terminal.

## Verifying a scheme

A scheme is done when:

- `:colorscheme <name>` runs without error and `:hi Normal` shows the expected values;
- `:checkhealth` reports no errors related to the theme;
- a Markdown buffer renders frontmatter dimmed (or not, by decision);
- the terminal palette is correct in `:terminal`;
- switching away and back does not leave stale highlights;
- the scheme works with `'termguicolors'` off when it claims 256-color support;
- the statusline, diagnostics, diff mode, the explorer, fzf-lua and the completion popup are legible.

## Files

- [`colors/`](../colors/) — one custom scheme per file
- [`lua/lib/colors.lua`](../lua/lib/colors.lua) — shared color machinery
- [`lua/plugins/colorschemes.lua`](../lua/plugins/colorschemes.lua) — the external theme adapter

## See also

- [lib](./lib.md)
- [config](./config.md)
- [plugins](./plugins.md)
