-- lua/config/keymaps/motion.lua

-- Motions, marks, command-line keys, search, file and buffer pickers and grep.
--
-- Grep needs ripgrep ($ sudo pacman -S ripgrep). Git-tracked grep lives in
-- lua/plugins/git.lua. Mappings that leave text on the command line pass
-- `silent = false`, so that the text is shown.
--
-- See: after/ftplugin/qf.lua
-- See: lua/lib/search.lua
-- See: lua/lib/keys.lua
-- See: man:rg

local keys = require("lib.keys")
local map = keys.map
local paths = require("lib.paths")
local search = require("lib.search")

---Delete the named mark typed after `dm`.
local function delete_mark()
	local ok, char = pcall(vim.fn.getcharstr)

	if ok and char:match("^%a$") then
		pcall(vim.cmd.delmarks, char)
	end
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
	keys.type_cmd(head, tail)
end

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

map("n", "<C-d>", "<C-d>zz", "Scroll down and center cursor")
map("n", "<C-u>", "<C-u>zz", "Scroll up and center cursor")
map("n", "<C-f>", "<C-f>zz", "Page down and center cursor")
map("n", "<C-b>", "<C-b>zz", "Page up and center cursor")

-- The command line is entered with `;`, while `:` is used to repeat character searches.
map({ "n", "x" }, ";", ":", "Enter command mode", { silent = false })
map({ "n", "x", "o" }, ":", ";", "Repeat last f/t/F/T motion (swap)")

-- `v:searchforward` is 0 after `?` and `#`, so `n` flips to `N` there and always
-- moves down the file, whichever way the search started.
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

map("n", "<leader>fr", search.find_root, "Find file in project root")
map("n", "<leader>ff", ":find ", "Find file by name in cwd", { silent = false })
map("n", "<leader>fg", grep_project, "Grep project (ripgrep), type pattern", { silent = false })
map("n", "<leader>fs", function() search.find_in(paths.studies) end, "Find file in studies repo")
map("n", "<leader>fd", function() search.find_in(paths.dotfiles) end, "Find file in dotfiles repo")
map("n", "<leader>fe", function() search.find_in(paths.notes) end, "Find file in notes repo")

map("n", "<leader>q", toggle_qflist, "Toggle quickfix list")
map("n", "<leader>l", toggle_loclist, "Toggle location list")

local replace_tail = "/gce | update"
local back = ("<Left>"):rep(#replace_tail)
map("n", "<leader>sq", ":cdo s/" .. replace_tail .. back, "Replace on the lines of the quickfix list, asking first", { silent = false })
map("n", "<leader>sl", ":ldo s/" .. replace_tail .. back, "Replace on the lines of the location list, asking first", { silent = false })
