-- lua/config/keymaps/motion.lua

-- Motions, marks, command-line keys, search, file and buffer pickers, grep and
-- the quickfix and location lists. Keys used inside the quickfix window live in
-- after/ftplugin/qf.lua.
--
-- Grep needs ripgrep ($ sudo pacman -S ripgrep) and tpope/vim-fugitive for
-- `:Ggrep` (see lua/plugins/git.lua). Mappings that leave text on the command
-- line pass `silent = false`, so that the text is shown.
--
-- See: after/ftplugin/qf.lua
-- See: lua/config/options.lua
-- See: lua/lib/search.lua
-- See: :help quickfix
-- See: man:rg

local map = require("lib.keys").map
local paths = require("lib.paths")
local search = require("lib.search")

search.setup()

---Delete the named mark typed after `dm`.
local function delete_mark()
	local ok, char = pcall(vim.fn.getcharstr)

	if ok and char:match("^%a$") then
		pcall(vim.cmd.delmarks, char)
	end
end

---Open the command-line window by feeding the native `<C-f>` without remapping.
local function open_cmdwin() vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-f>", true, false, true), "n", true) end

---With the completion menu open, accept the selected entry, to keep going down
---a path. On an empty search (`//`), search within the last visual selection.
---@return string keys
local function slash()
	if vim.fn.wildmenumode() == 1 then
		return "<C-y>"
	end
	if vim.fn.getcmdtype():match("^[/?]$") and vim.fn.getcmdline() == "" then
		return "<C-c><Esc>/\\%V"
	end
	return "/"
end

---Make the word under the cursor the last search, without moving.
local function search_word()
	vim.fn.setreg("/", "\\V\\<" .. vim.fn.escape(vim.fn.expand("<cword>"), "\\") .. "\\>")
	vim.o.hlsearch = true
end

---Clear search highlights and multiple cursors.
local function clear_highlights()
	local ns = vim.api.nvim_create_namespace("nvim.multicursor")
	vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
	vim.cmd.nohlsearch()
end

---Open a web search. The query is percent-encoded, so `&` and `#` survive.
---See: https://github.com/justinmk/config/blob/master/.config/nvim/lua/my/keymaps.lua
---@param query string
local function web_search(query) vim.ui.open("https://duckduckgo.com/search?q=" .. vim.uri_encode(query, "rfc2396")) end

---Search the web for the visual selection, then leave visual mode.
local function web_search_selection()
	local lines = vim.fn.getregion(vim.fn.getpos("."), vim.fn.getpos("v"), { type = vim.fn.mode() })
	web_search(vim.trim(table.concat(lines, " ")))
	vim.api.nvim_input("<esc>")
end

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

---Type a project grep. The pattern goes between single quotes, so spaces,
---parentheses and `$` need no escape. It is a smart-case ripgrep regex.
---`cwindow` opens the quickfix list only when there are matches.
local function grep_project()
	local rg = vim.fn.executable("rg") == 1
	local head = ":silent grep! " .. (rg and "--smart-case " or "") .. "-- '"
	local tail = "'" .. (rg and " " .. quoted_root() or "") .. " | redraw! | cwindow"
	type_cmd(head, tail)
end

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

---Type a grep of the Git-tracked files in the project.
local function grep_tracked() type_cmd((":Ggrep! %s '"):format(git_regex_flag()), "' -- " .. git_pathspecs() .. " | cwindow") end

---Type a grep of the current buffer. The pattern is a Vim regex inside a
---single-quoted string: type `''` for a literal `'`. It also becomes the last
---search, so `n`, `N` and `:s//new/` work on it. The quickfix list gets one
---entry per line. To replace in all of them: `:cdo s//new/ge | update`.
local function grep_buffer() type_cmd(":let @/ = '", "' | vimgrep //j % | cwindow | cfirst | let v:hlsearch = 1") end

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

-- Line motions. Move by screen line on wrapped text. With a [count], move by real lines.
map({ "n", "x" }, "j", function() return vim.v.count == 0 and "gj" or "j" end, "Down one screen line", { expr = true })
map({ "n", "x" }, "k", function() return vim.v.count == 0 and "gk" or "k" end, "Up one screen line", { expr = true })

