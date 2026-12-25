" autoload/coolor/code.vim - colors for the languages Vim has no syntax for
" License: MIT (see LICENSE)
"
" Vim 8.0 knows neither Rust, TypeScript, Kotlin, Swift, Terraform, Vue nor
" many others. When Vim has its own syntax file for a language, it is used
" (and colored by the theme); otherwise vim-coolor colors the language with
" this simple builder: comments, strings, numbers, keywords, types,
" constants, functions, and what makes the language stand out (decorators,
" variables, interpolations...). Every group links to a common group.

let s:save_cpo = &cpo
set cpo&vim

" A language: {
"   'line':  line comment markers         'block': [[open, close], ...]
"   'nest':  block comments nest          'str':   quotes with \ escapes
"   'raw':   quotes without escapes       'triple': ['"""', ...]
"   'ml':    quotes of strings on several lines (else one line)
"   'char':  'x' character literals       'interp': patterns in strings
"   'kw' 'type' 'const': words            'typecap': Capitalized = type
"   'func':  word( is a function (default 1)
"   'icase': ignore case                  'num': pattern of numbers
"   'match': [[group, pattern], ...] with group Pre, Var, Key, Const, Type,
"            Func, Keyword, Punct or Section
"   'regions': [[start, end], ...] other strings
"   'heredoc': <<EOF ... EOF strings      'cms': 'commentstring'
" }
let s:c = {'line': ['//'], 'block': [['/*', '*/']], 'str': ['"', "'"]}
let s:hash = {'line': ['#'], 'str': ['"', "'"]}
let s:ml = {'line': ['--'], 'block': [['{-', '-}']], 'nest': 1, 'str': ['"'], 'char': 1,
      \ 'typecap': 1, 'func': 0}

function! s:lang(base, spec) abort
  return extend(deepcopy(a:base), a:spec)
endfunction

let s:js_kw = 'break case catch class const continue debugger default delete do else export extends'
      \ . ' finally for function if import in instanceof let new return super switch this throw try'
      \ . ' typeof var void while with yield async await of static get set from as'
let s:ts_kw = s:js_kw . ' enum implements interface package private protected public type namespace'
      \ . ' declare abstract readonly keyof infer is satisfies module override accessor unique'
let s:ts = s:lang(s:c, {'str': ['"', "'", '`'], 'ml': ['`'], 'interp': ['\${[^}]*}'],
      \ 'kw': s:ts_kw, 'const': 'true false null undefined NaN Infinity',
      \ 'type': 'string number boolean any unknown never object symbol bigint',
      \ 'typecap': 1, 'match': [['Pre', '@\h\w*']]})
let s:clike_gpu = {'match': [['Pre', '^\s*#\s*\h\w*']], 'const': 'true false'}

