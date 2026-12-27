local util = require("util")

-- local mason_core_path = require("mason-core.path")
local mason_dap = require("mason-nvim-dap")

---@class mason_dap.config all sources with no handler get passed here
---@field public name string All the items below are looked up by the adapter name.
---@field public adapters table adapters mapping
---@field public configurations table configurations mapping
---@field public filetypes table filetypes mapping

-- https://github.com/jay-babu/mason-nvim-dap.nvim/blob/main/lua/mason-nvim-dap/mappings/source.lua
mason_dap.setup({
  ensure_installed = {
    "delve",
    "js",
    "python",
  },
  handlers = {
    ---@param config mason_dap.config
    function(config)
      mason_dap.default_setup(config)
    end,
  },
})

-- https://github.com/mfussenegger/nvim-dap/wiki/Debug-Adapter-installation
local dap = require("dap")

local dap_go = require("dap-go")
dap_go.setup({
  delve = {
    path = util.go_path("bin/dlv"),
    initialize_timeout_sec = 20,
    port = "${port}",
    args = {},
    build_flags = "",
    detached = vim.fn.has("win32") == 0,
  },
  tests = {
    verbose = true,
  },
})

local dap_docker = require("dap-docker")
dap_docker.setup({
  docker = {
    -- the path to the executable docker which will be used for debugging.
    -- by default, this is the "docker" executable on your PATH.
    path = "/Applications/Docker.app/Contents/Resources/bin/docker",
    -- builder sets the default builder to be used. If set to nil, it will
    -- default to the default builder from the docker context.
    -- Overridden by a configuration-specific `builder` in the launch configuration.
    builder = nil,
    -- standalone should be set to true if the buildx is being invoked
    -- directly instead of as a plugin. defaults to false.
    -- mostly used for development.
    standalone = false,
  },
})

dap.configurations.docker = {
  {
    type = "dockerfile",
    name = "Build (Cache-Only)",
    request = "launch",
    args = { "-o", "type=cacheonly" },
  },
}

--- Resolves an adapter (or adapter helper) binary on PATH (Mason's bin dir
--- included once mason-nvim-dap has set Mason up), keeping the bare name when
--- it is not installed so the launch error names what is missing.
---@param name string
---@return string
local function adapter_command(name)
  local path = vim.fn.exepath(name)
  return path ~= "" and path or name
end

dap.adapters.lldb = {
  type = "executable",
  command = adapter_command("lldb-dap"),
  name = "lldb",
}

-- bash-debug-adapter (vscode-bash-debug), under the adapter name and with
-- the launch fields mason-nvim-dap uses when the Mason package is installed.
if not dap.adapters.bash then
  dap.adapters.bash = {
    type = "executable",
    command = adapter_command("bash-debug-adapter"),
    name = "bash",
  }
end
local bashdb_dir = vim.fs.joinpath(vim.env.MASON or vim.fs.joinpath(vim.fn.stdpath("data"), "mason"), "opt", "bashdb")

dap.adapters.nlua = function(callback, config)
  callback({ type = "server", host = config.host, port = config.port })
end

-- https://github.com/go-delve/delve/blob/master/Documentation/usage/dlv_dap.md
dap.configurations.go = {
  {
    type = "go",
    -- command = join_path(go_path, "bin", "dlv"),
    name = "Debug",
    request = "launch",
    program = "${file}",
  },
  {
    type = "go",
    name = "Debug Package",
    request = "launch",
    program = "${fileDirname}",
  },
  {
    type = "go",
    name = "Attach",
    mode = "local",
    request = "attach",
    processId = require("dap.utils").pick_process,
  },
  {
    type = "go",
    name = "Debug test",
    request = "launch",
    mode = "test",
    program = "./${relativeFileDirname}",
  },
  {
    type = "go",
    name = "Debug test (legacy?)",
    request = "launch",
    mode = "test",
    program = "${file}",
  },
}

dap.configurations.c = {
  {
    name = "Launch",
    type = "lldb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable:", vim.fn.getcwd() .. "/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
    args = {},
    runInTerminal = false,
    -- postRunCommands = {'process handle -p true -s false -n false SIGWINCH'},
  },
}
dap.configurations.cpp = dap.configurations.c
dap.configurations.rust = {
  {
    name = "Launch",
    type = "lldb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
    args = {},
    runInTerminal = false,
  },
}
dap.configurations.sh = {
  {
    type = "bash",
    request = "launch",
    name = "Bash-Debug (simplest configuration)",
    program = "${file}",
    cwd = "${fileDirname}",
    pathBashdb = vim.fs.joinpath(bashdb_dir, "bashdb"),
    pathBashdbLib = bashdb_dir,
    -- Absolute, as the adapter commands above: the adapter spawns these.
    pathBash = adapter_command("bash"),
    pathCat = adapter_command("cat"),
    pathMkfifo = adapter_command("mkfifo"),
    pathPkill = adapter_command("pkill"),
    env = {},
    args = {},
    terminalKind = "integrated",
  },
}

-- nvim-dap looks configurations up by filetype, and bash scripts open as bash.
dap.configurations.bash = dap.configurations.sh

