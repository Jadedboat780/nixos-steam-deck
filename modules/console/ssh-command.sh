cmd="${SSH_ORIGINAL_COMMAND-}"
if [ -z "$cmd" ]; then
  exec "$SHELL" -l
fi

case "$cmd" in
  "rsync --server"* | "scp "* | *sftp-server* | internal-sftp* | git-upload-pack* | git-receive-pack* | *"nix-store --serve"* | *"nix-daemon --stdio"*)
    exec "$SHELL" -c "$cmd"
    ;;
esac

printf '$ %s\n' "$cmd" >"$SCREEN_LOG"

if [ -t 0 ] && [ -t 1 ]; then
  exec tmux new-session -s "cmd-$$" -- "$BASH" -c '
    "$SHELL" -c "$1"
    rc=$?
    if [ "$rc" -ne 0 ]; then
      printf "\n[exit code %s] Press Enter to close\n" "$rc"
      read -r _
    fi
  ' _ "$cmd"
fi

exec > >(tee -p >("$SCREEN_FILTER" >>"$SCREEN_LOG")) 2> >(tee -p >("$SCREEN_FILTER" >>"$SCREEN_LOG") >&2)
exec "$SHELL" -c "$cmd"
