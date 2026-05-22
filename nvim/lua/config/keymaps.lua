-- Set <space> as the leader key
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Clear highlights on search when pressing <Esc> in normal mode
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Quit neovim
vim.keymap.set('n', '<leader>q', '<cmd>qa<CR>', { desc = 'Quit All' })
vim.keymap.set('n', '<leader>or', '<cmd>restart<CR>', { desc = 'Restart Neovim' })

-- Save on Ctrl+S in normal and insert mode, then return to normal mode
vim.keymap.set({ 'n', 'i' }, '<C-s>', '<cmd>w<CR><Esc>', { desc = 'Save File' })

-- Save without formatting on Ctrl+Shift+S (bypass autocommands)
vim.keymap.set({ 'n', 'i' }, '<C-S-s>', '<cmd>noautocmd w<CR><Esc>', { desc = 'Save File Without Formatting' })

-- Yank whole text
vim.keymap.set('n', '<leader>cy', ':%y+<CR>', { desc = 'Yank Entire Buffer' })

-- Select whole text
vim.keymap.set('n', '<leader>cs', 'ggVG', { desc = 'Select Entire Buffer' })

-- Lsp actions
vim.keymap.set({ 'n', 'v' }, '<leader>ca', vim.lsp.buf.code_action, { desc = 'Code Action' })
vim.keymap.set('n', '<leader>cr', vim.lsp.buf.rename, { desc = 'Rename Symbol' })

-- Function to copy all diagnostics to the clipboard
local function copy_all_diagnostics()
  local diagnostics = vim.diagnostic.get(nil) -- get all diagnostics in current buffer
  if vim.tbl_isempty(diagnostics) then
    vim.notify('No diagnostics to copy!', vim.log.levels.INFO)
    return
  end

  local lines = {}
  for _, d in ipairs(diagnostics) do
    local msg = string.format(
      '[%s] %s:%d:%d: %s',
      vim.diagnostic.severity[d.severity]:sub(1, 1),
      vim.api.nvim_buf_get_name(0),
      d.lnum + 1,
      d.col + 1,
      d.message:gsub('\n', ' ')
    )
    table.insert(lines, msg)
  end

  local text = table.concat(lines, '\n')
  vim.fn.setreg('+', text) -- copy to system clipboard
  vim.notify('Diagnostics copied to clipboard!', vim.log.levels.INFO)
end

-- Keymap: <leader>cd to copy all diagnostics
vim.keymap.set('n', '<leader>cd', copy_all_diagnostics, { desc = 'Copy All Diagnostics' })

-- Center screen after scrolling or searching (from prime)
vim.keymap.set('n', '<C-d>', '<C-d>zz', { desc = 'Scroll down and center' })
vim.keymap.set('n', '<C-u>', '<C-u>zz', { desc = 'Scroll up and center' })
vim.keymap.set('n', 'n', 'nzzzv', { desc = 'Next search result centered' })
vim.keymap.set('n', 'N', 'Nzzzv', { desc = 'Previous search result centered' })

-- Navigate wrapped lines with arrow keys (gj/gk moves by visual line)
vim.keymap.set({ 'n', 'v' }, '<Down>', 'gj', { noremap = true, silent = true, desc = 'Move down by visual line' })
vim.keymap.set({ 'n', 'v' }, '<Up>', 'gk', { noremap = true, silent = true, desc = 'Move up by visual line' })

-- Map Ctrl-h and Ctrl-k to replicate default actions of Ctrl-o and Ctrl-i which are used by harpoon
vim.keymap.set('n', '<C-h>', '<C-o>', { desc = 'Jump back in jump list (same as Ctrl-o)' })
vim.keymap.set('n', '<C-k>', '<C-i>', { desc = 'Jump forward in jump list (same as Ctrl-i)' })

-- Map Ctrl-a to switch to the last buffer
vim.keymap.set('n', '<C-a>', '<C-^>', { desc = 'Switch to last buffer' })

-- Bind "(" for navigating to the previous error diagnostic using the new API
vim.keymap.set('n', '(', function()
  vim.diagnostic.jump {
    count = -1, -- Negative count moves to the previous diagnostic
  }
end, { desc = 'Go to previous error diagnostic' })

-- Bind ")" for navigating to the next error diagnostic using the new API
vim.keymap.set('n', ')', function()
  vim.diagnostic.jump {
    count = 1, -- Positive count moves to the next diagnostic
  }
end, { desc = 'Go to next error diagnostic' })

-- Navigation keymaps for next/previous functionality

-- Diagnostic Navigation
vim.keymap.set('n', '<leader>nd', function() vim.diagnostic.jump { count = 1 } end, { desc = 'Next diagnostic' })

vim.keymap.set('n', '<leader>pd', function() vim.diagnostic.jump { count = -1 } end, { desc = 'Previous diagnostic' })

vim.keymap.set(
  'n',
  '<leader>ne',
  function() vim.diagnostic.jump { count = 1, severity = vim.diagnostic.severity.ERROR } end,
  { desc = 'Next error' }
)

vim.keymap.set(
  'n',
  '<leader>pe',
  function() vim.diagnostic.jump { count = -1, severity = vim.diagnostic.severity.ERROR } end,
  { desc = 'Previous error' }
)

vim.keymap.set(
  'n',
  '<leader>nw',
  function() vim.diagnostic.jump { count = 1, severity = vim.diagnostic.severity.WARN } end,
  { desc = 'Next warning' }
)

vim.keymap.set(
  'n',
  '<leader>pw',
  function() vim.diagnostic.jump { count = -1, severity = vim.diagnostic.severity.WARN } end,
  { desc = 'Previous warning' }
)

-- Quickfix & Location List Navigation
vim.keymap.set('n', '<leader>nq', '<cmd>cnext<CR>', { desc = 'Next quickfix item' })
vim.keymap.set('n', '<leader>pq', '<cmd>cprev<CR>', { desc = 'Previous quickfix item' })
vim.keymap.set('n', '<leader>nl', '<cmd>lnext<CR>', { desc = 'Next location list item' })
vim.keymap.set('n', '<leader>pl', '<cmd>lprev<CR>', { desc = 'Previous location list item' })

-- Buffer Navigation
vim.keymap.set('n', '<leader>nb', '<cmd>bnext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '<leader>pb', '<cmd>bprev<CR>', { desc = 'Previous buffer' })

-- Tab Navigation
vim.keymap.set('n', '<leader>nt', '<cmd>tabnext<CR>', { desc = 'Next tab' })
vim.keymap.set('n', '<leader>pt', '<cmd>tabprev<CR>', { desc = 'Previous tab' })
