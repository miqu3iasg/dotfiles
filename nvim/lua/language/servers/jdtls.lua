-- lua/language/servers/jdtls.lua

-- Java through Eclipse JDT, for navigation, completion and diagnostics.
-- Formatting stays off, and formatting stays with conform.
--
-- nvim-jdtls starts it per buffer, unlike the other modules in `servers/`.
-- The editor options and keymaps live in `after/ftplugin/java.lua`.
-- The client stops with its last buffer, and the LSP toggle gates it.
--
-- :MasonInstall jdtls
-- $ sudo pacman -S jdk21-openjdk maven
--
-- See: lua/language/init.lua
-- See: after/ftplugin/java.lua
-- See: https://github.com/mfussenegger/nvim-jdtls
-- See: https://github.com/eclipse-jdtls/eclipse.jdt.ls
-- See: https://github.com/mason-org/mason.nvim

local M = {}

---@alias JavaTask "run"|"test"|"build"

---@class JavaJdk
---@field name string Java execution environment identifier advertised to jdtls.
---@field path string Filesystem path to the JDK installation.

local mason = vim.fn.stdpath("data") .. "/mason"
local pkg = mason .. "/packages"

---Resolve the project root of a Java buffer, reusing the running server for
---decompiled `jdt://` buffers, which have no path.
---@param bufnr? integer Defaults to the current buffer.
---@return string
function M.root(bufnr)
	return vim.fs.root(bufnr or 0, {
		{ "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts" },
		".git",
		{ "pom.xml", "build.gradle", "build.gradle.kts" },
	}) or (vim.lsp.get_clients({ name = "jdtls" })[1] or {}).root_dir or vim.fn.getcwd()
end

---Isolated jdtls workspace of a project root, holding only the index.
---@param root string
---@return string
local function workspace_of(root) return vim.fn.stdpath("cache") .. "/jdtls-workspace/" .. vim.fn.sha256(root):sub(1, 8) .. "-" .. vim.fs.basename(root) end

---Run a project task in a terminal split from the project root. The build
---tool is selected from the project files found at `root`.
---@param action JavaTask
function M.build(action)
	local root = M.root(0)

	local function has(f) return vim.uv.fs_stat(root .. "/" .. f) ~= nil end

	local maven = has("pom.xml") or has("mvnw")
	local gradle = not maven and (has("gradlew") or has("build.gradle") or has("build.gradle.kts"))
	local tool = maven and (has("mvnw") and "./mvnw" or "mvn") or (has("gradlew") and "./gradlew" or "gradle")

	local tasks = {
		run = gradle and "bootRun" or "spring-boot:run",
		test = "test",
		build = gradle and "build -x test" or "clean install -DskipTests",
	}

	vim.cmd(("botright vnew | lcd %s | terminal %s %s"):format(vim.fn.fnameescape(root), tool, tasks[action]))
end

---Ask the jdtls client that owns the current buffer to reload the Maven or
---Gradle configuration.
function M.update_project()
	local path = vim.api.nvim_buf_get_name(0)
	for _, c in ipairs(vim.lsp.get_clients({ name = "jdtls" })) do
		if c.root_dir and vim.startswith(path, c.root_dir) then
			c:exec_cmd({
				title = "Update project configuration",
				command = "java.projectConfiguration.update",
				arguments = { vim.uri_from_bufnr(0) },
			})
			return
		end
	end
end

---Stop every running jdtls client.
function M.stop()
	for _, c in ipairs(vim.lsp.get_clients({ name = "jdtls" })) do
		c:stop()
	end
end

