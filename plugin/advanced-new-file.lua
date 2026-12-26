-- Register the :AdvancedNewFile user command with minimal startup overhead.
vim.api.nvim_create_user_command("AdvancedNewFile", function()
	require("advanced-new-file").open()
end, {
	desc = "Fuzzy-find a directory with Telescope and create a new file or folder",
})
