#!/usr/bin/env sh
out=$(chezmoi status 2>/dev/null)
rc=$?
char="${1:-}"
if [ "$rc" -ne 0 ]; then
    printf '#[fg=red]%s' "$char"
elif [ -z "$out" ]; then
    printf '#[fg=green]%s' "$char"
else
    printf '#[fg=yellow]%s' "$char"
fi
