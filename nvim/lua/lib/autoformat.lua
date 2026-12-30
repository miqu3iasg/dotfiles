-- lua/lib/autoformat.lua

-- Single source of truth for the autoformat-on-save state. Readers and callers
-- go through this module, never the variables.
--
-- Formatting runs only when neither `g:disable_autoformat` nor
-- `b:disable_autoformat` is set.
--
-- Also defines the `FormatDisable`, `FormatEnable` and `FormatToggleBuffer`
-- user commands, which toggle this state from normal mode.

local M = {}

---Check whether autoformat is enabled for `bufnr`.
---@param bufnr? integer Defaults to the current buffer.
---@return boolean enabled
function M.enabled(bufnr)
	bufnr = bufnr or 0
	return not (vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat)
end

---Disable autoformat globally.
---@see M.enabled
function M.disable() vim.g.disable_autoformat = true end

---Enable autoformat globally and clear the override of the current buffer.
---@see M.enabled
function M.enable()
	vim.b.disable_autoformat = false
	vim.g.disable_autoformat = false
end

---Toggle the global state and notify the new one.
---@see M.enabled
function M.toggle()
	if vim.g.disable_autoformat then
		M.enable()
	else
		M.disable()
	end
	vim.notify("Autoformat: " .. (vim.g.disable_autoformat and "OFF" or "ON"))
end

---Toggle buffer-local autoformat state.
---@param bufnr? integer Defaults to current buffer.
---@return boolean enabled New buffer-local state.
function M.toggle_buffer(bufnr)
	bufnr = bufnr or 0
	vim.b[bufnr].disable_autoformat = not vim.b[bufnr].disable_autoformat
	vim.notify("Buffer autoformat: " .. (vim.b[bufnr].disable_autoformat and "OFF" or "ON"))
	return not vim.b[bufnr].disable_autoformat
end

-- User commands that change the autoformat state tracked by this module.
vim.api.nvim_create_user_command("FormatDisable", function() M.disable() end, { desc = "Disable autoformat on save" })
vim.api.nvim_create_user_command("FormatEnable", function() M.enable() end, { desc = "Enable autoformat on save" })
vim.api.nvim_create_user_command("FormatToggleBuffer", function() M.toggle_buffer() end, { desc = "Toggle autoformat in buffer" })

return M
