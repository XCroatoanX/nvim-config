# nvim-config
My custom, high-performance Neovim configuration built with native packages.

![Neovim Screenshot](https://github.com/XCroatoanX/nvim-config/blob/master/nvim-screenshot.png?raw=true)

## Prerequisites

For this configuration to run flawlessly, ensure the following native binaries are pre-installed on your system:

* Core Builders: git, rust (cargo), and system build essentials (base-devel or build-essential) for compiling native extensions.
* System Finders: fd (modern find tool) and ripgrep (rg for live grepping).
* Git Interface: lazygit
* Font: A patched Nerd Font (e.g., Fira Code Nerd Font) to render structural symbols and file icons properly.

## Installation & Setup

1. Make sure you have Neovim (v0.12+) installed.
2. Clone this repository directly into your Neovim configuration directory:

   Linux / macOS:
   git clone [https://github.com/XCroatoanX/nvim-config.git](https://github.com/XCroatoanX/nvim-config.git) ~/.config/nvim/

   Windows:
   git clone [https://github.com/XCroatoanX/nvim-config.git](https://github.com/XCroatoanX/nvim-config.git) ~/AppData/Local/nvim/

3. Open Neovim. The native package architecture (vim.pack) will automatically fetch, link, and compile required plugin libraries (including compiling the ultra-fast Rust fuzzy-matching engine for blink.cmp).

---

## Component Cheatsheet

### 📂 File Management (nvim-tree)
* Ctrl + e : Toggle file tree sidebar explorer.
* a : Create a new file or directory inside the active folder.
* r : Rename a file or folder.
* Enter : Open selected file or expand directory tree.

### 🔍 Search & Discovery (telescope.nvim & snacks.nvim)
* <leader>ff : Find files (automatically anchored to the project root directory).
* <leader>fg : Live grep search string across the project.
* <leader>fb : List active open buffers.
* <leader>fo : Show recently opened files history.
* <leader>fh : Search native Neovim help tags.

### 🤖 AI Engineering (opencode.nvim & Native Copilot)
* <leader>oa : Ask Opencode an LLM question about the active context buffer (@this).
* <leader>ox : Open the interactive action selection menu.
* Ctrl + . : Toggle the integrated Opencode processing terminal panel.
* go / goo : Add an operator range or targeted line directly into the context pool.
* Shift + Ctrl + u / Shift + Ctrl + d : Scroll the AI feedback panel up or down.
* <a-a> : (Inside Snacks Picker) Stream selected files straight to your active AI session.

> Copilot Configuration: Run :LspCopilotSignIn within any active workspace buffer to authenticate your connection. Run :LspCopilotSignOut to disconnect.

### ⚡ Autocompletion (blink.cmp)
* <CR> : Accept highlighted autocompletion entry.
* <Tab> / <S-Tab> : Step forward or step backward through active completion choices and snippets.

### 🎨 Greeter (alpha.nvim)
* Shown automatically when Neovim starts with no file argument. Press the shortcut key or press Enter on a button:
* f : Find file (Telescope) · r : Recent files (Telescope) · g : Live grep (Telescope)
* n : New file · o : Open project (browse for a folder) · p : Manage plugins (vim.pack) · q : Quit
* h (or <leader>ah) : Change header image — cycles through the art files in `ascii/` (alpha-ascii.nvim). One is picked at random on startup.
* 📁 Recent Projects: the projects you've worked in recently (detected via project root markers), newest first.
  Press 1..6 to open one — it cds into the project and opens the file explorer.
  Tracked automatically as you switch projects and persisted in `<state>/projects.json`.

#### Adding a new header image
Any `.lua` art file placed in `ascii/` is picked up on the next start — no config change needed. The files are generated from images with [img2art](https://github.com/Asthestarsfalll/img2art).

1. Install img2art once:
   ```sh
   uv tool install img2art
   ```
2. Convert a picture straight into the `ascii/` folder:
   ```sh
   img2art ~/Pictures/mypic.png --scale 0.1 --threshold 120 --alpha --quant 16 --save-raw ~/.config/nvim/ascii/mypic.lua
   ```
3. Open Neovim and press h on the greeter to cycle to it.

Flags:
* `--alpha` : Required. Writes the colored Lua format the greeter needs.
* `--scale` : Final size of the art — the one to tune (see below).
* `--quant 16` : Number of color levels. Keeps the file small; raise it for more color fidelity.
* `--threshold` : Brightness cutoff (0–255) for which pixels become dots. Adjust if the art looks too empty or too filled in.

Criteria:
* File name must end in `.lua` and not be `init.lua`. The name without the extension is the header's name.
* The file must end with `return { header = header }` (add the line if img2art did not write it).
* Size: the existing images are about 108 columns by 18 rows. Much taller than ~20 rows pushes the menu off screen; wider than the terminal gets cut off.
* Picking `--scale`: the art is drawn in braille characters, each covering roughly 2×4 pixels, so aim for a scaled image of about 216×72 pixels — `--scale` ≈ 216 ÷ image width. A wide (about 3:1) crop works best.
* High-contrast pictures with a simple or dark background convert best; fine detail is lost at this size.

To pin one image instead of a random one, set `header = "mypic"` (instead of `"random"`) in `lua/plugins/alpha.lua`.

### 🌳 Structural Code Control (Treesitter)
* Ctrl + Space : Initialize target selection scope / Expand active node context outward.

### 🛠️ Diagnostics & Code Health (trouble.nvim)
* <leader>xx : Toggle the aggregate global diagnostics layout panel.
* <leader>xX : Filter diagnostics down strictly to the local active buffer file.
* <leader>xq : Toggle local quickfix output list.

### ⚙️ Package Management & LSP Configuration (mason.nvim)
* Execute :Mason to open the package server controller.
* LSP setups are automatically wired up to track active packages via mason-lspconfig.

### 📦 Plugin Management (pack-ui.nvim)
* <leader>p : Open the vim.pack management menu (which-key).
* <leader>ps : Read-only overview of every managed plugin (press r inside to check remotes).
* <leader>pU : Check and apply every available plugin update.
* :PackStatus / :PackUpdate / :PackUpdateAll : The same actions as commands.

### 🚀 Miscellaneous Utilities
* <leader>lg : Open floating lazygit UI interface context.
* + / - : Increment or decrement the numbers positioned under your editing cursor.