let s:langs = {
      \ 'typescript': s:ts,
      \ 'typescriptreact': s:lang(s:ts, {'jsx': 1}),
      \ 'rust': s:lang(s:c, {'str': ['"'], 'nest': 1, 'char': 1,
      \   'kw': 'as async await break const continue crate dyn else enum extern fn for if impl in'
      \     . ' let loop match mod move mut pub ref return self Self static struct super trait type'
      \     . ' unsafe use where while yield macro_rules union',
      \   'type': 'bool char str u8 u16 u32 u64 u128 usize i8 i16 i32 i64 i128 isize f32 f64',
      \   'const': 'true false None Some Ok Err', 'typecap': 1,
      \   'match': [['Pre', '#!\=\[[^\]]*\]'], ['Pre', '\<\h\w*!\ze\s*[(\[{]'],
      \     ['Var', '''\h\w*\>''\@!']], 'regions': [['\<b\=r\z(#*\)"', '"\z1']]}),
      \ 'kotlin': s:lang(s:c, {'str': ['"'], 'nest': 1, 'char': 1, 'triple': ['"""'],
      \   'interp': ['\${[^}]*}', '\$\h\w*'],
      \   'kw': 'as break class continue do else for fun if in interface is object package return'
      \     . ' super this throw try typealias typeof val var when while by catch constructor'
      \     . ' finally get import init set where abstract annotation companion const data enum'
      \     . ' expect actual external final infix inline inner internal lateinit noinline open'
      \     . ' operator out override private protected public reified sealed suspend tailrec vararg',
      \   'type': 'Int Long Short Byte Float Double Boolean Char String Unit Any Nothing',
      \   'const': 'true false null', 'typecap': 1, 'match': [['Pre', '@\h[A-Za-z0-9_:]*']]}),
      \ 'dart': s:lang(s:c, {'nest': 1, 'triple': ['"""', "'''"], 'interp': ['\${[^}]*}', '\$\h\w*'],
      \   'kw': 'abstract as assert async await base break case catch class const continue covariant'
      \     . ' default deferred do dynamic else enum export extends extension external factory final'
      \     . ' finally for get hide if implements import in interface is late library mixin new on'
      \     . ' operator part required rethrow return sealed set show static super switch sync this'
      \     . ' throw try typedef var void when while with yield',
      \   'type': 'int double num bool String List Map Set Future Stream Object Never',
      \   'const': 'true false null', 'typecap': 1, 'match': [['Pre', '@\h\w*']]}),
      \ 'swift': s:lang(s:c, {'str': ['"'], 'nest': 1, 'triple': ['"""'], 'interp': ['\\([^)]*)'],
      \   'kw': 'associatedtype class deinit enum extension fileprivate func import init inout'
      \     . ' internal let open operator private protocol public rethrows static struct subscript'
      \     . ' typealias var break case catch continue default defer do else fallthrough for guard'
      \     . ' if in repeat return throw throws switch where while as await async is self Self'
      \     . ' super try some any convenience dynamic final indirect lazy mutating optional'
      \     . ' override required unowned weak willSet didSet get set',
      \   'type': 'Int Double Float Bool String Character Void', 'const': 'true false nil',
      \   'typecap': 1, 'match': [['Pre', '[@#]\h\w*']]}),
      \ 'elm': s:lang(s:ml, {'triple': ['"""'],
      \   'kw': 'if then else case of let in type alias module exposing import as port where'}),
      \ 'purescript': s:lang(s:ml, {'triple': ['"""'],
      \   'kw': 'module where import data type newtype class instance derive foreign if then else'
      \     . ' case of let in do ado forall infixl infixr infix as hiding'}),
      \ 'idris2': s:lang(s:ml, {'kw': 'module import namespace data record interface implementation'
      \     . ' where if then else case of let in do with total partial covering public export'
      \     . ' private mutual parameters using auto impossible rewrite'}),
      \ 'agda': s:lang(s:ml, {'char': 0, 'kw': 'module where import open data record field'
      \     . ' constructor postulate primitive let in with rewrite abstract private instance mutual'
      \     . ' infix infixl infixr syntax pattern forall'}),
      \ 'lean': s:lang(s:ml, {'block': [['/-', '-/']], 'char': 0,
      \   'kw': 'theorem lemma def example structure class instance inductive where fun let in match'
      \     . ' with if then else do return have show from by calc namespace section end open'
      \     . ' variable universe import axiom noncomputable private protected partial mutual'
      \     . ' deriving at', 'type': 'Nat Int Prop Type Bool String List', 'const': 'true false',
      \   'match': [['Pre', '@\[[^\]]*\]'], ['Pre', '#\h\w*']]}),
      \ 'nix': {'line': ['#'], 'block': [['/*', '*/']], 'str': ['"'], 'ml': ['"'],
      \   'interp': ['\${[^}]*}'], 'kw': 'let in with rec inherit if then else assert import or',
      \   'const': 'true false null', 'func': 0,
      \   'regions': [["''", "''"]], 'match': [['Key', '\h[-A-Za-z0-9_.]*\ze\s*=[^=]'],
      \     ['Var', '<[^>]\+>\|\.\{0,2}\/[-A-Za-z0-9._+\/]\+']]},
      \ 'hcl': {'line': ['#', '//'], 'block': [['/*', '*/']], 'str': ['"'], 'interp': ['\${[^}]*}'],
      \   'heredoc': 1, 'kw': 'for in if else endif endfor',
      \   'type': 'string number bool list map set object tuple any', 'const': 'true false null',
      \   'match': [['Key', '^\s*\h[-A-Za-z0-9_]*\ze\s*='], ['Section', '^\s*\h[-A-Za-z0-9_]*\ze\%(\s\+"[^"]*"\)*\s*{']]},
      \ 'zig': s:lang(s:c, {'str': ['"'], 'block': [], 'char': 1,
      \   'kw': 'addrspace align allowzero and anyframe anytype asm async await break callconv'
      \     . ' catch comptime const continue defer else enum errdefer error export extern fn for if'
      \     . ' inline linksection noalias noinline nosuspend opaque or orelse packed pub resume'
      \     . ' return struct suspend switch test threadlocal try union unreachable usingnamespace'
      \     . ' var volatile while',
      \   'type': 'i8 u8 i16 u16 i32 u32 i64 u64 i128 u128 isize usize f16 f32 f64 f128 bool void'
      \     . ' type anyerror noreturn', 'const': 'true false null undefined',
      \   'match': [['Pre', '@\h\w*'], ['String', '\\\\.*$']]}),
      \ 'odin': s:lang(s:c, {'nest': 1, 'raw': ['`'], 'char': 1, 'str': ['"'],
      \   'kw': 'import foreign package proc struct enum union bit_set map dynamic if else when for'
      \     . ' in not_in do switch case defer return break continue fallthrough using distinct cast'
      \     . ' transmute auto_cast or_else or_return context where',
      \   'type': 'int uint i8 u8 i16 u16 i32 u32 i64 u64 f32 f64 bool b8 b32 string cstring rawptr'
      \     . ' rune byte any typeid', 'const': 'true false nil', 'match': [['Pre', '[#@]\h\w*']]}),
      \ 'thrift': s:lang(s:c, {'line': ['//', '#'],
      \   'kw': 'include cpp_include namespace const typedef enum struct union exception service'
      \     . ' extends oneway throws required optional void',
      \   'type': 'bool byte i8 i16 i32 i64 double string binary list map set uuid', 'const': 'true false'}),
      \ 'graphql': {'line': ['#'], 'str': ['"'], 'triple': ['"""'], 'func': 0, 'typecap': 1,
      \   'kw': 'query mutation subscription fragment on type interface union enum input scalar'
      \     . ' schema extend directive implements repeatable',
      \   'type': 'Int Float String Boolean ID', 'const': 'true false null',
      \   'match': [['Pre', '@\h\w*'], ['Var', '\$\h\w*']]},
      \ 'fish': {'line': ['#'], 'str': ['"'], 'raw': ["'"], 'interp': ['\$\h\w*'], 'func': 0,
      \   'kw': 'and begin break builtin case command continue else end for function if in not or'
      \     . ' return set switch while argparse', 'const': 'true false',
      \   'match': [['Var', '\$\h\w*'], ['Key', '\s\zs--\=[A-Za-z][-A-Za-z0-9]*']]},
      \ 'ps1': {'line': ['#'], 'block': [['<#', '#>']], 'str': ['"'], 'raw': ["'"], 'icase': 1,
      \   'interp': ['\$\%({[^}]*}\|\h[A-Za-z0-9_:]*\)', '\$([^)]*)'],
      \   'kw': 'begin break catch class continue data define do dynamicparam else elseif end enum'
      \     . ' exit filter finally for foreach from function if in param process return switch'
      \     . ' throw trap try until using var while workflow',
      \   'match': [['Var', '\$\%({[^}]*}\|\h[A-Za-z0-9_:]*\)'], ['Const', '\$\%(true\|false\|null\)\>'],
      \     ['Func', '\<\u\l\+-\u\w*'], ['Type', '\[[A-Za-z][A-Za-z0-9.]*\%(\[\]\)\=\]'],
      \     ['Keyword', '\s\zs-\%(eq\|ne\|gt\|ge\|lt\|le\|like\|notlike\|match\|notmatch\|contains\|notcontains\|in\|notin\|replace\|and\|or\|not\|xor\|is\|isnot\|as\|f\)\>'],
      \   ], 'regions': [['@"\s*$', '^"@'], ["@'\\s*$", "^'@"]]},
      \ 'elixir': {'line': ['#'], 'str': ['"', "'"], 'triple': ['"""'], 'interp': ['#{[^}]*}'],
      \   'typecap': 1, 'kw': 'def defp defmodule defmacro defmacrop defstruct defprotocol defimpl'
      \     . ' defdelegate defguard defexception do end fn if else unless case cond with for'
      \     . ' receive try catch rescue after raise when and or not in import require alias use'
      \     . ' quote unquote', 'const': 'true false nil',
      \   'match': [['Const', '\%(^\|[^:]\)\zs:\h\w*[?!]\='], ['Key', '\<\h\w*:\ze\s'], ['Pre', '@\h\w*'],
      \     ['String', '\~[a-zA-Z]\%(/[^/]*/\|([^)]*)\|{[^}]*}\|\[[^\]]*\]\||[^|]*|\|"[^"]*"\)[a-zA-Z]*']]},
      \ 'fsharp': {'line': ['//'], 'block': [['(*', '*)']], 'nest': 1, 'str': ['"'], 'char': 1,
      \   'triple': ['"""'], 'typecap': 1,
      \   'kw': 'abstract and as assert base begin class default delegate do done downcast downto'
      \     . ' elif else end exception extern finally fixed for fun function global if in inherit'
      \     . ' inline interface internal lazy let match member module mutable namespace new not of'
      \     . ' open or override private public rec return select sig static struct then to try type'
      \     . ' upcast use val void when while with yield',
      \   'type': 'int float string bool unit char byte decimal list option seq array',
      \   'const': 'true false null None Some', 'match': [['Pre', '\[<[^>]*>\]'], ['Pre', '^\s*#\h\w*'],
      \     ['String', '@"\%([^"]\|""\)*"']]},
      \ 'rescript': s:lang(s:c, {'str': ['"', '`'], 'ml': ['`'], 'interp': ['\${[^}]*}'], 'char': 1,
      \   'kw': 'let rec and type module open include external if else switch when for in to downto'
      \     . ' while try catch exception as mutable private constraint assert lazy async await',
      \   'const': 'true false', 'typecap': 1, 'match': [['Pre', '[@%]\h[A-Za-z0-9_.]*']]}),
      \ 'reason': s:lang(s:c, {'str': ['"'], 'char': 1, 'typecap': 1,
      \   'kw': 'let rec and type module open include external if else switch when for in to downto'
      \     . ' while try exception as mutable fun pub pri', 'const': 'true false',
      \   'match': [['Pre', '\[@[^\]]*\]']]}),
      \ 'gdscript': {'line': ['#'], 'str': ['"', "'"], 'triple': ['"""', "'''"], 'typecap': 1,
      \   'kw': 'if elif else for while match break continue pass return class class_name extends'
      \     . ' is in as self signal func static const enum var onready export setget tool'
      \     . ' breakpoint preload await yield and or not super',
      \   'type': 'int float bool void', 'const': 'true false null PI TAU INF NAN',
      \   'match': [['Pre', '@\h\w*'], ['Var', '\$\h[A-Za-z0-9_/]*']]},
      \ 'gdshader': s:lang(s:c, extend(copy(s:clike_gpu), {
      \   'kw': 'shader_type render_mode uniform varying const in out inout if else for while do'
      \     . ' break continue return discard switch case default struct',
      \   'type': 'void bool int uint float vec2 vec3 vec4 ivec2 ivec3 ivec4 uvec2 uvec3 uvec4 bvec2'
      \     . ' bvec3 bvec4 mat2 mat3 mat4 sampler2D samplerCube'})),
      \ 'glsl': s:lang(s:c, extend(copy(s:clike_gpu), {
      \   'kw': 'attribute const uniform varying buffer shared layout centroid flat smooth'
      \     . ' noperspective patch sample break continue do for while switch case default if else'
      \     . ' subroutine in out inout invariant precise discard return struct precision highp'
      \     . ' mediump lowp',
      \   'type': 'void bool int uint float double vec2 vec3 vec4 dvec2 dvec3 dvec4 bvec2 bvec3 bvec4'
      \     . ' ivec2 ivec3 ivec4 uvec2 uvec3 uvec4 mat2 mat3 mat4 mat2x2 mat3x3 mat4x4 sampler1D'
      \     . ' sampler2D sampler3D samplerCube image2D',
      \   'match': [['Pre', '^\s*#\s*\h\w*'], ['Const', '\<gl_\w\+']]})),
      \ 'hlsl': s:lang(s:c, extend(copy(s:clike_gpu), {
      \   'kw': 'break continue do for while if else switch case default return discard struct'
      \     . ' class interface namespace typedef cbuffer tbuffer register packoffset static const'
      \     . ' uniform extern volatile in out inout inline shared groupshared nointerpolation'
      \     . ' linear centroid sample row_major column_major technique pass',
      \   'type': 'void bool int uint dword half float double vector matrix float2 float3 float4'
      \     . ' float2x2 float3x3 float4x4 int2 int3 int4 uint2 uint3 uint4 half2 half3 half4'
      \     . ' Texture2D Texture3D TextureCube SamplerState sampler2D RWTexture2D StructuredBuffer',
      \   'match': [['Pre', '^\s*#\s*\h\w*'], ['Pre', ':\s*\zs[A-Z_][A-Z0-9_]*\>']]})),
      \ 'metal': s:lang(s:c, extend(copy(s:clike_gpu), {
      \   'kw': 'using namespace template typename class struct enum union if else for while do'
      \     . ' switch case default break continue return constexpr const static inline kernel'
      \     . ' vertex fragment device constant threadgroup thread',
      \   'type': 'void bool char int uint short ushort half float double float2 float3 float4 half2'
      \     . ' half3 half4 int2 int3 int4 uint2 uint3 uint4 float2x2 float3x3 float4x4 texture2d sampler',
      \   'match': [['Pre', '^\s*#\s*\h\w*'], ['Pre', '\[\[[^\]]*\]\]']]})),
      \ 'wgsl': s:lang(s:c, {'nest': 1, 'str': ['"'],
      \   'kw': 'alias break case const const_assert continue continuing default diagnostic'
      \     . ' discard else enable fn for if let loop override requires return struct switch var while',
      \   'type': 'bool f16 f32 i32 u32 vec2 vec3 vec4 vec2f vec3f vec4f vec2i vec3i vec4i vec2u'
      \     . ' vec3u vec4u mat2x2 mat3x3 mat4x4 mat4x4f array atomic ptr sampler texture_2d',
      \   'const': 'true false', 'match': [['Pre', '@\h\w*']]}),
      \ 'prisma': {'line': ['//'], 'str': ['"'], 'func': 0, 'typecap': 1,
      \   'kw': 'model enum datasource generator type view',
      \   'type': 'String Int BigInt Float Decimal Boolean DateTime Json Bytes Unsupported',
      \   'const': 'true false null', 'match': [['Pre', '@@\=\h[A-Za-z0-9_.]*']]},
      \ 'cypher': {'line': ['//'], 'block': [['/*', '*/']], 'str': ['"', "'"], 'raw': ['`'], 'icase': 1,
      \   'kw': 'match optional where return with unwind order by skip limit create merge delete'
      \     . ' detach set remove on call yield union all distinct as and or xor not in starts ends'
      \     . ' contains is case when then else end exists foreach load csv from headers using'
      \     . ' index constraint asc desc', 'const': 'true false null',
      \   'match': [['Var', '\$\h\w*'], ['Type', '\%([(\[]\h\w*\|[(\[]\)\@<=:\h\w*']]},
      \ 'dbml': {'line': ['//'], 'block': [['/*', '*/']], 'str': ['"', "'"], 'triple': ["'''"],
      \   'func': 0, 'kw': 'Table Ref Enum Project TableGroup Note indexes as',
      \   'type': 'int integer varchar text bool boolean timestamp date decimal float uuid json bigint',
      \   'const': 'true false null', 'match': [['Pre', '\[[^\]]*\]']]},
      \ 'dhall': {'line': ['--'], 'block': [['{-', '-}']], 'nest': 1, 'str': ['"'], 'ml': ['"'],
      \   'interp': ['\${[^}]*}'], 'func': 0,
      \   'kw': 'if then else let in as using merge missing forall with toMap assert showConstructor',
      \   'type': 'Bool Natural Integer Double Text List Optional Type Kind Sort',
      \   'const': 'True False None Some', 'regions': [["''", "''"]]},
      \ 'bicep': {'line': ['//'], 'block': [['/*', '*/']], 'str': ["'"], 'triple': ["'''"],
      \   'interp': ['\${[^}]*}'],
      \   'kw': 'targetScope resource module param var output existing for in if import func type'
      \     . ' metadata using with as', 'type': 'string int bool object array',
      \   'const': 'true false null', 'match': [['Pre', '@\h\w*']]},
      \ 'cue': {'line': ['//'], 'str': ['"', "'"], 'triple': ['"""', "'''"], 'interp': ['\\([^)]*)'],
      \   'kw': 'package import for in if let', 'const': 'true false null',
      \   'type': 'string int float bool bytes number top bottom', 'match': [['Pre', '[@#]\h\w*']]},
      \ 'jsonnet': {'line': ['//', '#'], 'block': [['/*', '*/']], 'str': ['"', "'"],
      \   'kw': 'local function if then else for in import importstr importbin error assert self'
      \     . ' super tailstrict', 'const': 'true false null',
      \   'regions': [['|||', '|||']], 'match': [['Key', '\h\w*\ze\s*::\=:\=[^:=]'], ['Func', '\<std\.\h\w*']]},
      \ 'rego': {'line': ['#'], 'str': ['"'], 'raw': ['`'],
      \   'kw': 'package import as default else every if in not some with contains',
      \   'const': 'true false null'},
      \ 'sentinel': {'line': ['//', '#'], 'block': [['/*', '*/']], 'str': ['"'],
      \   'kw': 'import param rule func return if else for as when case all any filter map in'
      \     . ' contains matches is not and or xor break continue',
      \   'const': 'true false null undefined'},
      \ 'puppet': {'line': ['#'], 'block': [['/*', '*/']], 'str': ['"'], 'raw': ["'"], 'func': 0,
      \   'interp': ['\${[^}]*}', '\$\h[A-Za-z0-9_:]*'],
      \   'kw': 'class define node inherits include require contain if elsif else unless case default'
      \     . ' function type and or in', 'const': 'true false undef',
      \   'match': [['Var', '\$\%(::\)\=\h\w*\%(::\h\w*\)*'], ['Key', '\h\w*\ze\s*=>'],
      \     ['Type', '^\s*\h\w*\%(::\h\w*\)*\ze\s*{']]},
      \ 'cqlang': {'line': ['--', '//'], 'block': [['/*', '*/']], 'str': ["'"], 'raw': ['"'], 'icase': 1,
      \   'kw': 'select from where and or insert into values update set delete create alter drop'
      \     . ' table keyspace index type function aggregate materialized view if exists not primary'
      \     . ' key with order by limit allow filtering using ttl timestamp batch begin apply grant'
      \     . ' revoke use truncate clustering asc desc in contains',
      \   'type': 'ascii bigint blob boolean counter date decimal double duration float inet int list'
      \     . ' map set smallint text time timeuuid tinyint tuple uuid varchar varint frozen',
      \   'const': 'true false null'},
      \ 'sbt': s:lang(s:c, {'str': ['"'], 'triple': ['"""'], 'char': 1,
      \   'kw': 'abstract case catch class def do else extends final finally for if implicit import'
      \     . ' lazy match new object override package private protected return sealed super this'
      \     . ' throw trait try type val var while with yield',
      \   'const': 'true false null', 'match': [['Keyword', ':=\|++=\|+=\|%%\=']]}),
      \ 'meson': {'line': ['#'], 'str': ["'"], 'triple': ["'''"],
      \   'kw': 'if elif else endif foreach endforeach break continue and or not in',
      \   'const': 'true false'},
      \ 'wat': {'line': [';;'], 'block': [['(;', ';)']], 'nest': 1, 'str': ['"'], 'func': 0,
      \   'kw': 'module func param result local global memory table elem data import export type'
      \     . ' start call call_indirect if then else end block loop br br_if br_table return drop'
      \     . ' select unreachable nop mut offset',
      \   'type': 'i32 i64 f32 f64 v128 funcref externref',
      \   'match': [['Var', '\$[^ \t()]\+'], ['Func', '\<[if]\%(32\|64\)\.[a-z_0-9]\+']]},
      \ 'solution': {'line': ['#'], 'str': ['"'], 'func': 0,
      \   'kw': 'Project EndProject ProjectSection EndProjectSection Global EndGlobal GlobalSection'
      \     . ' EndGlobalSection', 'match': [['Const', '{\x\{8}-\%(\x\{4}-\)\{3}\x\{12}}'],
      \     ['Key', '^\s*[^=#"]\{-}\ze\s*=']]},
      \ 'gdresource': {'line': [';'], 'str': ['"'], 'const': 'true false null',
      \   'match': [['Section', '^\s*\[.*\]'], ['Key', '^\s*[A-Za-z0-9_\/:.]\+\ze\s*=']]},
      \ 'stylus': {'line': ['//'], 'block': [['/*', '*/']], 'str': ['"', "'"], 'func': 1,
      \   'num': '\<\d\+\%(\.\d\+\)\=\%(px\|em\|rem\|%\|vh\|vw\|vmin\|vmax\|s\|ms\|deg\|fr\|pt\)\=\>',
      \   'kw': 'if else unless for in return', 'const': 'true false null !important',
      \   'match': [['Section', '^[.#&:*>~+A-Za-z\[][^=]*$'], ['Key', '^\s\+[a-z-]\+\ze\%(\s*:\|\s\+\S\)'],
      \     ['Const', '#\x\{3,8}\>'], ['Var', '\$\h[-A-Za-z0-9_]*'], ['Pre', '@\h[-A-Za-z0-9_]*']]},
      \ }

let s:langs.terraform = s:langs.hcl
let s:langs['terraform-vars'] = s:langs.hcl

" Numbers: 10, 1_000, 0xff, 0o17, 0b101, 1.5e-3, with a type suffix.
let s:num = '\<\%(0[xX]\x[0-9A-Fa-f_]*\|0[oO]\o[0-7_]*\|0[bB][01][01_]*\|\d[0-9_]*\%(\.\d[0-9_]*\)\=\%([eE][-+]\=\d\+\)\=\)\%([a-zA-Z][a-zA-Z0-9]*\)\=\>'

function! coolor#code#languages() abort
  return sort(keys(s:langs))
endfunction

" The 'commentstring' of a language: '//%s', '#%s'...
function! coolor#code#commentstring(ft) abort
  let lang = get(s:langs, a:ft, {})
  if has_key(lang, 'cms')
    return lang.cms
  elseif !empty(get(lang, 'line', []))
    return lang.line[0] . ' %s'
  elseif !empty(get(lang, 'block', []))
    return lang.block[0][0] . ' %s ' . lang.block[0][1]
  endif
  return ''
endfunction

" A pattern delimiter that is not in {pat}.
function! s:delim(pat) abort
  for d in ['/', '+', '!', '@', '%', ',', ';', '~']
    if stridx(a:pat, d) < 0
      return d
    endif
  endfor
  return "\x01"
endfunction

function! s:match(group, pat, ...) abort
  let dl = s:delim(a:pat)
  let extra = a:0 ? a:1 : ''
  execute 'syntax match ' . a:group . ' ' . dl . a:pat . dl . ' ' . extra
endfunction

function! s:region(group, start, end, extra) abort
  let ds = s:delim(a:start)
  let de = s:delim(a:end)
  execute 'syntax region' a:group a:extra 'start=' . ds . a:start . ds 'end=' . de . a:end . de
endfunction

function! s:words(group, words) abort
  let words = split(a:words)
  " The options of ":syntax keyword" cannot be keywords: they become matches.
  let reserved = ['contains', 'contained', 'containedin', 'nextgroup', 'transparent', 'skipwhite',
        \ 'skipnl', 'skipempty', 'oneline', 'fold', 'display', 'extend', 'keepend', 'excludenl',
        \ 'conceal', 'cchar', 'concealends']
  let kw = filter(copy(words), 'v:val =~# "^\\k\\+$" && index(reserved, v:val) < 0')
  let other = filter(copy(words), 'v:val !~# "^\\k\\+$" || index(reserved, v:val) >= 0')
  while !empty(kw)
    execute 'syntax keyword' a:group join(remove(kw, 0, min([len(kw), 40]) - 1))
  endwhile
  for word in other
    call s:match(a:group, (word =~# '^\k' ? '\<' : '') . '\V' . escape(word, '\') . '\m\%(\k\)\@!')
  endfor
endfunction

" Build the syntax of {ft}, a language of s:langs.
function! coolor#code#build(ft) abort
  let L = s:langs[a:ft]
  execute 'syntax case' (get(L, 'icase', 0) ? 'ignore' : 'match')
  call coolor#syntax#todo()
  call s:match('coolorCodeNumber', get(L, 'num', s:num))
  if get(L, 'func', 1)
    call s:match('coolorCodeFunction', '\<\h\w*\ze\s*(')
  endif
  if get(L, 'typecap', 0)
    call s:match('coolorCodeType', '\<\u\w*\>')
  endif
  for [group, pat] in get(L, 'match', [])
    if group !=# 'String'
      call s:match('coolorCode' . group, pat)
    endif
  endfor
  call s:words('coolorCodeKeyword', get(L, 'kw', ''))
  call s:words('coolorCodeType', get(L, 'type', ''))
  call s:words('coolorCodeConstant', get(L, 'const', ''))
  " Strings.
  call s:match('coolorCodeEscape', '\\\%(x\x\{2}\|u{\x\+}\|u\x\{4}\|U\x\{8}\|\o\{1,3}\|.\)', 'contained')
  let inside = 'contains=coolorCodeEscape,coolorCodeInterp'
  for pat in get(L, 'interp', [])
    call s:match('coolorCodeInterp', pat, 'contained')
  endfor
  let ml = get(L, 'ml', [])
  for q in get(L, 'str', [])
    let one = index(ml, q) < 0 ? 'oneline' : ''
    call s:region('coolorCodeString', q, q, one . ' skip=/\\\\\|\\' . escape(q, '/') . '/ ' . inside)
  endfor
  for q in get(L, 'raw', [])
    call s:region('coolorCodeString', q, q, index(ml, q) < 0 ? 'oneline' : '')
  endfor
  if get(L, 'char', 0)
    call s:match('coolorCodeString', '''\%(\\\%(x\x\+\|u{\x\+}\|u\x\{4}\|.\)\|[^\\'']\)''')
  endif
  for q in get(L, 'triple', [])
    call s:region('coolorCodeString', q, q, inside)
  endfor
  for [group, pat] in get(L, 'match', [])
    if group ==# 'String'
      call s:match('coolorCodeString', pat, inside)
    endif
  endfor
  for [start, end] in get(L, 'regions', [])
    call s:region('coolorCodeString', start, end, inside)
  endfor
  if get(L, 'heredoc', 0)
    syntax region coolorCodeString start=/<<-\=\~\=\z(\h\w*\)\s*$/ end=/^\s*\z1\>/
          \ contains=coolorCodeInterp
  endif
  if get(L, 'jsx', 0)
    call s:jsx()
  endif
  " Comments last: they win over what starts at the same place.
  for [open, close] in get(L, 'block', [])
    let nest = get(L, 'nest', 0) ? ',coolorCodeComment' : ''
    call s:region('coolorCodeComment', '\V' . escape(open, '\'), '\V' . escape(close, '\'),
          \ 'contains=coolorTodo' . nest)
  endfor
  for mark in get(L, 'line', [])
    call s:match('coolorCodeComment', '\V' . escape(mark, '\') . '\m.*$', 'contains=coolorTodo')
  endfor
  syntax sync minlines=100
  call coolor#syntax#link({'coolorCodeKeyword': 'coolorKeyword', 'coolorCodeType': 'coolorType',
        \ 'coolorCodeConstant': 'coolorConstant', 'coolorCodeNumber': 'coolorNumber',
        \ 'coolorCodeString': 'coolorString', 'coolorCodeEscape': 'coolorEscape',
        \ 'coolorCodeInterp': 'coolorVariable', 'coolorCodeComment': 'coolorComment',
        \ 'coolorCodeFunction': 'coolorFunction', 'coolorCodePre': 'coolorDirective',
        \ 'coolorCodeVar': 'coolorVariable', 'coolorCodeKey': 'coolorKey',
        \ 'coolorCodeConst': 'coolorConstant', 'coolorCodeFunc': 'coolorFunction',
        \ 'coolorCodePunct': 'coolorPunct', 'coolorCodeSection': 'coolorSection'})
endfunction

" JSX in TSX files: <Tag attr={...}>, only where an expression can start, so
" that a < b and Array<T> stay what they are.
function! s:jsx() abort
  let inside = coolor#syntax#tags(1)
  syntax clear coolorXmlTag
  execute 'syntax region coolorXmlTag matchgroup=coolorXmlTagDelim'
        \ 'start=+\%(\%(^\|[(,=:?&|{}\[]\|return\)\s*\)\@<=<\ze[A-Za-z_]+'
        \ 'end=+/\=>+ contains=' . inside . ',coolorCodeJsxExpr'
  execute 'syntax region coolorXmlTag matchgroup=coolorXmlTagDelim'
        \ 'start=+</\ze[A-Za-z_]+ end=+>+ contains=' . inside
  syntax region coolorCodeJsxExpr matchgroup=coolorXmlTagDelim start=/{/ end=/}/ contained
        \ contains=TOP
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
