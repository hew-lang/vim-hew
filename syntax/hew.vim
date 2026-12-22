" Vim syntax file
" Language: Hew
" Maintainer: hew-lang

if exists('b:current_syntax')
  finish
endif

" ---- Comments ----
syn keyword hewTodo TODO FIXME XXX NOTE HACK contained
syn match   hewLineComment   "//.*$"  contains=hewTodo
syn match   hewDocComment    "//!.*$" contains=hewTodo
syn match   hewDocComment    "///\(/\)\@!.*$" contains=hewTodo
syn region  hewBlockComment  start="/\*" end="\*/" contains=hewBlockComment,hewTodo

" ---- Strings ----
syn match   hewEscape  "\\[nrt\\\"0]"              contained
syn match   hewEscape  "\\x[0-9a-fA-F]\{2\}"       contained
syn region  hewString  start='"' skip='\\"' end='"' contains=hewEscape
syn region  hewByteStr start='b"' skip='\\"' end='"' contains=hewEscape
syn region  hewRawStr  start='r"'           end='"'
syn region  hewFmtStr  start='f"' skip='\\"' end='"' contains=hewEscape,hewFmtInterp
syn region  hewFmtInterp start='{' end='}' contained contains=TOP
syn region  hewRawRegex start='re"' skip='\\.' end='"'
syn match   hewChar    "'\(\\[nrt\\'0]\|\\x[0-9a-fA-F]\{2\}\|[^']\)'"

" ---- Numbers ----
syn match   hewNumber  "\<0[xX][0-9a-fA-F][0-9a-fA-F_]*\>"
syn match   hewNumber  "\<0[bB][01][01_]*\>"
syn match   hewNumber  "\<0[oO][0-7][0-7_]*\>"
syn match   hewNumber  "\<[0-9][0-9_]*\.[0-9][0-9_]*\([eE][+-]\?[0-9][0-9_]*\)\?\>"
syn match   hewNumber  "\<[0-9][0-9_]*\>"
" @sync:duration_suffixes
syn match   hewNumber      "\<[0-9][0-9_]*\%(\.[0-9][0-9_]*\)\?\%(ms\|ns\|us\|h\|m\|s\)\>"

" ---- Operators ----
" Defined before the structural rules below, which win where a spelling
" starts one of them (`#[`, `::`, `.Variant`, `@1`).
" @sync:operators
syn match   hewOperator    "\.\.=\|<<=\|>>=\|-=\|->\|::\|!=\|??\|?\.\|\.\.\|\*=\|/=\|&-\|&\*\|&&\|&+\|&=\|#\[\|%=\|\^=\|+=\|<<\|<=\|==\|=>\|>=\|>>\||=\|||\|-\|!\|?\|\.\|@\|\*\|/\%(/\|\*\)\@!\|&\|%\|\^\|+\|<\|=\|>\||\|\~\|\$"

" ---- Attributes ----
syn region  hewAttribute start="#\[" end="\]" contains=hewString

" ---- Keywords ----
" @sync:control_flow !for
syn keyword hewControl  if else match loop while break continue return with
syn keyword hewControl  scope await in select after yield defer

" `for await` is a retired form, so `for` is a keyword only when no `await` follows.
syn match   hewControl    "\<for\>\%(\s\+await\>\)\@!"

" @sync:declarations
syn keyword hewDecl     let var const fn macro import pub package indirect
syn keyword hewDecl     enum trait impl type extern gen where as mut

" @sync:actors
syn keyword hewActor    actor fork spawn receive init move

syn match   hewActor    "\<interface\>\ze\s\+[A-Z]"

