extract_tar() {
    if [[ ! -f $1 ]]; then
        echo "File not found: $1" >&2
        return 1
    fi

    local dir="${1%.*}"    # strip .gz, .tgz, .tar, etc.
    dir="${dir%.tar}"      # strip a remaining .tar
    if [[ $dir == "$1" ]]; then
        echo "No file extension to strip: $1" >&2
        return 1
    fi

    mkdir -p -- "$dir" &&
        tar -xf "$1" -C "$dir" &&
        echo "Extracted $1 to $dir/"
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
        # If source path and dest path match, don't remove.
        # dest always has the same filename as src, so they're the same entry
        # if their parent directories are the same (-ef resolves symlinks)
        if [[ "$(dirname -- "$src")" -ef "$HOME/bin" ]]; then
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


# git: show modified files, output filenames _only_
gitmod() {
  local root
  root=$(git rev-parse --show-toplevel) || return
  git diff -z --name-only --diff-filter=M "$@" |
    tr '\0' '\n' |
    root="$root" awk '{ print ENVIRON["root"] "/" $0 }'
}

