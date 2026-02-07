return {
  'ggandor/leap.nvim',
  config = function()
    local leap = require('leap')
    -- Definimos el mapeo para buscar en ambas direcciones con 's'
    vim.keymap.set('n', 's', function()
      local focusable_windows = vim.api.nvim_tabpage_list_wins(0)
      leap.leap { target_windows = focusable_windows }
    end, { desc = 'Leap bidireccional' })

    -- Opcional: si quieres usar 'S' para buscar en otras ventanas abiertas
    -- (No es necesario si solo quieres buscar en el buffer actual)
  end
}
