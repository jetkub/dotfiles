# ls conveniences
alias ls="ls --color=auto"
alias ll="ls -hlF"
alias la="ls -halF"

# grep
alias grep='grep --color=auto'
alias grepc='grep --color=always' # preserve color when piped, e.g. pipe grepped logs to `tail -f`

# preserve aliases when using sudo
alias sudo='sudo '

# Ruby
command -v bundle >/dev/null && alias be="bundle exec"

# macOS-specific aliases
if [[ "$OSTYPE" == "darwin"* ]]; then
  command -v port >/dev/null && alias port_rnsearch="port search --regex --name"
  command -v limactl >/dev/null && alias lmc="limactl"
fi

# git conveniences
alias gl="git log --oneline"
alias gs="git status"
alias ga="git add"
alias gc="git commit"
alias gp="git push"

# mdf alias for bare git repo dotfile management
# now a function in $ZDOTDIR/functions/mdf.zsh instead
# alias mdf="git --git-dir=$HOME/.mdf/ --work-tree=$HOME"
alias mdfl="mdf log --oneline"
alias mdfs="mdf status"
alias mdfa="mdf add"
alias mdfc="mdf commit"
alias mdfp="mdf push"

# show color and use git style diff
alias diff='diff --color=auto -u'

# restrict search path to system man dir
# useful when command obtained through homebrew shadows a system
# provided command, e.g. `cmp`
alias sys-man='man -M /usr/share/man'

# Display new-line separated $PATH
alias split_path='tr ":" "\n" <<< "$PATH"'

# editor conveniences
command -v vim >/dev/null && alias vi="vim"
command -v nvim >/dev/null && alias v="nvim"
