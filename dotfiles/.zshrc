# Offline, dependency-free Zsh configuration for Terminator + tmux.
export PATH="$HOME/.local/bin:$PATH"
export EDITOR="${EDITOR:-vim}"
[[ -z "$TERM" || "$TERM" == dumb ]] && export TERM=xterm-256color

# Native Zsh recreation of the p3ta Starship prompt. No Starship/OMZ needed.
autoload -Uz colors && colors
setopt PROMPT_SUBST
autoload -Uz add-zsh-hook

# Same neon Tokyo Night palette used by the home shell.
# Use Zsh prompt escapes rather than raw ANSI bytes. ZLE knows these are
# zero-width, preventing Backspace/line-wrap redraw corruption.
P3TA_PINK='%F{#ff6ad5}'
P3TA_BLUE='%F{#22e1ff}'
P3TA_LAVENDER='%F{#7ab8ff}'
P3TA_GREEN='%F{#00f5c8}'
P3TA_RED='%F{#ff2e63}'
P3TA_YELLOW='%F{#ffe66d}'
P3TA_MUTED='%F{#565f89}'
P3TA_RESET='%f'

typeset -g P3TA_GIT_PROMPT=''
typeset -g P3TA_RUNTIME_PROMPT=''

_p3ta_prompt_update() {
  local rc=$?
  local label="${EXEGOL_CONTAINER:-${HOST%%.*}}"
  local marker
  (( rc == 0 )) && marker="${P3TA_GREEN}𝘹${P3TA_RESET}" || marker="${P3TA_RED}𝘹${P3TA_RESET}"

  P3TA_GIT_PROMPT=''
  if command git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    local branch remote symbol dirty=''
    branch="$(command git symbolic-ref --quiet --short HEAD 2>/dev/null || command git rev-parse --short HEAD 2>/dev/null)"
    remote="$(command git config --get remote.origin.url 2>/dev/null)"
    [[ "$remote" == *github* ]] && symbol='' || symbol=''
    [[ -n "$(command git status --porcelain 2>/dev/null)" ]] && dirty=" ${P3TA_YELLOW}●${P3TA_RESET}"
    P3TA_GIT_PROMPT=" ${P3TA_MUTED}at${P3TA_RESET} ${P3TA_LAVENDER}${symbol} ${branch}${P3TA_RESET}${dirty}"
  fi

  # Show detected project runtimes on the right, like the Starship setup.
  P3TA_RUNTIME_PROMPT=''
  [[ -f pyproject.toml || -f requirements.txt || -n "$VIRTUAL_ENV" ]] && P3TA_RUNTIME_PROMPT+="${P3TA_YELLOW} python ${P3TA_RESET}"
  [[ -f package.json ]] && P3TA_RUNTIME_PROMPT+="${P3TA_GREEN} node ${P3TA_RESET}"
  [[ -f Cargo.toml ]] && P3TA_RUNTIME_PROMPT+="${P3TA_RED} rust ${P3TA_RESET}"
  [[ -f go.mod ]] && P3TA_RUNTIME_PROMPT+="${P3TA_BLUE} go ${P3TA_RESET}"

  PROMPT="${P3TA_PINK}${label}${P3TA_RESET}${P3TA_BLUE} %~${P3TA_RESET}${P3TA_GIT_PROMPT} ${marker} "
  RPROMPT="${P3TA_RUNTIME_PROMPT}"
}
add-zsh-hook precmd _p3ta_prompt_update

# Shared, deduplicated history across tmux panes.
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt APPEND_HISTORY SHARE_HISTORY EXTENDED_HISTORY
setopt HIST_IGNORE_ALL_DUPS HIST_FIND_NO_DUPS HIST_REDUCE_BLANKS
unsetopt INC_APPEND_HISTORY INC_APPEND_HISTORY_TIME HIST_VERIFY
[[ -e "$HISTFILE" ]] || { : >| "$HISTFILE"; chmod 600 "$HISTFILE" 2>/dev/null; }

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
