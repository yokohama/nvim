-- Ors Search: ors searchのフローティングUI
local M = {}

local Popup = require('nui.popup')
local Layout = require('nui.layout')
local event = require('nui.utils.autocmd').event

local tabs = { 'query', 'command', 'track', 'writeup' }
local current_tab = 1
local layout = nil
local input_popup = nil
local result_popup = nil
local tab_popup = nil
local is_open = false

local function hl_setup()
  vim.api.nvim_set_hl(0, 'OrsTabActive', { fg = '#BB86FC', bold = true })
  vim.api.nvim_set_hl(0, 'OrsTabInactive', { fg = '#888888' })
  vim.api.nvim_set_hl(0, 'OrsBorder', { fg = '#9B59B6' })
  vim.api.nvim_set_hl(0, 'OrsTitle', { fg = '#BB86FC', bold = true })
  vim.api.nvim_set_hl(0, 'OrsBg', { bg = '#1A0A2E' })
  vim.api.nvim_set_hl(0, 'OrsInputBg', { bg = '#220E3A' })
end

local function render_tabs()
  if not tab_popup or not tab_popup.bufnr or not vim.api.nvim_buf_is_valid(tab_popup.bufnr) then
    return
  end
  vim.api.nvim_buf_set_option(tab_popup.bufnr, 'modifiable', true)

  local parts = {}
  for i, name in ipairs(tabs) do
    if i == current_tab then
      table.insert(parts, ' [' .. name .. '] ')
    else
      table.insert(parts, '  ' .. name .. '  ')
    end
  end
  local line = table.concat(parts, '│')
  vim.api.nvim_buf_set_lines(tab_popup.bufnr, 0, -1, false, { line })

  vim.api.nvim_buf_clear_namespace(tab_popup.bufnr, -1, 0, -1)
  local col = 0
  for i, name in ipairs(tabs) do
    local label
    if i == current_tab then
      label = ' [' .. name .. '] '
    else
      label = '  ' .. name .. '  '
    end
    local hl = i == current_tab and 'OrsTabActive' or 'OrsTabInactive'
    vim.api.nvim_buf_add_highlight(tab_popup.bufnr, -1, hl, 0, col, col + #label)
    col = col + #label
    if i < #tabs then
      col = col + 3 -- │ (3 bytes in UTF-8)
    end
  end

  vim.api.nvim_buf_set_option(tab_popup.bufnr, 'modifiable', false)
end

local function cycle_tab()
  current_tab = current_tab % #tabs + 1
  render_tabs()
end

local function get_input_query()
  local input_lines = vim.api.nvim_buf_get_lines(input_popup.bufnr, 0, 1, false)
  return input_lines[1] or ''
end

local function build_search_cmd(tab_name, query, index, cat)
  local parts = { 'ors search' }
  if tab_name == 'query' then
    if query == '' then return nil end
    table.insert(parts, 'query')
    table.insert(parts, vim.fn.shellescape(query))
  else
    table.insert(parts, tab_name)
    if query and query ~= '' then
      table.insert(parts, vim.fn.shellescape(query))
    end
  end
  if index then table.insert(parts, index) end
  if cat then table.insert(parts, '--cat') end
  table.insert(parts, '2>&1')
  return table.concat(parts, ' ')
end

local function set_result_lines(lines, filetype)
  vim.api.nvim_buf_set_option(result_popup.bufnr, 'modifiable', true)
  vim.api.nvim_buf_set_lines(result_popup.bufnr, 0, -1, false, lines)
  if filetype then
    vim.api.nvim_buf_set_option(result_popup.bufnr, 'filetype', filetype)
  end
  vim.api.nvim_buf_set_option(result_popup.bufnr, 'modifiable', false)
end

local function run_search(query, stay)
  if not result_popup or not result_popup.bufnr or not vim.api.nvim_buf_is_valid(result_popup.bufnr) then
    return
  end

  local tab_name = tabs[current_tab]
  local cmd = build_search_cmd(tab_name, query)

  if not cmd then
    set_result_lines({ '  検索キーワードを入力してください' })
    return
  end

  local output = vim.fn.system(cmd)
  local lines = vim.split(output, '\n', { trimempty = true })
  if #lines == 0 then lines = { '  結果なし' } end

  set_result_lines(lines)

  if not stay then
    vim.cmd('stopinsert')
    vim.api.nvim_set_current_win(result_popup.winid)
    vim.cmd('normal! gg')
  end
end

local function get_index_at_cursor()
  local line = vim.api.nvim_get_current_line()
  return line:match('^%s*(%d+)')
end

local function show_detail()
  local index = get_index_at_cursor()
  if not index then return end

  local cmd = build_search_cmd(tabs[current_tab], get_input_query(), index)
  if not cmd then return end

  local output = vim.fn.system(cmd)
  local lines = vim.split(output, '\n', { trimempty = true })
  set_result_lines(lines)
  vim.cmd('normal! gg')
end

local function show_markdown()
  local index = get_index_at_cursor()
  if not index then return end

  local cmd = build_search_cmd(tabs[current_tab], get_input_query(), index, true)
  if not cmd then return end

  local output = vim.fn.system(cmd)
  local lines = vim.split(output, '\n', { trimempty = true })
  set_result_lines(lines, 'markdown')
  vim.cmd('normal! gg')
end

local function focus_input(insert)
  if input_popup and input_popup.winid and vim.api.nvim_win_is_valid(input_popup.winid) then
    vim.api.nvim_set_current_win(input_popup.winid)
    if insert then
      vim.cmd('startinsert!')
    else
      vim.cmd('stopinsert')
    end
  end
end

local function focus_result()
  vim.cmd('stopinsert')
  if result_popup and result_popup.winid and vim.api.nvim_win_is_valid(result_popup.winid) then
    vim.api.nvim_set_current_win(result_popup.winid)
  end
end

local function focus_tab()
  vim.cmd('stopinsert')
  if tab_popup and tab_popup.winid and vim.api.nvim_win_is_valid(tab_popup.winid) then
    vim.api.nvim_set_current_win(tab_popup.winid)
  end
end

local function close()
  if layout then layout:hide() end
  is_open = false
end

local function auto_search_if_needed()
  local tab_name = tabs[current_tab]
  if tab_name ~= 'query' then
    run_search('', true)
  else
    set_result_lines({ '  検索キーワードを入力してください' })
  end
end

local function cycle_tab_forward()
  current_tab = current_tab % #tabs + 1
  render_tabs()
  auto_search_if_needed()
end

local function cycle_tab_backward()
  current_tab = (current_tab - 2) % #tabs + 1
  render_tabs()
  auto_search_if_needed()
end

local function setup_keymaps()
  -- h/l: タブ切り替え（タブエリア）
  tab_popup:map('n', 'l', cycle_tab_forward)
  tab_popup:map('n', 'h', cycle_tab_backward)

  -- Tab: タブエリアにフォーカス
  input_popup:map('i', '<Tab>', focus_tab)
  input_popup:map('n', '<Tab>', focus_tab)
  result_popup:map('n', '<Tab>', focus_tab)

  -- j/k: エリア間の上下移動
  tab_popup:map('n', 'j', focus_input)
  input_popup:map('n', 'j', focus_result)
  input_popup:map('n', 'k', focus_tab)

  -- Enter
  tab_popup:map('n', '<CR>', focus_input)
  input_popup:map('i', '<CR>', function() run_search(get_input_query()) end)
  result_popup:map('n', '<CR>', show_detail)

  -- i: 入力エリアにフォーカス（インサートモード）
  tab_popup:map('n', 'i', function() focus_input(true) end)
  result_popup:map('n', 'i', function() focus_input(true) end)

  -- o: MD表示
  result_popup:map('n', 'o', show_markdown)

  -- Ctrl+j/k: エリア間移動
  input_popup:map('i', '<C-j>', focus_result)
  input_popup:map('n', '<C-j>', focus_result)
  result_popup:map('n', '<C-k>', focus_input)

  -- 結果エリア移動キー
  result_popup:map('n', 'j', 'j', { noremap = true })
  result_popup:map('n', 'k', function()
    local row = vim.api.nvim_win_get_cursor(0)[1]
    if row == 1 then
      focus_input()
    else
      vim.cmd('normal! k')
    end
  end)
  result_popup:map('n', 'G', 'G', { noremap = true })
  result_popup:map('n', 'gg', 'gg', { noremap = true })

  -- q/Esc: 閉じる
  for _, popup in ipairs({ tab_popup, input_popup, result_popup }) do
    popup:map('n', 'q', close)
    popup:map('n', '<Esc>', close)
  end

  -- BufLeave: ORS外にフォーカスが移ったら閉じる
  local ors_wins = { tab_popup, input_popup, result_popup }
  for _, popup in ipairs(ors_wins) do
    popup:on(event.BufLeave, function()
      vim.defer_fn(function()
        if not is_open then return end
        local cur_win = vim.api.nvim_get_current_win()
        for _, p in ipairs(ors_wins) do
          if p and p.winid and vim.api.nvim_win_is_valid(p.winid) and p.winid == cur_win then
            return
          end
        end
        close()
      end, 100)
    end)
  end
end

function M.open()
  if is_open then
    close()
    return
  end

  -- 前回のlayoutが残っていれば再表示
  if layout then
    layout:show()
    is_open = true
    if tab_popup and tab_popup.winid and vim.api.nvim_win_is_valid(tab_popup.winid) then
      vim.api.nvim_set_current_win(tab_popup.winid)
    end
    return
  end

  hl_setup()

  local width = math.floor(vim.o.columns * 0.9)
  local height = math.floor(vim.o.lines * 0.9)

  tab_popup = Popup({
    enter = true,
    focusable = true,
    border = {
      style = 'rounded',
      text = { top = ' Ors Search ', top_align = 'center' },
      padding = { 0, 1 },
    },
    buf_options = { modifiable = false },
    win_options = {
      winhighlight = 'Normal:OrsBg,FloatBorder:OrsBorder,FloatTitle:OrsTitle',
      winblend = 0,
    },
  })

  input_popup = Popup({
    enter = false,
    border = {
      style = 'rounded',
      text = { top = ' Search ', top_align = 'left' },
      padding = { 0, 1 },
    },
    buf_options = { modifiable = true, buftype = 'nofile' },
    win_options = {
      winhighlight = 'Normal:OrsInputBg,FloatBorder:OrsBorder,FloatTitle:OrsTitle',
      winblend = 0,
    },
  })

  result_popup = Popup({
    border = {
      style = 'rounded',
      text = { top = ' Results ', top_align = 'left' },
      padding = { 0, 1 },
    },
    buf_options = { modifiable = false },
    win_options = {
      winhighlight = 'Normal:OrsBg,FloatBorder:OrsBorder,FloatTitle:OrsTitle',
      cursorline = true,
      winblend = 0,
    },
  })

  layout = Layout(
    {
      position = '50%',
      relative = 'editor',
      size = { width = width, height = height },
    },
    Layout.Box({
      Layout.Box(tab_popup, { size = 3 }),
      Layout.Box(input_popup, { size = 3 }),
      Layout.Box(result_popup, { grow = 1 }),
    }, { dir = 'col' })
  )

  layout:mount()
  is_open = true

  current_tab = 1
  render_tabs()
  run_search('')

  if tab_popup and tab_popup.winid and vim.api.nvim_win_is_valid(tab_popup.winid) then
    vim.api.nvim_set_current_win(tab_popup.winid)
  end

  setup_keymaps()
end

function M.setup()
  vim.api.nvim_create_user_command('Ors', function()
    M.open()
  end, { desc = 'Ors Search UI' })
end

return M
