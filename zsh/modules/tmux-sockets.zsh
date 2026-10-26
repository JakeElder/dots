# fzf pick a tmux socket: union of ~/code tmuxinator projects and live
# servers (core/home excluded). running first, then not running, alpha
# within. enter attaches (starting the project first if down: ./start if
# present, else tmuxinator); ctrl-d kills.
tmux-sockets() {
  # lister is a string so fzf's ctrl-d reload can re-run it
  local list='
    typeset -A repos count_of
    local -a running dead
    local f s name n max=0 line opts
    for f in ~/code/*/.tmuxinator.yml(N); do
      while IFS= read -r line; do
        [[ "$line" == *tmux_options:* ]] || continue
        opts=${line#*tmux_options:}
        [[ "$opts" == *"-L "* ]] || break
        name=${${opts#*-L }%%[[:space:]]*}
        [[ -n "$name" ]] && repos[$name]=$f
        break
      done < "$f"
    done
    for s in /tmp/tmux-$UID/*(N); do
      name=${s:t}
      [[ "$name" == core || "$name" == home ]] && continue
      n=$(tmux -L "$name" display-message -p "#{server_sessions}" 2>/dev/null) || continue
      [[ "$n" == <-> && "$n" -gt 0 ]] || continue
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
      printf "\x1b[90m\xe2\x97\x8f\x1b[0m\t%-${max}s\t\t%s\n" "$name" "${repos[$name]}"
    done
  '
  local line name count proj
  local -a fields fzf_opts
  [[ -n "$TMUX" ]] && fzf_opts+=(--border=none)
  line=$(zsh -c "$list" | fzf --ansi "${fzf_opts[@]}" \
    --height="${FZF_TMUX_HEIGHT:-40%}" --min-height=20+ \
    --delimiter='\t' --with-nth=1..3 --tabstop=2 \
    --jump-labels=HIJKLMNOPQRSTUVWXYZ --color=alt-bg:"$TC_BASE" \
    --bind="tab:jump,jump:accept,ctrl-z:ignore,ctrl-d:execute-silent(tmux -L {2} kill-server)+reload(zsh -c ${(q)list})") || return
  fields=("${(@ps:\t:)line}")
  name=${fields[2]%% *}
  count=$fields[3]
  proj=$fields[4]
  [[ -n "$name" ]] || return
  [[ -n "$count" || -n "$proj" ]] || return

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
[[ -o interactive && -t 0 ]] && zle -N tmux-sockets-widget
