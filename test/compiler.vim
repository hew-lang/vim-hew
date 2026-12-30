" Read real `hew check` output through the compiler plugin's 'errorformat'.
set runtimepath^=.
compiler! hew

cgetexpr [
      \ 'src/main.hew:2:18: error[E_TYPE_MISMATCH]: type mismatch: expected `i64`, found `string`',
      \ ' 2 |     let x: i64 = "a";',
      \ '   |                  ^^^',
      \ '  = help: read a number from text with `text.to_int()`',
      \ 'src/main.hew:5:9: warning[unused_variable]: unused variable: `y`',
      \ 'src/main.hew:7:1: error: expected `}`',
      \ ]

let s:found = map(getqflist(), {_, entry ->
      \ [bufname(entry.bufnr), entry.lnum, entry.col, toupper(entry.type), entry.text]})
call assert_equal([
      \ ['src/main.hew', 2, 18, 'E', 'type mismatch: expected `i64`, found `string`'],
      \ ['src/main.hew', 5, 9, 'W', 'unused variable: `y`'],
      \ ['src/main.hew', 7, 1, 'E', 'expected `}`'],
      \ ], s:found)
call assert_equal('hew check %:S', &makeprg)

if !empty(v:errors)
  call writefile(v:errors, '/dev/stderr')
  cquit
endif
qall!
