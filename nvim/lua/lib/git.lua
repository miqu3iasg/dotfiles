-- lua/lib/git.lua

-- Git-specific helpers: grep capability and pathspecs, plus arguments for
-- `git log` views. Plugin commands and mappings live in the Git adapter.
--
-- `%d` and `--decorate` (ref decorations) are left out on purpose, since they
-- force git to load every ref and match it to each commit.
--
-- Every log is capped because its viewer builds the buffer synchronously, so
-- an unbounded log freezes the UI on large histories. Raise the limits, or run
-- `git log` in the terminal, when you need more.
--
-- See: lua/plugins/git.lua
-- See: https://github.com/bruhtus/dotfiles/blob/master/.vim/after/autoload/enable/fugitive_log.vim

local buffers = require("lib.buffers")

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

---Cached answer to whether git was built with PCRE.
---@type boolean?
local git_pcre

---Regex flag for `git grep`: `-P` with PCRE support, `-E` otherwise.
---`git grep -P` without a pattern fails with "no pattern given" only when PCRE
---is built in. Outside a repository the answer is unknown and is not cached.
---@return "-P"|"-E"
function M.regex_flag()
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

---Pathspecs for `git grep`, excluding `exclude` and lock files.
---@param exclude string[] Directory names to keep out of the search.
---@return string
function M.pathspecs(exclude)
	local specs = { "':/'" }
	for _, name in ipairs(exclude) do
		if name ~= ".git" then
			specs[#specs + 1] = ("':/!%s/'"):format(name)
		end
	end
	specs[#specs + 1] = "':/!*.lock'"
	return table.concat(specs, " ")
end

---Return the escaped path of the current buffer, or nil with a warning when it
---is not a real file.
---@return string|nil
local function current_file()
	if not buffers.is_file(0) then
		vim.notify("Git log: buffer is not a regular file", vim.log.levels.WARN)
		return nil
	end
	return vim.fn.fnameescape(vim.api.nvim_buf_get_name(0))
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

---@param first integer
---@param last integer
---@param file string
---@return string
local function range_log_args(first, last, file)
	warn_if_changed()
	return ("-n %d %s -L %d,%d:%s"):format(LIMIT_EXPANDED, FORMAT, first, last, file)
end

---Arguments for the log as a graph of one-line commits.
---@return string
function M.oneline_log_args() return ("-n %d --color=never --oneline --graph"):format(LIMIT) end

---Arguments for the log with stats and patches.
---@return string
function M.expanded_log_args() return ("-n %d --color=never --stat -p --date=short"):format(LIMIT_EXPANDED) end

---Arguments for the history of the current file, following renames.
---@return string|nil
function M.file_log_args()
	local file = current_file()
	if not file then
		return
	end
	return ("-n %d %s --follow %s"):format(LIMIT, FORMAT, file)
end

---Arguments for the history of the function under the cursor.
---@return string|nil
function M.func_log_args()
	local file = current_file()
	if not file then
		return
	end
	local first, last = enclosing_function()
	if not first then
		vim.notify("Git log: no function found at cursor", vim.log.levels.WARN)
		return
	end
	return range_log_args(first, last, file)
end

---Arguments for the history of a line range of the current file.
---@param first integer
---@param last integer
---@return string|nil
function M.selection_log_args(first, last)
	local file = current_file()
	if not file then
		return
	end
	return range_log_args(first, last, file)
end

return M
