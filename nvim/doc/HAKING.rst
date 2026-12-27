====================
Hacking on my Neovim
====================

The config serves me, not the other way around. This file holds only rules
that stay true when plugins, themes, servers or snippets change. What is
installed or enabled lives in the code, never here.


1. Principles
=============

- Prefer what Neovim ships. Add a dependency only if it earns its startup cost.
- Use a plugin for peripheral or industrial work (parsers, finders, formatters,
  servers). Write a module for what shapes my workflow.
- Adding or removing a feature is local: one file, plus at most one entry
  elsewhere.


2. Where things go
==================

::

    init.lua          load order only
    lua/config/       startup behavior: options, autocmds, commands, keymaps
    lua/plugins/      one adapter per third-party plugin suite
    lua/modules/      my own features
    lua/lib/          shared helpers and state
    lua/language/     LSP and linting
    lua/snippets/     one file per filetype
    after/            filetype options and query overrides
    colors/           colorschemes, one per file
    pandoc/           export settings, profiles and filters

Layers only require downwards::

    init.lua > config > plugins > modules > lib

- Registers a command, autocmd or keymap: module. Otherwise: lib. The lazy
  loader (lib/lazy.lua) is the one exception.
- Two features need the same logic or state: move it into lib/.
- A module owns its state. Others go through its API.
- If a change needs to break a layer, restructure. A new flag is not a fix.


3. Adding and removing
======================

Eager plugin
    declare in config/pack.lua (build steps go in PackChanged),
    add the adapter in plugins/, list it in plugins/init.lua.

Lazy plugin
    one adapter that declares itself through lib.lazy. A global
    needed for filetype detection goes at the adapter's top level.

Module
    one file in modules/, with setup() if it registers anything,
    called from init.lua or from whatever owns the context.

LSP server
    one file in language/servers/ (config, optional on_attach) and
    its name in the modules list of language/init.lua. A server
    started by its own client goes in install_only.

Formatter
    plugins/formatting.lua. Keep after/ftplugin indentation in
    agreement with it.

Linter
    language/lint.lua.

Snippet
    lua/snippets/<ft>.lua. A new filetype is also registered in
    plugins/completions.lua.

Colorscheme
    colors/<name>. The default is chosen in init.lua.

Keymap
    the matching file in config/keymaps/, or the plugin adapter if
    it only makes sense with that plugin. Always set desc.

To remove, go backwards: call site, file, plugin declaration, keymaps, and any
"See:" line pointing to it. Grep for the name.


4. Decisions to keep
====================

- Only conform formats. Keep server formatters off.
- Diagnostics start disabled on purpose.
- Autoformat state lives only in lib/autoformat.lua.
- Export paths live only in lib/exports.lua; personal folders only in
  lib/paths.lua.
- 'sessionoptions' in config/options.lua must match modules/sessions.lua.
- Never overwrite an existing note.
- nvim-pack-lock.json is generated. Update with :PackUpdate, never by hand.


5. When something breaks
========================

Check, in this order, before editing code:

1. Missing executable:  :checkhealth config
2. Startup errors:      :messages
3. Plugin not loaded:   :scriptnames, and :autocmd LazyPack for lazy ones
4. LSP:                 :checkhealth lsp, :Mason, and whether diagnostics
                        are simply off
5. Unexpected option:   :verbose set <option>?

Slow startup: nvim --startuptime /tmp/start.log


6. Before committing
====================

From the config root::

    nvim --headless --cmd 'set rtp+=.' -u init.lua -c 'qa'
    stylua --check lua after

Read the output of the first command; errors may not change the exit status.
Test session and notes changes with a throwaway directory or vault.


7. Comments and docs
====================

- Code is the documentation. Comments explain why, not what. In English.
- Header of a Lua file: its path, one or two lines on its purpose, any caveat
  the code cannot show, install commands for external tools, then "See:" lines.
  No API lists, dates, versions or changelog.
- Annotate functions and shared types for LuaLS with precise types. Fix the
  cause before suppressing a warning.
- Documentation snippets (doc*) name a concept, so the same trigger means the
  same thing across languages, rendered in each language's official style.
- This file changes only when a rule or the structure changes. No inventories
  of plugins, themes, servers, formatters, snippets, commands or keymaps.
