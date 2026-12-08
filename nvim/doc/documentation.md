# Documentation

The documentation standard of this Neovim config

## Synopsis

- `doc/documentation.md` — this page
- `doc/structure.md` — where each page belongs

## Description

Documentation in this config is an engineering artifact, not decoration. It exists so a future reader, usually the author six months later, can understand a file's purpose, its decisions and its external requirements without opening every other file.

Three principles govern it:

1. The code is the primary documentation. Comments explain why, not what; the what is the code itself. A header is a short index of the file, never a narration of it.
2. Every file is self-contained. A reader of a file should not need to open others to know what it does; cross-reference with `See:` instead of narrating elsewhere.
3. Detail lives where it is maintained. The code comments index, the `doc/` pages give the overview, and the official documentation of Neovim and each plugin carries reference detail. No layer repeats another.

The repository migrated from Vim help files to Markdown. The pages are now Markdown documents, and the standard below is the Markdown one; the old man-page rules about full-width prose and no formatting no longer apply.

## The layers

Documentation exists in three layers, from nearest to farthest:

Header comments
: Every file under `lua/` and `after/ftplugin/` opens with a short header: what it is, the exception that the code cannot show, its dependencies and its references. It indexes, it does not narrate.

`doc/` pages
: Overviews for a reader new to the config: what exists, where it lives, how the pieces relate. Never a substitute for the headers. Written in Markdown, with headings, tables, fenced code and relative links.

`README.md`
: The repo-level overview: structure, conventions, how to add things and requirements. One dense paragraph per topic, no fluff, with a pointer to the docs.

## File headers

Every file starts with a path comment and a short header block:

```lua
-- lua/modules/compile.lua

-- Native, Emacs-like `:Compile` that runs a build command
-- asynchronously and streams its output into a `*compilation*`
-- buffer. Failing output goes to the quickfix list.
--
-- State is kept per working directory and owned by this module.
--
-- The compilers come from the distribution.
--
-- $ sudo pacman -S gcc clang jdk21-openjdk python
--
-- See: lua/config/autocmds.lua
-- See: :help quickfix
```

The rules of the header:

- Line 1 is the file's own path: `-- lua/<path>.lua`, or `-- after/ftplugin/python.lua` for ftplugins.
- One blank line, then one or two lines saying what the file is and why it exists.
- One or two lines of exception follow, only when the code cannot show them: load order, state that another file reads, a caveat that would otherwise be lost.
- External dependencies take one short sentence for the whole block, a blank line, then the commands, one per line, consecutive, with no indentation and no label such as `Requires:`.
- References come last, one `See:` per line, in the order `doc/`, `lua/`, `:help`, `man:`, URL, with no blank lines between them. Keep only what a reader would not find alone.
- The header does not list API, explain settings, carry dates or versions, or keep a changelog. `doc/lib.md`, `doc/modules.md` and the official documentation already do that.
- Aim for twelve lines without dependencies and twelve plus the number of commands with them. A longer header is a signal that detail belongs in a doc page.

The header is at most an index. If a header needs a paragraph, the paragraph belongs in `doc/`.

## Lua annotations

Annotations are the API documentation of the config, and the part of the comments that is never trimmed. LuaLS reads them for hover, completion, signature help and diagnostics, so they are checked: a wrong annotation raises a warning, while a stale prose comment stays silent. Write them for the reader who calls a function without opening it.

