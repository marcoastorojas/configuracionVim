require('dap').set_log_level('TRACE')

return function()
  local dap = require("dap")
  local dapui = require("dapui")

  -- Usar directamente el .exe
  local netcoredbg_path = vim.fn.stdpath('data') .. '\\mason\\packages\\netcoredbg\\netcoredbg\\netcoredbg.exe'

  -- Verificar que existe
  if vim.fn.filereadable(netcoredbg_path) ~= 1 then
    vim.notify("ERROR: netcoredbg.exe not found at: " .. netcoredbg_path, vim.log.levels.ERROR)
    return
  end

  -- Configurar adaptador
  dap.adapters.coreclr = {
    type = 'executable',
    command = netcoredbg_path,
    args = { '--interpreter=vscode' },
  }

  -- Listeners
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

  -- Función helper para encontrar el DLL
  local function find_dll()
    local cwd = vim.fn.getcwd()

    -- Buscar archivos .csproj
    local csproj_files = vim.fn.glob(cwd .. '\\*.csproj', false, true)

    if #csproj_files == 0 then
      vim.notify("No .csproj file found in current directory", vim.log.levels.ERROR)
      return nil
    end

    local project_name = vim.fn.fnamemodify(csproj_files[1], ':t:r')

    -- Buscar el DLL en las rutas comunes
    local possible_paths = {
      cwd .. '\\bin\\Debug\\net8.0\\' .. project_name .. '.dll',
      cwd .. '\\bin\\Debug\\net7.0\\' .. project_name .. '.dll',
      cwd .. '\\bin\\Debug\\net6.0\\' .. project_name .. '.dll',
      cwd .. '\\bin\\Debug\\net5.0\\' .. project_name .. '.dll',
    }

    for _, path in ipairs(possible_paths) do
      if vim.fn.filereadable(path) == 1 then
        return path
      end
    end

    -- Si no se encuentra, buscar cualquier .dll en bin\Debug
    local dll_search = vim.fn.glob(cwd .. '\\bin\\Debug\\**\\*.dll', false, true)
    if #dll_search > 0 then
      -- Filtrar para excluir archivos de dependencias
      for _, dll in ipairs(dll_search) do
        if dll:match(project_name) then
          return dll
        end
      end
      return dll_search[1]
    end

    return nil
  end

  -- Configuración de debug
  dap.configurations.cs = {
    {
      type = "coreclr",
      name = "launch - netcoredbg",
      request = "launch",
      program = function()
        -- Construir el proyecto
        vim.notify("Building project...", vim.log.levels.INFO)
        local build_cmd = 'dotnet build'
        local build_result = vim.fn.system(build_cmd)

        if vim.v.shell_error ~= 0 then
          vim.notify("Build failed:\n" .. build_result, vim.log.levels.ERROR)
          return nil
        end

        vim.notify("Build successful!", vim.log.levels.INFO)

        -- Buscar el DLL automáticamente
        local dll_path = find_dll()

        if dll_path then
          vim.notify("Found DLL: " .. dll_path, vim.log.levels.INFO)
          return dll_path
        else
          -- Si no se encuentra, pedir manualmente
          dll_path = vim.fn.input('Path to dll: ', vim.fn.getcwd() .. '\\bin\\Debug\\', 'file')
          if dll_path == '' then
            vim.notify("No DLL specified", vim.log.levels.ERROR)
            return nil
          end
          return dll_path
        end
      end,
      cwd = function()
        return vim.fn.getcwd()
      end,
      stopAtEntry = false,
      console = "integratedTerminal",
    },
  }

  dap.configurations.fsharp = dap.configurations.cs
end
