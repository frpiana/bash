# Agent SSH.
#
# Su macOS non serve nulla: l'agent lo gestisce il Keychain di sistema e il
# repo zsh si limita a delegare a ~/.ssh/config. Su Debian non esiste un
# equivalente, e il ruolo di agent se lo prende gnome-keyring — che però è un
# agent solo a metà: elenca le chiavi che trova in ~/.ssh (quindi `ssh-add -l`
# le mostra e sembra tutto a posto), ma quando ssh gli chiede di FIRMARE la
# sfida risponde `agent refused operation` se il portachiavi è bloccato, e ssh
# finisce con un `Permission denied (publickey)` che sembra un problema di
# chiave o di GitHub. Qui lo scartiamo e usiamo un ssh-agent vero.

# 1. Scarta l'agent di gnome-keyring/gcr: meglio nessun agent che uno che non firma.
case "${SSH_AUTH_SOCK:-}" in
  */keyring/ssh | */gcr/ssh) unset SSH_AUTH_SOCK ;;
esac

# 2. Riusa l'agent già avviato da un'altra shell, altrimenti avviane uno.
#    Il file d'ambiente sta in XDG_RUNTIME_DIR (già a 0700, e ripulito al
#    logout), così tutte le shell — kitty, pannelli tmux, sessioni SSH —
#    condividono lo stesso agent invece di accumularne uno a testa.
_ssh_agent_env="${XDG_RUNTIME_DIR:-/tmp}/ssh-agent.env"

if [ -z "${SSH_AUTH_SOCK:-}" ] || [ ! -S "${SSH_AUTH_SOCK}" ]; then
  [ -r "$_ssh_agent_env" ] && . "$_ssh_agent_env" >/dev/null 2>&1
fi

if [ -z "${SSH_AUTH_SOCK:-}" ] || [ ! -S "${SSH_AUTH_SOCK}" ]; then
  if command -v ssh-agent >/dev/null 2>&1; then
    umask 077
    ssh-agent -s > "$_ssh_agent_env" 2>/dev/null
    . "$_ssh_agent_env" >/dev/null 2>&1
  fi
fi

unset _ssh_agent_env

# Le chiavi non si caricano qui: ci pensa `AddKeysToAgent yes` in
# ~/.ssh/config, che le aggiunge al primo uso chiedendo la passphrase una
# volta sola per la durata dell'agent. Vedi il README, sezione SSH.
