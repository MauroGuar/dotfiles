# - - - - - - - - - - - - - - - - - - - - - - - -
# --         FISH CONFIGURATION FILE           --
# - Main configuration file for the fish shell. -
# - - - - - - - - - - - - - - - - - - - - - - - -

##++ PATH CONFIGURATIONS ++##
# First line removes the path; second line sets it.  Without the first line,
# the path gets massive and fish becomes very slow.
set -e fish_user_paths
set -U fish_user_paths $HOME/.bin $HOME/.local/bin $HOME/.cargo/bin $fish_user_paths
##-- END PATH CONFIGURATION --##

##++ EXPORTS ++##
set fish_greeting # Disable fish greeting
set -gx TERM xterm-256color
set -gx EDITOR nvim
set -gx VISUAL code
set -gx REDIT_EDITOR code
##-- END EXPORTS --##

##++ ALIASES ++##
# replace ls for eza
alias ls='eza -al --color=always --icons=always --group-directories-first'
alias ll='eza -l --color=always --icons=always --group-directories-first'
alias lT='eza -aT --color=always --group-directories-first'
alias lg='eza -a --color=always --group-directories-first'
# replace z for cd
alias cd='z'
# clear for cl
alias cl='clear'
# dotfiles git management
alias dotfiles="/usr/bin/git --git-dir=$HOME/.dotfiles.git/ --work-tree=$HOME"
##-- END ALIASES --##

##++ INIT  ++##
zoxide init fish | source # zoxide
# fzf --fish | source # fzf
##-- END INIT --##

## INTERACTIVE SETTINGS ##
if status --is-interactive
    fish_vi_key_bindings # Enable vi key bindings 
end
