# INSTRUCTIONS.md — advanced-new-file.nvim

## 1. Project Overview

**advanced-new-file** is a Neovim plugin inspired by the VS Code extension
[`patbenatar.advanced-new-file`](https://marketplace.visualstudio.com/items?itemName=patbenatar.advanced-new-file).

It uses [`telescope.nvim`](https://github.com/nvim-telescope/telescope.nvim) to
fuzzy-find directories and paths inside the current workspace, allowing users to
create new files and nested folders directly from the picker prompt.

### Core User Flows
1. **Create a file in the selected directory:**
   Type `filename.ext` → creates `<selected_dir>/filename.ext` and opens it in a buffer.
2. **Create nested folders only:**
   Type a trailing slash `some/path/` (or `/some/path/`) → creates `<selected_dir>/some/path/` without opening a file.
3. **Create nested folders and a file:**
   Type `some/path/filename.ext` or `/some/path/filename.ext` → creates any missing parent directories under `<selected_dir>` and creates + opens `filename.ext`.
4. **Existing files:**
   If the target file already exists, simply open it in a buffer without overwriting it.

> **Path resolution rule:** A leading slash (`/`) is stripped and treated identically to a relative path—it always resolves from the directory selected in Telescope, never from the filesystem root.

### Environment & Dependencies
- **Neovim:** `v0.13.0`
- **Lua:** `5.5.1` *(Note: Neovim's embedded runtime is typically LuaJIT / Lua 5.1—avoid Lua 5.5-only syntax if targeting standard Neovim builds.)*
- **Required plugin:** `nvim-telescope/telescope.nvim`
- **Peer dependency:** `nvim-lua/plenary.nvim` (bundled with Telescope)

### Audience
These instructions are written for **both AI coding assistants and human contributors**. Follow the conventions and constraints in this document when adding features, fixing bugs, or refactoring.

---

## 2. Directory Structure & Architecture

Keep the layout minimal. Do **not** split code into separate files just to hold a single function—only create a new module when it has a clear, distinct responsibility.

```text
advanced-new-file.nvim/
├── docs/
│   ├── INSTRUCTIONS.md         # Contributor & AI assistant guidelines
│   └── advanced-new-file.txt   # Vim help documentation (:help advanced-new-file)
├── lua/
│   └── advanced-new-file/
│       ├── init.lua            # Public API: setup(opts), open(), config defaults
│       └── picker.lua          # Telescope picker, path handling, & file/folder creation
├── plugin/
│   └── advanced-new-file.lua   # Registers the :AdvancedNewFile user command
└── README.md
```

### Module Responsibilities
- **`lua/advanced-new-file/init.lua`**: Stores default options (including the customizable global keymap), merges user config via `setup(opts)`, sets up the keymap, and exposes `open()`.
- **`lua/advanced-new-file/picker.lua`**: Builds the Telescope directory picker, normalizes user input (strips leading `/`), creates missing directories/files, and opens new or existing files.
- **`plugin/advanced-new-file.lua`**: Defines the `:AdvancedNewFile` user command without heavy work or side effects on startup.
- **`docs/`**: Contains this `INSTRUCTIONS.md` and Vim help docs (`advanced-new-file.txt`).

---

## 3. Configuration & Coding Conventions

### Configuration (`setup(opts)`)
- Default global keymap to open the picker: **`<leader>an`**.
- Users must be able to customize or disable the keymap (e.g., via `opts.keymap = "<leader>..."` or `false`).
- Merge user options cleanly into defaults using `vim.tbl_deep_extend("force", defaults, opts or {})`.
- Calling `setup()` must be optional—running `:AdvancedNewFile` should still work with sensible defaults.

### Code Style & Principles
- **Simplicity first:** Write straightforward, readable Lua. Avoid unnecessary abstractions, wrapper classes, or single-function files.
- **LuaDoc annotations:** Document public functions, config tables, and non-trivial helpers using standard LuaDoc / LuaLS annotations (`---@class`, `---@field`, `---@param`, `---@return`).
- **Safety on filesystem operations:**
  - Strip any leading `/` from user input so paths always resolve relative to the selected Telescope directory.
  - Detect a trailing `/` to mean "create folder(s) only" (do not open a buffer).
  - Create missing parent directories with `vim.fn.mkdir(dir, "p")`.
  - Never overwrite an existing file—if it already exists, simply open it.
- **User feedback:** Use `vim.notify()` for clear, concise messages on errors or when folders are created.

---

## 4. Workflow & Documentation Rules

- **Keep docs in sync:** Update `docs/advanced-new-file.txt` and `README.md` whenever commands, options, or default keymaps change.
- **No unrequested scaffolding:** Do not add test suites, CI configs, or extra modules unless explicitly requested.
- **Minimal changes:** When modifying existing code, stick strictly to the task at hand and match the style of surrounding code.