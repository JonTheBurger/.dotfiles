--[[ TO DEBUG NEOVIM:
1. Open a Neovim instance (instance A)
2. Launch the DAP server with (A): <leader>dN
   (AKA :lua require"osv".launch({port=8086}))
3. Open another Neovim instance (instance B)
4. Open `util.lua` (B)
5. Place a breakpoint on line 30 using (B): <F9>
   (AKA :lua require"dap".toggle_breakpoint())
6. Connect the DAP client using (B): <F5>
   (AKA :lua require"dap".continue())
7. Run `util.lua` in the other instance (A):
  :luafile util.lua
8. The breakpoint should hit and freeze the instance (B)
--]]

---@module "lazy"
---@type LazyPluginSpec[]
return {
  {
    -- https://github.com/mfussenegger/nvim-dap
    "mfussenegger/nvim-dap",
    enabled = not vim.g.vscode,
    dependencies = {
      { "jbyuki/one-small-step-for-vimkind" },
      { "nvim-neotest/nvim-nio" },
      { "theHamsta/nvim-dap-virtual-text" },
    },
    keys = {
      -- stylua: ignore start
      { "<leader>dN",  function() require("osv").launch({ port = 8086, log=true }) end,   desc = "Launch nvim Server", },
      { "<leader>dj",  function() require("dap").up() end,                                desc = "Go Up 1 Stack Frame", },
      { "<leader>dk",  function() require("dap").down() end,                              desc = "Go Down 1 Stack Frame", },
      { "<F5>",        function() require("dap").continue() end,                          desc = "Continue", },
      { "<F6>",        function() require("dap").run_to_cursor() end,                     desc = "Run to Cursor", },
      { "<F8>",        function() require("dap").set_breakpoint(vim.fn.input( "󰯲 ")) end, desc = "Conditional Breakpoint", },
      { "<F9>",        function() require("dap").toggle_breakpoint() end,                 desc = "Toggle Breakpoint", },
      { "<F10>",       function() require("dap").step_over() end,                         desc = "Step Over", },
      { "<F11>",       function() require("dap").step_into() end,                         desc = "Step In", },
      { "<F12>",       function() require("dap").step_out() end,                          desc = "Step Out", },
      { "<leader>d<F9>", function() require("dap").set_exception_breakpoints({ "Warning", "Error", "Exception", "raised", "uncaught" }) end, desc = "Set Exception Breakpoints", },
      { "[<F9>", function() require("config.fn").bkpt.jump("prev") end,  mode = { "n", "x", "o" }, desc = "Previous Breakpoint" },
      { "]<F9>", function() require("config.fn").bkpt.jump("next") end,  mode = { "n", "x", "o" }, desc = "Next Breakpoint" },
      -- stylua: ignore end
    },
    opts = {
      -- https://github.com/mfussenegger/nvim-dap/wiki/Debug-Adapter-installation
      adapters = {
        gdb = {
          id = "gdb",
          name = "gdb",
          type = "executable",
          command = "gdb",
          args = { "--quiet", "--interpreter=dap" },
        },
        cppdbg = {
          id = "cppdbg",
          name = "cppdbg",
          type = "executable",
          command = tostring(require("config.fn").fs.find_vscode_binary("ms-vscode.cpptools", "OpenDebugAD7")),
        },
        lldb = {
          id = "lldb",
          name = "lldb",
          type = "executable",
          command = "/usr/bin/lldb-dap",
        },
        -- rr = {
        --   id = "rr",
        --   name = "rr",
        --   type = "executable",
        --   command = require("config.fn").fs.find_vscode_node(),
        --   args = {
        --     "-e",
        --     "delete process.env.ELECTRON_RUN_AS_NODE;require(process.argv[1])",
        --     tostring(require("config.fn").fs.find_vscode_binary("farrese.midas", "")),
        --   },
        -- },
        cmake = {
          id = "cmake",
          name = "cmake",
          type = "pipe",
          executable = {
            command = "cmake",
            args = require("config.fn").gbl.cmake_args,
          },
          pipe = "${pipe}",
        },
        -- https://github.com/mfussenegger/nvim-dap/wiki/Debug-Adapter-installation#python
        python = function(callback, config)
          if config.request == "attach" then
            local port = (config.connect or config).port
            local host = (config.connect or config).host or "127.0.0.1"
            callback({
              type = "server",
              port = assert(port, "`connect.port` is required for a python `attach` configuration"),
              host = host,
              options = { source_filetype = "python" },
            })
          else
            callback({
              type = "executable",
              command = "python",
              args = { "-m", "debugpy.adapter" },
              options = { source_filetype = "python" },
              justMyCode = false,
            })
          end
        end,
        -- https://github.com/jbyuki/one-small-step-for-vimkind?tab=readme-ov-file#configuration
        nlua = function(callback, config) callback({ type = "server", host = config.host or "127.0.0.1", port = config.port or 8086 }) end,
        ["local-lua"] = {
          id = "local-lua",
          name = "local-lua",
          type = "executable",
          command = "node",
          args = {
            tostring(
              require("config.fn").fs.find_vscode_binary("tomblind.local-lua-debugger-vscode", "debugAdapter.js")
            ),
          },
        },
      },
      launchers = {
        gdb = {
          name = "gdb: launch",
          type = "gdb",
          request = "launch",
          program = require("config.fn").pick.cxx_exe,
          cwd = "${workspaceFolder}",
          env = { ["NOCOLOR"] = "1" },
          stopOnEntry = false,
          args = {},
          runInTerminal = false,
          setupCommands = {
            {
              text = "-enable-pretty-printing",
              description = "enable pretty printing",
              ignoreFailures = false,
            },
          },
        },
        -- https://github.com/mfussenegger/nvim-dap/wiki/C-C---Rust-(gdb-via--vscode-cpptools)
        cppdbg = {
          name = "cppdbg: launch",
          type = "cppdbg",
          request = "launch",
          program = require("config.fn").pick.cxx_exe,
          cwd = "${workspaceFolder}",
          env = { ["NOCOLOR"] = "1" },
          stopOnEntry = false,
          args = require("config.fn").pick.args,
          runInTerminal = false,
          setupCommands = {
            {
              text = "-enable-pretty-printing",
              description = "enable pretty printing",
              ignoreFailures = false,
            },
          },
        },
        gdbserver = {
          name = "cppdbg: server",
          type = "cppdbg",
          request = "launch",
          cwd = "${workspaceFolder}",
          program = require("config.fn").pick.cxx_exe,
          stopAtEntry = false,
          MIMode = "gdb",
          miDebuggerServerAddress = "localhost:2331",
          miDebuggerPath = "/usr/bin/gdb-multiarch",
          serverLaunchTimeout = 5000,
          postRemoteConnectCommands = {
            {
              text = "monitor reset",
              ignoreFailures = false,
            },
            {
              text = "load",
              ignoreFailures = false,
            },
          },
        },
        lldb = {
          name = "lldb: launch",
          type = "lldb", -- matches the adapter
          request = "launch", -- could also attach to a currently running process
          program = require("config.fn").pick.cxx_exe,
          cwd = "${workspaceFolder}",
          env = { ["NOCOLOR"] = "1" },
          stopOnEntry = false,
          args = {},
          runInTerminal = false,
        },
        -- rr = {
        --   name = "rr",
        --   type = "rr",
        --   request = "launch",
        -- },
        -- CMake https://github.com/mfussenegger/nvim-dap/pull/992
        cmake = {
          name = "cmake: debug",
          type = "cmake",
          request = "launch",
          args = require("config.fn").pick.cmake_args,
        },
        python_file = {
          type = "python",
          request = "launch",
          name = "python launch file",
          program = "${file}",
          args = require("config.fn").pick.args,
          cwd = "${workspaceFolder}",
          -- pythonPath = require("config.fn").os.find_python,
        },
        -- https://github.com/jbyuki/one-small-step-for-vimkind?tab=readme-ov-file#configuration
        nlua = {
          type = "nlua",
          request = "attach",
          name = "Attach to running Neovim instance",
        },
      },
    },
    init = function()
      vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticSignError", linehl = "", numhl = "" })
      vim.fn.sign_define("DapBreakpointCondition", { text = "󰯲", texthl = "DiagnosticSignError", linehl = "", numhl = "" })
      vim.fn.sign_define("DapBreakpointRejected", { text = "ⓧ", texthl = "DiagnosticSignWarn", linehl = "", numhl = "" })
      vim.fn.sign_define("DapLogPoint", { text = "✎", texthl = "DiagnosticSignInfo", linehl = "", numhl = "" })
      vim.fn.sign_define("DapStopped", { text = "→", texthl = "DiagnosticSignWarn", linehl = "DiagnosticSignError", numhl = "DiagnosticSignError" })
    end,
    config = function(_, opts)
      local dap = require("dap")

      dap.adapters = opts.adapters
      dap.configurations = {
        c = {
          opts.launchers.cppdbg,
          opts.launchers.gdbserver,
          opts.launchers.gdb,
          opts.launchers.lldb,
          -- opts.launchers.rr,
        },
        cpp = {
          opts.launchers.cppdbg,
          opts.launchers.gdbserver,
          opts.launchers.gdb,
          opts.launchers.lldb,
          -- opts.launchers.rr,
        },
        cmake = {
          opts.launchers.cmake,
        },
        python = {
          opts.launchers.python_file,
        },
        lua = {
          opts.launchers.nlua,
        },
        -- rust = {
        --   opts.launchers.lldb,
        -- },
      }

      dap.listeners.after.event_initialized["overseer_close"] = function() vim.cmd("silent! OverseerClose") end
      dap.listeners.after.event_stopped["center_view"] = function() vim.cmd("normal! zz") end
      -- dap.listeners.before["event_custom-event-ports-allocated"] = { cortex = function(_session, _body) end }
    end,
  },
  {
    -- https://github.com/jedrzejboczar/nvim-dap-cortex-debug
    "jedrzejboczar/nvim-dap-cortex-debug",
    dependencies = {
      "mfussenegger/nvim-dap",
    },
    opts = {
      debug = false,
      extension_path = vim.fn.expand("~/.vscode-server/extensions/marus25.cortex-debug*"),
      node_path = require("config.fn").fs.find_vscode_node(),
      dapui_rtt = not require("config.prefs").use_dap_view, -- register nvim-dap-ui RTT element
      dap_vscode_filetypes = { "c", "cpp" },
      rtt = {
        buftype = "Terminal", -- 'Terminal' or 'BufTerminal' for terminal buffer vs normal buffer
      },
    },
    config = function(_, opts)
      vim.api.nvim_create_autocmd({ "BufWinEnter", "TermOpen" }, {
        pattern = "cortex-debug://*",
        callback = function(ev)
          vim.defer_fn(function() vim.fn.setbufvar(ev.buf, "&buflisted", 0) end, 100)
        end,
      })

      local cortex = require("dap-cortex-debug")
      cortex.setup(opts)
      local cortex_cfg = cortex.jlink_config({
        name = "cortex: jlink",
        request = "launch",
        cwd = "${workspaceFolder}",
        executable = require("config.fn").pick.cxx_exe,
        gdbPath = vim.fn.exepath("arm-none-eabi-gdb"),
        interface = "swd",
        device = "CY8C6XXA_CM4_CUSTOM",
        rtos = "FreeRTOS",
        runToEntryPoint = "",
        breakAfterReset = false,
        showDevDebugOutput = false,
        -- rttConfig = cortex.rtt_config(0),
      })

      local dap = require("dap")
      dap.configurations.c[#dap.configurations.c + 1] = cortex_cfg
      dap.configurations.cpp[#dap.configurations.cpp + 1] = cortex_cfg
    end,
  },
  {
    "igorlfs/nvim-dap-view",
    enabled = require("config.prefs").use_dap_view and not vim.g.vscode,
    lazy = false,
    version = "1.*",
    keys = {
      -- stylua: ignore start
      { "<leader>dx", function() require("dap").terminate() require("dap-view").close() end, desc = "Terminate", },
      { "<leader>dw", "<cmd>DapViewWatch<CR>",                                        desc = "Add symbol under cursor to watches", },
      { "_d",         function() require("dap-view").toggle() end,                    desc = "Toggle Debugger", },
      { "<leader>ds", function() require("dap-view").show_view("scopes") end,         desc = "Show view scopes", },
      { "<leader>dS", function() require("dap-view").jump_to_view("scopes") end,      desc = "Jump view scopes", },
      { "<leader>db", function() require("dap-view").show_view("breakpoints") end,    desc = "Show view breakpoints", },
      { "<leader>dB", function() require("dap-view").jump_to_view("breakpoints") end, desc = "Jump view breakpoints", },
      { "<leader>de", function() require("dap-view").show_view("exceptions") end,     desc = "Show view exceptions", },
      { "<leader>dE", function() require("dap-view").jump_to_view("exceptions") end,  desc = "Jump view exceptions", },
      { "<leader>dW", function() require("dap-view").jump_to_view("watches") end,     desc = "Jump view watches", },
      { "<leader>dt", function() require("dap-view").show_view("threads") end,        desc = "Show view threads", },
      { "<leader>dT", function() require("dap-view").jump_to_view("threads") end,     desc = "Jump view threads", },
      { "<leader>dr", function() require("dap-view").show_view("repl") end,           desc = "Show view repl", },
      { "<leader>dR", function() require("dap-view").jump_to_view("repl") end,        desc = "Jump view repl", },
      { "<leader>dc", function() require("dap-view").show_view("console") end,        desc = "Show view console", },
      { "<leader>dC", function() require("dap-view").jump_to_view("console") end,     desc = "Jump view console", },
      -- stylua: ignore end
    },
    ---@module 'dap-view'
    ---@type dapview.Config
    opts = {
      winbar = {
        show = true,
        sections = { "console", "watches", "scopes", "breakpoints", "threads", "repl", "exceptions", "disassembly", "gdbserver" },
        default_section = "threads",
        show_keymap_hints = true,
        separators = nil,
        base_sections = {
          breakpoints = { label = " Bkp", keymap = "B" },
          scopes = { label = "󱡠 Sco", keymap = "S" },
          exceptions = { label = "󱐋 Exc", keymap = "E" },
          watches = { label = " Wtch", keymap = "W" },
          threads = { label = "  Thrd", keymap = "T" },
          repl = { label = "  REPL", keymap = "R" },
          sessions = { label = "  Sess", keymap = "K" },
          console = { label = " Con", keymap = "C" },
        },
        -- https://igorlfs.github.io/nvim-dap-view/custom-views
        custom_sections = {
          gdbserver = {
            label = " GDB",
            keymap = "Z",
            action = function() end,
            buffer = function()
              local buf = -1
              for _, b in ipairs(vim.api.nvim_list_bufs()) do
                if vim.api.nvim_buf_get_name(b):match("gdb%-server%-console") then
                  buf = b
                  break
                end
              end
              if buf == -1 then
                buf = vim.api.nvim_create_buf(true, false)
                vim.api.nvim_buf_set_lines(buf, 0, 0, false, { "No GDB Server Detected" })
              end

              vim.keymap.set("n", "<", function() require("dap-view").navigate({ count = -1, wrap = true, type = "views" }) end, { buf = buf })
              vim.keymap.set("n", ">", function() require("dap-view").navigate({ count = 1, wrap = true, type = "views" }) end, { buf = buf })
              vim.keymap.set("n", "?", "g?", { buf = buf, remap = true })
              return buf
            end,
          },
        },
        controls = {
          enabled = true,
          position = "right",
          buttons = {
            "play",
            -- "step_into",
            -- "step_over",
            "step_out",
            "step_back",
            "run_last",
            "terminate",
            "disconnect",
          },
          custom_buttons = {},
        },
      },
      windows = {
        size = 0.25,
        position = "below",
        terminal = {
          size = 0.5,
          position = "left",
          -- List of debug adapters for which the terminal should be ALWAYS hidden
          hide = {},
        },
      },
      help = {
        border = nil,
      },
      render = {
        -- https://igorlfs.github.io/nvim-dap-view/custom-formatting
        threads = {
          format = function(name, lnum, path)
            local value = name:gsub("%(anonymous namespace%)", "?")
            value = value:gsub("::v%d::", "::")
            return {
              { text = value },
              { text = path, hl = "FileName", separator = ":" },
              { text = lnum, hl = "LineNumber" },
            }
          end,
        },
      },
      virtual_text = {
        enabled = true,
        format = function(variable, _, _)
          local value = variable.value:gsub("%s+", " ") -- strip new lines
          value = value:gsub("%(anonymous namespace%)", "?")
          value = value:gsub("::v%d::", "::")
          return " " .. value
        end,
      },
      switchbuf = "usetab,uselast",
      auto_toggle = false,
      follow_tab = false,
    },
    config = function(_, opts)
      local dapview = require("dap-view")
      dapview.setup(opts)

      local dap = require("dap")
      dap.listeners.after.event_initialized["dapview_config"] = function() dapview.open() end
      dap.listeners.before.event_terminated["dapview_config"] = function() dapview.close() end
      dap.listeners.before.event_exited["dapview_config"] = function() dapview.close() end

      vim.api.nvim_create_autocmd({ "FileType" }, {
        desc = "Buffer local keymaps for DAP View",
        pattern = { "dap-view", "dap-view-term", "dap-repl", "dap-disassembly" },
        callback = function()
          vim.keymap.set("n", "<", function() require("dap-view").navigate({ count = -1, wrap = true, type = "views" }) end, { buf = 0 })
          vim.keymap.set("n", ">", function() require("dap-view").navigate({ count = 1, wrap = true, type = "views" }) end, { buf = 0 })
          vim.keymap.set("n", "?", "g?", { buf = 0, remap = true })
        end,
      })

      vim.api.nvim_set_hl(0, "NvimDapViewFrameCurrent", { link = "DiffAdded" })
    end,
  },
  {
    -- https://github.com/Jorenar/nvim-dap-disasm
    "https://codeberg.org/Jorenar/nvim-dap-disasm.git",
    dependencies = "igorlfs/nvim-dap-view",
    opts = {
      dapview = {
        label = " Disas",
        keymap = "D",
        short_label = " [D]",
      },
    },
  },
  {
    -- https://github.com/rcarriga/nvim-dap-ui
    "rcarriga/nvim-dap-ui",
    enabled = not require("config.prefs").use_dap_view and not vim.g.vscode,
    lazy = false,
    dependencies = {
      { "mfussenegger/nvim-dap" },
    },
    ---@module "dapui.config"
    ---@type dapui.Config
    opts = {
      layouts = {
        {
          position = "left",
          size = 40,
          elements = {
            { id = "breakpoints", size = 0.10 },
            { id = "stacks", size = 0.30 },
            { id = "scopes", size = 0.30 },
            { id = "watches", size = 0.30 },
          },
        },
        {
          position = "bottom",
          size = 10,
          elements = {
            { id = "console", size = 0.20 },
            { id = "repl", size = 0.80 },
          },
        },
      },
    },
    config = function(_, opts)
      local dapui = require("dapui")
      dapui.setup(opts)

      local dap = require("dap")
      dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end
    end,
    keys = {
      -- stylua: ignore start
      { "<leader>dx",  function() require("dap").terminate() require("dapui").close() end,          desc = "Terminate", },
      { "<leader>dw",  function() require("dapui").elements.watches.add() end, mode = { "n", "v" }, desc = "Add symbol under cursor to watches", },
      { "_d",          function() require("dapui").toggle() end,                                    desc = "Toggle Debugger", },
      -- stylua: ignore end
    },
  },
  {
    -- https://github.com/theHamsta/nvim-dap-virtual-text
    "theHamsta/nvim-dap-virtual-text",
    enabled = not require("config.prefs").use_dap_view and not vim.g.vscode,
    opts = {
      display_callback = function(variable, _buf, _stackframe, _node, options)
        local value = variable.value:gsub("%s+", " ") -- strip new lines
        value = value:gsub("%(anonymous namespace%)", "?")
        value = value:gsub("::v%d::", "::")
        if options.virt_text_pos == "inline" then
          return " = " .. value
        else
          return variable.name .. " = " .. value
        end
      end,
    },
  },
}
