-- after/ftplugin/java.lua

-- Editor options and buffer-local keymaps for Java buffers. The jdtls client
-- itself is started and owned by `lua/language/servers/jdtls.lua`, which is
-- required here with the buffer so the server starts on the first Java buffer
-- of each project.
--
-- See: lua/language/servers/jdtls.lua
-- See: lua/plugins/formatting.lua

local jdtls = require("language.servers.jdtls")
local map = require("lib.keys").bmap
local opt = vim.opt_local

opt.softtabstop = -1
opt.textwidth = 120
opt.formatoptions:remove("t")
opt.formatoptions:append({ "r", "o" })
opt.suffixesadd:append(".java")

map("n", "<leader>;", "mzA;<Esc>`z", "Java: append semicolon")

local function toggle_test()
	local path = vim.api.nvim_buf_get_name(0)
	local target
	if path:match("Test%.java$") then
		target = path:gsub("/src/test/", "/src/main/"):gsub("Test%.java$", ".java")
	else
		target = path:gsub("/src/main/", "/src/test/"):gsub("%.java$", "Test.java")
	end
	if vim.uv.fs_stat(target) then
		vim.cmd.edit({ args = { target } })
	else
		vim.notify("Not found: " .. target, vim.log.levels.WARN)
	end
end

map("n", "<leader>jo", require("jdtls").organize_imports, "Java: organize imports")
map("n", "<leader>ju", jdtls.update_project, "Java: reload Maven/Gradle project")
map("n", "<leader>jl", jdtls.stop, "Java: stop LSP")
map("n", "<leader>jW", jdtls.wipe_workspace, "Java: wipe workspace and restart LSP")

jdtls.start(0)
