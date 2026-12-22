set nomore
set runtimepath^=.
syntax enable

edit test.hew
setlocal filetype=hew
runtime! syntax/hew.vim
syntax sync fromstart

function! s:assert_group(pattern, expected) abort
  call cursor(1, 1)
  let [line, column] = searchpos(a:pattern, 'W')
  call assert_true(line > 0, 'missing syntax fixture token: ' . a:pattern)
  if line == 0
    return
  endif
  let actual = synIDattr(synID(line, column, 1), 'name')
  call assert_equal(a:expected, actual, a:pattern)
endfunction

call s:assert_group('pub \zsinterface', 'hewActor')
call s:assert_group('identity(\zsinterface', '')
call s:assert_group('12 \zs/', 'hewOperator')
call s:assert_group('/\* \zstimestamp', 'hewBlockComment')
call s:assert_group('observed_at: \zstimestamp', 'hewType')
call s:assert_group('elapsed: \zsduration', 'hewType')
call s:assert_group('// \zstimestamp', 'hewLineComment')
call s:assert_group('label = "\zstimestamp', 'hewString')
call s:assert_group('collections\zs\.', 'hewOperator')
call s:assert_group('collections\.{\zsHashMap', 'hewType')
call s:assert_group('HashSet\.\zsnew', 'hewFuncCall')
call s:assert_group('\zs\.[A-Z]\w*', 'hewVariant')
call s:assert_group('import \zscollections::\*', 'hewLegacyGlobImport')
call s:assert_group('import \zscollections\.\*', 'hewLegacyGlobImport')
call s:assert_group('Result\zs\.Ok', 'hewOperator')
call s:assert_group('HashSet\zs::new', 'hewLegacyPathSeparator')
call s:assert_group('HashSet\zs::<u32>', 'hewLegacyTurbofish')

call s:assert_group('close(\zsconsume', 'hewConsume')
call s:assert_group('fn \zsconsume', 'hewFuncCall')
call s:assert_group('let \zsasync', '')
call s:assert_group('^\zsgen fn values', 'hewDecl')
call s:assert_group('^\zsfor item', 'hewControl')
call s:assert_group('^\zsasync gen', 'hewRetired')
call s:assert_group('^\zsfor await', 'hewRetired')
call s:assert_group('work() \zs| after', 'hewRetired')
call s:assert_group('fn\[\zsvar', 'hewCallableCapability')
call s:assert_group('var, \zssuspends', 'hewCallableCapability')
call s:assert_group('^let bump = \zscapture', 'hewCapture')
call s:assert_group('found \zs??', 'hewOperator')
call s:assert_group('^\zsawait_restart', 'hewRetired')
call s:assert_group('^let \zsclone_copy', '')
call s:assert_group(') -> i64 \zsfails', 'hewFailureWord')
call s:assert_group('^fn deposit(account: Account) \zsfails', 'hewFailureWord')
call s:assert_group('^    return \zserror "bad"', 'hewFailureWord')
call s:assert_group('^    return \zserror \.Invalid', 'hewFailureWord')
" Everyday words are syntax only at their clause: the language server colours
" them there, and a spelling-only highlighter leaves them as names.
call s:assert_group('^    return \zserror;', '')
call s:assert_group('^    return \zserror + 1', '')
call s:assert_group('Push(i64) \zs@1', 'hewWireTag')
call s:assert_group('^    \zs#\[offload', 'hewAttribute')
call s:assert_group('^let equal: \zsfn', 'hewDecl')
call s:assert_group('= |<\zsT', 'hewType')
call s:assert_group('= |<T: \zsEq', 'hewType')
call s:assert_group('^    \zsparallel state', 'hewContextual')
call s:assert_group('^        \zsregion payment', '')
call s:assert_group('^            \zsinitial Waiting', '')
call s:assert_group('^            \zsfinal state Paid', '')
call s:assert_group('Working \zshistory reenter', '')
call s:assert_group('on \zscompletion:', 'hewContextual')
call s:assert_group('^    \zsalways:', 'hewContextual')
call s:assert_group('// \zsparallel region', 'hewLineComment')
call s:assert_group('//! \zsInner', 'hewDocComment')
call s:assert_group('//// \zsbanner', 'hewLineComment')
call s:assert_group('///// \zsfive-slash', 'hewLineComment')
call s:assert_group('/// \zsDocuments', 'hewDocComment')
call s:assert_group('///! \zsOuter', 'hewDocComment')
call s:assert_group('chart_label = "\zsparallel region', 'hewString')
call s:assert_group('^    \zsbackoff: restart', 'hewContextual')
call s:assert_group('permanent \zsbackoff:', 'hewContextual')

call s:assert_group('(?P<\zsword', 'hewRawRegex')
call s:assert_group('\zsif word !=', 'hewControl')
call s:assert_group('\zsif ready', 'hewControl')

call s:assert_group('^    \zsprivate internal_value:', 'hewPrivateField')
call s:assert_group('^    \zsprivate: i64', '')
call s:assert_group('fn \zsprivate(', 'hewFuncCall')
call s:assert_group('private\.\zsprivate', '')
call s:assert_group('marker = "\zsprivate internal_value:', 'hewString')
call s:assert_group('// \zsprivate internal_value:', 'hewLineComment')
call s:assert_group('fn wrapped(\zsfrom', '')
call s:assert_group('a \zs&+ from', 'hewOperator')
call s:assert_group('total \zs&\* 2', 'hewOperator')
call s:assert_group('2 \zs&- 1', 'hewOperator')
call s:assert_group('next\zs?\.value', 'hewOperator')
call s:assert_group('initial: \zs100ms', 'hewNumber')
call s:assert_group('^    0\.25\zss', 'hewNumber')

call s:assert_group('^    \zswith (TENANT', 'hewControl')
call s:assert_group('fn\[\zsnowait', 'hewCallableCapability')
call s:assert_group('nowait, \zssend\]', 'hewCallableCapability')
call s:assert_group('let \zssend =', 'hewContextual')
call s:assert_group('let \zsnowait =', 'hewContextual')
call s:assert_group('let \zsonce =', '')
call s:assert_group('let \zscontained =', '')
call assert_match('xxx contained ', execute('syntax list hewCallableCapability'))
call assert_notmatch('xxx contained .*\<contained\>', execute('syntax list hewCallableCapability'))
call s:assert_group('^    \zsrace {', 'hewRetired')
call s:assert_group('= \zssimple_one_for_one', 'hewRetired')
call s:assert_group('^    let \zschosen', '')

if len(v:errors)
  for error in v:errors
    echomsg error
  endfor
  cquit
endif
quit
