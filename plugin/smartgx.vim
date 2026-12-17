if exists('g:loaded_smartgx') &&! exists('g:debug_smartgx') | finish | endif
if exists('g:debug_smartgx')
    try
        nunmap gx
    catch /E31/
        echo "Caught E31"
    endtry
endif
let g:loaded_smartgx = v:true
let s:save_cpo = &cpo
set cpo&vim
let s:url_pat = '\v<(https?|file)://[^[:space:]<>"]*[^[:space:]<>".,;:!?)''\]]'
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

function! s:SmartgxBase(line) abort
    call <SID>Debug("START SmartgxBase")
    let l:current_line = a:line
    let l:url = matchstr(l:current_line, s:url_pat)
    if !empty(l:url)
        echo "Opening URL: " s:Truncate(l:url)
        execute 'Open ' . fnameescape(l:url)
    endif
    call <SID>Debug("END SmartgxBase")
endfunction
function! s:Smartgx() abort
    call <SID>Debug("START Smartgx")
    call <SID>SmartgxBase(getline("."))
    call <SID>Debug("END Smartgx")
endfunction
" test: https://www.google.com/
" test: https://www.google.com/?verylonglonglonglonglonglonglonglonglongstring
nnoremap <Plug>Smartgx; <Cmd>call <SID>Smartgx()<CR>

if !hasmapto('<Plug>Smartgx;', 'n')
    nmap gx <Plug>Smartgx;
endif

let &cpo = s:save_cpo
unlet s:save_cpo
