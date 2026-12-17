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
let s:handlers = [
            \ {'name': 'URL', 'pattern': s:url_pat, 'resolve': {match -> 'Open ' . fnameescape(match)}},
            \ ]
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
        if !empty(l:command)
            echo "Opening " .. l:handler.name .. ":" s:Truncate(l:match)
            if !a:isranged
                echo "(use visual mode -> gx or gX<text object> if this is the wrong one)"
            endif
            execute l:command
            break
        endif
    endfor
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
