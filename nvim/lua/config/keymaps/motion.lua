-- lua/config/keymaps/motion.lua

-- Cursor motions, scrolling, marks, search, grep and the quickfix and location
-- lists. Keys used inside the quickfix window live in after/ftplugin/qf.lua.
--
-- Grep needs ripgrep ($ sudo pacman -S ripgrep) and tpope/vim-fugitive for
-- `:Ggrep` (see lua/plugins/git.lua).
--
-- See: after/ftplugin/qf.lua
-- See: lua/config/options.lua
-- See: lua/lib/search.lua
-- See: :help mark-motions
-- See: :help quickfix
-- See: man:rg

local km = vim.keymap.set
local paths = require("lib.paths")
local search = require("lib.search")

search.setup()

-- Move by screen line on wrapped text. With a [count], move by real lines.
km({ "n", "x" }, "j", function() return vim.v.count == 0 and "gj" or "j" end, { expr = true, desc = "Down one screen line" })
km({ "n", "x" }, "k", function() return vim.v.count == 0 and "gk" or "k" end, { expr = true, desc = "Up one screen line" })

-- Scrolling and paragraph jumps keep the cursor centered.
km("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center cursor" })
km("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center cursor" })
km("n", "<C-f>", "<C-f>zz", { desc = "Page down and center cursor" })
km("n", "<C-b>", "<C-b>zz", { desc = "Page up and center cursor" })
km("n", "}", "}zz", { desc = "Jump to next paragraph and center cursor" })
km("n", "{", "{zz", { desc = "Jump to previous paragraph and center cursor" })

-- Marks. `m` is mapped to itself only to give it a description.
km("n", "m", "m", { desc = "Set mark" })
km({ "n", "v", "o" }, "gm", "`", { desc = "Jump to mark (exact position)" })
km({ "n", "v", "o" }, "gM", "'", { desc = "Jump to mark (start of line)" })

---Delete the named mark typed after `dm`.
local function delete_mark()
	local ok, char = pcall(vim.fn.getcharstr)

	if ok and char:match("^%a$") then
		pcall(vim.cmd.delmarks, char)
	end
end

km("n", "dm", delete_mark, { desc = "Delete mark" })
km("n", "<leader>dm", "<cmd>silent! delmarks!<CR>", { desc = "Delete all marks in buffer" })

-- Search matches. `v:searchforward` is 0 after `?` and `#`, so `n` flips to `N`
-- there and always moves down the file, whichever way the search started.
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

km("n", "<leader>sw", function()
	vim.fn.setreg("/", "\\V\\<" .. vim.fn.escape(vim.fn.expand("<cword>"), "\\") .. "\\>")
	vim.o.hlsearch = true
end, { desc = "Search word under cursor" })

km("n", "<Esc>", function()
	local ns = vim.api.nvim_create_namespace("nvim.multicursor")
	vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
	vim.cmd.nohlsearch()
end, { desc = "Clear search highlights and cursors" })

-- File and buffer pickers.
km("n", "<leader>ff", ":find ", { desc = "Find file by name in cwd" })
km("n", "<leader>fr", search.find_root, { desc = "Find file in project root" })
km("n", "<leader>fb", ":b ", { desc = "Switch buffers" })

km("n", "<leader>fn", function() search.find_in(paths.nvim) end, { desc = "Find file in nvim config" })
km("n", "<leader>fs", function() search.find_in(paths.studies) end, { desc = "Find file in studies repo" })
km("n", "<leader>fe", function() search.find_in(paths.notes) end, { desc = "Find file in notes repo" })

---Type `head .. tail` on the command line, leaving the cursor between them.
---@param head string
---@param tail string
local function type_cmd(head, tail)
	local keys = head .. tail .. vim.keycode("<Left>"):rep(vim.fn.strchars(tail))
	vim.api.nvim_feedkeys(keys, "n", false)
end

---Project root quoted for the shell, with `%`, `#` and `|` protected from Ex.
---@return string
local function quoted_root() return vim.fn.escape(vim.fn.shellescape(search.root()), "%#|") end

