_theme_complete() {
    [ "$COMP_CWORD" -eq 1 ] || return 0
    mapfile -t COMPREPLY < <(compgen -W "$(theme --list) --help" -- "${COMP_WORDS[1]}")
}
complete -F _theme_complete theme

[ -f ~/.config/theme/env.sh ] && . ~/.config/theme/env.sh