---Stop jdtls, delete the workspace of the current project and reload the
---buffer so the server restarts from a clean index.
function M.wipe_workspace()
	local workspace = workspace_of(M.root(0))
	M.stop()
	vim.wait(2000, function() return #vim.lsp.get_clients({ name = "jdtls" }) == 0 end)
	vim.fn.delete(workspace, "rf")
	vim.notify("Wiped " .. workspace)
	if vim.bo.modified then
		vim.notify("Save the buffer and run :edit to restart jdtls", vim.log.levels.WARN)
	else
		vim.cmd.edit()
	end
end

---@param client vim.lsp.Client
local function on_attach(client)
	-- Disable every provider that is not needed, so Neovim never requests
	-- them from the server. Completion is deliberately kept.
	for _, provider in ipairs({
		"semanticTokensProvider",
		"signatureHelpProvider",
		"codeLensProvider",
		"inlayHintProvider",
		"documentHighlightProvider",
	}) do
		client.server_capabilities[provider] = nil
	end
end

---Installed JDKs and runtime settings, discovered once per session. Installing
---a new JDK requires a restart to refresh the cache.
---@type { runtimes: JavaJdk[], server_jdk: string }?
local jdk_cache

---@return { runtimes: JavaJdk[], server_jdk: string }?
local function discover_jdk()
	if jdk_cache then
		return jdk_cache
	end

	local jvm_dir = "/usr/lib/jvm"

	---Installed JDK paths indexed by major version.
	---@type table<integer, string>
	local installed = {}

	if vim.fn.isdirectory(jvm_dir) == 1 then
		for name in vim.fs.dir(jvm_dir) do
			local version = tonumber(name:match("^java%-(%d+)%-openjdk"))
			if version and version >= 8 and version <= 25 then
				installed[version] = jvm_dir .. "/" .. name
			end
		end
	end

	---@type JavaJdk[]
	local runtimes = {}

	---JDK used to run the server itself, which is the highest installed version
	---that is 21 or newer.
	---@type string?
	local server_jdk
	local server_version = 0

	for version, path in pairs(installed) do
		table.insert(runtimes, { name = version == 8 and "JavaSE-1.8" or ("JavaSE-" .. version), path = path })
		if version >= 21 and version > server_version then
			server_jdk, server_version = path, version
		end
	end

	if not server_jdk then
		return
	end

	jdk_cache = { runtimes = runtimes, server_jdk = server_jdk }
	return jdk_cache
end

---Start jdtls for the buffer, or reuse the client of its project root.
---Notifies instead of raising when the server or a JDK 21+ is missing.
---@param bufnr? integer Defaults to the current buffer.
function M.start(bufnr)
	if not require("language").enabled() then
		return
	end

	if vim.fn.isdirectory(pkg .. "/jdtls") == 0 then
		vim.notify("Run :MasonInstall jdtls", vim.log.levels.WARN)
		return
	end

	local jdk = discover_jdk()
	if not jdk then
		vim.notify("jdtls requires a JDK 21+ in /usr/lib/jvm", vim.log.levels.ERROR)
		return
	end

	local root = M.root(bufnr)
	local workspace = workspace_of(root)

	local cmd = {
		mason .. "/bin/jdtls",
		"--jvm-arg=-Xmx2g",
		"--jvm-arg=-XX:+UseSerialGC",
		"-data",
		workspace,
	}

	local lombok = pkg .. "/jdtls/lombok.jar"
	if vim.uv.fs_stat(lombok) then
		table.insert(cmd, 2, "--jvm-arg=-javaagent:" .. lombok)
	end

	-- Dynamic file watching is expensive on large repositories.
	local capabilities = vim.lsp.protocol.make_client_capabilities()
	capabilities.workspace.didChangeWatchedFiles.dynamicRegistration = false

	local config = {
		cmd = cmd,
		cmd_env = { JAVA_HOME = jdk.server_jdk },
		root_dir = root,
		capabilities = capabilities,
		on_attach = on_attach,
		flags = { debounce_text_changes = 800 },
		settings = {
			java = {
				-- Required for the server to compile and publish diagnostics.
				autobuild = { enabled = true },
				completion = {
					enabled = true,
					guessMethodArguments = true,
					favoriteStaticMembers = {
						"org.junit.jupiter.api.Assertions.*",
						"org.mockito.Mockito.*",
					},
				},
				format = { enabled = false },
				signatureHelp = { enabled = false },
				referencesCodeLens = { enabled = false },
				implementationsCodeLens = { enabled = false },
				maxConcurrentBuilds = 1,
				compile = { nullAnalysis = { mode = "disabled" } },
				configuration = {
					runtimes = vim.deepcopy(jdk.runtimes),
					updateBuildConfiguration = "automatic",
				},
				maven = { downloadSources = true },
				project = {
					resourceFilters = {
						"node_modules",
						".git",
						".gradle",
						"target",
						"build",
						"out",
					},
				},
			},
		},
		-- Required for go-to-definition into library classes (jdt:// URIs).
		init_options = {
			extendedClientCapabilities = require("jdtls").extendedClientCapabilities,
		},
	}

	require("jdtls").start_or_attach(config)
end

-- The JVM stops with its last buffer, so it does not idle for the rest of the
-- session. Switching buffers keeps it, since the buffer stays loaded and
-- attached.
vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
	group = vim.api.nvim_create_augroup("JavaLspLifecycle", { clear = true }),
	desc = "Java: stop jdtls when its last buffer is closed",
	callback = function()
		-- The buffer detaches after the event, so the check is deferred.
		vim.schedule(function()
			for _, client in ipairs(vim.lsp.get_clients({ name = "jdtls" })) do
				if next(client.attached_buffers) == nil then
					client:stop()
				end
			end
		end)
	end,
})

-- Reload the project configuration when a build file is saved.
vim.api.nvim_create_autocmd("BufWritePost", {
	group = vim.api.nvim_create_augroup("JavaBuildFile", { clear = true }),
	pattern = { "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle", "settings.gradle.kts" },
	callback = M.update_project,
	desc = "Java: reload project configuration when a build file is saved",
})

return M