-- Scrolling. Half pages, pages and paragraph jumps keep the cursor centered.
map("n", "<C-d>", "<C-d>zz", "Scroll down and center cursor")
map("n", "<C-u>", "<C-u>zz", "Scroll up and center cursor")
map("n", "<C-f>", "<C-f>zz", "Page down and center cursor")
map("n", "<C-b>", "<C-b>zz", "Page up and center cursor")
map("n", "}", "}zz", "Jump to next paragraph and center cursor")
map("n", "{", "{zz", "Jump to previous paragraph and center cursor")

-- Marks. Set, jump to and delete marks. `m` is mapped to itself only to give it a description.
map("n", "m", "m", "Set mark")
map({ "n", "x", "o" }, "gm", "`", "Jump to mark (exact position)")
map({ "n", "x", "o" }, "gM", "'", "Jump to mark (start of line)")
map("n", "dm", delete_mark, "Delete mark")
map("n", "<leader>dm", "<cmd>silent! delmarks!<CR>", "Delete all marks in buffer")

-- Command line. `;` enters it, and `:` takes over repeating character searches.
map({ "n", "x" }, ";", ":", "Enter command mode", { silent = false })
map({ "n", "x", "o" }, ":", ";", "Repeat last f/t/F/T motion (swap)")
map("c", "<C-o>", open_cmdwin, "Open command-line window", { silent = false })
map("c", "/", slash, "Accept completion, or search in selection", { expr = true, silent = false })

-- Search. Jump between matches, search for words and on the web, and clear highlights.
map("n", "n", function() return (vim.v.searchforward == 1 and "n" or "N") .. "zzzv" end, "Next match downward, center cursor and open fold", { expr = true })
map("n", "N", function() return (vim.v.searchforward == 1 and "N" or "n") .. "zzzv" end, "Previous match upward, center cursor and open fold", { expr = true })
map("n", "*", "*zzzv", "Search word forward and center cursor")
map("n", "#", "#zzzv", "Search word backward and center cursor")
map("n", "g*", "g*zzzv", "Search partial word forward and center cursor")
map("n", "g#", "g#zzzv", "Search partial word backward and center cursor")
map("n", "<leader>sw", search_word, "Search word under cursor")
map("n", "<Esc>", clear_highlights, "Clear search highlights and cursors")
map("n", "g??", function() web_search(vim.fn.expand("<cword>")) end, "Web search the word below the cursor")
map("x", "g??", web_search_selection, "Web search the selection")

-- Pickers. Find files by name, here or in a known repository, and switch buffers.
map("n", "<leader>ff", ":find ", "Find file by name in cwd", { silent = false })
map("n", "<leader>fr", search.find_root, "Find file in project root")
map("n", "<leader>fb", ":b ", "Switch buffers", { silent = false })
map("n", "<leader>fn", function() search.find_in(paths.nvim) end, "Find file in nvim config")
map("n", "<leader>fs", function() search.find_in(paths.studies) end, "Find file in studies repo")
map("n", "<leader>fe", function() search.find_in(paths.notes) end, "Find file in notes repo")

-- Grep. Each grep types its command and leaves the cursor on the pattern. The matches go to the quickfix list.
map("n", "<leader>fg", grep_project, "Grep project (ripgrep), type pattern", { silent = false })
map("n", "<leader>ft", grep_tracked, "Grep Git-tracked files in project, type pattern", { silent = false })
map("n", "<leader>fl", grep_buffer, "Grep current buffer, type pattern", { silent = false })

-- Quickfix and location lists. Toggle them and jump between their items.
map("n", "<leader>q", toggle_qflist, "Toggle quickfix list")
map("n", "]q", "<cmd>cnext<cr>zz", "Next quickfix item")
map("n", "[q", "<cmd>cprev<cr>zz", "Previous quickfix item")
map("n", "<leader>l", toggle_loclist, "Toggle location list")
map("n", "]l", "<cmd>lnext<cr>zz", "Next location list item")
map("n", "[l", "<cmd>lprev<cr>zz", "Previous location list item")

-- List replacement. Replace on the lines of a list, with the cursor at the bar.
local replace_tail = "/gce | update"
local back = ("<Left>"):rep(#replace_tail)
map("n", "<leader>sq", ":cdo s/" .. replace_tail .. back, "Replace on the lines of the quickfix list, asking first", { silent = false })
map("n", "<leader>sl", ":ldo s/" .. replace_tail .. back, "Replace on the lines of the location list, asking first", { silent = false })
