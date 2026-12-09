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
    local func_name="$0"
    _bin_script_usage() {
        echo "Moves script to \$HOME/bin"
        echo "  Usage: $func_name <path/to/script>"
    }

    if [[ "$1" == "-h" || "$1" == "--help" ]]; then
        _bin_script_usage
        return 0
    fi

    if [[ -z "$1" ]]; then
        _bin_script_usage >&2
        return 1
    fi

    cp -f "$1" "$HOME/bin"
    echo "Deployed $1 to ~/bin"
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

# edits hosts file; tie domain to specific hostname
hosts_select() (
  mode=on
  if [ "${1:-}" = "--off" ]; then
    mode=off
    shift
  fi
  
  if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    echo "Usage: hosts_select [--off] <server-hostname>" >&2
    exit 2
  fi
  
  tmp=$(mktemp) || exit 1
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
  ' /etc/hosts > "$tmp"; then
    echo "Expected one row tagged for $1; /etc/hosts was not changed." >&2
    exit 1
  fi

  sudo cp -p /etc/hosts /etc/hosts.bak &&
    sudo tee /etc/hosts < "$tmp" > /dev/null
)

