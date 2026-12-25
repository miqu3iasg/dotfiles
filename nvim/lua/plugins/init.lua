-- lua/plugins/init.lua

-- Loads every plugin configuration module. The order matters, since some
-- modules depend on others.
--
for _, mod in ipairs({
	"plugins.treesitter",
	"plugins.formatting",
	"plugins.completions",
	"language",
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
