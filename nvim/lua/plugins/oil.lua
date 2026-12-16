-- lua/plugins/oil.lua

-- File explorer that edits the filesystem as a buffer, replacing netrw. The
-- adapter keeps the `oil` name because canola.nvim, the maintained fork it
-- configures, still ships the `oil` Lua module. Deletions go to the trash, and
-- simple edits apply without confirmation.
--
-- The `gx` viewer must be installed for the extension to open.
--
-- $ sudo pacman -S zathura zathura-pdf-mupdf zathura-djvu zathura-cb imv mpv xdg-utils
--
-- See: lua/modules/sessions.lua
-- See: https://forge.barrettruth.com/barrettruth/canola.nvim

local oil = require("oil")

local keys = require("lib.keys")

-- Viewer app by extension. `gx` opens the entry with the matching app, or
-- with the system default.
---@type table<string, string>
local app_map = {}
for app, exts in pairs({
	zathura = { "pdf", "djvu", "epub", "cbz", "cbr", "xps" },
	imv = { "png", "jpg", "jpeg", "gif", "webp", "bmp", "svg" },
	mpv = { "mp4", "mkv", "webm", "mov", "avi", "mp3", "flac", "wav" },
}) do
	for _, ext in ipairs(exts) do
		app_map[ext] = app
	end
end

---Open the entry under the cursor with its extension's viewer app, falling
---back to the OS default.
local function open_with_viewer()
	local entry = oil.get_cursor_entry() ---@type oil.Entry?
	local dir = oil.get_current_dir() ---@type string?
	if not (entry and dir) then
		return
	end

	local ext = entry.name:match("%.([^.]+)$") ---@type string?
	local app = ext and app_map[ext:lower()]
	if app then
		vim.fn.jobstart({ app, dir .. entry.name }, { detach = true })
	else
		require("oil.actions").open_external.callback()
	end
end

---Open the home directory in oil.
local function open_home() oil.open(vim.fn.expand("~")) end

---Open the current working directory in oil.
local function open_cwd() oil.open(vim.fn.getcwd()) end

oil.setup({
	columns = {
		"permissions",
		"owner",
		"size",
		{ "mtime", format = "%d/%m %H:%M" },
		{ "ctime", format = "%d/%m %H:%M" },
		{ "birthtime", format = "%d/%m %H:%M" },
	},
	keymaps = {
		-- Disabled to avoid conflicts with the tmux navigation keys.
		["<C-c>"] = false,
		["<C-h>"] = false,
		["<C-l>"] = false,
		["-"] = "actions.parent",
		["H"] = "actions.parent",
		["<CR>"] = "actions.select",
		["L"] = "actions.select",
		["sh"] = "actions.select_split",
		["sv"] = "actions.select_vsplit",
		["gp"] = { "actions.preview", opts = { vertical = true, split = "botright" } },
		["gR"] = "actions.refresh",
		["<C-r>"] = "actions.refresh",
		["gs"] = "actions.change_sort",
		["gx"] = { callback = open_with_viewer, desc = "Open with viewer app" },
		["gy"] = "actions.copy_entry_path",
		["gh"] = "actions.toggle_hidden",
		["cd"] = "actions.cd",
		["q"] = "actions.close",
		["~"] = { callback = open_home, desc = "Open home directory" },
		["_"] = { callback = open_cwd, desc = "Open cwd" },
	},
	delete_to_trash = true,
	watch_for_changes = true,
	constrain_cursor = "name",
	default_file_explorer = true,
	lsp_file_methods = { autosave_changes = "unmodified" },
	view_options = { show_hidden = true },
	skip_confirm_for_simple_edits = true,
	skip_confirm_for_delete = true,
	preview_win = { border = "single" },
	win_options = {
		number = false,
		relativenumber = false,
		cursorline = true,
	},
})

-- Marks every explorer buffer, so consumers do not have to depend on the
-- `oil` filetype staying the same (canola is an oil fork).
-- See: lua/modules/sessions.lua
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("oil_explorer_flag", { clear = true }),
	pattern = "oil",
	callback = function(args) vim.b[args.buf].explorer = true end,
})

keys.map("n", "go", "<CMD>Oil<CR>", "Open parent directory")
