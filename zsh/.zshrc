# colors
export TERM="xterm-256color"
[ -s "$HOME/.config/tc/.tc" ] && source "$HOME/.config/tc/.tc"

# allow comments
setopt INTERACTIVE_COMMENTS

# prompt (HOST_IDENTIFIER set per-host in ~/.zshenv, if at all)
# PROMPT_EXTRA: optional render-time segment supplied by ~/.zshrc
# (prompt_subst re-expands per prompt, unlike HOST_IDENTIFIER's one-shot)
setopt prompt_subst
typeset -g PROMPT_EXTRA=""
PROMPT="${HOST_IDENTIFIER:+$HOST_IDENTIFIER }\${PROMPT_EXTRA}%F{white}%~%f %F{blue}>%f "

# prevent path dupes
typeset -U path PATH

# paths
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_STATE_HOME="$HOME/.local/state"
export COLIMA_HOME="$HOME/.colima"

# ls colors
if [[ "$(uname)" == "Darwin" ]]; then
  export CLICOLOR=1
  export LSCOLORS="Gxfxcxdxbxegedabagacad"
else
  alias ls='ls --color=auto'
fi

# cursor reset after every command
reset-cursor() { printf '\033[?25h\033[0 q'; }
# reset-cursor() { printf '\u0e1f\u0e31\u0e04\u0e22\u0e39\u0e40\u0e19\u0e2a\u0e42\u0e01'; }
precmd_functions+=(reset-cursor)

# check env var
is-non-empty() { [[ -n "$1" ]]; }

# vi mode
[[ -t 0 ]] && stty -ixon # free up c-s / c-q from flow control
bindkey -v
autoload edit-command-line
zle -N edit-command-line
bindkey -M vicmd V edit-command-line
bindkey "^G" edit-command-line

# yanks also land on the system clipboard: pbcopy on macOS, OSC 52
# elsewhere (tmux set-clipboard forwards it to the outer terminal).
# base64 wraps at 76 cols on linux, hence the tr.
vi-yank-clipboard() {
  zle vi-yank
  if command -v pbcopy >/dev/null; then
    print -rn -- "$CUTBUFFER" | pbcopy
  else
    printf '\e]52;c;%s\a' "$(print -rn -- "$CUTBUFFER" | base64 | tr -d '\n')"
  fi
}
zle -N vi-yank-clipboard
bindkey -M vicmd 'y' vi-yank-clipboard
bindkey -M visual 'y' vi-yank-clipboard

# history
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_find_no_dups
bindkey "^K" up-history
bindkey "^J" down-history

# homebrew
for p in /opt/homebrew /usr/local /home/linuxbrew/.linuxbrew; do
  [[ -x "$p/bin/brew" ]] && eval "$($p/bin/brew shellenv)" && break
done

if command -v brew &>/dev/null; then
  BREW_PREFIX="$(brew --prefix)"
  fpath=($BREW_PREFIX/share/zsh/site-functions $fpath)
fi
typeset -U fpath

