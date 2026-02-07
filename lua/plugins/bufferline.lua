return {
  'akinsho/bufferline.nvim',
  version = "*",
  dependencies = {
    'nvim-tree/nvim-web-devicons',
    'famiu/bufdelete.nvim', -- Añade esto para cierres limpios
  },
  config = function()
    require('bufferline').setup()

    _G.close_buffer = function()
      local bufnr = vim.api.nvim_get_current_buf()

      -- 1. Si es terminal, cerrar sin piedad
      if vim.bo.buftype == "terminal" then
        vim.cmd("bd!")
        return
      end

      -- 2. Obtener lista de buffers activos de forma eficiente
      local listed_buffers = vim.fn.getbufinfo({ buflisted = 1 })

      -- 3. Si es el último buffer, cerramos Neovim
      if #listed_buffers <= 1 then
        vim.cmd("confirm qall")
        return
      end

      -- 4. Cerrar el buffer actual usando Bdelete (de bufdelete.nvim)
      -- Esto evita que Neo-tree se expanda o que la ventana se cierre
      vim.cmd("Bdelete")
    end

    -- Mapeos rápidos
    local opts = { noremap = true, silent = true }
    vim.keymap.set('n', '<Tab>', '<Cmd>BufferLineCycleNext<CR>', opts)
    vim.keymap.set('n', '<S-Tab>', '<Cmd>BufferLineCyclePrev<CR>', opts)
    vim.keymap.set('n', '<C-w>', '<Cmd>lua _G.close_buffer()<CR>', opts)
  end
}