-- The pattern goes between single quotes, so spaces, parentheses and `$` need no
-- escape. It is a smart-case ripgrep regex. `cwindow` opens the quickfix list
-- only when there are matches.
km("n", "<leader>fg", function()
	local rg = vim.fn.executable("rg") == 1
	local head = ":silent grep! " .. (rg and "--smart-case " or "") .. "-- '"
	local tail = "'" .. (rg and " " .. quoted_root() or "") .. " | redraw! | cwindow"
	type_cmd(head, tail)
end, { desc = "Grep project (ripgrep), type pattern" })

---Pathspecs for `:Ggrep`, excluding `search.exclude` and lock files.
---@return string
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

---Cached answer to whether git was built with PCRE.
---@type boolean?
local git_pcre

---Regex flag for `git grep`: `-P` with PCRE support, `-E` otherwise.
---`git grep -P` without a pattern fails with "no pattern given" only when PCRE
---is built in. Outside a repository the answer is unknown and is not cached.
---@return "-P"|"-E"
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

-- The pattern is a Vim regex inside a single-quoted string: type `''` for a
-- literal `'`. It also becomes the last search, so every match is highlighted
-- and `n`, `N` and `:s//new/` work on it. The quickfix list gets one entry per
-- line. To replace in all of them: `:cdo s//new/ge | update`.
km(
	"n",
	"<leader>fl",
	function() type_cmd(":let @/ = '", "' | vimgrep //j % | cwindow | cfirst | let v:hlsearch = 1") end,
	{ desc = "Grep current buffer, type pattern" }
)

-- Grep all file buffers. The quickfix list is cleared first and mark `S` is set
-- to jump back. The pattern is a case-sensitive Vim regex.
km("n", "\\b", function()
	vim.cmd("normal! mS")
	type_cmd(
		":let g:wig = &wildignore | set wildignore= | cexpr [] | exe 'bufdo silent! noautocmd vimgrepadd /\\C",
		"/j %' | let &wildignore = g:wig | botright copen"
	)
end, { desc = "Grep all buffers, type pattern" })

---Toggle the quickfix list.
local function toggle_qflist()
	local qf_win = vim.fn.getqflist({ winid = 0 }).winid
	if qf_win ~= 0 then
		vim.cmd("cclose")
	else
		vim.cmd("copen")
	end
end

---Toggle the location list of the current window.
local function toggle_loclist()
	local loc_win = vim.fn.getloclist(0, { winid = 0 }).winid
	if loc_win ~= 0 then
		vim.cmd("lclose")
		return
	end

	-- `:lopen` fails with E776 when the window has no location list.
	local ok = pcall(vim.cmd, "lopen")
	if not ok then
		vim.notify("No location list for this window", vim.log.levels.INFO)
	end
end

km("n", "<leader>q", toggle_qflist, { desc = "Toggle quickfix list" })
km("n", "]q", "<cmd>cnext<cr>zz", { desc = "Next quickfix item" })
km("n", "[q", "<cmd>cprev<cr>zz", { desc = "Previous quickfix item" })

km("n", "<leader>l", toggle_loclist, { desc = "Toggle location list" })
km("n", "]l", "<cmd>lnext<cr>zz", { desc = "Next location list item" })
km("n", "[l", "<cmd>lprev<cr>zz", { desc = "Previous location list item" })

-- Replace on the lines of a list, with the cursor at the bar. The `c` flag asks
-- before each change (y/n/a/q, and `<C-c>` stops everything). Type `old/new`, or
-- just `/new` to reuse the last search.
local replace_tail = "/gce | update"
km("n", "<leader>sq", ":cdo s/" .. replace_tail .. ("<Left>"):rep(#replace_tail), { desc = "Replace on the lines of the quickfix list, asking first" })
km("n", "<leader>sl", ":ldo s/" .. replace_tail .. ("<Left>"):rep(#replace_tail), { desc = "Replace on the lines of the location list, asking first" })
