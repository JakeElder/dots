# fzf view of listening TCP sockets; ctrl-x kills the process
ports() {
  # lister is a string so fzf's ctrl-x reload can re-run it
  local list='
    pids=$(lsof -tiTCP -sTCP:LISTEN | sort -un | paste -sd, -)
    lsof -iTCP -sTCP:LISTEN -P -n | awk '\''
      NR==FNR { if (/^p/) pid=substr($0,2); else if (/^n/) cwd[pid]=substr($0,2); next }
      FNR==1 { printf "%-8s %-8s %-26s  %-10s %-5s %-15s %s\n", "PID", "USER", "CWD", "COMMAND", "TYPE", "HOST", "PORT"; next }
      { addr = $(NF-1); match(addr, /:[0-9]+$/); host = substr(addr, 1, RSTART-1); port = substr(addr, RSTART+1); c = cwd[$2]; sub(ENVIRON["HOME"], "~", c); if (length(c) > 26) c = "..." substr(c, length(c)-22); printf "%-8s %-8s %-26s  %-10s %-5s %-15s %s\n", $2, $3, c, $1, $5, host, port }
    '\'' <(lsof -nP -a -d cwd -Fp -Fn -p "$pids" 2>/dev/null) -
  '
  zsh -c "$list" | fzf \
    --height="${FZF_TMUX_HEIGHT:-40%}" --min-height=20+ \
    --header-lines=1 \
    --bind="ctrl-z:ignore,ctrl-x:execute-silent(kill {1})+reload(zsh -c ${(q)list})"
}

# zle wrapper; bound to a key in .zshrc. widget-run commands don't get the
# terminal (no tcsetpgrp, stdin is /dev/null), so run it via accept-line as a
# normal foreground command instead; push-line stashes any typed text
ports-widget() {
  zle push-line
  BUFFER="ports"
  zle accept-line
}
[[ -t 0 ]] && zle -N ports-widget
