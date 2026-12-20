-- Minimal Key Mappings
local keymap = vim.keymap.set

-- File operations
keymap('n', 'fw', ':w!<CR>', { desc = 'Save file' })
keymap('n', 'fq', ':q!<CR>', { desc = 'Quit' })
keymap('n', 'fv', ':vsplit<CR>', { desc = 'Vertical split' })
keymap('n', 'fs', ':split<CR>', { desc = 'Horizontal split' })

-- Terminal mode escape
keymap('t', 'fq', "<C-\\><C-n>", { desc = 'Exit terminal mode' })

-- Window navigation
-- C-h/j/k/l navigation handled by vim-tmux-navigator plugin

-- Tab navigation
keymap('n', 'tn', ':tabnew<CR>', { desc = 'New tab' })
keymap('n', 'tj', ':tabprev<CR>', { desc = 'Previous tab' })
keymap('n', 'tk', ':tabnext<CR>', { desc = 'Next tab' })
keymap('n', 'tq', ':tabclose<CR>', { desc = 'Close tab' })

-- Search
keymap("n", "<leader>h", ":nohlsearch<CR>", { desc = 'Clear search highlight' })
keymap("n", "<leader>H", ":set hlsearch<CR>", { desc = 'Enable search highlight' })

-- Reload current file
keymap('n', '<leader>e', ':e!<CR>', { desc = 'Reload file' })

-- Oil
vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open file explorer" })

-- FZF Fuzzy Finder
keymap('n', '<leader>g', ':FzfLua git_files<CR>', { desc = 'Git files (fzf)' })
keymap('n', '<leader>f', ':FzfLua files<CR>', { desc = 'Find files (fzf)' })
keymap('n', '<leader>b', ':FzfLua buffers<CR>', { desc = 'Buffers (fzf)' })
keymap('n', '<leader>s', function()
  require('fzf-lua').live_grep({
    prompt = 'Text> ',
    rg_opts = '--column --line-number --no-heading --color=always --smart-case --max-columns=4096 --fixed-strings -e',
    grep_opts = '--binary-files=without-match --line-number --recursive --color=always --fixed-strings -e',
    no_esc = true,
    rg_glob = false, -- Treat pasted text containing " --" literally too.
  })
end, { desc = 'Live grep literal text (fzf)' })
keymap('n', '<leader>S', function()
  require('fzf-lua').live_grep({ prompt = 'Regex> ' })
end, { desc = 'Live grep regex (fzf)' })
keymap('n', '<leader>w', ':FzfLua grep_cword<CR>', { desc = 'Grep word under cursor (fzf)' })
keymap('n', '<leader>c', function() require('fzf-lua').git_status() end, { desc = 'Git status (fzf)' })

