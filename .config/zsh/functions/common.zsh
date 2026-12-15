z_ed_rc()      { $EDITOR $ZDOTDIR/.zshrc; }
z_ed_env()     { $EDITOR $ZDOTDIR/.zshenv; }
z_ed_profile() { $EDITOR $ZDOTDIR/.zprofile; }
z_ed_alias()   { $EDITOR $ZDOTDIR/aliases.zsh; }
z_ed_kb()      { $EDITOR $ZDOTDIR/key_binds.zsh; }

z_reload_shell() {
    echo "Reloading zsh configuration."
    exec zsh -l
}

extract_tar() {
    if [ -f "$1" ]; then
        dirname="${1%%.*}"
        mkdir -p "$dirname"
        tar -xf "$1" -C "$dirname"
        echo "Extracted $1 to $dirname/"
    else
        echo "File not found: $1"
    fi
}

z_search_conf() {
    if [ -z "$1" ]; then
        echo "Usage: $0 <search_pattern>"
        return 1
    fi

    # Search for the pattern and color the output
    grep -irn --color=always "$1" ~/.zshenv $ZDOTDIR |
        grep -Ev "brew_formulae|zsh_history"
}

bin_script() {
    local usage='Usage: bin_script [-c|--copy] [-f|--force] [--] <path/to/script>'
    local mode='link' force=0
    local src dest

    while (( $# )); do
        case $1 in
            -h|--help)
                printf '%s\n' \
                    'Symlink a script into $HOME/bin by default.' \
                    'Use --copy to copy it and -f or --force to replace it.' \
                    "$usage"
                return 0
                ;;
            -c|--copy)
                mode='copy'
                shift
                ;;
            -f|--force)
                force=1
                shift
                ;;
            --)
                shift
                break
                ;;
            -*)
                printf 'bin_script: unknown option: %s\n%s\n' "$1" "$usage" >&2
                return 2
                ;;
            *)
                break
                ;;
        esac
    done

    if (( $# != 1 )); then
        printf '%s\n' "$usage" >&2
        return 2
    fi

    src=$1
    if [[ ! -f $src ]]; then
        printf 'bin_script: not a regular file: %s\n' "$src" >&2
        return 1
    fi

    # Build the dest path from the source filename
    # ${src##*/} strips the longest prefix ending in /,
    # so if this/path/is/given, $dest is $HOME/bin/given
    dest="$HOME/bin/${src##*/}"
    mkdir -p -- "$HOME/bin" || return

    if [[ -e $dest || -L $dest ]]; then
        # Reject an existing destination unless --force was given
        if (( ! force )); then
            printf 'bin_script: destination already exists: %s\n' "$dest" >&2
            return 1
        fi

        # Refuse to replace entries other than files and symlinks
        if [[ ! -f $dest && ! -L $dest ]]; then
            printf 'bin_script: not a file or symlink: %s\n' "$dest" >&2
            return 1
        fi
        # If source path and dest path match, don't remove
        # ${src:h:A} - take the parent dir (head), make it Absolute, resolve symlinks
        # ${src:t} - take the filename (tail)
        if [[ "${src:h:A}/${src:t}" == "${dest:h:A}/${dest:t}" ]]; then
            printf 'bin_script: source is the destination: %s\n' "$src" >&2
            return 1
        fi

        # Remove the old entry so cp won't follow a dest symlink
        rm -- "$dest" || return
    fi

    if [[ $mode == 'copy' ]]; then
        cp -- "$src" "$dest" || return
        printf 'Copied %s to %s\n' "$src" "$dest"
    else
        # If src path is not absolute, prefix with current dir
        [[ $src == /* ]] || src="$PWD/$src"
        ln -s -- "$src" "$dest" || return
        printf 'Linked %s -> %s\n' "$dest" "$src"
    fi
}

print_term_col() {
    for i in {0..255}; do
        print -Pn "%K{$i}  %k%F{$i}${(l:3::0:)i}%f " ${${(M)$((i%6)):#3}:+$'\n'}
    done
}

print_masked_key() {
    local key="$1"
    local len=${#key}

    if [[ -z "$key" ]]; then
        echo "(not set)"
    elif [[ "$len" -le 8 ]]; then
        echo "***"
     else
        echo "${key:0:3}...${key: -3}"
     fi
}

hosts_select () {
    (
        mode=on
        if [ "${1:-}" = "--off" ]
        then
            mode=off
            shift
        fi
        if [ "$#" -ne 1 ] || [ -z "$1" ]
        then
            echo "Usage: hosts_select [--off] <server-hostname>" >&2
            exit 2
        fi
        tmp=$(mktemp)  || exit 1
        trap 'rm -f "$tmp"' EXIT
        if ! LOGIN_MODE="$mode" LOGIN_SERVER="$1" awk '
    BEGIN { wanted = ENVIRON["LOGIN_SERVER"] }
    {
      original[NR] = row = $0
      sub(/^[[:blank:]]*/, "", row)
      commented[NR] = sub(/^#[[:blank:]]*/, "", row)

      n = split(row, field, /[[:blank:]]+/)
      if (n < 2 || field[1] ~ /^#/ || field[2] ~ /^#/) next
      alias[NR] = field[2]

      if (n < 3 || field[3] !~ /^#[^#]/) next
      tag = substr(field[3], 2)
      short_tag = tag
      sub(/\..*$/, "", short_tag)
      if (wanted == tag || wanted == short_tag) {
        matches++
        selected = NR
        enabled = row
      }
    }
    END {
      if (matches != 1) exit 1
      for (i = 1; i <= NR; i++) {
        if (ENVIRON["LOGIN_MODE"] == "off")
          print (i == selected && !commented[i] ? "#" original[i] : original[i])
        else if (i == selected)
          print enabled
        else if (alias[i] == alias[selected] && !commented[i])
          print "#" original[i]
        else
          print original[i]
      }
    }
  ' /etc/hosts > "$tmp"
        then
            echo "Expected one row tagged for $1; /etc/hosts was not changed." >&2
            exit 1
        fi
        sudo cp -p /etc/hosts /etc/hosts.bak && sudo tee /etc/hosts < "$tmp" > /dev/null
    )
}

# git: show modified files, output filenames _only_
gitmod() {
  local root
  root=$(git rev-parse --show-toplevel) || return
  git diff -z --name-only --diff-filter=M "$@" |
    tr '\0' '\n' |
    root="$root" awk '{ print ENVIRON["root"] "/" $0 }'
}

