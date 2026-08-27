# File di login: eseguito dalle shell di login (kitty ne apre una).
# È l'UNICO posto dove aggiungere voci di PATH, come il .zprofile del repo zsh.
#
# ATTENZIONE: se esiste ~/.bash_profile, bash IGNORA ~/.profile — e su Debian è
# proprio ~/.profile a mettere ~/bin e ~/.local/bin nel PATH e a caricare
# ~/.bashrc. Entrambe le cose sono replicate qui sotto: non serve più.

# Aggiunge una voce in testa al PATH solo se la cartella esiste e non c'è già.
# È l'equivalente di `typeset -U path` di zsh, che in bash non esiste.
path_prepend() {
  [ -d "$1" ] || return 0
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$1:$PATH" ;;
  esac
}

# Voci di PATH personali: una riga per voce, le nuove si aggiungono qui.
# L'ultima chiamata è quella che finisce più in alto nel PATH.
path_prepend "$HOME/bin"                           # binari utente (era in ~/.profile)
path_prepend "$HOME/.local/bin"                    # idem, e installer pip --user
path_prepend "$HOME/.local/share/nvim/mason/bin"   # Mason (LSP e tool di nvim)
export PATH

# Una shell di login deve caricare anche la configurazione interattiva.
[ -f "$HOME/.config/bash/bashrc" ] && . "$HOME/.config/bash/bashrc"
