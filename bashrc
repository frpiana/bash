# File principale della configurazione interattiva di bash.
# Carica tutti i moduli, come il .zshrc del repo zsh.

# Solo shell interattive: se non lo è, non c'è nulla da configurare.
case $- in
  *i*) ;;
    *) return ;;
esac

# Radice della configurazione: bash non ha un equivalente di ZDOTDIR, quindi
# il percorso lo teniamo in una variabile nostra e i moduli lo riusano.
export BASH_CONFIG_HOME="${BASH_CONFIG_HOME:-$HOME/.config/bash}"

# Carica le configurazioni di base
[ -f "$BASH_CONFIG_HOME/options.bash" ] && . "$BASH_CONFIG_HOME/options.bash"

# Carica le variabili d'ambiente
[ -f "$BASH_CONFIG_HOME/env.bash" ] && . "$BASH_CONFIG_HOME/env.bash"

# Carica gli alias
[ -f "$BASH_CONFIG_HOME/aliases.bash" ] && . "$BASH_CONFIG_HOME/aliases.bash"

# Carica le funzioni
[ -f "$BASH_CONFIG_HOME/functions.bash" ] && . "$BASH_CONFIG_HOME/functions.bash"

# Carica l'agent SSH (su Linux non lo gestisce il sistema, vedi ssh.bash)
[ -f "$BASH_CONFIG_HOME/ssh.bash" ] && . "$BASH_CONFIG_HOME/ssh.bash"

# Carica i completamenti
[ -f "$BASH_CONFIG_HOME/completions.bash" ] && . "$BASH_CONFIG_HOME/completions.bash"

# Cronologia condivisa e aggiornata tra sessioni aperte (SHARE_HISTORY di zsh).
# Bash non ha un'opzione equivalente: l'unico aggancio è PROMPT_COMMAND.
# Va impostato PRIMA di `starship init`: starship se lo salva in
# STARSHIP_PROMPT_COMMAND e lo esegue nel punto giusto del suo precmd, dopo
# aver ripristinato $?. Prependerlo DOPO l'init funzionerebbe all'apparenza ma
# romperebbe il modulo command_duration (lo dice il commento nell'init stesso).
_hist_sync() { history -a; history -n; }
PROMPT_COMMAND="_hist_sync${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# Abilita Starship come ultima cosa (gestisce prompt, info Git e virtualenv).
# Tutto ciò che tocca il prompt va messo SOPRA questa riga: starship si installa
# un proprio PROMPT_COMMAND e un trap DEBUG per misurare la durata dei comandi.
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
else
  printf '%s\n' \
    "bash: starship non trovato, resta il prompt di default. Installalo con:" \
    "  curl -sS https://starship.rs/install.sh | sh" >&2
fi
