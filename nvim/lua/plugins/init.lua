-- lua/plugins/init.lua

-- Loads every plugin adapter. The explicit list keeps startup deterministic
-- and isolates a failing adapter.
--
for _, mod in ipairs({
	"plugins.treesitter",
	"plugins.formatting",
	"plugins.completions",
	"plugins.git",
	"plugins.tmux",
	"plugins.oil",
	"plugins.lisp",
	"plugins.undotree",
	"plugins.cfilter",
}) do
	local ok, err = pcall(require, mod)
	if not ok then
		vim.notify(("Error loading %s:\n%s"):format(mod, err), vim.log.levels.ERROR)
	end
end
