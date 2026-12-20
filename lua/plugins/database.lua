return {
  {
    "kristijanhusak/vim-dadbod-ui",
    cmd = {
      "DBUI",
      "DBUIToggle",
      "DBUIAddConnection",
      "DBUIFindBuffer",
    },
    dependencies = {
      {
        "kristijanhusak/vim-dadbod-completion",
        dependencies = { "tpope/vim-dadbod" },
        ft = { "sql", "mysql", "plsql" },
        lazy = true,
      },
    },
    keys = {
      { "<leader>z", "<Nop>", desc = "SQL mappings", mode = { "n", "v" } },
      { "<leader>zu", "<cmd>DBUIToggle<CR>", desc = "SQL: toggle database UI" },
      { "<leader>za", "<cmd>DBUIAddConnection<CR>", desc = "SQL: add connection" },
      { "<leader>zf", "<cmd>DBUIFindBuffer<CR>", desc = "SQL: attach buffer" },
      { "<leader>zr", "<cmd>DB < %<CR>", desc = "SQL: run buffer", mode = "n" },
      { "<leader>zr", ":DB<CR>", desc = "SQL: run selection", mode = "v" },
    },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
      vim.g.db_ui_winwidth = 40
      vim.g.db_ui_execute_on_save = 0
      vim.g.db_ui_save_location = vim.fn.stdpath("data") .. "/dadbod_ui"

      local libpq_bin = "/opt/homebrew/opt/libpq/bin"
      if vim.fn.executable("psql") == 0 and vim.fn.isdirectory(libpq_bin) == 1 then
        vim.env.PATH = libpq_bin .. ":" .. vim.env.PATH
      end
    end,
  },
}