-- Switch between changed (uncommitted) files via the quickfix list.
--   <leader>gc  -> collect staged + unstaged + untracked files into qf, open it
--   ]q / [q     -> jump to next / previous changed file
--   ]Q / [Q     -> last / first
local function changed_files_to_qf()
  local out = vim.fn.systemlist(
    'git -c core.quotepath=false status --porcelain=v1 --untracked-files=all'
  )
  if vim.v.shell_error ~= 0 then
    vim.notify('Not inside a git repository', vim.log.levels.WARN)
    return
  end
  local items = {}
  for _, line in ipairs(out) do
    if line ~= '' then
      local path = line:sub(4)            -- drop the 2-char status + space
      local renamed = path:match(' -> (.+)$')
      if renamed then path = renamed end   -- keep destination of renames
      if path:sub(1, 1) == '"' and path:sub(-1) == '"' then
        path = path:sub(2, -2)            -- unquote paths with spaces
      end
      items[#items + 1] = { filename = path, text = line, lnum = 1, col = 1 }
    end
  end
  if #items == 0 then
    vim.fn.setqflist({}, 'r')
    vim.cmd('cclose')
    vim.notify('No uncommitted changes', vim.log.levels.INFO)
    return
  end
  vim.fn.setqflist({}, 'r', { title = 'Changed files', items = items })
  vim.cmd('copen')
  vim.notify(#items .. ' uncommitted file(s) in quickfix')
end

keymap('n', '<leader>gc', changed_files_to_qf, { desc = 'Git: changed files -> quickfix' })
keymap('n', ']q', '<cmd>cnext<CR>zv',  { desc = 'Next changed file (qf)' })
keymap('n', '[q', '<cmd>cprev<CR>zv',  { desc = 'Prev changed file (qf)' })
keymap('n', ']Q', '<cmd>clast<CR>zv',  { desc = 'Last changed file (qf)' })
keymap('n', '[Q', '<cmd>cfirst<CR>zv', { desc = 'First changed file (qf)' })

-- LSP Diagnostics
keymap('n', '<leader>D', '<cmd>lua vim.diagnostic.open_float()<CR>', { desc = 'Show diagnostic' })
keymap('n', '[d', function() vim.diagnostic.jump({ count = -vim.v.count1, float = true }) end, { desc = 'Previous diagnostic' })
keymap('n', ']d', function() vim.diagnostic.jump({ count = vim.v.count1, float = true }) end, { desc = 'Next diagnostic' })
keymap('n', '<leader>q', '<cmd>lua vim.diagnostic.setloclist()<CR>', { desc = 'Diagnostic location list' })

-- Typst Preview
keymap('n', '<leader>tp', ':TypstPreview<CR>', { desc = 'Typst preview' })

-- Common
keymap("n", 'H', '^')
keymap("n", 'L', '$')

-- Russian layout (ЙЦУКЕН) support
-- All usual Vim commands and custom mappings keep working while the keyboard
-- is in the Russian layout. Three mechanisms are used together:
--
--   1. 'langmap'  - translates built-in Normal/Visual/Operator-pending
--                   commands (dw, gg, f<char>, ...).
--   2. remap loop - reprocesses standalone Cyrillic keys through global and
--                   buffer-local mappings.
--   3. lhs translation - creates a Russian copy of every existing keymap
--                   (<leader>f -> <leader>а, ]q -> ]й, fw -> ац). This is
--                   needed because multi-key mapping lookup compares the raw
--                   input before individual-key translation can complete it.
--
-- Insert and Command-line modes are untouched, so Russian text can still
-- be typed (search/input for f/t/r also receives the literal Cyrillic char).
--
-- Key correspondence (same physical key):
--   ё й ц у к е н г ш щ з х ъ     ` q w e r t y u i o p [ ]
--    ф ы в а п р о л д ж э         a s d f g h j k l ; '
--     я ч с м и т ь б ю             z x c v b n m , .
local en_lower = [[`qwertyuiop[]asdfghjkl;'zxcvbnm,.]]
local ru_lower = [[ёйцукенгшщзхъфывапролджэячсмитьбю]]
local en_upper = [[~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>]]
local ru_upper = [[ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ]]

local ru_chars = vim.fn.split(ru_lower .. ru_upper, [[\zs]])
local en_chars = vim.fn.split(en_lower .. en_upper, [[\zs]])

-- 1. Built-in commands
local function escape_langmap(str)
  return vim.fn.escape(str, [[;,."|\]])
end

vim.opt.langmap = table.concat({
  escape_langmap(ru_lower) .. ';' .. escape_langmap(en_lower),
  escape_langmap(ru_upper) .. ';' .. escape_langmap(en_upper),
}, ',')

-- 2. Single keys (remap=true so translated keys are re-matched against
--    plugin and buffer-local mappings)
local en_to_ru = {}
for i, ru_char in ipairs(ru_chars) do
  local en_char = en_chars[i]
  en_to_ru[en_char] = ru_char
  keymap({ 'n', 'x', 'o' }, ru_char, en_char,
    { remap = true, desc = 'RU layout: ' .. en_char })
end

-- 3. Russian copies of all keymaps defined by config and plugins.
-- Runs on VimEnter so that keymaps from plugins.lua are included.
local function lhs_to_ru(lhs)
  local out, i = {}, 1
  while i <= #lhs do
    local c = lhs:sub(i, i)
    if c == '<' then -- keep keycode sequences like <Space>, <C-h> as-is
      local close = lhs:find('>', i, true)
      if close then
        table.insert(out, lhs:sub(i, close))
        i = close + 1
      else
        table.insert(out, en_to_ru[c] or c)
        i = i + 1
      end
    else
      table.insert(out, en_to_ru[c] or c)
      i = i + 1
    end
  end
  return table.concat(out)
end

local function translate_keymaps_to_ru()
  for _, mode in ipairs({ 'n', 'x', 'o' }) do
    for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
      local ru_lhs = lhs_to_ru(map.lhs)
      if ru_lhs ~= map.lhs then
        pcall(vim.keymap.set, mode, ru_lhs, map.callback or map.rhs, {
          desc = (map.desc or map.rhs or '') .. ' (RU)',
          silent = map.silent == 1,
          expr = map.expr == 1,
          nowait = map.nowait == 1,
          remap = map.noremap == 0,
        })
      end
    end
  end
end

if vim.v.vim_did_enter == 1 then
  translate_keymaps_to_ru()
else
  vim.api.nvim_create_autocmd('VimEnter', {
    once = true,
    callback = translate_keymaps_to_ru,
    desc = 'Register Russian-layout copies of all keymaps',
  })
end
