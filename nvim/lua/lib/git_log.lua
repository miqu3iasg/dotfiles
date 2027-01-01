-- lua/lib/git_log.lua

-- `git log` helpers for vim-fugitive.
--
-- `%d` and `--decorate` (ref decorations) are left out on purpose, since they
-- force git to load every ref and match it to each commit.
--
-- Every log is capped because fugitive builds the buffer synchronously, so an
-- unbounded log freezes the UI on large histories. Raise the limits, or run
-- `git log` in the terminal, when you need more.
--
-- See: https://github.com/bruhtus/dotfiles/blob/master/.vim/after/autoload/enable/fugitive_log.vim

local M = {}

local FORMAT = "--color=never --date=short --pretty=format:'%h %cd  %s (%an)'"
local LIMIT = 300
local LIMIT_EXPANDED = 50 -- for logs with a patch per commit

-- Treesitter node types that define a function. Extend it for other languages.
local FUNCTION_NODES = {
	function_declaration = true,
	function_definition = true,
	function_expression = true,
	arrow_function = true,
	method_definition = true,
	method_declaration = true,
}

---Open `git log` in a new tab
---@param limit integer
---@param args string
local function open(limit, args) vim.cmd(("-tab Git log -n %d %s"):format(limit, args)) end

---Return the escaped path of the current buffer, or nil when it is not a
---regular file such as a fugitive, terminal or unnamed buffer
---@return string|nil
local function current_file()
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" or file:match("^%w+://") then
		vim.notify("Git log: buffer is not a regular file", vim.log.levels.WARN)
		return nil
	end
	return vim.fn.fnameescape(file)
end

---Wrap `fn` so it only runs when the buffer is a regular file, receiving the
---file followed by the wrapper's own arguments
---@param fn fun(file: string, ...)
---@return fun(...)
local function with_file(fn)
	return function(...)
		local file = current_file()
		if file then
			fn(file, ...)
		end
	end
end

---Warn when the buffer differs from HEAD, since `git log -L` reads line numbers
---against HEAD
local function warn_if_changed()
	local path = vim.api.nvim_buf_get_name(0)
	local cmd = { "git", "-C", vim.fs.dirname(path), "diff", "--quiet", "HEAD", "--", path }
	if vim.bo.modified or vim.system(cmd):wait().code == 1 then
		vim.notify("Git log: file has changes, line range may be off", vim.log.levels.WARN)
	end
end

---@param node TSNode
---@return boolean
local function is_function(node) return FUNCTION_NODES[node:type()] == true end

---Return the line range of the function or method enclosing the cursor, via
---treesitter, so it does not depend on git knowing the filetype
---@return integer|nil first
---@return integer|nil last
local function enclosing_function()
	local ok, node = pcall(vim.treesitter.get_node)
	if not ok then
		return
	end
	while node do
		if is_function(node) then
			local srow, _, erow, ecol = node:range()
			-- A node ending at column 0 does not include that last row.
			return srow + 1, (ecol == 0 and erow - 1 or erow) + 1
		end
		node = node:parent()
	end
end

---Open the history of a line range of `file`
---@param first integer
---@param last integer
---@param file string
local function open_range(first, last, file)
	warn_if_changed()
	open(LIMIT_EXPANDED, ("%s -L %d,%d:%s"):format(FORMAT, first, last, file))
end

---Open the log as a graph of one-line commits
function M.oneline() open(LIMIT, "--color=never --oneline --graph") end

---Open the log with stats and patches
function M.expanded() open(LIMIT_EXPANDED, "--color=never --stat -p --date=short") end

---Open the history of the current file, following renames
M.file = with_file(function(file) open(LIMIT, ("%s --follow %s"):format(FORMAT, file)) end)

---Open the history of the function under the cursor
M.func = with_file(function(file)
	local first, last = enclosing_function()
	if not first then
		vim.notify("Git log: no function found at cursor", vim.log.levels.WARN)
		return
	end
	open_range(first, last, file)
end)

---Open the history of a line range, called as `M.selection(first, last)`
M.selection = with_file(function(file, first, last) open_range(first, last, file) end)

return M
