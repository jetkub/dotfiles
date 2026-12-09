# ls conveniences
alias ls="ls --color=auto"
alias ll="ls -hlF"
alias la="ls -halF"

# preserve aliases when using sudo
alias sudo='sudo '

alias split_path='print -l ${(s/:/)PATH}'

command -v vim >/dev/null && alias vi="vim"
command -v nvim >/dev/null && alias v="nvim"

# Ruby
command -v bundle >/dev/null && alias be="bundle exec"

# macOS-specific aliases
if [[ "$OSTYPE" == "darwin"* ]]; then
  command -v port >/dev/null && alias port_rnsearch="port search --regex --name"
  command -v limactl >/dev/null && alias lmc="limactl"
fi

# git conveniences
alias gitmod="git diff --name-only --diff-filter=M"
alias gitl="git log --oneline --max-count=10"

# mdf alias for bare git repo dotfile management
alias mdf="git --git-dir=$HOME/.mdf/ --work-tree=$HOME"
alias mdfmod="mdf diff --name-only --diff-filter=M"
alias mdfl="mdf log --oneline --max-count=10"

# show color and use git style diff
alias diff='diff --color=auto -u'

# restrict search path to system man dir
# useful when command obtained through homebrew shadows a system
# provided command, e.g. `cmp`
alias sys-man='man -M /usr/share/man'
