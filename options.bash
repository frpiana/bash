# Opzioni di base di bash — controparte di options.zsh del repo zsh.

# --- Cronologia (HISTFILE/HISTSIZE/HISTCONTROL sono in env.bash) ---
shopt -s histappend    # accoda a HISTFILE invece di sovrascriverlo a fine sessione
shopt -s cmdhist       # un comando multilinea diventa una sola voce di cronologia
shopt -s histverify    # con l'espansione !! mostra il comando prima di eseguirlo

# --- Comodità d'uso ---
shopt -s autocd        # "nomecartella" senza cd entra nella cartella
shopt -s checkwinsize  # riallinea LINES/COLUMNS dopo ogni comando (utile in tmux)
shopt -s globstar      # ** attraversa le sottocartelle
shopt -s no_empty_cmd_completion   # TAB su riga vuota non elenca tutto il PATH

# I commenti con # nella shell interattiva sono già attivi di default in bash
# (opzione interactive_comments), a differenza di zsh che richiede INTERACTIVE_COMMENTS.
