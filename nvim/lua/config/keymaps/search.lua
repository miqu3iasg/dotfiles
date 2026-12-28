-- lua/config/keymaps/search.lua

-- Scrolling, search navigation, highlights, file pickers and grep.
--
-- $ sudo pacman -S ripgrep
-- tpope/vim-fugitive, for :Ggrep (see lua/plugins/git.lua)
--
-- See: lua/config/options.lua
-- See: lua/config/keymaps/quickfix.lua
-- See: lua/lib/search.lua
-- See: man:rg

local km = vim.keymap.set
local paths = require("lib.paths")
local search = require("lib.search")
local substitute = require("lib.substitute")

search.setup()

km("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center cursor" })
km("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center cursor" })
km("n", "<C-f>", "<C-f>zz", { desc = "Page down and center cursor" })
km("n", "<C-b>", "<C-b>zz", { desc = "Page up and center cursor" })

-- `v:searchforward` is 0 after `?` and `#`, so `n` flips to `N` there and always
-- moves down the file, whichever way the search started.
km(
	"n",
	"n",
	function() return (vim.v.searchforward == 1 and "n" or "N") .. "zzzv" end,
	{ expr = true, desc = "Next match downward, center cursor and open fold" }
)
km(
	"n",
	"N",
	function() return (vim.v.searchforward == 1 and "N" or "n") .. "zzzv" end,
	{ expr = true, desc = "Previous match upward, center cursor and open fold" }
)
km("n", "*", "*zzzv", { desc = "Search word forward and center cursor" })
km("n", "#", "#zzzv", { desc = "Search word backward and center cursor" })
km("n", "g*", "g*zzzv", { desc = "Search partial word forward and center cursor" })
km("n", "g#", "g#zzzv", { desc = "Search partial word backward and center cursor" })
km("n", "}", "}zz", { desc = "Jump to next paragraph and center cursor" })
km("n", "{", "{zz", { desc = "Jump to previous paragraph and center cursor" })

-- See: lua/lib/substitute.lua (pattern escaping)
km("n", "<leader>sw", function()
	vim.fn.setreg("/", substitute.escape_pattern(vim.fn.expand("<cword>"), true))
	vim.o.hlsearch = true
end, { desc = "Search word under cursor" })

km("n", "<Esc>", function()
	local ns = vim.api.nvim_create_namespace("nvim.multicursor")
	vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
	vim.cmd.nohlsearch()
end, { desc = "Clear search highlights and cursors" })

km("n", "<leader>ff", ":find ", { desc = "Find file by name in cwd" })
km("n", "<leader>fr", search.find_root, { desc = "Find file in project root" })
km("n", "<leader>fb", ":b ", { desc = "Switch buffers" })

km("n", "<leader>fn", function() search.find_in(paths.nvim) end, { desc = "Find file in nvim config" })
km("n", "<leader>fs", function() search.find_in(paths.studies) end, { desc = "Find file in studies repo" })
km("n", "<leader>fe", function() search.find_in(paths.notes) end, { desc = "Find file in notes repo" })

-- Types `head .. tail` on the command line and leaves the cursor between them,
-- so the pattern is typed there.
local function type_cmd(head, tail)
	local keys = head .. tail .. vim.keycode("<Left>"):rep(vim.fn.strchars(tail))
	vim.api.nvim_feedkeys(keys, "n", false)
end

-- Project root quoted for the shell, with `%`, `#` and `|` protected from Ex.
local function quoted_root() return vim.fn.escape(vim.fn.shellescape(search.root()), "%#|") end

-- Pattern between single quotes, so spaces, parentheses and `$` need no escape.
-- The pattern is a ripgrep regex, smart-case. `cwindow` opens the quickfix only
-- when there are matches.
km("n", "<leader>fg", function()
	local rg = vim.fn.executable("rg") == 1
	local head = ":silent grep! " .. (rg and "--smart-case " or "") .. "-- '"
	local tail = "'" .. (rg and " " .. quoted_root() or "") .. " | redraw! | cwindow"
	type_cmd(head, tail)
end, { desc = "Grep project (ripgrep), type pattern" })

-- Fugitive `:Ggrep`. The pathspecs after `--` come from `search.exclude`, plus
-- lock files. `-P` is used when git was built with PCRE, `-E` otherwise.
local function git_pathspecs()
	local specs = { "':/'" }
	for _, name in ipairs(search.exclude) do
		if name ~= ".git" then
			specs[#specs + 1] = ("':/!%s/'"):format(name)
		end
	end
	specs[#specs + 1] = "':/!*.lock'"
	return table.concat(specs, " ")
end

-- Whether git supports `-P`, found once: `git grep -P` without a pattern fails
-- with "no pattern given" only when PCRE is built in. Outside a repository the
-- answer is unknown, so nothing is cached.
---@type boolean?
local git_pcre

local function git_regex_flag()
	if git_pcre == nil then
		local out = vim.fn.system({ "git", "grep", "-P" })
		if out:find("no pattern", 1, true) then
			git_pcre = true
		elseif not out:find("not a git repository", 1, true) then
			git_pcre = false
		end
	end
	return git_pcre and "-P" or "-E"
end

km(
	"n",
	"<leader>ft",
	function() type_cmd((":Ggrep! %s '"):format(git_regex_flag()), "' -- " .. git_pathspecs() .. " | cwindow") end,
	{ desc = "Grep Git-tracked files in project, type pattern" }
)

-- The pattern is a Vim regex, inside a Vim single-quoted string: type `''` for a
-- literal `'`. It also becomes the last search, so every match is highlighted
-- and `n`, `N` and `:s//new/` work on it. The quickfix gets one entry per line.
-- To replace in all of them: `:cdo s//new/ge | update`.
km(
	"n",
	"<leader>fl",
	function() type_cmd(":let @/ = '", "' | vimgrep //j % | cwindow | cfirst | let v:hlsearch = 1") end,
	{ desc = "Grep current buffer, type pattern" }
)

-- Grep all file buffers: the quickfix list is cleared first, and mark `S` is set
-- to jump back. The pattern is a Vim regex, case-sensitive.
km("n", "\\b", function()
	vim.cmd("normal! mS")
	type_cmd(
		":let g:wig = &wildignore | set wildignore= | cexpr [] | exe 'bufdo silent! noautocmd vimgrepadd /\\C",
		"/j %' | let &wildignore = g:wig | botright copen"
	)
end, { desc = "Grep all buffers, type pattern" })
