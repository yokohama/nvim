local M = {}

local trans_win = nil

local function close_trans()
  if trans_win and vim.api.nvim_win_is_valid(trans_win) then
    vim.api.nvim_win_close(trans_win, true)
    trans_win = nil
    return true
  end
  trans_win = nil
  return false
end

local function has_japanese(text)
  return text:match("[\xe3][\x81-\x83]") ~= nil or
         text:match("[\xe4-\xe9][\x80-\xbf][\x80-\xbf]") ~= nil
end

local function translate(text)
  if not text or text == "" then
    vim.notify("テキストが選択されていません", vim.log.levels.WARN)
    return
  end

  local target = has_japanese(text) and "en" or "ja"
  local url = string.format(
    "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=%s&dt=t",
    target
  )

  vim.system(
    { "curl", "-s", "-L", "-G", url, "--data-urlencode", "q=" .. text },
    { text = true },
    vim.schedule_wrap(function(result)
      if result.code ~= 0 then
        vim.notify("翻訳エラー: 通信に失敗しました", vim.log.levels.ERROR)
        return
      end

      local ok, decoded = pcall(vim.json.decode, result.stdout)
      if not ok or not decoded or not decoded[1] then
        vim.notify("翻訳エラー: レスポンスの解析に失敗しました", vim.log.levels.ERROR)
        return
      end

      local parts = {}
      for _, segment in ipairs(decoded[1]) do
        if segment[1] then
          table.insert(parts, segment[1])
        end
      end

      local result_text = table.concat(parts, "")
      if result_text == "" then
        vim.notify("翻訳結果が空です", vim.log.levels.WARN)
        return
      end

      local lines = vim.split(result_text, "\n")
      local max_width = 0
      for _, line in ipairs(lines) do
        max_width = math.max(max_width, vim.fn.strdisplaywidth(line))
      end
      local width = math.min(math.max(max_width + 2, 20), math.floor(vim.o.columns * 0.8))
      local height = math.min(#lines, math.floor(vim.o.lines * 0.5))

      local buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      vim.bo[buf].buftype = "nofile"
      vim.bo[buf].bufhidden = "wipe"
      vim.bo[buf].modifiable = false

      close_trans()
      trans_win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        row = math.floor((vim.o.lines - height) / 2),
        col = math.floor((vim.o.columns - width) / 2),
        width = width,
        height = height,
        style = "minimal",
        border = "rounded",
        title = " Trans ",
        title_pos = "center",
      })
    end)
  )
end

function M.setup()
  vim.keymap.set("v", "<leader>tx", function()
    local save = vim.fn.getreg("z")
    local save_type = vim.fn.getregtype("z")
    vim.cmd('noautocmd normal! "zy')
    local text = vim.fn.getreg("z")
    vim.fn.setreg("z", save, save_type)
    translate(text)
  end, { noremap = true, silent = true, desc = "Translate selected text" })

  vim.keymap.set("n", "<leader>tx", function()
    close_trans()
  end, { noremap = true, silent = true, desc = "Close translation window" })
end

return M