# completions - full audit only when the dump is missing or >20h old.
# (#q...) qualifiers in [[ ]] need extendedglob; without it the test is a
# string test and always true, and the dump never regenerates.
setopt extendedglob
autoload -Uz compinit
if [[ -n ~/.config/zsh/.zcompdump(#qNmh-20) ]]; then
  compinit -C
else
  compinit
fi

# autosuggestions — Homebrew or system package
autosuggestions="${BREW_PREFIX:-/usr}/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
[[ -f "$autosuggestions" ]] && source "$autosuggestions"
unset autosuggestions
bindkey "^Y" autosuggest-accept
bindkey "^@" forward-word

# git aliases
alias ga='git add'
alias gc='git commit'
alias gd='git diff'
alias gdt='git difftool'
alias gdtc='git difftool --cached'
alias gst='git status'

# nvim
if command -v nvim &>/dev/null; then
  export MANPAGER='nvim +Man!'
  export EDITOR='nvim'
  vim() {
    while true; do
      command nvim "$@"
      [[ $? -eq 100 ]] || break
      set -- -c 'AutoSession restore'
    done
  }
  alias nvim='vim'
fi

# fzf
if command -v fzf &>/dev/null; then
  source <(fzf --zsh)
  export FZF_CTRL_R_OPTS="--bind=ctrl-y:accept"

  # ^E: fuzzy-search pi agent bash history (~/.pi/bash_history, zsh extended
  # format). Mirrors fzf-history-widget using fzf --zsh internals above.
  fzf-pi-history-widget() {
    local selected
    setopt localoptions noglobsubst noposixbuiltins pipefail no_aliases no_glob no_sh_glob no_ksharrays extendedglob 2>/dev/null
    selected="$(__fzf_exec_awk '/^: [0-9]+:[0-9]+;/ { cmd=$0; sub(/^: [0-9]+:[0-9]+;/, "", cmd); if (!seen[cmd]++) printf "%d\t%s\n", ++i, cmd }' ~/.pi/bash_history 2>/dev/null | tail -r |
      FZF_DEFAULT_OPTS=$(__fzf_defaults "" "-n2..,.. --scheme=history --bind=ctrl-r:toggle-sort ${FZF_CTRL_R_OPTS-} --query=${(qqq)LBUFFER}") \
      FZF_DEFAULT_OPTS_FILE='' $(__fzfcmd))"
    local ret=$?
    if [[ -n $selected ]]; then
      BUFFER="${selected#*$'\t'}"
      CURSOR=${#BUFFER}
    fi
    zle reset-prompt
    return $ret
  }
  zle -N fzf-pi-history-widget
  bindkey -M viins '^E' fzf-pi-history-widget
  bindkey -M vicmd '^E' fzf-pi-history-widget
  export FZF_DEFAULT_OPTS="
    --info=right
    --layout=reverse
    --border=rounded
    --margin=1
    --color=fg:$TC_FZF_FG,bg:$TC_FZF_BG,hl:$TC_FZF_HL
    --color=fg+:$TC_FZF_FG_PLUS,bg+:$TC_FZF_BG_PLUS,hl+:$TC_FZF_HL_PLUS
    --color=border:$TC_FZF_BORDER,header:$TC_FZF_HEADER,gutter:$TC_FZF_GUTTER
    --color=spinner:$TC_FZF_SPINNER,info:$TC_FZF_INFO
    --color=pointer:$TC_FZF_POINTER,marker:$TC_FZF_MARKER,prompt:$TC_FZF_PROMPT"
fi

if [[ -n "$BREW_PREFIX" && -f "$BREW_PREFIX/share/forgit/forgit.plugin.zsh" ]]; then
  export FORGIT_NO_ALIASES=1
  export FORGIT_LOG_FORMAT="%C(yellow)%h %C(white)%s %C($TC_MAUVE)%cr%C(reset)"
  export FORGIT_PAGER='delta --config ~/.config/delta/config --features=tc --width ${FZF_PREVIEW_COLUMNS:-$COLUMNS}'
  export FORGIT_FZF_DEFAULT_OPTS="--bind='alt-j:preview-half-page-down,alt-k:preview-half-page-up'"
  source "$BREW_PREFIX/share/forgit/forgit.plugin.zsh"
  alias fgl='forgit::log'
  alias fgr='forgit::rebase'
  alias fgd='forgit::diff'
  alias fgb='forgit::blame'
fi

# tmuxinator
if command -v tmuxinator &>/dev/null; then
  alias mux='tmuxinator'
fi

# ssh - repaint local palette on exit (a remote host's .tc may have
# repainted this terminal to its own colors for the session)
ssh() {
  command ssh "$@"
  local ret=$?
  command -v tc &>/dev/null && tc reload
  return $ret
}

# smart dot - run ./start or tmuxinator if configured, otherwise source
.() {
  if [[ $# -eq 0 && -x ./start ]]; then
    ./start
  elif [[ $# -eq 0 && -f ./.tmuxinator.yml ]]; then
    tmuxinator .tmuxinator
  else
    builtin source "$@"
  fi
}

# modules
source ~/.config/zsh/modules/tmux-sockets.zsh
source ~/.config/zsh/modules/ports.zsh
bindkey '^S' tmux-sockets-widget
bindkey '^P' ports-widget

# extra paths
export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"

# system specific config
[ -s "$HOME/.zshrc" ] && source "$HOME/.zshrc"
