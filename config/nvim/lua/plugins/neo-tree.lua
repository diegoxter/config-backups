return {
  "nvim-neo-tree/neo-tree.nvim",
  ---@module 'neo-tree'
  ---@type neotree.Config
  opts = {
    -- enable_git_status = false,
    -- enable_diagnostics = false,
    window = {
      position = "right",
      width = 40,
    },
    filesystem = {
      -- hijack_netrw_behavior = "disabled", -- Impede o ciclo de substituição/sleep de janelas ao abrir pastas
    },
  },
}
