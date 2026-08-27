# Completamento automatico.
#
# Su Debian il grosso arriva dal pacchetto bash-completion. Di norma lo carica
# lo scheletro di ~/.bashrc: siccome quello è stato sostituito dallo stub che
# punta a questo repo, va caricato qui esplicitamente.
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# Stile del completamento (readline). L'accoppiata show-all-if-ambiguous +
# menu-complete è ciò che più si avvicina a `zstyle ':completion:*' menu select`
# di zsh: primo TAB elenca, i successivi ciclano tra le alternative.
# Se il ciclo dà fastidio, basta togliere le ultime due righe.
bind 'set show-all-if-ambiguous on'
bind 'set completion-ignore-case on'
bind 'set colored-stats on'
bind 'TAB:menu-complete'
bind '"\e[Z": menu-complete-backward'   # Shift+Tab torna indietro
