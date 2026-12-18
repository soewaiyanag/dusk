# dusk: a minimal one-line zsh prompt. https://github.com/soewaiyanag/dusk
#
#   user@host ~/Code/project (main*+) [1] $
#
#   ~/Code/project  current folder; 5+ levels deep shows only the last 3 parts
#   (main*+)        git branch; * = unstaged changes, + = staged changes
#   [1]             exit code of the last command, shown only when it failed
#
# Plain characters only: no Nerd Font or icons needed.
#
# Colors are terminal palette numbers (0-15), so the prompt follows the terminal's
# color scheme. With the dusk palette: red user@host, blue folder, violet branch,
# bright red error code. To change them, set any of these before sourcing this file:
#   typeset -gA DUSK_COLORS=(user 1 dir 12 git 13 err 9)

[[ -o interactive ]] || return 0

typeset -gA DUSK_COLORS
: ${DUSK_COLORS[user]:=1} ${DUSK_COLORS[dir]:=12} ${DUSK_COLORS[git]:=13} ${DUSK_COLORS[err]:=9}

autoload -Uz vcs_info add-zsh-hook

# Git info runs under its own vcs_info context ("dusk"), so these styles don't
# change any vcs_info settings of your own.
zstyle -L ':vcs_info:*' enable >/dev/null || zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:*:dusk:*' check-for-changes true
zstyle ':vcs_info:*:dusk:*' unstagedstr '*'
zstyle ':vcs_info:*:dusk:*' stagedstr '+'
zstyle ':vcs_info:*:dusk:*' formats ' (%b%u%c)'
zstyle ':vcs_info:*:dusk:*' actionformats ' (%b|%a%u%c)'   # e.g. (main|rebase*)

_dusk_precmd() { vcs_info dusk }
add-zsh-hook precmd _dusk_precmd

setopt PROMPT_SUBST
PROMPT='%F{${DUSK_COLORS[user]}}%n@%m%f %F{${DUSK_COLORS[dir]}}%(5~|.../%3~|%~)%f%F{${DUSK_COLORS[git]}}${vcs_info_msg_0_}%f %(?..%F{${DUSK_COLORS[err]}}[%?]%f )$ '
