return {
  "mfussenegger/nvim-dap",
  dependencies = {
    "rcarriga/nvim-dap-ui",
    "nvim-neotest/nvim-nio",
  },
  config = function()
    local dapui = require("dapui")
    local dap = require("dap")

    dapui.setup()

    vim.fn.sign_define('DapBreakpoint', {
      text = '🔴', -- Ícono de breakpoint
      texthl = 'DapBreakpoint', -- Resaltado (puedes definirlo más abajo)
      linehl = '', -- Resaltado de línea (opcional)
      numhl = '' -- Resaltado de número (opcional)
    })

    vim.fn.sign_define('DapStopped', {
      text = '👉',
      texthl = 'DapStopped',
      linehl = 'DapStopped',
      numhl = ''
    })

    vim.keymap.set({ "n", "v" }, "K", function()
      if dap.session() then
        -- si hay sesión de debug, muestra el valor (eval) con nvim-dap-ui
        dapui.eval()
      else
        -- si no, muestra la información de lsp
        vim.lsp.buf.hover()
      end
    end, { desc = "smart hover: lsp / dap ui" })

    vim.keymap.set('n', '<F4>', dap.toggle_breakpoint, {});
    vim.keymap.set('n', '<F6>', dap.terminate, {}) -- Mapeo para detener el debug

    vim.keymap.set('n', '<F5>', dap.continue, {});
    vim.keymap.set('n', '<F9>', dap.step_over, {});
    vim.keymap.set('n', '<F10>', dap.step_into, {});



    local M = {
      register_dotnet_dap = require("plugins.debugconfig.dotnet"),
      register_javascript_dap = require("plugins.debugconfig.javascript")
    }

    M.register_dotnet_dap()
    M.register_javascript_dap()
  end
}
