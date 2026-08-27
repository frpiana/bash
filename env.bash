# Variabili di ambiente — controparte di env.zsh del repo zsh.
#
# Nel setup zsh LANG/XDG_* stanno in ~/.zshenv, letto da TUTTE le shell zsh.
# bash non ha un file equivalente, quindi vivono qui: valgono per le shell
# interattive, che è ciò che serve a kitty, tmux e Neovim.

export EDITOR=nvim

# XDG Base Directory
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# Localizzazione: impostata solo se il locale è davvero generato, altrimenti
# LC_ALL fa stampare "cannot change locale" a mezzo sistema. Se manca:
#   sudo sed -i 's/^# en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen && sudo locale-gen
if locale -a 2>/dev/null | grep -qix 'en_US\.utf-\?8'; then
  export LANG=en_US.UTF-8
  export LC_ALL=en_US.UTF-8
fi

# Config di Starship: punta al tema attivo, gestito dallo script `theme`
# del repo starship (le impostazioni globali vivono in testa a ogni tema).
export STARSHIP_CONFIG="$HOME/.config/starship/active/starship.toml"

# Cronologia comandi: il file resta nel repo (gitignorato), non in HOME,
# come .zsh_history nel repo zsh.
export HISTFILE="${BASH_CONFIG_HOME:-$HOME/.config/bash}/.bash_history"
export HISTSIZE=50000
export HISTFILESIZE=50000
export HISTCONTROL=ignoreboth:erasedups   # HIST_IGNORE_SPACE + HIST_IGNORE_ALL_DUPS
export HISTTIMEFORMAT='%F %T '            # EXTENDED_HISTORY: salva il timestamp

# Ambiente virtuale Python: disabilita il prompt integrato (lo mostra Starship)
export VIRTUAL_ENV_DISABLE_PROMPT=1

# less: mostra il contenuto di archivi e binari (default Debian, era in ~/.bashrc)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"
