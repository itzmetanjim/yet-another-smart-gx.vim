if exists('g:loaded_smartgx') &&! exists('g:debug_smartgx') | finish | endif
if exists('g:debug_smartgx')
    try
        nunmap gx
    catch /E31/
        echo "Caught E31"
    endtry
endif
function! s:GitOriginWebURL() abort
    let dir=expand('%:p:h')
    let url=trim(system('git -C ' .. shellescape(dir) .. ' remote get-url origin'))
    if v:shell_error
        return v:false
    endif
    let url=substitute(url, '\v^git\@([^:]+):', 'https://\1/', '')
    let url=substitute(url, '\v^ssh://([^@]+\@)?', 'https://', '')
    let url=substitute(url, '\.git$', '', '')
    let url=substitute(url, '\v\/$', '', '')
    return url
endfunction
function! OpenGHIssue(number) abort
    let num=matchstr(a:number,"\\v^#\\zs.*")
    let repo=<SID>GitOriginWebURL()
    if empty(repo)
        return v:false
    endif
    return 'Open ' .. fnameescape(repo .. "/issues/" .. num)
endfunction
let g:loaded_smartgx = v:true
let s:save_cpo = &cpo
set cpo&vim
let s:url_pat = '\v<(https?|file)://[^[:space:]<>"]*[^[:space:]<>".,;:!?)''\]]'
function! s:OpenRefURL(ref) abort
    let pat = '\c\v^\s{0,3}\[\V' .. escape(a:ref, '\') .. '\v\]:\s*(\S+)'
    for line in getline(1,'$')
        let m = matchlist(line,pat)
        if !empty(m)
            return 'Open ' .. fnameescape(m[1])
        endif
    endfor
    return v:false
endfunction
let s:handlers = [
            \ {'name': 'URL', 'pattern': s:url_pat, 'resolve': {match -> 'Open ' .. fnameescape(match)}},
            \ {'name': 'reference link', 'pattern': '\v!@<!\[([^\]]+)\]\[\zs([^\]]*)\ze\]', 'resolve': {match -> <SID>OpenRefURL(match)}},
            \ {'name': 'email', 'pattern': '\v<[[:alnum:]._%+-]+\@[[:alnum:].-]+\.\a{2,}>', 'resolve': {match -> "Open mailto:" .. fnameescape(match)}},
            \ {'name': 'DOI', 'pattern': '\v<10\.\d{4,9}/[-._;()/:[:alnum:]]*[[:alnum:]]', 'resolve': {match -> "Open https://doi.org/" .. fnameescape(match)}},
            \ {'name': 'GitHub issue/PR', 'pattern':'\v%([[:alnum:]/._-])@1<![[:alnum:]][[:alnum:]-]{,38}/[[:alnum:]._-]+#\d+>', 'resolve': {match -> "Open https://github.com/" .. fnameescape(substitute(match,"#","/issues/","")) }},
            \ {'name': 'issue/PR', 'pattern': '\v%(^|\W)\zs#\d+>', 'resolve': {match -> OpenGHIssue(match) }}
            \ ]
" test: https://www.google.com/
" test: https://www.google.com/?verylonglonglonglonglonglonglonglonglongstring
" test: #123
" test: [link][ref], uncomment the line below temporarily
" [ref]: https://example.com
" test: example@example.com
" test: 10.21105/joss.03362
" test: itzmetanjim/yet-another-smart-gx.vim#123

function! s:Debug(string) abort
    if exists("g:debug_smartgx")
        echo a:string
    endif
    return
endfunction
function! s:Truncate(string) abort
    "call <SID>Debug("START Truncate")"
    if strchars(a:string)>50
        return matchstr(a:string,"\\v^.{22}") ..
                    \ "[...]" .. matchstr(a:string,"\\v.{23}$")
    else
        return a:string
    endif
    echo "huh??"
    return a:string
    "call <SID>Debug("END Truncate")"
endfunction

function! s:SmartgxBase(line,isranged = v:false) abort
    call <SID>Debug("START SmartgxBase")
    let l:current_line = a:line
    for l:handler in s:handlers
        let l:match = matchstr(l:current_line, l:handler.pattern)
        if empty(l:match)
            continue
        endif
        let l:command = l:handler.resolve(l:match)
        " echo l:match empty(l:match) l:command empty(l:command)
        if !empty(l:command)
            echo "Opening " .. l:handler.name .. ":" s:Truncate(l:match)
            if !a:isranged
                echo "(use visual mode -> gx or gX<text object> if this is the wrong one)"
            endif
            execute l:command
            break
        else
            continue
            " im using empty command (or v:false) to mean "this doesnt apply"
        endif
    endfor
    call <SID>Debug("END SmartgxBase")
endfunction
function! s:Smartgx() abort
    call <SID>Debug("START Smartgx")
    call <SID>SmartgxBase(getline("."))
    call <SID>Debug("END Smartgx")
endfunction
nnoremap <Plug>Smartgx; <Cmd>call <SID>Smartgx()<CR>

if !hasmapto('<Plug>Smartgx;', 'n')
    nmap gx <Plug>Smartgx;
endif

let &cpo = s:save_cpo
unlet s:save_cpo
