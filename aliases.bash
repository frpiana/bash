# Alias utili — allineati a aliases.zsh del repo zsh.

# LS_COLORS per ls/grep (default Debian, era nello scheletro di ~/.bashrc)
if [ -x /usr/bin/dircolors ]; then
  eval "$(dircolors -b "$HOME/.dircolors" 2>/dev/null || dircolors -b)"
fi

alias ls='ls --color=auto'
alias ll='ls -la'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias etr="eza --tree --all --long --header"
alias ptn="python3"

# Cambia tema a kitty, Starship, tmux e Neovim in un colpo solo (repo starship)
alias theme="$HOME/.config/starship/bin/theme"