The reference for every tag is the [LuaLS annotations wiki](https://luals.github.io/wiki/annotations/). This section fixes only the conventions of this config.

### Principles

1. The annotation states the contract, the body states the mechanism. Say what goes in, what comes out and what the caller must know. The how belongs in the code or in a comment that explains why.
2. Annotate the boundary. Functions, option tables, constants, enums and classes carry a full annotation. Local variables and expressions that LuaLS infers carry none.
3. Be precise before being brief. `integer` over `number`, `string[]` over `table`, `"menu"|"inline"` over `string`. A narrow type documents the value and lets LuaLS reject a wrong one.
4. Prose carries what types cannot: side effects, ordering, ownership, units, and restrictions on the calling context.
5. Annotations are part of the API. A behavior change that changes a signature or a return value changes its annotation in the same commit.

### Block layout

The block sits directly above the definition, with no blank line between them. It has this order:

1. The summary.
2. An optional paragraph, after a bare `---` line, for a contract the types cannot express.
3. `---@deprecated`, when it applies.
4. `---@generic`.
5. `---@param`, one per meaningful parameter, in signature order.
6. `---@return`, one per returned value, in order.
7. `---@overload`, only when a union of parameters cannot express the call shapes.
8. `---@see`, only for a Lua symbol.

The summary follows these rules:

- It starts right after the dashes with no space: `---Summary`. This matches the existing code and keeps it distinct from a `-- ` comment.
- It is one line, at most two, with no final period.
- It uses the imperative for functions that act (`Open the menu`) and `Whether ...` for predicates.
- It does not repeat the function name or the types. `---Get the buffer` over `function get_buffer` adds nothing.

Descriptions of `@param`, `@return` and `@field` are noun phrases or short fragments that start with a capital letter and take no final period. State what the value means, never what its type already says.

```lua
---Collect the distinct words of a buffer, in order of first appearance
---@param buf integer Buffer number, `0` for the current one
---@param opts? lib.words.Opts
---@return string[] words
function M.collect(buf, opts) end
```

The module above is illustrative, not part of the config.

Every function gets a summary, including local ones. An inline callback passed straight to an API (`callback = function() ... end`) needs none; when it grows past a few lines, extract it into a named, documented function.

### What each tag is for

- `---@param name type`: a parameter. A trailing `?` on the name marks it optional, and `|nil` on the type marks a value that may be passed as nil. Underscore parameters are not annotated.
- `---@return type name`: a returned value, with a name when it helps the reader. A function without a return takes no `---@return`.
- `---@type`: a constant or variable whose type LuaLS cannot infer, such as an empty table that will be filled.
- `---@class` and `---@field`: the shape of a table. Fields use a noun phrase.
- `---@alias`: a name for a union of literals or for a function type used in several places.
- `---@enum`: a constant table whose values form a closed set.
- `---@generic`: a function whose result type follows its input type.
- `---@cast`: a narrowing that LuaLS cannot prove, used sparingly.
- `---@deprecated`: a symbol kept for compatibility, with the replacement in the text.

### Types

Prefer the most specific type that is true:

```lua
---@type table<string, boolean>   -- a set
---@type string[]                 -- a list
---@type [integer, integer]       -- a tuple, such as (row, col)
---@type fun(buf: integer): boolean
---@type "menu"|"inline"          -- a closed set of strings
---@type integer|nil              -- may be absent
```

Rules:

- `?` and `|nil` mean different things. `x?` on a parameter or field says it may be omitted. `|nil` on a type or return says the value may be nil when present.
- Name the parameters of a function type, `fun(buf: integer): boolean`, so hover shows what each one means.
- Use `table` only for a table with no known shape, and `any` only when the value is genuinely open. Neither is a default.
- Reuse the types that Neovim and the plugins ship (`vim.lsp.Client`, `vim.diagnostic.Opts`) instead of redeclaring them.
- Generics name their parameter after its role: `---@generic T`, `---@param list T[]`, `---@return T`.

### Classes, options and enums

Describe the options of a function with an exact class, so a misspelled key is a diagnostic:

```lua
---@class (exact) lib.words.Opts
---@field case? lib.words.Case Case applied to every word, `"keep"` by default
---@field min_len? integer Shortest word kept
---@field exclude? table<string, boolean> Words to drop, as a set

---@alias lib.words.Case "lower"|"upper"|"keep"
```

Use `---@alias` of literals for a closed set that is only passed in. Use `---@enum` when the code also reads the values from a constant table:

```lua
---@enum lib.words.Case
local Case = { lower = "lower", upper = "upper", keep = "keep" }
```

A module table needs `---@class` only when it is passed around as a value or its fields are assigned dynamically. A plain `local M = {}` with `function M.name` definitions is inferred.

### Names

Class and alias names are global across the workspace, so a bare `Opts` or `Direction` collides with the next file that uses it. Name every type after its module path, then the type: `lib.words.Opts`, `plugins.completions.Direction`. Types declared for a plugin that ships none take the plugin's name, such as `luasnip.Snippet`.

### Contracts types cannot express

Some rules are about the calling context, not the value. State them in the second line of the summary or in a paragraph under it. An expr mapping callback is the typical case in this config:

```lua
---Build a callback that moves the snippet choice or the completion selection
---It runs under `textlock`, so the choice change is scheduled
---@param dir 1|-1 Forward or backward
---@return fun(): string keys Keys fed by the expr mapping
local function select_item(dir) end
```

The same applies to ordering (`must run after setup`), ownership (`the caller closes the buffer`) and units (`milliseconds`).

### Suppressions and casts

Fix the code or the annotation before silencing LuaLS. A suppression names the diagnostic and gives a one-line reason:

```lua
---@diagnostic disable-next-line: need-check-nil -- the client exists after LspAttach
```

`---@cast` is acceptable where the surrounding code guarantees what LuaLS cannot see, and the reason goes in the line above. A file-wide `---@diagnostic disable` is not acceptable.

A type outside the workspace is declared as a minimal `---@class` in the file, or written as `table` or `any`. Never leave a type that LuaLS reports as undefined.

### Checking

Hover on a symbol shows what a caller will see; read it after writing the block. Before committing a change that touches annotations, run the checker over the config and resolve every warning it reports:

```sh
lua-language-server --check . --checklevel=Warning
```

The LuaLS settings live in `lua/language/servers/lua_ls.lua`.

### Mistakes to avoid

- `number` where the value is an integer, and `table` where the shape is known.
- A description that restates the name: `---@param buf integer The buffer`.
- Documenting the mechanism in the annotation instead of the contract.
- An annotation that disagrees with the body after a refactor.
- A `---@return` on a function that returns nothing, or a missing one on a function that does.
- A bare, unprefixed class or alias name.
- A suppression without a reason.

## Cross-references

In code, a pointer to related material is a `See:` line, grouped at the bottom of the header or after the paragraph that needs it:

```lua
-- See: lua/config/pack.lua     a file, from the repo root
-- See: :help lsp               a help tag
-- See: man:rg                  a man page
-- See: https://github.com/...  an external source
```

Conventions:

- File paths are relative to the repo root and written in full (`lua/lib/buffers.lua`), never as bare file names.
- The line keeps its colon, `See:`, in the header and in the body.
- References are symmetric when it makes sense: if A's header says "See: B", B's header usually says "See: A". A reader should be able to traverse the whole feature from any of its files.
- Inline `See:` comments in the body mark the spot where a dependency matters, for example above a `sessionoptions` line that must match `modules/sessions.lua`.
- Trivial, adjacent references are omitted. Not everything is linked, only what a reader would otherwise miss.
- In doc pages, cross-references are relative Markdown links (`[modules](./modules.md)`), and file paths in prose are backticked (`lua/lib/exports.lua`).

## Markdown page format

Every page is one Markdown file named after its subject, with a first-level heading, a short synopsis and the sections below. The standard shape:

```markdown
# Subject

One sentence saying what the page is about.

## Synopsis

- `file/or/folder` — what it owns
- `doc/page.md` — this page

## Description

What the subject is and why it exists. The mental model goes here.

## ... topic sections

...
```

Rules for the pages:

- One first-level heading per page. The title is the page subject, not the folder name.
- `## Synopsis` lists the files a reader needs and the page itself.
- `## Description` gives the mental model. Topic sections follow in reading order.
- `## Files` closes the page with links to the files that implement the subject, using paths relative to the page (`../lua/...`).
- `## See also` closes with relative links to related pages, then any `:help` tags.
- Fenced code blocks for shell, Lua, YAML and directory trees. Use `console` or `sh` for commands, and include the `$` prompt only where it helps.
- Tables are allowed for commands, options and inventories. Keep them narrow enough to read in a split window.
- Inline code for identifiers, options, commands and paths.
- Relative links for pages and repository files. Do not use absolute URLs to this repository.
- No HTML, no raw CSS, no badge walls, no generated tables of contents.
- No dates or version numbers in the page body unless they are part of the behavior. The git history carries the timeline.
- No keymaps in the pages. They change too often; a stale keymap list is worse than none. Describe the feature, its commands or its files, and point to the keymap module when the reader needs the keys.
- Commands are documented with their arguments, even when a keymap also triggers them, because commands are stable and keys are not.

## Writing style

- Language is English, present tense, direct. Functions and commands use the imperative.
- State behavior, then the reason. "The LSP stack stops clients" is better than "clients are stopped".
- Prefer short paragraphs over inventories. A list is for things that are actually a set, not for sentences that lost their punctuation.
- No em dash. Use a comma, a period or a colon.
- No marketing adjectives and no filler such as "simply", "basically" or "note that".
- Do not claim behavior that is commented out, planned or true only on another branch. The page describes what the code does now.
- When behavior is a deliberate limitation, say so and name the consequence, for example "the search count caps at `>999`".
- Quote option and command names in backticks: `'sessionoptions'`, `:Pandoc`, `M.build`.
- Name the scope when it matters: buffer-local, window-local, global, tabpage-local.

## Keymaps

Keymaps are the deliberate exception to "document everything":

- they are never listed in `doc/` or in the README;
- a code comment describes behavior, not the keys that trigger it;
- the `desc` field of each mapping and the keymap files are the documentation, and they surface in `:map` and the completion of the leader menu;
- a keymap that only makes sense inside one plugin lives in that plugin's adapter; all others live in the matching theme file under `lua/config/keymaps/`;
- when a feature page needs a trigger documented, document the user command instead.

## Keeping docs current

Documentation is part of the change:

- a behavior change updates the header of the file that owns it and the matching `doc/` page in the same commit;
- moving a feature between layers moves its `See:` web with it; dead references are bugs;
- adding a new module kind, a new convention or a new page updates this page and the inventory in [structure](./structure.md);
- changing a threshold, a command signature or a naming rule means grepping the docs for the old value, not just editing the code;
- the README changes only for structural or requirement changes, not for every small edit;
- `nvim-pack-lock.json` is generated; do not document its contents as if they were decisions.

A useful check before committing a doc change:

```sh
rg -n "TODO|TBD|FIXME" doc README.md
rg -n "\]\(\./|See: " doc/*.md README.md
```

The first finds placeholders left behind. The second finds relative links and `See:` references; open each one and confirm the target exists.

Review checklist for a doc-affecting patch:

1. Does the file header still index what the file does?
2. Are the exceptions the code cannot show still stated?
3. Are new external tools documented with their install command in the header?
4. Are new functions, tables and classes annotated for LuaLS, with precise types, prefixed names and a summary in the imperative?
5. Does the annotation still match the body after the change, and does `lua-language-server --check` report nothing new?
6. Are `See:` references added, and none left dangling?
7. Does the header stay an index, with no list, changelog or narration?
8. Do the `doc/` pages contradict the code anywhere?
9. Is the affected page in the synopsis and the "Files" list of its neighbors?
10. Are commands documented with their arguments?
11. Are keymaps still absent from the pages?

## Files

- [`README.md`](../README.md) — the repo overview
- [`doc/structure.md`](./structure.md) — the page inventory and the folder contract
- [`doc/development.md`](./development.md) — how to change the config and its docs
- [`doc/snippets.md`](./snippets.md) — the snippet and header standard
- [`lua/snippets/headers.lua`](../lua/snippets/headers.lua) — the header machinery the snippets build on
- [`lua/language/servers/lua_ls.lua`](../lua/language/servers/lua_ls.lua) — the LuaLS settings that the annotations are checked against

## See also

- [structure](./structure.md)
- [development](./development.md)
- [snippets](./snippets.md)
- [LuaLS annotations](https://luals.github.io/wiki/annotations/)
