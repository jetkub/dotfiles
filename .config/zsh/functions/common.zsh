z_ed_rc()      { $EDITOR $ZDOTDIR/.zshrc; }
z_ed_env()     { $EDITOR $ZDOTDIR/.zshenv; }
z_ed_profile() { $EDITOR $ZDOTDIR/.zprofile; }
z_ed_kb()      { $EDITOR $ZDOTDIR/key_binds.zsh; }
z_ed_alias()   { $EDITOR $MY_SH_COMMONS/aliases.sh; }


z_reload_shell() {
    echo "Reloading zsh configuration."
    exec zsh -l
}


z_search_conf() {
    if [ -z "$1" ]; then
        echo "Usage: $0 <search_pattern>"
        return 1
    fi

    # Search for the pattern and color the output
    grep -irn --color=always "$1" ~/.zshenv $ZDOTDIR |
        grep -Ev "brew_formulae|zsh_history|antidote"
}


print_term_col() {
    for i in {0..255}; do
        print -Pn "%K{$i}  %k%F{$i}${(l:3::0:)i}%f " ${${(M)$((i%6)):#3}:+$'\n'}
    done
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
    cat /etc/hosts | grep "$1"
  )
}
