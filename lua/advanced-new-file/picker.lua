local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local conf = require("telescope.config").values
local finders = require("telescope.finders")
local pickers = require("telescope.pickers")

---@class AdvancedNewFilePicker
local M = {}

---Return a list of subdirectories under `cwd`, always including `"."`.
---@param cwd string
---@param exclude_dirs string[] Directory names or patterns to exclude.
---@return string[]
local function get_directories(cwd, exclude_dirs)
	local dirs = { "." }
	local cmd

	if vim.fn.executable("fd") == 1 then
		cmd = { "fd", "--type", "d", "--hidden" }
		for _, pattern in ipairs(exclude_dirs) do
			table.insert(cmd, "--exclude")
			table.insert(cmd, pattern)
		end
		table.insert(cmd, ".")
		table.insert(cmd, cwd)
	else
		cmd = { "find", cwd, "-type", "d" }
		for _, pattern in ipairs(exclude_dirs) do
			table.insert(cmd, "-not")
			table.insert(cmd, "-path")
			table.insert(cmd, "*/" .. pattern)
			table.insert(cmd, "-not")
			table.insert(cmd, "-path")
			table.insert(cmd, "*/" .. pattern .. "/*")
		end
	end

	local result = vim.fn.systemlist(cmd)
	if vim.v.shell_error ~= 0 then
		vim.notify("advanced-new-file: failed to list directories", vim.log.levels.ERROR)
		return dirs
	end

	for _, path in ipairs(result) do
		local rel = vim.fs.relpath(cwd, path)
		if rel and rel ~= "" and rel ~= "." then
			table.insert(dirs, rel)
		end
	end

	return dirs
end
---Normalize user input by stripping leading slashes.
---@param input string
---@return string
local function normalize_input(input)
	return (input:gsub("^/+", ""))
end

---Create a file or nested folders under `base_dir` based on `raw_input`.
---@param base_dir string Absolute path to the selected directory.
---@param raw_input string Relative path entered by the user.
local function create_path(base_dir, raw_input)
	local rel_path = normalize_input(vim.trim(raw_input))
	if rel_path == "" then
		return
	end

	local is_dir = rel_path:sub(-1) == "/"
	local target = vim.fs.normalize(vim.fs.joinpath(base_dir, rel_path))

	if is_dir then
		if vim.fn.mkdir(target, "p") == 1 then
			vim.notify("Created directory: " .. target, vim.log.levels.INFO)
		else
			vim.notify("advanced-new-file: failed to create directory " .. target, vim.log.levels.ERROR)
		end
		return
	end

	local parent_dir = vim.fs.dirname(target)
	if vim.fn.isdirectory(parent_dir) == 0 then
		if vim.fn.mkdir(parent_dir, "p") == 0 then
			vim.notify("advanced-new-file: failed to create parent directory " .. parent_dir, vim.log.levels.ERROR)
			return
		end
	end

	if vim.fn.filereadable(target) == 0 then
		local file, err = io.open(target, "w")
		if not file then
			vim.notify(
				"advanced-new-file: failed to create file (" .. (err or "unknown error") .. ")",
				vim.log.levels.ERROR
			)
			return
		end
		file:close()
	end

	vim.cmd.edit(vim.fn.fnameescape(target))
end

---Open the Telescope directory picker, then prompt for the new file or folder path.
---@param opts? table Optional Telescope picker options.
function M.open(opts)
	opts = opts or {}
	local cwd = vim.fn.getcwd()
	local exclude_dirs = opts.exclude_dirs or { ".git", "node_modules" }
	local directories = get_directories(cwd, exclude_dirs)

	pickers
		.new(opts, {
			prompt_title = "Advanced New File: Select Directory",
			finder = finders.new_table({
				results = directories,
			}),
			sorter = conf.generic_sorter(opts),
			attach_mappings = function(prompt_bufnr)
				actions.select_default:replace(function()
					local selection = action_state.get_selected_entry()
					actions.close(prompt_bufnr)

					if not selection then
						return
					end

					local selected_rel = selection[1]
					local base_dir = selected_rel == "." and cwd or vim.fs.joinpath(cwd, selected_rel)
					local prompt_label = string.format("Create in %s/: ", selected_rel)

					vim.ui.input({ prompt = prompt_label }, function(input)
						if input then
							create_path(base_dir, input)
						end
					end)
				end)

				return true
			end,
		})
		:find()
end

return M