dap.configurations.lua = {
  {
    type = "nlua",
    request = "attach",
    name = "Attach to running Neovim instance",
    host = function()
      local value = vim.fn.input("Host [127.0.0.1]:")
      if value ~= "" then
        return value
      end
      return "127.0.0.1"
    end,
    port = function()
      local val = tonumber(vim.fn.input("Port:"))
      assert(val, "Please provide a port number")
      return val
    end,
  },
}

local dap_virtual_text = require("nvim-dap-virtual-text")
dap_virtual_text.setup({
  enabled = true,
  enabled_commands = true,
  all_frames = false,
  commented = false,
  highlight_changed_variables = true,
  highlight_new_as_changed = true,
  show_stop_reason = true,
  only_first_definition = true,
  all_references = false,
  -- text_prefix = '',
  -- separator = ',',
  -- error_prefix = '  ',
  -- info_prefix = '  ',
  -- position of virtual text, see `:h nvim_buf_set_extmark()`
  virt_text_pos = "eol",
  virt_lines = false,
  virt_lines_above = true,
  virt_text_win_col = nil, -- position the virtual text at a fixed window column (starting from the first text column) ,
  filter_references_pattern = "<module", -- filter references (not definitions) pattern when all_references is activated (Lua gmatch pattern, default filters out Python modules)
  --- A callback that determines how a variable is displayed or whether it should be omitted
  --- param variable https://microsoft.github.io/debug-adapter-protocol/specification#Types_Variable
  --- @param buf number
  --- param stackframe https://microsoft.github.io/debug-adapter-protocol/specification#Types_StackFrame
  --- @param node userdata tree-sitter node identified as variable definition of reference (see `:h tsnode`)
  --- @return string|nil A text how the virtual text should be displayed or nil, if this variable shouldn't be displayed
  --- @diagnostic disable-next-line: unused-local
  display_callback = function(variable, buf, stackframe, node)
    return variable.name .. " = " .. variable.value
  end,
})

local dapui = require("dapui")
local dapui_default_config = {
  icons = { expanded = "", collapsed = "", current_frame = "" },
  mappings = {
    -- Use a table to apply multiple mappings
    expand = { "<CR>", "<2-LeftMouse>" },
    open = "o",
    remove = "d",
    edit = "e",
    repl = "r",
    toggle = "t",
  },
  element_mappings = {},
  expand_lines = true,
  force_buffers = true,
  layouts = {
    {
      -- You can change the order of elements in the sidebar
      elements = {
        -- Provide IDs as strings or tables with "id" and "size" keys
        {
          id = "scopes",
          size = 0.25, -- Can be float or integer > 1
        },
        { id = "breakpoints", size = 0.25 },
        { id = "stacks", size = 0.25 },
        { id = "watches", size = 0.25 },
      },
      size = 40,
      position = "left", -- Can be "left" or "right"
    },
    {
      elements = {
        "repl",
        "console",
      },
      size = 10,
      position = "bottom", -- Can be "bottom" or "top"
    },
  },
  floating = {
    max_height = nil,
    max_width = nil,
    border = "single",
    mappings = {
      ["close"] = { "q", "<Esc>" },
    },
  },
  controls = {
    enabled = vim.fn.exists("+winbar") == 1,
    element = "repl",
    icons = {
      pause = "",
      play = "",
      step_into = "",
      step_over = "",
      step_out = "",
      step_back = "",
      run_last = "",
      terminate = "",
      disconnect = "",
    },
  },
  render = {
    max_type_length = nil, -- Can be integer or nil.
    max_value_lines = 100, -- Can be integer or nil.
    indent = 1,
  },
}

dapui.setup(dapui_default_config)

-- dapui.setup({
--   icons = {
--     expanded = "▾",
--     collapsed = "▸",
--   },
--   mappings = {
--     expand = { "<CR>", "<2-LeftMouse>" },
--     open = "o",
--     remove = "d",
--     edit = "e",
--     repl = "r",
--     toggle = "t",
--   },
--   element_mappings = {},
--   expand_lines = true,
--   force_buffers = true,
--   layouts = {
--     {
--       elements = {
--         {
--           id = "scopes",
--           size = 0.25,
--         },
--         { id = "breakpoints", size = 0.25 },
--         { id = "stacks",      size = 0.25 },
--         { id = "watches",     size = 00.25 },
--       },
--       size = 300,
--       position = "right", -- "left", "right", "top", "bottom"
--     },
--     {
--       elements = {
--         "repl",
--         "console",
--       },
--       size = 10,
--       position = "bottom",
--     },
--   },
--   floating = {
--     max_height = nil,
--     max_width = nil,
--     border = "rounded", -- "single", "double", "rounded"
--     mappings = {
--       close = { "q", "<Esc>" },
--     },
--   },
--   controls = {
--     enabled = true,
--     element = "",
--   },
--   render = {
--     indent = 2,
--     max_type_length = nil,
--     max_value_lines = nil,
--   },
-- })

dap.listeners.after.event_initialized["dapui_config"] = function()
  local move = function()
    vim.api.nvim_feedkeys("lll", "n", false)
  end

  dapui.open({ layout = 1 })
  vim.defer_fn(move, 500)
end

dap.listeners.before.event_terminated["dapui_config"] = function()
  dapui.close({ layout = 1 })
end

dap.listeners.before.event_exited["dapui_config"] = function()
  dapui.close({ layout = 1 })
end
