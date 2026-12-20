local sql_sources = { "dadbod", "snippets", "buffer", "path" }

return {
  "saghen/blink.cmp",
  version = "1.*",
  dependencies = { "rafamadriz/friendly-snippets" },
  opts = {
    keymap = {
      -- Preset merging treats <C-i> and <Tab> as the same key.
      preset = "none",
      ["<C-i>"] = { "show", "fallback" },
      ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
      ["<C-CR>"] = { "select_and_accept", "fallback" },
      ["<C-y>"] = { "select_and_accept", "fallback" },
      ["<C-e>"] = { "cancel", "fallback" },
      ["<C-n>"] = { "select_next", "fallback_to_mappings" },
      ["<C-p>"] = { "select_prev", "fallback_to_mappings" },
      ["<Down>"] = { "select_next", "fallback" },
      ["<Up>"] = { "select_prev", "fallback" },
      ["<C-b>"] = { "scroll_documentation_up", "fallback" },
      ["<C-f>"] = { "scroll_documentation_down", "fallback" },
      ["<C-k>"] = { "show_signature", "hide_signature", "fallback" },
      ["<Tab>"] = { "snippet_forward", "fallback" },
      ["<S-Tab>"] = { "snippet_backward", "fallback" },
    },
    completion = {
      list = { selection = { preselect = true, auto_insert = false } },
      menu = {
        border = "rounded",
        draw = {
          columns = {
            { "label", "label_description", gap = 1 },
            { "kind_icon", "kind", gap = 1 },
            { "source_name" },
          },
          components = {
            label = { width = { max = 50 } },
            source_name = {
              text = function(ctx)
                return "[" .. ctx.source_name .. "]"
              end,
            },
          },
        },
      },
      documentation = { auto_show = true, window = { border = "rounded" } },
    },
    signature = { enabled = true, window = { border = "rounded" } },
    cmdline = { completion = { menu = { auto_show = true } } },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
      per_filetype = {
        lua = { inherit_defaults = true, "lazydev" },
        sql = sql_sources,
        mysql = sql_sources,
        plsql = sql_sources,
      },
      providers = {
        snippets = { name = "Snip" },
        buffer = { name = "Buf" },
        lazydev = {
          name = "LazyDev",
          module = "lazydev.integrations.blink",
          -- Module names are available even when lua-language-server is not installed.
          enabled = true,
          score_offset = 100,
        },
        dadbod = { name = "Dadbod", module = "vim_dadbod_completion.blink", score_offset = 60 },
      },
    },
    -- The portable xxh environment may not have a native fuzzy matcher.
    fuzzy = { implementation = vim.env.NVIM_CONFIG_HS and "lua" or "prefer_rust" },
  },
}
