---@class AdvancedNewFileConfig
---@field keymap string|false Global normal-mode keymap to open the picker. Set to `false` to disable.
---@field exclude_dirs string[] List of directory names or patterns to exclude from the picker.

---@type AdvancedNewFileConfig
local defaults = {
	keymap = "<leader>an",
	exclude_dirs = { ".git", "node_modules" },
}

---@class AdvancedNewFile
local M = {}

---@type AdvancedNewFileConfig
M.config = vim.deepcopy(defaults)

---Open the Telescope picker to select a base directory and create a new file or folder.
function M.open()
	require("advanced-new-file.picker").open({
		exclude_dirs = M.config.exclude_dirs,
	})
end

---Configure the plugin options and register the default keymap.
---@param opts? AdvancedNewFileConfig
function M.setup(opts)
	M.config = vim.tbl_deep_extend("force", defaults, opts or {})

	if M.config.keymap and M.config.keymap ~= "" then
		vim.keymap.set("n", M.config.keymap, M.open, {
			desc = "Advanced New File: Create file or folder",
			silent = true,
		})
	end
end

return M
