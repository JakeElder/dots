# fzf pick a tmux socket: union of ~/code tmuxinator projects and live
# servers (core/home excluded). running first, then not running, alpha
# within. enter attaches (starting the project first if down: ./start if
# present, else tmuxinator); ctrl-d kills.
tmux-sockets() {
  # lister is a string so fzf's ctrl-d reload can re-run it
  local list='
    typeset -A repos count_of
    local -a running dead
    local f s name n max=0
    for f in ~/code/*/.tmuxinator.yml(N); do
      name=$(grep -m1 "tmux_options:" "$f" | sed -n "s/.*-L \([a-zA-Z0-9._-]*\).*/\1/p")
      [[ -n "$name" ]] && repos[$name]=1
    done
    for s in /tmp/tmux-$UID/*(N); do
      name=${s:t}
      [[ "$name" == core || "$name" == home ]] && continue
      n=$(tmux -L "$name" list-sessions 2>/dev/null | wc -l | tr -d " ")
      [[ "$n" != "0" ]] || continue
      running+=("$name")
      count_of[$name]=$n
    done
    for name in ${(k)repos}; do
      (( ${running[(Ie)$name]} )) || dead+=("$name")
    done
    for name in "${running[@]}" "${dead[@]}"; do
      (( ${#name} > max )) && max=${#name}
    done
    for name in ${(o)running}; do
      printf "\x1b[32m\xe2\x97\x8f\x1b[0m\t%-${max}s\t\x1b[90m%s sessions\x1b[0m\n" "$name" "${count_of[$name]}"
    done
    for name in ${(o)dead}; do
      printf "\x1b[90m\xe2\x97\x8f\x1b[0m\t%-${max}s\t\n" "$name"
    done
  '
  local line name count
  line=$(zsh -c "$list" | fzf --ansi \
    --height="${FZF_TMUX_HEIGHT:-40%}" --min-height=20+ \
    --delimiter='\t' \
    --bind="ctrl-z:ignore,ctrl-d:execute-silent(tmux -L \$(echo {2}) kill-server)+reload(zsh -c ${(q)list})") || return
  name=$(echo "$line" | cut -f2 | sed 's/ *$//')
  count=$(echo "$line" | cut -f3)
  [[ -n "$name" ]] || return

  # down: find the project that owns this socket
  local f proj=""
  if [[ -z "$count" ]]; then
    for f in ~/code/*/.tmuxinator.yml(N); do
      if [[ $(grep -m1 "tmux_options:" "$f" | sed -n 's/.*-L \([a-zA-Z0-9._-]*\).*/\1/p') == "$name" ]]; then
        proj=$f
        break
      fi
    done
    [[ -n "$proj" ]] || return
  fi

  if [[ -n "$TMUX" ]]; then
    # starters run post-detach so their attach lands in the real terminal,
    # not the popup/pane that issued them
    local cmd="tmux -L ${(q)name} attach"
    if [[ -n "$proj" ]]; then
      if [[ -x "${proj:h}/start" ]]; then
        cmd="cd ${(q)proj:h} && ./start"
      else
        cmd="cd ${(q)proj:h} && tmuxinator start -p ${(q)proj} --no-attach && tmux -L ${(q)name} attach"
      fi
    fi
    tmux detach-client -E "$cmd"
  else
    if [[ -n "$proj" && -x "${proj:h}/start" ]]; then
      (cd "${proj:h}" && ./start) # attaches itself
    else
      [[ -n "$proj" ]] && (cd "${proj:h}" && tmuxinator start -p "$proj" --no-attach)
      tmux -L "$name" attach
    fi
  fi
}

# zle wrapper; bound to a key in .zshrc. widget-run commands don't get the
# terminal (no tcsetpgrp, stdin is /dev/null), so run it via accept-line as a
# normal foreground command instead; push-line stashes any typed text
tmux-sockets-widget() {
  zle push-line
  BUFFER="tmux-sockets"
  zle accept-line
}
[[ -t 0 ]] && zle -N tmux-sockets-widget
