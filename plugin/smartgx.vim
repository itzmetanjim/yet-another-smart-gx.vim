if exists('g:loaded_smartgx') &&! exists('g:debug_smartgx') | finish | endif
if exists('g:debug_smartgx')
    try
        nunmap gx
    catch /E31/
        echo "Caught E31"
    endtry
    try
        vunmap gx
    catch /E31/
        echo "Caught E31"
    endtry
    try
        nunmap gX
        nunmap gXX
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
function! s:OpenGHIssue(number) abort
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

function! s:OpenFile(match) abort
    let path = a:match =~# '^[~$]' ? expand(a:match) : a:match
    if !(filereadable(path) || isdirectory(path))
        return v:false
    endif
    return "edit " .. fnameescape(path)
endfunction
function! s:ViewCommit(match, dir) abort
    new
    setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted
    call setline(1, systemlist('git -C ' .. shellescape(a:dir) .. ' show ' .. shellescape(a:match)))
    setlocal filetype=git nomodifiable
    execute 'silent file' fnameescape('git-show-' .. a:match[:7])
endfunction

function! s:ReturnCommitViewCmd(match) abort
    let l:sha=trim(system('git -C ' .. shellescape(expand('%:p:h')) .. ' rev-parse --verify --quiet ' .. shellescape(a:match .. '^{commit}')))
    if v:shell_error
        return v:false
    endif
    if exists(':Gedit') == 2
        return 'Gedit ' .. l:sha
    else
        return function("s:ViewCommit", [l:sha, expand('%:p:h')])
    endif
endfunction
let s:handlers = [
            \ {'name': 'URL', 'pattern': s:url_pat, 'resolve': {match -> 'Open ' .. fnameescape(match)}},
            \ {'name': 'reference link', 'pattern': '\v!@<!\[([^\]]+)\]\[\zs([^\]]*)\ze\]', 'resolve': {match -> <SID>OpenRefURL(match)}},
            \ {'name': 'email', 'pattern': '\v<[[:alnum:]._%+-]+\@[[:alnum:].-]+\.\a{2,}>', 'resolve': {match -> "Open mailto:" .. fnameescape(match)}},
            \ {'name': 'DOI', 'pattern': '\v<10\.\d{4,9}/[-._;()/:[:alnum:]]*[[:alnum:]]', 'resolve': {match -> "Open https://doi.org/" .. fnameescape(match)}},
            \ {'name': 'GitHub issue/PR', 'pattern':'\v%([[:alnum:]/._-])@1<![[:alnum:]][[:alnum:]-]{,38}/[[:alnum:]._-]+#\d+>', 'resolve': {match -> "Open https://github.com/" .. fnameescape(substitute(match,"#","/issues/","")) }},
            \ {'name': 'issue/PR', 'pattern': '\v%(^|\W)\zs#\d+>', 'resolve': {match -> s:OpenGHIssue(match) }},
            \ {'name': 'file/directory', 'pattern': '\v\f@<!\f*%(\f&[^.,;:])', 'resolve': {match -> s:OpenFile(match)}},
            \ {'name': "Git commit:", 'pattern': '\v#@<!<[0-9a-f]{7,64}>', 'resolve': {match -> s:ReturnCommitViewCmd(match)}}
            \ ]

" test: https://www.google.com/
" test: https://www.google.com/?verylonglonglonglonglonglonglonglonglongstring
" test: #123
" test: [link][ref], uncomment the line below temporarily
" [ref]: https://example.com
" test: example@example.com
" test: 10.21105/joss.03362
" test: itzmetanjim/yet-another-smart-gx.vim#123
" test: /Users/tanjim/yet-another-smart-gx.vim/autoload/smartgx.vim "
" test: doc/
" test: doc/nonexistent_file.txt
" test: d676b69c

function! s:Debug(string) abort
    if exists("g:debug_smartgx")
        echo a:string
    endif
    return
endfunction
function! s:Truncate(string) abort
    "call <SID>Debug("START Truncate")"
    if strchars(a:string)>35
        return matchstr(a:string,"\\v^.{15}") ..
                    \ "[...]" .. matchstr(a:string,"\\v.{15}$")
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
    for l:handler in get(g:, 'smartgx_handlers', []) + s:handlers
        let l:count = 1
        let l:found = v:false
        while v:true
            let [l:match, l:match_start, l:match_end] = matchstrpos(l:current_line, l:handler.pattern, 0, l:count)
            if l:match_start < 0
                break
            endif
            let l:count += 1
            let l:Command = l:handler.resolve(l:match)
            " echo l:match empty(l:match) l:Command empty(l:Command)
            if !empty(l:Command)
                if !a:isranged
                    echo "Opening " .. l:handler.name .. ":" s:Truncate(l:match) .. "  (use gX or visual if this is not the correct one)"
                else
                    echo "Opening " .. l:handler.name .. ":" s:Truncate(l:match)
                endif
                if type(l:Command) == v:t_func
                    call l:Command()
                else
                    execute l:Command
                endif
                let l:found = v:true
                break
            else
                continue
                " im using empty command (or v:false) to mean "this doesnt apply" so i can do stuff like file existence checks or git repo checks
            endif
        endwhile
        if l:found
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
function! s:SmartgxVisual() abort
    let vte=join(getregion(getpos("'<"), getpos("'>"), #{type: visualmode()}), "\n")
    call s:SmartgxBase(vte, v:true)
endfunction
nnoremap <Plug>Smartgx; <Cmd>call <SID>Smartgx()<CR>
xnoremap <Plug>SmartgxVisual; :<C-u>call <SID>SmartgxVisual()<CR>

if !hasmapto('<Plug>Smartgx;', 'n')
    nmap gx <Plug>Smartgx;
endif
if !hasmapto('<Plug>SmartgxVisual;', 'x')
    xmap gx <Plug>SmartgxVisual;
endif
if !hasmapto('<Plug>SmartgxOp;', 'n')
    nmap gX <Plug>SmartgxOp;
    nmap gXX <Plug>SmartgxOp;_
endif
function s:SmartgxOpfunc(type) abort
    let l:regtype = {'char': 'v', 'line': 'V', 'block': "\<C-v>"}[a:type]
    let l:lines = getregion(getpos("'["), getpos("']"),
        \ #{type: l:regtype, exclusive: v:false})
    let text=join(l:lines, "\n")
    call s:SmartgxBase(text, v:true)
endfunction

function s:SmartgxOperator() abort
    let &operatorfunc = expand("<SID>") .. "SmartgxOpfunc"
    return 'g@'
endfunction
nnoremap <expr> <Plug>SmartgxOp; <SID>SmartgxOperator()
let &cpo = s:save_cpo
unlet s:save_cpo
