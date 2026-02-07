return {
  "akinsho/toggleterm.nvim",
  version = "*",
  config = function()
    require("toggleterm").setup({
      size = 15,
      open_mapping = [[<C-\>]], -- Usa Ctrl+\ para abrir/cerrar la terminal
      shade_terminals = true,
      direction = "float",      -- Opciones: "horizontal", "vertical", "float"
      persist_mode = true,      -- 🔥 Mantiene la terminal activa aunque la ocultes
      persist_size = true,      -- Mantiene el tamaño de la terminal
      close_on_exit = false,    -- 🔥 Evita que la terminal se cierre automáticamente
      shell = vim.o.shell,      -- Usa la shell del sistema
    })
  end
}
