# This is read first, before any other zsh startup files
# It's always read, even for non-interactive shells
# It's read for every shell instance, including scripts
# It's ideal for environment variables that should be available everywhere

# Due to a macOS quirk, PATH modifications should be done in .zprofile instead of .zshenv
# https://apple.stackexchange.com/questions/432226/homebrew-path-set-in-zshenv-is-overridden
# Set variables here that don't get modified by path_helper

[[ -f "$MY_SH_COMMONS/env.sh" ]] && source "$MY_SH_COMMONS/env.sh"
