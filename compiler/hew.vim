" Vim compiler file
" Language: Hew
" Maintainer: hew-lang

if exists('g:current_compiler')
  finish
endif
let g:current_compiler = 'hew'

let s:save_cpo = &cpo
set cpo&vim

CompilerSet makeprg=hew\ check\ %:S
CompilerSet errorformat=%f:%l:%c:\ %trror[%[%^]]%#]:\ %m,%f:%l:%c:\ %tarning[%[%^]]%#]:\ %m,%f:%l:%c:\ %trror:\ %m,%f:%l:%c:\ %tarning:\ %m,%-G%.%#

let &cpo = s:save_cpo
unlet s:save_cpo
