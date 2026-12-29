# Common env vars
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"
export MY_SH_COMMONS="${MY_SH_COMMONS:-$XDG_CONFIG_HOME/shell}"
export GOPATH="$HOME/go"

HOST="${HOST:-${HOSTNAME:-$(uname -n)}}"

# macOS-specific
if [[ "$OSTYPE" == "darwin"* ]]; then
    ## Specify the provider library for FIDO/U2F security-key-backed SSH keys.
    # Use secure enclave protected key.
    [[ -f /usr/lib/ssh-keychain.dylib ]] && export SSH_SK_PROVIDER=/usr/lib/ssh-keychain.dylib

    export HOMEBREW_CASK_OPTS="--appdir=~/Applications"
    export BBEDIT_DIR="$HOME/Library/Application Support/BBEdit"

    # `/etc/zshrc` sources `/etc/zshrc_Apple_Terminal` when
    # `TERM_PROGRAM=Apple_Terminal`
    # That script saves per-window state (cwd and separate history per window) so
    # Terminal can restore windows after a restart.

    export SHELL_SESSION_DIR="$XDG_STATE_HOME/zsh/sessions"

    # machine-specific
    ## personal
    if [[ "$HOST" == "mbpro"* ]]; then
        # shell vars
        MY_PROJECTS="$HOME/Desktop/Projects"
        MY_NOTES="$HOME/Desktop/Resources/Notes"
        MY_SCRIPTS="$HOME/Desktop/Projects/Scripts"
        # env vars
        export LIMA_HOME="$HOME/.lima"
        export SCRIPTEDITOR_DIR="$HOME/Library/Mobile Documents/com~apple~ScriptEditor2/Documents"
        export BBEDIT_DIR="$HOME/Library/Mobile Documents/iCloud~com~barebones~bbedit/Documents/Application Support"
    fi

    ## work
    if [[ "$HOST" == "CFX1"* ]]; then
        # shell vars
        MY_PROJECTS="$HOME/My/Projects/"
        MY_SCRIPTS="$HOME/My/Projects/Code/utilities/"
        MY_SSH_CONF="$HOME/My/Areas/Configuration/ssh/config"
    fi

fi

# Linux-specific
if [[ "$OSTYPE" == "linux"* ]]; then
    # fix systemd pager scrollback issues
    export SYSTEMD_LESS=FRSMK
fi

