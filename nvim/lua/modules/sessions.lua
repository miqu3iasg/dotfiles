-- lua/modules/sessions.lua

-- Minimal, fully automatic, per-directory session management built on
-- :mksession and :source.
--
-- See: https://github.com/mhinz/vim-startify/blob/81e36c352a8deea54df5ec1e2f4348685569bed2/autoload/startify.vim#L27
-- See: https://github.com/tpope/vim-obsession/blob/master/plugin/obsession.vim
-- See: https://github.com/bruhtus/dotfiles/blob/master/.vim/after/autoload/possession.vim

local buffers = require("lib.buffers")

local M = {}

-- Session files live in the Neovim state directory, one per working directory
---@type string
local SESSION_DIR = vim.fn.stdpath("state") .. "/sessions/"

-- Filetypes that must not trigger a save on their own, e.g. when Neovim is
-- used as `git commit` editor inside a project that has a stored session.
---@type table<string, boolean>
local IGNORED_FILETYPES = { gitcommit = true, gitrebase = true }

---Number of buffers that represent real files on disk, excluding special
---buffers, unnamed buffers and the ignored filetypes.
---@return integer
local function count_file_buffers()
	local count = 0
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buffers.is_file(buf) and not IGNORED_FILETYPES[vim.bo[buf].filetype] then
			count = count + 1
		end
	end
	return count
end

-- Delete explorer buffers, which are virtual `oil://` buffers, so they are not
-- written into the session file. The explorer plugin marks them with this flag
-- so the integration does not depend on its filetype.
-- See: lua/plugins/oil.lua
local function remove_oil_buffers()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.b[buf].explorer then
			pcall(vim.api.nvim_buf_delete, buf, { force = true })
		end
	end
end

---Whether session handling is active (only inside tmux).
---@return boolean
function M.enabled() return vim.env.TMUX ~= nil end

---Absolute path of the session file for the current working directory,
---flattened into a single file name.
---@return string
function M.path()
	local name = vim.fn.getcwd():gsub("/", "__"):gsub("[^%w%-%._]", "_")
	return SESSION_DIR .. name
end

---Restore the session of the current directory, if one exists. Errors while
---sourcing are suppressed, so a partly outdated session still opens.
---@return boolean restored true if a session file was found and sourced
function M.load()
	local path = M.path()
	if not vim.uv.fs_stat(path) then
		return false
	end
	vim.cmd("silent! source " .. vim.fn.fnameescape(path))
	return true
end

---Save the session of the current directory. Nothing happens without a real
---file buffer, so the explorer alone never overwrites a session.
function M.save()
	if count_file_buffers() < 1 then
		return
	end

	remove_oil_buffers()

	vim.fn.mkdir(SESSION_DIR, "p")
	vim.cmd("mksession! " .. vim.fn.fnameescape(M.path()))
end

---Register user commands and the exit hook for session control.
function M.setup()
	local cmd = vim.api.nvim_create_user_command
	cmd("SessionSave", M.save, { desc = "Save session" })
	cmd("SessionLoad", M.load, { desc = "Load session" })

	-- The save is wrapped in `pcall` so a failure never blocks quitting.
	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = vim.api.nvim_create_augroup("SessionSave", { clear = true }),
		desc = "Save the session of the current directory on exit, inside tmux only",
		callback = function()
			if M.enabled() then
				pcall(M.save)
			end
		end,
	})
end

return M
