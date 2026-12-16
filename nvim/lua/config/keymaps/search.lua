-- lua/config/keymaps/search.lua

-- Scrolling, search navigation, highlights, grep, matches of the last search
-- and file pickers.
--
-- `:grep` and the project finder run from the project root, not from the cwd.
--
-- Project grep and vimgrep run on ripgrep.
--
-- $ sudo pacman -S ripgrep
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

local function has_rg() return vim.fn.executable("rg") == 1 end

-- Literal grep that runs right away. Does nothing when there is no text to search for.
local function grep_literal(text, flags)
	if text and text ~= "" then
		search.grep(text, flags)
	end
end

-- Whole word: `foo` does not match `foobar`. The visual selection is literal
-- and uses only its first line, since a newline cannot go into a grep pattern.
km("n", "<leader>fw", function() grep_literal(vim.fn.expand("<cword>"), "-F -w") end, { desc = "Grep word" })
km("x", "<leader>fw", function()
	local text = search.get_selection():match("^[^\n]*")
	vim.cmd("normal! \27") -- leave visual mode
	grep_literal(text, "-F")
end, { desc = "Grep selection (first line)" })

-- Project root quoted for the shell, with `%`, `#` and `|` protected from Ex.
local function quoted_root() return vim.fn.escape(vim.fn.shellescape(search.root()), "%#|") end

-- Text inside a single-quoted shell argument: `'` becomes `'\''`, and `%`, `#`
-- and `|` are protected from Ex.
local function quote_inner(text) return vim.fn.escape((text:gsub("'", [['\'']])), "%#|") end

-- Types `head .. tail` on the command line and leaves the cursor between them,
-- so the pattern can be edited before running. `<Left>` counts characters, not
-- bytes. Nothing runs until you press Enter.
local function type_cmd(head, tail)
	local keys = head .. tail .. vim.keycode("<Left>"):rep(vim.fn.strchars(tail))
	vim.api.nvim_feedkeys(keys, "n", false)
end

-- Types a full `:grep` line with the pattern between single quotes, so spaces,
-- parentheses and `$` need no escape. With ripgrep the line shows `--smart-case`
-- and the project root, so both can be edited. `cwindow` opens the quickfix only
-- when there are matches and closes it when there are none.
--   `|` in a regex: write `\|`. `%` and `#`: write `\%` and `\#`.
--   `'` in the pattern: write `'\''`.
---@param flags string Extra flags, with a trailing space, such as `-F -w `.
---@param text string Text already inside the quotes.
local function type_grep(flags, text)
	local rg = has_rg()
	local head = ":silent grep! " .. (rg and "--smart-case " or "") .. flags .. "-- '" .. text
	local tail = "'" .. (rg and " " .. quoted_root() or "") .. " | redraw! | cwindow"
	type_cmd(head, tail)
end

-- The pattern is a ripgrep regex (see `'grepprg'`).
km("n", "<leader>fg", function() type_grep("", "") end, { desc = "Grep project, edit before running" })

-- Same line with the word under the cursor already inside, literal and whole word.
-- Delete `-F` for a regex, or `-w` for a substring.
km("n", "<leader>fW", function() type_grep("-F -w ", quote_inner(vim.fn.expand("<cword>"))) end, { desc = "Grep word, edit before running" })

-- The pattern is a Vim regex. The location list opens only on a match.
km("n", "<leader>fl", function() type_cmd(":lvimgrep /", "/j % | lopen") end, { desc = "Grep current buffer" })

-- The pattern is a Vim regex. It also becomes the search pattern, so every match is
-- highlighted. The file list comes from ripgrep, which honors .gitignore.
-- The pattern sits inside a Vim single-quoted string: type `''` for a literal `'`.
km("n", "<leader>fv", function()
	if not has_rg() then
		vim.notify("ripgrep (rg) not found", vim.log.levels.WARN)
		return
	end

	local files = ("`rg --files --hidden --glob '!.git' %s`"):format(quoted_root())
	local tail = "' | noautocmd vimgrep //gj " .. files .. " | cfirst | let v:hlsearch = 1"
	type_cmd(":let @/ = '", tail)
end, { desc = "Vimgrep project files, highlight, list closed" })

-- Types a fugitive `:Ggrep` for the word under the cursor and leaves the cursor
-- inside the quotes, so the pattern can be edited before running. The pathspecs
-- after `--` exclude paths from the search; edit the list for your projects.
-- `-P` is used when git was built with PCRE, `-E` otherwise. `mS` marks the
-- position, and `` `S `` returns to it.
local git_grep_excludes = [[ ':/' ':/!node_modules/' ':/!dist/' ':/!target/' ':/!*.lock']]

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

km("n", "<leader>fG", function()
	vim.cmd("normal! mS")
	local head = (":Ggrep! %s '%s"):format(git_regex_flag(), quote_inner(vim.fn.expand("<cword>")))
	type_cmd(head, "' --" .. git_grep_excludes)
end, { desc = "Git grep word, edit pattern before running" })

km("n", "<leader>fn", function() search.find_in(paths.nvim) end, { desc = "Find file in nvim config" })
km("n", "<leader>fs", function() search.find_in(paths.studies) end, { desc = "Find file in studies repo" })
km("n", "<leader>fe", function() search.find_in(paths.notes) end, { desc = "Find file in notes repo" })