" `clone <operand>` — the eager copy-on-write cost operation. A contextual
" prefix operator, matched only in prefix position: not preceded by `.` and
" followed by whitespace then an operand start. This skips `x.clone()`,
" `fn clone(`, `clone(args)`, and `clone = ...`, where `clone` stays an
" ordinary identifier.
syn match   hewCloneOp     /\%(\.\)\@<!\<clone\>\ze\s\+[A-Za-z0-9_"'[{]/

" @sync:supervisor
syn keyword hewSupervisor  supervisor child restart strategy

" @sync:wire
syn keyword hewWire     reserved optional deprecated repeated

" @sync:machine
syn keyword hewMachine  machine state event on when entry exit

" @sync:other
syn keyword hewOther    dyn unsafe is

" @sync:retired
syn keyword hewRetired  simple_one_for_one race

" @sync:logical
syn keyword hewBool     true false

" @sync:none
syn keyword hewNone     None

syn keyword hewSelf        self
syn keyword hewSelfType    Self

" @sync:supervisor_config
syn keyword hewStrategy  permanent transient temporary one_for_one one_for_all
syn keyword hewStrategy  rest_for_one
syn keyword hewStrategy  block drop_new drop_old fail

" @sync:types
syn keyword hewType     i8 i16 i32 i64 u8 u16 u32 u64 isize usize f32 f64
syn keyword hewType     bool char string bytes duration instant timestamp
syn keyword hewType     HashMap HashSet Vec Option Result Some Ok Err Rc Weak
syn keyword hewType     Range
syn keyword hewType     Stream Sink Task Generator
syn keyword hewType     Send Sync Copy Clone Eq PartialOrd Ord Num Hash
syn keyword hewType     Display Debug Drop Decode Encode Serializable Resource

syn match   hewType        "\<[A-Z][a-zA-Z0-9_]*\>"

" @sync:contextual
syn keyword hewContextual  always backoff clone coalesce completion emit emits
syn keyword hewContextual  fails fallback intensity mailbox nowait overflow
syn keyword hewContextual  parallel reenter send suspends wired_to within

" ---- Functions ----
syn match   hewFuncDef     "\<fn\s\+\zs[a-zA-Z_][a-zA-Z0-9_]*"
syn match   hewFuncCall    "\<[a-zA-Z_][a-zA-Z0-9_]*\ze\s*("

" Retired forms are errors: the compiler reports E_PATH_LEGACY_SEPARATOR for
" `::` paths and E_LEGACY_TURBOFISH for `::<...>` scopes. Imports use `.{ }`.
syn match   hewLegacyPathSeparator "::"
syn match   hewLegacyTurbofish      "::\s*<"
syn match   hewLegacyGlobImport     "\%(\<import\>\s\+\)\@<=\S\+\%(::\|\.\)\*"

" Variants are contextual: `.Ok`, `.Err`, and user-defined `.Variant` forms
" are distinct from type names.
syn match   hewVariant     "\%([a-zA-Z0-9_]\)\@<!\.[A-Z][a-zA-Z0-9_]*\>"
" `-> T fails E` and `return error <expr>` are contextual: `fails` and `error`
" stay ordinary identifiers elsewhere, and after `return` an operator, call,
" index, `?`, `as`, `else`, `handle` or terminator keeps `error` a binding.
" The match starts at the whitespace before the word because a keyword in the
" generated contextual list would otherwise win at the word's own column.
syn match   hewFailureClause "\%([A-Za-z0-9_>)\]]\)\@<=\s\+fails\>\ze\s\+[A-Za-z_(\[]" contains=hewFailureWord
syn match   hewFailureReturn "\s\+return\s\+error\>\ze\s\+\%(\%(as\|else\|handle\)\>\)\@![A-Za-z0-9_\"'{.]" contains=hewFailureWord,hewReturnWord
syn match   hewFailureWord   "\<\%(fails\|error\)\>" contained
syn keyword hewReturnWord    return contained
syn match   hewWireTag     "@\d\+\>"
" Private only introduces a field before a name and colon.
syn match   hewPrivateField /\<private\>\ze\s\+[A-Za-z_][A-Za-z0-9_]*\s*:/
" Consume is contextual to a method receiver.
syn match   hewConsume     "\<consume\>\ze\s\+self\>"
syn match   hewRetired     "\<for\s\+await\>"
syn match   hewRetired     "\<async\s\+gen\s\+fn\>"
syn match   hewRetired     "|\s*after\>"
syn match   hewRetired     "\<await_restart\>"
syn match   hewRetired     "\<brutal_kill\>"

" Callable qualifiers and capture prefixes are contextual, not reserved names.
syn region  hewCallableCapabilities matchgroup=hewDecl start=/\%(\<fn\s*\)\@<=\[/ end=/\]/ contains=hewCallableCapability
" @sync:callable_qualifiers
syn keyword hewCallableCapability  var clone nowait once send contained
syn keyword hewCallableCapability  suspends contained

syn match   hewCapture     /\<capture\>\ze\s*(\s*var\>/

" ---- Labels ----
syn match   hewLabel       "'[a-zA-Z_][a-zA-Z0-9_]*"

" ---- Highlighting ----
hi def link hewLineComment   Comment
hi def link hewDocComment    SpecialComment
hi def link hewBlockComment  Comment
hi def link hewTodo          Todo

hi def link hewString        String
hi def link hewByteStr       String
hi def link hewRawStr        String
hi def link hewFmtStr        String
hi def link hewRawRegex      String
hi def link hewChar          Character
hi def link hewEscape        SpecialChar

hi def link hewNumber        Number

hi def link hewAttribute     PreProc

hi def link hewControl       Conditional
hi def link hewDecl          Keyword
hi def link hewActor         Keyword
hi def link hewSupervisor    Keyword
hi def link hewWire          Keyword
hi def link hewFailureWord   Keyword
hi def link hewReturnWord    hewControl
hi def link hewWireTag       Number
hi def link hewMachine       Keyword
hi def link hewOther         Keyword

hi def link hewBool          Boolean
hi def link hewNone          Constant
hi def link hewSelfType      Type
hi def link hewStrategy      Constant
hi def link hewContextual    Identifier

hi def link hewType          Type
hi def link hewVariant       Constant
hi def link hewFuncDef       Function
hi def link hewFuncCall      Function

hi def link hewOperator      Operator
hi def link hewLegacyPathSeparator Error
hi def link hewLegacyTurbofish      Error
hi def link hewLegacyGlobImport     Error
hi def link hewCloneOp       Operator
hi def link hewConsume       Keyword
hi def link hewCallableCapability Keyword
hi def link hewCapture       Keyword
hi def link hewPrivateField  Keyword
hi def link hewRetired       Error
hi def link hewLabel         Label

let b:current_syntax = 'hew'
