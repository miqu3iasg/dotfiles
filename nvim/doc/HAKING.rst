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

    init.lua          composition root: load order only
    lua/config/       startup behavior: options, autocmds, keymaps, health
    lua/plugins/      adapters for plugins that need custom behavior
    lua/modules/      my own features
    lua/lib/          shared helpers, state and plugin-loading infrastructure
    lua/language/     LSP stack: shared setup and one module per server
    lua/snippets/     one file per filetype
    after/            filetype entry points and query overrides
    colors/           colorschemes, one per file
    pandoc/           export settings, profiles and filters

Dependency rules:

- ``lib/`` never requires ``config/``, ``plugins/``, ``modules/`` or
  ``language/``.
- ``modules/`` may require ``lib/`` only.
- ``language/`` may require ``lib/`` and its own ``servers/`` modules.
- ``plugins/`` may require ``lib/`` and their third-party packages; they do not
  require ``modules/``, ``language/`` or other adapters.
- ``config/`` may require ``lib/``; startup callbacks may lazily require plugin
  adapters or modules to coordinate startup.
- ``after/`` consumes established module, language, lib and plugin APIs. It is
  not a composition root.
- Do not introduce upward or circular dependencies. If a change needs one,
  restructure.

- A feature's state and commands live in ``modules/``. Shared logic without a
  feature home lives in ``lib/``. Two features need the same logic or state:
  move it into ``lib/``.
- Git-specific helpers live in ``lib/git.lua``; Fugitive and diffs.nvim commands
  and Git keymaps live in ``plugins/git.lua``. Generic search lives in
  ``lib/search.lua`` and never depends on Git.
- Real-file buffer classification lives in ``lib/buffers.lua``; checks with a
  different meaning stay local.
- ``lib/lazy.lua`` is the shared filetype-based lazy loader; lazy plugins
  register through it and there is no second lazy-loading system.


3. Adding and removing
======================

Eager plugin
    declare in ``config/pack.lua`` (build steps go in ``PackChanged``), add an
    adapter in ``plugins/`` only if custom behavior is needed, and list it in
    ``plugins/init.lua``. Default-behavior plugins and colorschemes need no
    adapter. ``diffs.nvim`` is the exception: its declaration and configuration
    live in ``plugins/git.lua`` because ``vim.g.diffs`` must be set immediately
    before ``vim.pack.add``.

Lazy plugin
    one adapter registers it through ``lib/lazy.lua``. ``configure`` runs before
    ``packadd``, and any global needed before loading is set there.

Module
    one file in ``modules/``, with ``setup()`` if it registers anything,
    called from ``init.lua`` or from whatever owns the context.

LSP server
    one file in ``language/servers/`` (config, optional ``on_attach``) and its
    name in the modules list of ``language/init.lua``. A server started by its
    own client, such as jdtls, lives in ``servers/`` but is started from its
    ftplugin and included in the managed toggle list.

Formatter
    ``plugins/formatting.lua``. ``lua/config/health.lua`` mirrors the configured
    executables; ``:ConformInfo`` shows the live formatter view.

Snippet
    ``lua/snippets/<ft>.lua``. LuaSnip loads the directory, so a new filetype
    needs no registration.

Colorscheme
    ``colors/<name>``. The default is chosen in ``init.lua``.

Keymap
    the matching file in ``config/keymaps/``, or the plugin adapter if it only
    makes sense with that plugin. Always set ``desc``.

To remove, go backwards: call site, file, plugin declaration, keymaps, and any
"See:" line pointing to it. Grep for the name.


4. Decisions to keep
====================

- Save formatting uses conform only. Manual ``<leader>k`` falls back to an LSP
  server when no conform formatter applies.
- Diagnostics start disabled on purpose.
- Export paths live only in ``lib/exports.lua``; personal folders only in
  ``lib/paths.lua``.
- Search configuration and exclusions live only in ``lib/search.lua``; its
  ``wildignore`` patterns and ripgrep globs intentionally differ.
- ``'sessionoptions'`` lives in ``config/options.lua``. ``modules/sessions.lua``
  owns session save/load commands, setup and the ``VimLeavePre`` hook, active
  only inside tmux; startup coordination stays in ``config/autocmds.lua``.
- Oil marks explorer buffers with ``vim.b[buf].explorer``; sessions rely on that
  flag, not on the Oil filetype.
- ``nvim-pack-lock.json`` is generated. Update with ``:PackUpdate``, never by
  hand.


5. When something breaks
========================

Check, in this order, before editing code:

1. Missing executable:  ``:checkhealth config``
2. Startup errors:      ``:messages``
3. Plugin not loaded:   ``:scriptnames``, and ``:autocmd LazyPack`` for lazy ones
4. LSP:                 ``:checkhealth lsp``, ``:Mason``, and whether diagnostics
                        are simply off
5. Formatting:          ``:ConformInfo``
6. Unexpected option:   ``:verbose set <option>?``

Slow startup: ``nvim --startuptime /tmp/start.log``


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
