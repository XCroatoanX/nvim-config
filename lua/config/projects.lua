-- Recent projects tracker: records project roots as you work, so the greeter
-- can offer an IDE-style "recent projects" list.
--
-- Persisted to <state>/projects.json, newest first.

local root = require("config.root")

local M = {}

local state_file = vim.fn.stdpath("state") .. "/projects.json"
local MAX_PROJECTS = 10

-- Directory browser settings (used by M.pick)
local MAX_PICKER_DIRS = 3000
local PICKER_MAX_DEPTH = 8
local PICKER_SKIP_DIRS = {
    [".git"] = true,
    [".hg"] = true,
    [".svn"] = true,
    ["node_modules"] = true,
    ["target"] = true,
    [".cache"] = true,
    [".local"] = true,
    [".npm"] = true,
    [".yarn"] = true,
    [".cargo"] = true,
    [".rustup"] = true,
    [".venv"] = true,
    ["venv"] = true,
    ["__pycache__"] = true,
    [".mypy_cache"] = true,
    [".pytest_cache"] = true,
    [".next"] = true,
}

-- Recursively collect directories under `base` as sorted absolute paths.
-- Uses only primitive APIs (glob/isdirectory) so it works on any nvim version.
local function collect_dirs(base, depth, out)
    if depth > PICKER_MAX_DEPTH then
        return out
    end
    local names = {}
    local escaped = vim.fn.fnameescape(base)
    for _, pattern in ipairs({ escaped .. "/*", escaped .. "/.*" }) do
        for _, entry in ipairs(vim.fn.glob(pattern, false, true)) do
            local name = vim.fn.fnamemodify(entry, ":t")
            if name ~= "." and name ~= ".." and not PICKER_SKIP_DIRS[name] then
                names[#names + 1] = entry
            end
        end
    end
    table.sort(names)
    for _, full in ipairs(names) do
        if #out >= MAX_PICKER_DIRS then
            break
        end
        if vim.fn.isdirectory(full) == 1 then
            out[#out + 1] = full
            collect_dirs(full, depth + 1, out)
        end
    end
    return out
end

local projects -- list of absolute paths, newest first

local function normalize(path)
    path = vim.fn.fnamemodify(path, ":p")
    path = path:gsub("/+$", "")
    if path == "" then
        path = "/"
    end
    return path
end

local function load_projects()
    if projects then
        return projects
    end
    projects = {}
    local ok, data = pcall(vim.fn.readfile, state_file)
    if not ok or type(data) ~= "table" then
        return projects
    end
    local ok2, decoded = pcall(vim.json.decode, table.concat(data, "\n"))
    if not ok2 or type(decoded) ~= "table" then
        return projects
    end
    local fresh = {}
    for _, p in ipairs(decoded) do
        if type(p) == "string" and vim.fn.isdirectory(p) == 1 then
            fresh[#fresh + 1] = p
        end
    end
    projects = fresh
    return projects
end

local function save_projects()
    vim.fn.mkdir(vim.fn.stdpath("state"), "p")
    vim.fn.writefile({ vim.json.encode(projects) }, state_file)
end

--- Record a project root as recently used (moves it to the front).
function M.add(path)
    if type(path) ~= "string" or path == "" then
        return
    end
    path = normalize(path)
    if vim.fn.isdirectory(path) ~= 1 then
        return
    end
    load_projects()
    if projects[1] == path then
        return
    end
    for i, p in ipairs(projects) do
        if p == path then
            table.remove(projects, i)
            break
        end
    end
    table.insert(projects, 1, path)
    while #projects > MAX_PROJECTS do
        table.remove(projects)
    end
    save_projects()
end

--- Record the project of a real file buffer.
function M.record(bufnr)
    local buf = bufnr or 0
    if not vim.api.nvim_buf_is_valid(buf) then
        return
    end
    local name = vim.api.nvim_buf_get_name(buf)
    if name == "" then
        return
    end
    if vim.bo[buf].buftype ~= "" or not vim.bo[buf].buflisted then
        return
    end
    if name:match("^/tmp/") or name:match("^/var/tmp/") or name:match("^/dev/") then
        return
    end
    local ok_root, project = pcall(root.get, buf)
    if ok_root and project and project ~= "" then
        M.add(project)
    end
end

--- The n most recent project roots (newest first).
function M.list(n)
    load_projects()
    n = n or 5
    local out = {}
    for i = 1, math.min(n, #projects) do
        out[i] = projects[i]
    end
    return out
end

--- Open a project: cd into it and show the file explorer.
function M.open(path)
    if type(path) ~= "string" then
        return
    end
    path = normalize(path)
    if vim.fn.isdirectory(path) ~= 1 then
        vim.notify("Project not found: " .. path, vim.log.levels.WARN, { title = "Recent projects" })
        return
    end
    M.add(path)
    vim.cmd.tcd(vim.fn.fnameescape(path))

    if vim.fn.exists(":NvimTreeOpen") == 2 then
        local alpha_buf = vim.api.nvim_get_current_buf()
        local ok = pcall(vim.cmd, "NvimTreeOpen")
        if ok then
            -- drop the greeter window; alpha wipes its buffer once undisplayed
            for _, win in ipairs(vim.api.nvim_list_wins()) do
                if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == alpha_buf then
                    pcall(vim.api.nvim_win_close, win, true)
                end
            end
        else
            pcall(require("telescope.builtin").find_files, { cwd = path })
        end
    else
        pcall(require("telescope.builtin").find_files, { cwd = path })
    end
    vim.notify("Project opened: " .. vim.fn.fnamemodify(path, ":t"), vim.log.levels.INFO, { title = "Recent projects" })
end

--- Prompt for a folder path and open it (fallback when the folder scan fails).
local function prompt_path(default)
    local path = vim.fn.input("Open project: ", default, "dir")
    if path ~= "" then
        M.open(vim.fn.fnamemodify(path, ":p"))
    end
end

--- Browse for a folder and open it as a project (IDE-style "Open Folder").
function M.pick()
    local ok_telescope = pcall(require, "telescope")
    if not ok_telescope then
        prompt_path(vim.fn.getcwd() .. "/")
        return
    end

    local finders = require("telescope.finders")
    local pickers = require("telescope.pickers")
    local actions = require("telescope.actions")
    local action_state = require("telescope.actions.state")
    local conf = require("telescope.config").values

    local home = vim.fn.expand("~") -- browse from home so any project is reachable by name
    local ok_walk, dirs = pcall(function()
        return collect_dirs(home, 0, {})
    end)
    if not ok_walk then
        vim.notify("Folder scan error: " .. tostring(dirs), vim.log.levels.ERROR, { title = "Open project" })
        prompt_path(home .. "/")
        return
    end
    if #dirs == 0 then
        vim.notify("No folders found under " .. home, vim.log.levels.WARN, { title = "Open project" })
        prompt_path(home .. "/")
        return
    end
    local results = dirs

    pickers.new({}, {
        prompt_title = "Open project (folder)",
        finder = finders.new_table({
            results = results,
            entry_maker = function(entry)
                return {
                    value = entry,
                    ordinal = entry,
                    display = vim.fn.fnamemodify(entry, ":~"),
                }
            end,
        }),
        sorter = conf.generic_sorter({}),
        previewer = false,
        attach_mappings = function(prompt_bufnr, _map)
            actions.select_default:replace(function()
                local selection = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                if selection then
                    M.open(selection.value or selection[1])
                end
            end)
            return true
        end,
    }):find()
end

-- ---------------------------------------------------------------------------
-- Tracking
-- ---------------------------------------------------------------------------
local augroup = vim.api.nvim_create_augroup("RecentProjects", { clear = true })

-- Record the project of the file(s) opened at startup
vim.api.nvim_create_autocmd("VimEnter", {
    group = augroup,
    callback = function()
        if vim.fn.argc() > 0 then
            M.record(0)
        end
    end,
})

-- Record the project whenever a real file buffer is entered
vim.api.nvim_create_autocmd("BufEnter", {
    group = augroup,
    callback = function(args)
        M.record(args.buf)
    end,
})

-- Record directory changes (e.g. :cd, :tcd, opening a project)
vim.api.nvim_create_autocmd("DirChanged", {
    group = augroup,
    callback = function()
        M.add(vim.fn.getcwd())
    end,
})

return M
