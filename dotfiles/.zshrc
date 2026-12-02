# Offline, dependency-free Zsh configuration for Terminator + tmux.
export PATH="$HOME/.local/bin:$PATH"
export EDITOR="${EDITOR:-vim}"
[[ -z "$TERM" || "$TERM" == dumb ]] && export TERM=xterm-256color

# Neon two-line prompt using only Zsh (no Starship/OMZ required).
autoload -Uz colors && colors
setopt PROMPT_SUBST
PROMPT='%F{51}%n%f%F{244}@%m%f %F{39}%~%f %(?..%F{196}[%?]%f )%F{46}❯%f '
RPROMPT='%F{244}%D{%H:%M}%f'

# Shared, deduplicated history across tmux panes.
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt APPEND_HISTORY SHARE_HISTORY EXTENDED_HISTORY
setopt HIST_IGNORE_ALL_DUPS HIST_FIND_NO_DUPS HIST_REDUCE_BLANKS
unsetopt INC_APPEND_HISTORY INC_APPEND_HISTORY_TIME HIST_VERIFY

# Type "nxc" (or any prefix), then Up/Down for matching commands only.
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
for seq in '^[[A' '^[OA' '^[[1A' '^[[1;1A' '^P'; do bindkey "$seq" up-line-or-beginning-search; done
for seq in '^[[B' '^[OB' '^[[1B' '^[[1;1B' '^N'; do bindkey "$seq" down-line-or-beginning-search; done
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[1~' beginning-of-line
bindkey '^[[4~' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# Use syntax highlighting only when it is already present locally.
for highlighter in \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  "$HOME/.local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"; do
  if [[ -r "$highlighter" ]]; then source "$highlighter"; break; fi
done
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[default]='none'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=red,bold'
ZSH_HIGHLIGHT_STYLES[arg0]='fg=green'
ZSH_HIGHLIGHT_STYLES[command]='fg=green'
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg=green'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=green'
ZSH_HIGHLIGHT_STYLES[alias]='fg=green'
ZSH_HIGHLIGHT_STYLES[function]='fg=green'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#ff10f0,bold'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#ff10f0,bold'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#00ff9f'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#00ff9f'

alias ll='ls -lah --color=auto'
alias la='ls -A --color=auto'
alias l='ls -CF --color=auto'
alias h='history'
alias gs='git status'
alias gd='git diff'
alias ports='ss -tulanp'
