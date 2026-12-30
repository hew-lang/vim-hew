-- Start the real language server through `vim.lsp.enable` and check a file.
local compiler = assert(vim.env.HEW_COMPILER, 'set HEW_COMPILER to a hew binary')
vim.opt.runtimepath:prepend(vim.fn.getcwd())
vim.cmd('filetype plugin on')

local directory = vim.fn.tempname()
vim.fn.mkdir(directory .. '/bin', 'p')
vim.uv.fs_symlink(vim.fn.fnamemodify(compiler, ':p'), directory .. '/bin/hew')
vim.env.PATH = directory .. '/bin:' .. vim.env.PATH

local file = directory .. '/main.hew'
vim.fn.writefile({ 'fn main() {', '    let count: i64 = "a";', '    println(count);', '}' }, file)
vim.lsp.enable('hew')
vim.cmd.edit(file)

local function errors()
  return vim.diagnostic.get(0, { severity = vim.diagnostic.severity.ERROR })
end
assert(vim.wait(30000, function() return #errors() > 0 end, 20), 'no errors arrived')
assert(errors()[1].lnum == 1, vim.inspect(errors()))

vim.api.nvim_buf_set_lines(0, 1, 2, false, { '    let count: i64 = 1;' })
assert(vim.wait(30000, function() return #errors() == 0 end, 20), 'the error did not clear')

vim.api.nvim_win_set_cursor(0, { 3, 13 })
local position = vim.lsp.util.make_position_params(0, 'utf-16')
local definition = vim.lsp.buf_request_sync(0, 'textDocument/definition', position, 10000)
local _, answer = next(assert(definition))
assert(answer.result.range.start.line == 1, vim.inspect(answer))
print('language server: ok')
