-- lua/config/options.lua

-- Global editor options, set once at startup.
--
-- `grepprg` relies on ripgrep, and the session options must match what
-- lua/modules/sessions.lua saves and restores.
--
-- See: lua/modules/sessions.lua
-- See: :help option-summary

-- `--smart-case` mirrors the search case rule below; `lib/substitute.lua`
-- passes `--case-sensitive` explicitly.
if vim.fn.executable("rg") == 1 then
	vim.opt.grepprg = "rg --vimgrep --smart-case --hidden --glob '!.git'"
end

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Neovim mutes every bell by default. Only the events below ring.
vim.opt.belloff = "all"
vim.opt.belloff:remove({ "error", "register", "spell" })

vim.opt.showtabline = 0
vim.opt.switchbuf = "uselast" -- Jumps to the window that last showed the buffer.
vim.opt.showcmd = false
vim.opt.showcmdloc = "statusline" -- enables %S
vim.opt.statusline = "%<%f%( %m%)%h%w%r%=%{get(t:,'zoomed',0)?'[Z]  ':''}%S  %-14.(%l,%c%V%) %P"
vim.opt.mouse = ""
vim.opt.wrap = false
vim.opt.listchars = { tab = "¬·", trail = "•", nbsp = "·", space = "·" }
vim.opt.diffopt:remove("linematch:40")
vim.opt.diffopt:append({ "algorithm:histogram", "linematch:60", "hiddenoff", "foldcolumn:0" })

vim.opt.ignorecase = true
vim.opt.smartcase = true -- Case-sensitive only when the pattern has uppercase.
vim.opt.inccommand = "nosplit"
vim.opt.wildignorecase = true
vim.opt.wildignore:append({ "*/.git/*", "*/node_modules/*", "*/target/*", "*/dist/*" })
vim.opt.completeopt = "menu,noselect,fuzzy" -- See: lua/plugins/completions.lua

vim.opt.path:append("**") -- Makes `:find` and `gf` recursive.
-- With the default `wildmode=full`, Tab inserts the best fuzzy match right
-- away and opens the menu; further Tabs cycle through the others.
vim.opt.wildoptions = "pum,fuzzy"
vim.opt.pumheight = 15

vim.opt.matchpairs:append("<:>") -- Lets `%` jump between angle brackets.
vim.opt.isfname:append("@-@")
vim.opt.formatoptions:remove("o")
vim.opt.clipboard = "unnamedplus" -- Yanks go to the system clipboard.
vim.opt.virtualedit = "block" -- Lets the cursor pass the line end in blockwise visual mode.
vim.opt.jumpoptions = "view" -- Restores the scroll position on jumps.
vim.opt.iskeyword:append("-") -- Treats kebab-case as one word.

vim.opt.tabstop = 4
vim.opt.shiftwidth = 0 -- Follows `tabstop`.
vim.opt.softtabstop = -1 -- Follows `shiftwidth`.
vim.opt.expandtab = true

vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.winborder = "single"

vim.opt.title = true
vim.opt.titlestring = "%{empty(expand('%')) ? 'nvim' : expand('%:~')} %m"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.scrolloff = 4
vim.opt.sidescrolloff = 5
vim.opt.signcolumn = "no"

vim.opt.shortmess:append("aIWsc")
vim.opt.shortmess:remove("F")

vim.opt.shada:prepend({ "r/tmp/", "rzipfile:", "rterm:", "rhealth:" })
vim.opt.synmaxcol = 200
vim.opt.includeexpr = [[substitute(v:fname,'^[^\/]*/','','')]]

vim.opt.foldmethod = "indent"
vim.opt.foldlevel = 99 -- Starts with every fold open.
vim.opt.foldenable = true
vim.opt.foldopen:remove({ "search", "hor" }) -- Search and horizontal motions do not open folds.

-- Undo is persistent, so swap and backup files are not needed.
vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undofile = true
vim.opt.undolevels = 10000
-- Must match what the sessions feature saves and restores.
vim.opt.sessionoptions = "buffers,curdir,tabpages,winsize,help,globals,skiprtp,folds,terminal"

vim.opt.guicursor = "a:block"
