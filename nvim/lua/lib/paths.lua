-- lua/lib/paths.lua

local home = vim.env.HOME

local notes = vim.env.NOTES_DIR
if not notes or notes == "" then
	notes = home .. "/dev/notes"
end

return {
	dotfiles = home .. "/dotfiles",
	nvim = home .. "/dotfiles/nvim",
	dev_scripts = home .. "/dev/scripts",
	studies = home .. "/dev/repos/studies",
	workspace = home .. "/dev/repos",
	notes = notes,
}
