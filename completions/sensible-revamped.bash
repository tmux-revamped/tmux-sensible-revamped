# shellcheck shell=bash

_sensible_revamped_reply() {
  local words
  words=$(compgen "$@") || :
  IFS=$'\n' read -r -d '' -a COMPREPLY <<<"${words}" || :
}

_sensible_revamped() {
  local cur prev
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD - 1]}"

  case "${prev}" in
  --theme)
    _sensible_revamped_reply -W "kodougu catppuccin-mocha catppuccin-latte dracula nord gruvbox tokyo-night mono" -- "${cur}" || :
    return
    ;;
  --keys)
    _sensible_revamped_reply -W "on off" -- "${cur}" || :
    return
    ;;
  --last-window-key | --reload-key)
    return
    ;;
  *) ;;
  esac

  _sensible_revamped_reply -W "apply list resize-sync doctor version help --json --theme --keys --last-window-key --reload-key" -- "${cur}" || :
}

complete -F _sensible_revamped sensible-revamped
