# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# Set up shell commons
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
MY_SH_COMMONS="$XDG_CONFIG_HOME/shell"

for f in env.sh functions.sh mdf.sh aliases.sh; do
    [[ -r "$MY_SH_COMMONS/$f" ]] && source "$MY_SH_COMMONS/$f"
done
unset f

# History settings
HISTCONTROL=ignoreboth
HISTSIZE=500000
HISTFILESIZE=500000
HISTFILE=~/.bash_history
shopt -s histappend

# Check window size after each command
shopt -s checkwinsize

# Set a fancy prompt
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

if [ "$color_prompt" = yes ]; then
    PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\] \$ '
else
    PS1='\u@\h:\w\$ '
fi
unset color_prompt

# --- Environment Variables

# Enable color support
export CLICOLOR=1
export LS_COLORS="${LS_COLORS:+$LS_COLORS:}so=01;36"

# Add homebrew to start of $PATH
PATH="/opt/homebrew/bin:${PATH}"