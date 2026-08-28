# Configurazione di Bash per Debian

Configurazione modulare di bash, usata su **Debian** dove la shell di login
resta quella di sistema. È la controparte del repo
[zsh](https://github.com/frpiana/zsh) (usato su macOS): stessa struttura a
moduli, stesso prompt Starship, stessi alias e stesso aggancio alla centrale
dei temi ([starship](https://github.com/frpiana/starship)).

Starship supporta bash nativamente, quindi non serve cambiare shell con
`chsh`: il prompt, i temi e il comando `theme` funzionano identici.

## Contenuto

- `bash_profile` — shell di login: **unico punto in cui aggiungere voci di PATH**
- `bashrc` — file principale, carica i moduli e inizializza Starship
- `options.bash` — opzioni `shopt`, cronologia e comodità d'uso
- `env.bash` — variabili d'ambiente
- `aliases.bash` — alias
- `functions.bash` — funzioni personalizzate (placeholder)
- `completions.bash` — bash-completion e stile readline
- `ssh.bash` — agent SSH (su Linux non lo gestisce il sistema)

## Installazione

bash non ha un equivalente di `ZDOTDIR`: cerca `~/.bashrc` e `~/.bash_profile`
in HOME e basta. Il repo si clona comunque in `~/.config/` come gli altri, e in
HOME restano due stub di una riga che lo caricano — lo stesso ruolo che ha
`~/.zshenv` nel setup zsh.

```sh
git clone git@github.com:frpiana/bash.git ~/.config/bash

echo '[ -f "$HOME/.config/bash/bashrc" ] && . "$HOME/.config/bash/bashrc"' > ~/.bashrc
echo '[ -f "$HOME/.config/bash/bash_profile" ] && . "$HOME/.config/bash/bash_profile"' > ~/.bash_profile

curl -sS https://starship.rs/install.sh | sh   # se non già installato
~/.config/starship/bin/theme tokyo-night
```

Poi riaprire il terminale. Se il prompt resta quello di prima, `bash -lic exit`
mostra eventuali errori di caricamento.

### Due trappole di Debian

1. **`~/.bash_profile` disattiva `~/.profile`.** bash legge il primo che trova
   fra `~/.bash_profile`, `~/.bash_login` e `~/.profile`: creando il primo, lo
   `~/.profile` di Debian smette di essere letto. Quello faceva due cose —
   mettere `~/bin` e `~/.local/bin` nel PATH e caricare `~/.bashrc` — ed
   entrambe sono replicate in `bash_profile`, quindi non si perde nulla.
2. **Lo scheletro di `~/.bashrc` viene sostituito.** Il `~/.bashrc` di default
   di Debian carica bash-completion, `lesspipe`, `dircolors` e le opzioni di
   cronologia. Sostituendolo con lo stub si perderebbero: sono tutti replicati
   nei moduli di questo repo (`completions.bash`, `env.bash`, `aliases.bash`,
   `options.bash`).

## Corrispondenze con il repo zsh

Le opzioni non si chiamano allo stesso modo. Traduzione di quelle usate:

| zsh | bash | dove |
|---|---|---|
| `SHARE_HISTORY` | `_hist_sync` in `PROMPT_COMMAND` (`history -a; history -n`) | `bashrc` |
| `HIST_IGNORE_ALL_DUPS` + `HIST_IGNORE_SPACE` | `HISTCONTROL=ignoreboth:erasedups` | `env.bash` |
| `EXTENDED_HISTORY` | `HISTTIMEFORMAT` | `env.bash` |
| `HIST_VERIFY` | `shopt -s histverify` | `options.bash` |
| `AUTO_CD` | `shopt -s autocd` | `options.bash` |
| `INTERACTIVE_COMMENTS` | attivo di default in bash | — |
| `typeset -U path` | funzione `path_prepend` | `bash_profile` |
| `zstyle ':completion:*' menu select` | `show-all-if-ambiguous` + `TAB:menu-complete` | `completions.bash` |
| `HIST_REDUCE_BLANKS` | nessun equivalente | — |

Non c'è modo di replicare `HIST_REDUCE_BLANKS`: bash salva la riga com'è
stata scritta.

## Cronologia condivisa e Starship: l'ordine conta

`PROMPT_COMMAND` viene impostato **prima** di `starship init bash`, e non dopo.
Non è un dettaglio estetico: l'init di Starship, quando trova un
`PROMPT_COMMAND` già valorizzato, se lo salva in `STARSHIP_PROMPT_COMMAND` e lo
esegue dentro il proprio `starship_precmd`, dopo aver ripristinato `$?`. Il
commento nel codice di Starship è esplicito: *appending to PROMPT_COMMAND
breaks exit status checking, prepending breaks command duration*. Impostarlo
prima è quindi l'unico modo per avere la cronologia condivisa senza rompere né
il codice di uscita né il modulo `cmd_duration`.

A regime la situazione è questa:

```
PROMPT_COMMAND          = starship_precmd
STARSHIP_PROMPT_COMMAND = _hist_sync
```

Vale in generale: **qualsiasi cosa tocchi il prompt va messa sopra la riga
`starship init` in `bashrc`.**

## SSH: perché serve un modulo dedicato

Sul repo zsh la questione è liquidata in due righe, perché su macOS l'agent lo
gestisce il **Keychain** e a `~/.ssh/config` basta `UseKeychain yes`. Su Debian
non esiste niente di equivalente, e il posto lasciato vuoto se lo prende
**gnome-keyring**, che è un agent solo a metà.

Il sintomo è insidioso perché mente in modo credibile:

```
sign_and_send_pubkey: signing failed for ED25519 "..." from agent: agent refused operation
git@github.com: Permission denied (publickey).
```

`ssh-add -l` elenca regolarmente la chiave, quindi sembra tutto a posto — ma
gnome-keyring si limita a pubblicizzare le chiavi che *trova* dai `.pub` in
`~/.ssh`: quando ssh gli chiede di firmare la sfida, se il portachiavi è
bloccato (login automatico, password del portachiavi diversa da quella
dell'utente, nessun dialogo di sblocco in sessione Wayland) rifiuta. ssh resta
senza credenziali e GitHub chiude con un `Permission denied` che sembra un
problema di chiave o di permessi sul repo.

`ssh.bash` fa due cose: scarta `SSH_AUTH_SOCK` se punta a
`*/keyring/ssh` o `*/gcr/ssh` — meglio nessun agent che uno che non firma — e
avvia (o riusa) un `ssh-agent` vero, con il file d'ambiente in
`$XDG_RUNTIME_DIR`, così kitty, i pannelli tmux e le sessioni SSH condividono
lo stesso agent invece di accumularne uno a testa.

### ~/.ssh/config

Il modulo non carica chiavi: quello è compito di `~/.ssh/config`, che non è
versionato qui. Il blocco minimo:

```sshconfig
Host github.com
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519
  IdentitiesOnly yes
  AddKeysToAgent yes
```

`IdentityFile` è **obbligatorio se la chiave non ha un nome standard**: da solo
ssh prova soltanto `id_rsa`, `id_ecdsa`, `id_ed25519` e `id_dsa`, e con una
chiave chiamata diversamente non offre nulla — stesso `Permission denied`, ma
per tutt'altra ragione. `AddKeysToAgent yes` la aggiunge all'agent al primo
uso, chiedendo la passphrase una volta sola.

**`UseKeychain yes` non va messo qui**: esiste solo nella versione Apple di
OpenSSH e su Linux fa abortire ssh con `Bad configuration option`.

### Se gnome-keyring continua a intromettersi

`ssh.bash` lo neutralizza dentro la shell, che è dove serve. Per toglierlo di
mezzo anche alle app grafiche:

```sh
systemctl --user list-unit-files | grep -iE 'keyring|gcr'   # trova l'unit giusta
systemctl --user mask gcr-ssh-agent.socket gcr-ssh-agent.service
```

Il nome dell'unit cambia fra versioni (`gnome-keyring-ssh` nelle più vecchie),
per questo il primo comando serve a identificarla invece di indovinare.

## Note

- Il file di cronologia sta in `~/.config/bash/.bash_history` (gitignorato),
  non in HOME, come `.zsh_history` nel repo zsh.
- `LANG`/`LC_ALL` sono impostati solo se il locale è davvero generato: su
  Debian `en_US.UTF-8` non c'è di default e forzarlo fa stampare
  `cannot change locale` a mezzo sistema. Per generarlo:
  `sudo sed -i 's/^# en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen && sudo locale-gen`.
- Se `starship` non è installato, `bashrc` lo dice a video invece di lasciare
  un prompt spoglio silenzioso — che è esattamente il sintomo che ha portato
  a creare questo repo.
- Il completamento con `TAB:menu-complete` cicla fra le alternative come il
  menu di zsh; per tornare al comportamento standard di bash basta togliere le
  ultime due righe di `completions.bash`.
