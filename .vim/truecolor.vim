" Automatically enable termguicolors in supported terminals

" Decide whether true color is safe to use
function! s:SupportsTrueColor() abort
  if !has('termguicolors')
    return 0
  endif

  " Inside tmux, what matters is whether tmux itself has RGB enabled
  " (COLORTERM is inherited from the outer terminal even if tmux isn't set up for RGB).
  if !empty($TMUX) && executable('tmux')
    return system('tmux display -p "#{client_termfeatures}"') =~# '\<RGB\>'
  endif

  if $COLORTERM ==# 'truecolor' || $COLORTERM ==# '24bit' || $LC_TERMINAL ==# 'iTerm2'
    return 1
  endif

  " Direct-color terminfo entries such as xterm-direct (Vim 9.1+)
  if exists('*terminalprops') && get(terminalprops(), 'rgb', 'n') ==# 'y'
    return 1
  endif

  return 0
endfunction

if s:SupportsTrueColor()
  " Tell Vim how to send RGB colors when running under tmux/screen
  if &term =~# '^\%(screen\|tmux\)'
    let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
    let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
  endif
  set termguicolors
endif

