sig() { stat -c '%y %s' "$SCREEN_LOG" 2>/dev/null; }
age() { echo $(($(date +%s) - $(stat -c %Y "$SCREEN_LOG" 2>/dev/null || echo 0))); }
has_session() { tmux ls -F '#{session_name}' 2>/dev/null | grep -q '^cmd-'; }

shown=""
skip=""
while true; do
  session="$(tmux ls -F '#{session_name}' 2>/dev/null | grep -m1 '^cmd-')"
  if [ -n "$session" ]; then
    printf '\033[13]\033[9;0]'
    tmux attach-session -r -t "$session"
    sleep 0.5
    shown=""
    skip="$(sig)"
    continue
  fi
  if [ "$(age)" -lt 60 ] && [ "$(sig)" != "$skip" ]; then
    if [ "$(sig)" != "$shown" ]; then
      shown="$(sig)"
      printf '\033[13]\033[9;0]'
      clear
      tail -n "$(($(tput lines) - 1))" "$SCREEN_LOG"
    fi
    sleep 1
    continue
  fi
  printf '\033[9;1]'
  clear
  fastfetch
  idle="$(sig)"
  until has_session || [ "$(sig)" != "$idle" ]; do
    sleep 1
  done
  shown=""
done
