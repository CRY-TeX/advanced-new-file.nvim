# advanced-new-file.nvim

A minimal Neovim plugin inspired by the VS Code extension [`patbenatar.advanced-new-file`](https://marketplace.visualstudio.com/items?itemName=patbenatar.advanced-new-file). It uses [`telescope.nvim`](https://github.com/nvim-telescope/telescope.nvim) to fuzzy-find directories in your workspace and lets you create new files or nested folders directly from a prompt.

![advanced-new-file.nvim screenshot](assets/advanced-new-file.png)

## Requirements

- Neovim (`v0.13.0` target)
- [`nvim-telescope/telescope.nvim`](https://github.com/nvim-telescope/telescope.nvim)
- [`nvim-lua/plenary.nvim`](https://github.com/nvim-lua/plenary.nvim)
- Optional: [`fd`](https://github.com/sharkdp/fd) (automatically falls back to `find`)

## Installation

Install with [`lazy.nvim`](https://github.com/folke/lazy.nvim):

```lua
return {
  "CRY-TeX/advanced-new-file.nvim",
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
  },
  opts = {
    -- Optional: customize defaults
    -- keymap = "<leader>an",
    -- exclude_dirs = { ".git", "node_modules" },
  },
}
```


## Usage

Run `:AdvancedNewFile` or press `<leader>an` (default) in normal mode:

1. Fuzzy-find a directory in your workspace (select `.` for the workspace root) and press `<CR>`.
2. Enter the path you want to create:
* `filename.ext` → creates `<selected_dir>/filename.ext` and opens it in a buffer.
* `some/path/` → creates `<selected_dir>/some/path/` without opening a buffer.
* `some/path/filename.ext` or `/some/path/filename.ext` → creates any missing parent directories, creates the file, and opens it.



> **Note:** Leading slashes (`/`) are stripped and always resolve relative to the selected Telescope directory. If the target file already exists, it is opened without being overwritten.

## Configuration

Calling `setup()` is optional if you only use `:AdvancedNewFile`.

```lua
require("advanced-new-file").setup({
  -- Global normal-mode keymap (set to `false` to disable)
  keymap = "<leader>an",

  -- Directories to exclude from the Telescope picker
  exclude_dirs = { ".git", "node_modules" },
})

```

## License

This project is licensed under the [MIT License](https://www.google.com/search?q=LICENSE).

