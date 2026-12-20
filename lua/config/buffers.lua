local M = {}

local function replacement(closing)
  local previous = vim.fn.bufnr("#")
  local recent
  for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    local buf = info.bufnr
    if buf ~= closing and vim.bo[buf].buftype == "" then
      if buf == previous then
        return buf
      end
      if not recent or info.lastused > recent.lastused then
        recent = info
      end
    end
  end
  return recent and recent.bufnr or vim.api.nvim_create_buf(true, false)
end

local function save(buf)
  return vim.api.nvim_buf_call(buf, function()
    if vim.fn.bufname() == "" then
      local name = vim.fn.input("Save as: ", "", "file")
      if name == "" then
        return false
      end
      vim.cmd("confirm saveas " .. vim.fn.fnameescape(name))
    else
      vim.cmd("confirm write")
    end
    return not vim.bo.modified
  end)
end

function M.close(buf, force)
  if not buf or buf == 0 then
    buf = vim.api.nvim_get_current_buf()
  end
  if not vim.api.nvim_buf_is_valid(buf) then
    return false
  end

  if vim.bo[buf].buftype == "" then
    if vim.bo[buf].modified and not force then
      local name = vim.fn.bufname(buf)
      local prompt = ('Save changes to "%s"?'):format(name ~= "" and name or "[No Name]")
      local choice = vim.fn.confirm(prompt, "&Yes\n&No\n&Cancel", 1)
      if choice == 1 then
        if not save(buf) then
          return false
        end
      elseif choice == 2 then
        force = true
      else
        return false
      end
    end

    -- :bdelete closes windows still showing the buffer. Each has its own alternate file.
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
      if vim.api.nvim_win_get_config(win).relative == "" then
        vim.api.nvim_win_call(win, function()
          vim.cmd("hide buffer " .. replacement(buf))
        end)
      end
    end
  end

  if vim.api.nvim_buf_is_valid(buf) then
    vim.cmd.bdelete({ args = { tostring(buf) }, bang = force, mods = { confirm = not force } })
  end
  return vim.fn.buflisted(buf) == 0
end

return M
