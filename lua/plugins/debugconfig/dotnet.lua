require('dap').set_log_level('TRACE')

return function()
  local dap = require("dap")
  local dapui = require("dapui")

  -- Ruta de netcoredbg instalado por Mason (Windows)
  local netcoredbg_path =
      vim.fn.stdpath('data') ..
      "\\mason\\packages\\netcoredbg\\netcoredbg\\netcoredbg.exe"

  if vim.fn.filereadable(netcoredbg_path) ~= 1 then
    vim.notify(
      "ERROR: netcoredbg.exe not found:\n" .. netcoredbg_path,
      vim.log.levels.ERROR
    )
    return
  end

  ---------------------------------------------------------------------------
  -- ADAPTER
  ---------------------------------------------------------------------------
  dap.adapters.coreclr = {
    type = "executable",
    command = netcoredbg_path,
    args = { "--interpreter=vscode" },
  }

  ---------------------------------------------------------------------------
  -- DAP UI
  ---------------------------------------------------------------------------
  dap.listeners.before.attach.dapui_config = function()
    dapui.open()
  end

  dap.listeners.before.launch.dapui_config = function()
    dapui.open()
  end

  dap.listeners.before.event_terminated.dapui_config = function()
    dapui.close()
  end

  dap.listeners.before.event_exited.dapui_config = function()
    dapui.close()
  end

  ---------------------------------------------------------------------------
  -- HELPERS
  ---------------------------------------------------------------------------

  -- Seleccionar .csproj del monorepo
  local function pick_csproj()
    local cwd = vim.fn.getcwd()
    local projects = vim.fn.glob(cwd .. "/**/*.csproj", true, true)

    if #projects == 0 then
      vim.notify("No .csproj found in repository", vim.log.levels.ERROR)
      return nil
    end

    local items = { "Select project:" }
    for i, p in ipairs(projects) do
      table.insert(items, string.format(
        "%d. %s",
        i,
        vim.fn.fnamemodify(p, ":~:.")
      ))
    end

    local choice = vim.fn.inputlist(items)
    if choice < 1 or choice > #projects then
      return nil
    end

    return projects[choice]
  end

  -- Obtener DLL a partir del .csproj
  local function csproj_to_dll(csproj)
    local project_dir = vim.fn.fnamemodify(csproj, ":h")
    local project_name = vim.fn.fnamemodify(csproj, ":t:r")

    local dlls = vim.fn.glob(
      project_dir .. "/bin/Debug/**/" .. project_name .. ".dll",
      true,
      true
    )

    return dlls[1]
  end

  ---------------------------------------------------------------------------
  -- CONFIGURACIÓN DEBUG
  ---------------------------------------------------------------------------
  dap.configurations.cs = {
    {
      type = "coreclr",
      name = "Launch .NET project (monorepo)",
      request = "launch",

      program = function()
        local csproj = pick_csproj()
        if not csproj then return nil end

        vim.notify("Building:\n" .. csproj, vim.log.levels.INFO)

        local build_cmd = string.format('dotnet build "%s"', csproj)
        local result = vim.fn.system(build_cmd)

        if vim.v.shell_error ~= 0 then
          vim.notify("Build failed:\n" .. result, vim.log.levels.ERROR)
          return nil
        end

        local dll = csproj_to_dll(csproj)
        if not dll then
          vim.notify("DLL not found after build", vim.log.levels.ERROR)
          return nil
        end

        vim.notify("Running:\n" .. dll, vim.log.levels.INFO)
        return dll
      end,

      cwd = function()
        return vim.fn.getcwd()
      end,

      stopAtEntry = false,
      console = "integratedTerminal",
      exceptionBreakpointFilters = {
        {
          filter = "user-unhandled",
          label = "Unhandled Exceptions",
          default = true,
        },
        {
          filter = "user-handled",
          label = "Handled Exceptions",
          default = false,
        },
      },
    },
  }

  -- F# usa la misma config
  dap.configurations.fsharp = dap.configurations.cs
end
