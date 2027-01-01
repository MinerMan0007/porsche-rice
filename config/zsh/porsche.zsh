# Porsche Retrowave shell. Loaded from ~/.zshrc; put your own settings there, below that line.
# Colours are the 16 terminal colours, so they follow the theme.
# Every program here is optional: what is not installed is left out.

typeset -U path
path=(~/.local/bin $path)

# --- History, shared by all windows ---
HISTFILE=${HISTFILE:-${ZDOTDIR:-$HOME}/.zsh_history} HISTSIZE=50000 SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks
[[ -s $HISTFILE || ! -s ~/.bash_history ]] || fc -R ~/.bash_history   # start with what bash knew

# --- Behave like bash where it matters for pasted commands ---
setopt interactive_comments no_nomatch auto_cd no_beep

# --- Keys ---
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
for key in '^[[A' '^[OA'; do bindkey $key up-line-or-beginning-search; done     # only lines that start the same
for key in '^[[B' '^[OB'; do bindkey $key down-line-or-beginning-search; done
for key in '^[[H' '^[OH'; do bindkey $key beginning-of-line; done
for key in '^[[F' '^[OF'; do bindkey $key end-of-line; done
bindkey '^[[3~' delete-char '^[[1;5C' forward-word '^[[1;5D' backward-word '^H' backward-kill-word
unset key

# --- Completion: Tab opens a menu, arrow keys choose ---
eval "$(dircolors -b)"
mkdir -p ${XDG_CACHE_HOME:-~/.cache}/zsh
autoload -Uz compinit && compinit -d ${XDG_CACHE_HOME:-~/.cache}/zsh/zcompdump
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS} 'ma=30;45'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{cyan}%d%f'

# --- Coloured output ---
alias grep='grep --color=auto' diff='diff --color=auto' ip='ip -color=auto'
if (( $+commands[eza] )); then
    alias ls='eza --icons=auto --group-directories-first'
    alias ll='ls -l --git --time-style=long-iso' la='ls -la --git --time-style=long-iso' lt='ls --tree --level=2'
else
    alias ls='ls --color=auto' ll='ls -l --color=auto' la='ls -la --color=auto'
fi
if (( $+commands[bat] )); then
    export BAT_THEME=ansi
    alias cat='bat --paging=never --style=plain'
fi
if (( $+commands[fzf] )); then
    export FZF_DEFAULT_OPTS='--height=45% --layout=reverse --border=rounded --pointer=❯ --color=16,fg+:15,bg+:0,hl:5,hl+:5,pointer:5,prompt:5,info:6,border:8,header:6'
    source <(fzf --zsh)   # Ctrl+R: history, Ctrl+T: files, Alt+C: folders
fi

# --- Prompt ---
if (( $+commands[starship] )); then
    export STARSHIP_CONFIG=${XDG_CONFIG_HOME:-~/.config}/zsh/porsche-starship.toml
    eval "$(starship init zsh)"
else
    PROMPT=$'\n%B%F{magenta}%~%f%b\n%(?.%F{cyan}.%F{red})❯%f '
fi

# --- Suggestions from the history (Right arrow accepts) and colours while you type ---
plugins=/usr/share/zsh/plugins
[[ -r $plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source $plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
if [[ -r $plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then   # must be last
    source $plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    for key in command builtin function alias precommand hashed-command; do ZSH_HIGHLIGHT_STYLES[$key]='fg=green,bold'; done
    for key in single-hyphen-option double-hyphen-option; do ZSH_HIGHLIGHT_STYLES[$key]='fg=magenta'; done
    for key in single-quoted-argument double-quoted-argument dollar-quoted-argument; do ZSH_HIGHLIGHT_STYLES[$key]='fg=yellow'; done
    ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=red,bold'
    ZSH_HIGHLIGHT_STYLES[path]='fg=cyan'
    ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=blue,bold'
    ZSH_HIGHLIGHT_STYLES[comment]='fg=8'
    unset key
fi
unset plugins

# --- Greeting, in the first window only ---
if [[ $KITTY_WINDOW_ID == 1 && $COLUMNS -ge 70 && "$(</proc/$PPID/comm)" == kitty ]] && (( $+commands[fastfetch] )); then
    fastfetch
fi
