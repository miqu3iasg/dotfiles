-- lua/plugins/markdown.lua

-- Markdown note-taking through img-clip.nvim. Note creation, naming and
-- search live in `lua/modules/notes.lua`.
--
-- The vault is `$NOTES_DIR`, or `~/dev/notes` when unset, and must exist.
--
-- :MasonInstall marksman
-- :packadd markdown-preview.nvim
--
-- See: lua/modules/notes.lua
-- See: after/ftplugin/markdown.lua
-- See: ~/.local/bin/nt
-- See: https://github.com/iamcco/markdown-preview.nvim

local notes = require("modules.notes")

local VAULT_PATH = notes.vault()
local ATTACHMENTS = "attachments"

notes.setup()

--- Directory where pasted images are stored.
--- Notes inside the vault share a single attachments folder; any other
--- markdown file uses the attachments folder at its project root.
local function attachments_dir()
	if notes.is_note_path(vim.api.nvim_buf_get_name(0)) then
		return VAULT_PATH .. "/" .. ATTACHMENTS
	end

	local root = vim.fs.root(0, { ".git", ".obsidian" }) or vim.fn.expand("%:p:h")
	return root .. "/" .. ATTACHMENTS
end

require("img-clip").setup({
	-- Global defaults
	default = {
		-- Where and how files are saved
		dir_path = attachments_dir,
		file_name = "%Y-%m-%d-%H-%M-%S",
		prompt_for_file_name = false,

		-- How paths are written into the buffer
		relative_to_current_file = false,
		relative_template_path = true,
		use_absolute_path = false,

		-- Behavior
		insert_mode_after_paste = false,
		embed_image_as_base64 = false,
		verbose = false,

		drag_and_drop = {
			enabled = true,
			insert_mode = true,
		},
	},

	-- Regular markdown files (outside the vault)
	filetypes = {
		markdown = {
			url_encode_path = true,
			template = "![$CURSOR]($FILE_PATH)",
			download_images = true,
		},
	},

	-- Vault notes use Obsidian-style wiki embeds
	dirs = {
		[VAULT_PATH] = {
			url_encode_path = false,
			template = "![[$FILE_NAME]]",
		},
	},
})
