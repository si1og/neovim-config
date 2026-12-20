local M = {}
local modes = { "n", "x", "s", "o" }
local global_synced = false
local native_langmap = vim.fn.has("nvim-0.13") == 1

local function is_leader_mapping(lhs)
  return lhs:sub(1, 1) == " " or lhs:sub(1, 7) == "<Space>"
end

local function copy_mappings(mode, bufnr)
  -- Neovim 0.13 applies langmap to multibyte keys before looking up mappings.
  -- Preserve literal input in Select mode and the existing leader aliases.
  local leaders_only = native_langmap or mode == "s"
  local translate = leaders_only and "NvimConfigTranslateLeaders" or "NvimConfigTranslateMappings"
  if vim.fn.exists("*" .. translate) ~= 1 then
    return false
  end

  local mappings = bufnr and vim.api.nvim_buf_get_keymap(bufnr, mode) or vim.api.nvim_get_keymap(mode)
  local existing = {}
  local candidates = {}
  local lhs = {}
  for _, mapping in ipairs(mappings) do
    existing[mapping.lhs] = true
    -- Do not translate our own aliases again (Space / -> Space . -> Space ю).
    local generated = vim.endswith(mapping.desc or "", " [RU]")
    if not generated and (not leaders_only or is_leader_mapping(mapping.lhs)) then
      candidates[#candidates + 1] = mapping
      lhs[#lhs + 1] = mapping.lhs
    end
  end

  if #candidates == 0 then
    return true
  end

  local ok, translated = pcall(vim.fn[translate], lhs)
  if not ok or #translated ~= #candidates then
    return false
  end

  for index, mapping in ipairs(candidates) do
    local russian_lhs = translated[index]

    if russian_lhs ~= "" and not existing[russian_lhs] then
      local opts = {
        -- Dispatch through the original mapping. This is important for
        -- lazy.nvim key handlers, whose callback is tied to the Latin LHS.
        remap = true,
        silent = mapping.silent == 1,
        nowait = mapping.nowait == 1,
        desc = ((mapping.desc and mapping.desc ~= "") and mapping.desc or mapping.lhs) .. " [RU]",
      }
      if bufnr then
        opts.buffer = bufnr
      end

      pcall(vim.keymap.set, mode, russian_lhs, mapping.lhs, opts)
      existing[russian_lhs] = true
    end
  end
  return true
end

function M.sync_global()
  local complete = true
  for _, mode in ipairs(modes) do
    complete = copy_mappings(mode) and complete
  end
  global_synced = complete
  return complete
end

function M.sync_buffer(bufnr)
  if not bufnr or not vim.api.nvim_buf_is_valid(bufnr) then
    return false
  end

  local complete = true
  for _, mode in ipairs(modes) do
    complete = copy_mappings(mode, bufnr) and complete
  end
  return complete
end

function M.sync(bufnr)
  M.sync_global()
  M.sync_buffer(bufnr)
end

function M.setup()
  local group = vim.api.nvim_create_augroup("russian-keymaps", { clear = true })

  vim.api.nvim_create_autocmd({ "BufEnter", "FileType", "LspAttach" }, {
    group = group,
    callback = function(event)
      vim.schedule(function()
        if not global_synced then
          M.sync_global()
        end
        M.sync_buffer(event.buf)
      end)
    end,
  })

  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = { "LazyDone", "VeryLazy" },
    callback = function()
      vim.schedule(function()
        M.sync(vim.api.nvim_get_current_buf())
      end)
    end,
  })

  -- The Haskell provider registers its RPC functions asynchronously.
  local function sync_when_ready(delay)
    if global_synced then
      return
    end
    M.sync(vim.api.nvim_get_current_buf())
    if not global_synced and delay <= 1000 then
      vim.defer_fn(function()
        sync_when_ready(delay * 2)
      end, delay)
    end
  end
  vim.schedule(function()
    sync_when_ready(20)
  end)
end

return M
